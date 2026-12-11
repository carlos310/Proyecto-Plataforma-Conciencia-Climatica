// controller/agenteController.ts
import { Request, Response } from "express";
import { AsesoriaApplication } from "../../app/asesoriaApplication.js";
import { PedidoEntradaSchema } from "../../agent/schemas.js";

export class AgenteController {
    constructor(private readonly asesoria: AsesoriaApplication) {}

    async consultar(req: Request, res: Response): Promise<Response> {
        const usuarioID = Number((req as any).user?.id);

        if (!Number.isInteger(usuarioID) || usuarioID < 1) {
            return res.status(401).json({
                error: "Usuario no autenticado",
            });
        }

        const mensaje =
            typeof req.body?.mensaje === "string"
                ? req.body.mensaje.trim()
                : "";

        if (mensaje.length < 3 || mensaje.length > 1000) {
            return res.status(400).json({
                error: "El mensaje debe tener entre 3 y 1000 caracteres",
            });
        }

        // Pedido opcional: [{ id, cantidad }]
        const pedido = PedidoEntradaSchema.safeParse(
            req.body?.pedido ?? [],
        );

        if (!pedido.success) {
            return res.status(400).json({
                error: "El pedido enviado no es válido",
            });
        }

        try {
            return res.status(200).json(
                await this.asesoria.asesorar(
                    usuarioID,
                    mensaje,
                    pedido.data,
                ),
            );
        } catch (error) {
            if ((error as { status?: number })?.status === 429) {
                console.warn(
                    "[AgenteController] Cuota de Gemini agotada",
                );

                return res.status(503).json({
                    error:
                        "El asesor alcanzó el límite de consultas por hoy. Intenta de nuevo más tarde.",
                });
            }

            console.error(
                "[AgenteController] Error consultando al agente",
                error instanceof Error
                    ? error.message
                    : "Error desconocido",
            );

            return res.status(500).json({
                error: "No se pudo procesar la consulta",
            });
        }
    }

    // Ejecuta el nodo de mantenimiento para un pedido confirmado
    async mantenimiento(
        req: Request,
        res: Response,
    ): Promise<Response> {
        const usuarioID = Number(
            (req as any).user?.id,
        );

        if (!Number.isInteger(usuarioID) || usuarioID < 1) {
            return res.status(401).json({
                error: "Usuario no autenticado",
            });
        }

        const pedido = PedidoEntradaSchema
            .min(1)
            .safeParse(req.body?.pedido ?? []);

        if (!pedido.success) {
            return res.status(400).json({
                error: "El pedido confirmado no es válido",
            });
        }

        try {
            const respuesta =
                await this.asesoria.mantenimiento(
                    pedido.data,
                );

            return res.status(200).json(respuesta);
        } catch (error) {
            console.error(
                "[AgenteController] Error generando mantenimiento",
                error instanceof Error
                    ? error.message
                    : "Error desconocido",
            );

            return res.status(500).json({
                error:
                    "No se pudieron generar las instrucciones de mantenimiento",
            });
        }
    }
}