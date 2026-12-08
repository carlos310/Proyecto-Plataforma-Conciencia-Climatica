// controller/agenteController.ts
import { Request, Response } from "express";
import { AsesoriaApplication } from "../../app/asesoriaApplication.js";

export class AgenteController {
    constructor(private readonly asesoria: AsesoriaApplication) {}

    async consultar(req: Request, res: Response): Promise<Response> {
        const usuarioID = Number((req as any).user?.id);
        if (!Number.isInteger(usuarioID) || usuarioID < 1) {
            return res.status(401).json({ error: "Usuario no autenticado" });
        }
        const mensaje = typeof req.body?.mensaje === "string" ? req.body.mensaje.trim() : "";
        if (mensaje.length < 3 || mensaje.length > 1000) {
            return res.status(400).json({ error: "El mensaje debe tener entre 3 y 1000 caracteres" });
        }
        try {
            return res.status(200).json(await this.asesoria.asesorar(usuarioID, mensaje));
        } catch (error) {
            console.error("[AgenteController] Error consultando al agente", error instanceof Error ? error.message : "Error desconocido");
            return res.status(500).json({ error: "No se pudo procesar la consulta" });
        }
    }
}