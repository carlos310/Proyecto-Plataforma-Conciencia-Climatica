// routes/AgenteRoutes.ts
import { Router, Request, Response } from "express";
import { ticketApplication } from "../../app/ticketAgenteApplication.js";
import { AgenteApplication } from "../../app/agenteApplication.js";
import { AsesoriaApplication } from "../../app/asesoriaApplication.js";
import { TicketAdapter } from "../adapter/ticketAgenteAdapter.js";
import { GeminiModeloAdapter } from "../adapter/geminiModeloAdapter.js";
import { ProductoAdapter } from "../adapter/productoAdapter.js";
import { AgenteController } from "../controller/agenteController.js";
import { authenticateToken } from "../web/authMiddleware.js";

const agenteRouter = Router();

// 1) adaptadores: hablan con el exterior
const ticketAdapter = new TicketAdapter();
const modeloAdapter = new GeminiModeloAdapter();
const productoAdapter = new ProductoAdapter(); // catálogo: productos activos de la base de datos
// 2) aplicaciones: la lógica
const ticketApp = new ticketApplication(ticketAdapter);
const agenteApp = new AgenteApplication(modeloAdapter, productoAdapter);
const asesoriaApp = new AsesoriaApplication(ticketApp, agenteApp);
// 3) controller
const agenteController = new AgenteController(asesoriaApp);

agenteRouter.post("/consulta", authenticateToken, (req: Request, res: Response) =>
    agenteController.consultar(req, res));

export default agenteRouter;