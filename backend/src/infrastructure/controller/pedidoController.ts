import type { Request, Response } from "express";
import { z } from "zod";
import type { PedidoApplication } from "../../app/pedidoApplication.js";
import { PedidoInvalidoError } from "../../domain/pedido.js";

const PedidoSchema = z.object({
    items: z.array(z.object({
        id: z.number().int().positive(),
        cantidad: z.number().int().min(1).max(1000),
    })).min(1).max(50),
});

export class PedidoController {
    constructor(private readonly app: PedidoApplication) {}

    // POST /api/pedidos  { items: [{ id, cantidad }] } → 201 con la factura PENDIENTE guardada
    async facturar(req: Request, res: Response): Promise<Response> {
        const usuario = (req as any).user as { id?: number; email?: string } | undefined;
        const usuarioId = Number(usuario?.id);
        if (!Number.isInteger(usuarioId) || usuarioId < 1) {
            return res.status(401).json({ error: "Usuario no autenticado" });
        }

        const datos = PedidoSchema.safeParse(req.body);
        if (!datos.success) {
            return res.status(400).json({ error: "El pedido debe tener entre 1 y 50 productos con cantidades válidas" });
        }

        try {
            const factura = await this.app.facturarPedido(usuarioId, usuario?.email ?? `Usuario #${usuarioId}`, datos.data.items);
            return res.status(201).json(factura);
        } catch (error) {
            if (error instanceof PedidoInvalidoError) {
                return res.status(400).json({ error: error.message });
            }
            console.error("[PedidoController] Error registrando el pedido", error instanceof Error ? error.message : error);
            return res.status(500).json({ error: "No se pudo guardar la factura. Intenta de nuevo." });
        }
    }
}
