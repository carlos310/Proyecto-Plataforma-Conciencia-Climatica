import type { ItemSolicitado, PedidoFacturado } from "./pedido.js";

export interface PedidoPort {
    // Guarda venta, detalle de productos y factura PENDIENTE en una sola transacción
    registrarPedido(usuarioId: number, cliente: string, items: ItemSolicitado[]): Promise<PedidoFacturado>;
}
