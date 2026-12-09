import type { PedidoPort } from "../domain/pedidoPort.js";
import { PedidoInvalidoError, type ItemSolicitado, type PedidoFacturado } from "../domain/pedido.js";

export class PedidoApplication {
    constructor(private readonly port: PedidoPort) {}

    // Registra el pedido como factura pendiente de pago. Si el mismo producto viene repetido, se suman las cantidades.
    async facturarPedido(usuarioId: number, cliente: string, items: ItemSolicitado[]): Promise<PedidoFacturado> {
        const agrupados = new Map<number, number>();
        for (const { id, cantidad } of items) agrupados.set(id, (agrupados.get(id) ?? 0) + cantidad);
        if (agrupados.size === 0) throw new PedidoInvalidoError("El pedido está vacío");

        return this.port.registrarPedido(
            usuarioId,
            cliente,
            [...agrupados].map(([id, cantidad]) => ({ id, cantidad })),
        );
    }
}
