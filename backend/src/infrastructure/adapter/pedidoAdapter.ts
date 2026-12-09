import type { EntityManager } from "typeorm";
import { AppDataSource } from "../config/data-base.js";
import type { PedidoPort } from "../../domain/pedidoPort.js";
import { PedidoInvalidoError, type ItemSolicitado, type LineaFactura, type PedidoFacturado } from "../../domain/pedido.js";

const redondear = (valor: number) => Math.round(valor * 100) / 100;

// Fecha local (YYYY-MM-DD) para las columnas tipo date
function hoy(): string {
    const f = new Date();
    return `${f.getFullYear()}-${String(f.getMonth() + 1).padStart(2, "0")}-${String(f.getDate()).padStart(2, "0")}`;
}

// Registra el pedido del Asesor siguiendo el modelo que ya usa la base de datos:
//   ventas (cabecera) → productos_has_ventas (detalle) → facturas (tipo VENTA, referencia = ven_id, PENDIENTE)
// La base de datos tiene triggers que hacen parte del trabajo:
//   - trg_create_factura_venta: al insertar la venta crea su factura VENTA en estado PENDIENTE
//   - trg_update_stock_venta_*: al insertar el detalle descuenta el stock de cada producto
// Por eso aquí NO se inserta la factura: se lee la que creó el trigger (y solo si no existe se crea).
// Todo en una transacción: si algo falla no queda nada a medias.
export class PedidoAdapter implements PedidoPort {
    async registrarPedido(usuarioId: number, cliente: string, items: ItemSolicitado[]): Promise<PedidoFacturado> {
        return AppDataSource.transaction(async (manager) => {
            const lineas = await this.armarLineas(manager, items);
            const cantidad = lineas.reduce((suma, l) => suma + l.cantidad, 0);
            const total = redondear(lineas.reduce((suma, l) => suma + l.subtotal, 0));
            const fecha = hoy();

            // Cliente asociado al usuario (si tiene ficha en la tabla clientes)
            const [clienteFila] = await manager.query(
                `SELECT cli_id FROM aqua_nova.clientes WHERE usu_id = $1 ORDER BY cli_id LIMIT 1`,
                [usuarioId],
            );

            const [venta] = await manager.query(
                `INSERT INTO aqua_nova.ventas (ven_total, ven_cantidad, ven_fecha, usu_id, cli_id)
                 VALUES ($1, $2, $3, $4, $5) RETURNING ven_id`,
                [total, cantidad, fecha, usuarioId, clienteFila?.cli_id ?? null],
            );

            for (const linea of lineas) {
                await manager.query(
                    `INSERT INTO aqua_nova.productos_has_ventas (ven_id, prod_id, phv_cantidad, phv_precio_unitario, phv_subtotal)
                     VALUES ($1, $2, $3, $4, $5)`,
                    [venta.ven_id, linea.productoId, linea.cantidad, linea.precioUnitario, linea.subtotal],
                );
            }

            const factura = await this.obtenerFactura(manager, venta.ven_id, {
                fecha, total, cantidad, usuarioId, cliente,
            });

            return {
                facturaId: factura.fac_id,
                ventaId: venta.ven_id,
                numero: `FAC-${String(factura.fac_id).padStart(6, "0")}`,
                fecha: new Date().toISOString(),
                estado: factura.fac_estado,
                cliente: factura.fac_proveedor_cliente,
                lineas,
                cantidad,
                total,
            };
        });
    }

    // Factura de la venta: la crea el trigger trg_create_factura_venta. Si el usuario no tiene ficha de cliente,
    // el trigger pone "Cliente Contado"; en ese caso se guarda su email para saber quién hizo el pedido.
    // Si la base de datos no tiene el trigger, se crea aquí con los mismos datos.
    private async obtenerFactura(
        manager: EntityManager,
        ventaId: number,
        datos: { fecha: string; total: number; cantidad: number; usuarioId: number; cliente: string },
    ): Promise<{ fac_id: number; fac_estado: string; fac_proveedor_cliente: string }> {
        const [creadaPorTrigger] = await manager.query(
            `SELECT fac_id, fac_estado, fac_proveedor_cliente FROM aqua_nova.facturas
             WHERE fac_tipo = 'VENTA' AND fac_referencia_id = $1 ORDER BY fac_id DESC LIMIT 1`,
            [ventaId],
        );

        if (creadaPorTrigger) {
            // Se asegura el estado pendiente de pago (por si el trigger cambia en el futuro)
            const [actualizada] = await manager.query(
                `UPDATE aqua_nova.facturas
                 SET fac_estado = 'PENDIENTE',
                     fac_proveedor_cliente = CASE WHEN fac_proveedor_cliente IS NULL OR fac_proveedor_cliente = 'Cliente Contado'
                                                  THEN $2 ELSE fac_proveedor_cliente END
                 WHERE fac_id = $1
                 RETURNING fac_id, fac_estado, fac_proveedor_cliente`,
                [creadaPorTrigger.fac_id, datos.cliente.slice(0, 100)],
            );
            return actualizada[0] ?? actualizada;
        }

        const [creada] = await manager.query(
            `INSERT INTO aqua_nova.facturas
               (fac_tipo, fac_referencia_id, fac_fecha, fac_total, fac_cantidad, fac_estado, fac_proveedor_cliente, usu_id)
             VALUES ('VENTA', $1, $2, $3, $4, 'PENDIENTE', $5, $6)
             RETURNING fac_id, fac_estado, fac_proveedor_cliente`,
            [ventaId, datos.fecha, datos.total, datos.cantidad, datos.cliente.slice(0, 100), datos.usuarioId],
        );
        return creada;
    }

    // Toma nombre y precio de la base de datos y valida que cada producto esté activo y con stock suficiente.
    // FOR UPDATE bloquea esas filas hasta terminar, para que dos pedidos a la vez no vendan el mismo stock.
    private async armarLineas(manager: EntityManager, items: ItemSolicitado[]): Promise<LineaFactura[]> {
        const ids = items.map((i) => i.id);
        const productos: { prod_id: number; prod_nombre: string; prod_categoria: string; prod_precio_venta: string; prod_stock: string }[] =
            await manager.query(
                `SELECT prod_id, prod_nombre, prod_categoria, prod_precio_venta, prod_stock
                 FROM aqua_nova.productos WHERE prod_id = ANY($1::int[]) AND prod_activo = true
                 FOR UPDATE`,
                [ids],
            );
        const porId = new Map(productos.map((p) => [p.prod_id, p]));

        return items.map(({ id, cantidad }) => {
            const producto = porId.get(id);
            if (!producto) throw new PedidoInvalidoError(`El producto #${id} ya no está disponible`);

            // El trigger de stock hace CAST(prod_stock AS INTEGER): si no es un número entero, la venta fallaría
            const stock = /^\s*-?\d+\s*$/.test(producto.prod_stock) ? Number.parseInt(producto.prod_stock, 10) : Number.NaN;
            if (!Number.isFinite(stock)) {
                throw new PedidoInvalidoError(`${producto.prod_nombre} no tiene un stock válido registrado; contacta a Aqua Nova`);
            }
            if (cantidad > stock) {
                throw new PedidoInvalidoError(`Solo hay ${stock} unidades disponibles de ${producto.prod_nombre}`);
            }

            const precioUnitario = Number(producto.prod_precio_venta);
            return {
                productoId: id,
                nombre: producto.prod_nombre,
                categoria: producto.prod_categoria,
                cantidad,
                precioUnitario,
                subtotal: redondear(precioUnitario * cantidad),
            };
        });
    }
}
