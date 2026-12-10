// agent/nodes/validarStock.ts
import type { ProductoCatalogo } from "../schemas.js";
import type { EstadoAgenteTipo } from "../states.js";
import type { CatalogoPort } from "./cargarCatalogo.js";

export interface AlertaStock {
  id: number;
  nombre: string;
  solicitado: number;
  disponible: number;
  motivo: "SIN_STOCK" | "STOCK_INSUFICIENTE";
}

// Nodo validarStock: consulta nuevamente la tabla de productos para refrescar existencias en tiempo real,
// filtra los productos agotados y valida si el pedido actual supera el stock disponible.
export const crearNodoValidarStock = (productos: CatalogoPort) =>
  async (estado: EstadoAgenteTipo): Promise<{
    catalogo: ProductoCatalogo[];
    alertasStock: AlertaStock[];
  }> => {
    try {
      // 1. Lectura fresca directa desde la tabla de productos (actualización constante)
      const listaActualizada = await productos.getProductoAllProducto();

      const catalogoActualizado: ProductoCatalogo[] = listaActualizada.map((p) => ({
        id: Number(p.id),
        nombre: p.name,
        categoria: p.category,
        descripcion: p.description,
        medidas: p.measure ?? "",
        material: p.material ?? "",
        precio: Number(p.sellValue),
        stock: String(p.stock ?? "0"),
      }));

      const porId = new Map(catalogoActualizado.map((p) => [p.id, p]));
      const alertasStock: AlertaStock[] = [];

      // 2. Validar el pedido actual del usuario contra el stock real
      for (const item of estado.pedido ?? []) {
        const prod = porId.get(item.id);
        const stockDisponible = prod ? Number(prod.stock ?? 0) : 0;

        if (!prod || stockDisponible <= 0) {
          alertasStock.push({
            id: item.id,
            nombre: prod?.nombre ?? `Producto #${item.id}`,
            solicitado: item.cantidad,
            disponible: 0,
            motivo: "SIN_STOCK",
          });
        } else if (item.cantidad > stockDisponible) {
          alertasStock.push({
            id: item.id,
            nombre: prod.nombre,
            solicitado: item.cantidad,
            disponible: stockDisponible,
            motivo: "STOCK_INSUFICIENTE",
          });
        }
      }

      // 3. Dejar en el catálogo solo productos con disponibilidad real (stock > 0)
      const catalogoDisponible = catalogoActualizado.filter(
        (p: ProductoCatalogo) => Number(p.stock ?? 0) > 0,
      );

      return {
        catalogo: catalogoDisponible,
        alertasStock,
      };
    } catch (error) {
      console.warn(
        "[validarStock] Error al refrescar stock, usando catálogo previo:",
        error instanceof Error ? error.message : error,
      );
      const fallbackDisponible = (estado.catalogo ?? []).filter(
        (p: ProductoCatalogo) => Number(p.stock ?? 0) > 0,
      );
      return {
        catalogo: fallbackDisponible,
        alertasStock: [],
      };
    }
  };