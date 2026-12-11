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

// 1) Adaptadores
const ticketAdapter = new TicketAdapter();
const modeloAdapter = new GeminiModeloAdapter();
const productoAdapter = new ProductoAdapter();

// 2) Aplicaciones
const ticketApp = new ticketApplication(ticketAdapter);
const agenteApp = new AgenteApplication(
    modeloAdapter,
    productoAdapter,
);
const asesoriaApp = new AsesoriaApplication(
    ticketApp,
    agenteApp,
);

// 3) Controlador
const agenteController = new AgenteController(
    asesoriaApp,
);

agenteRouter.post(
    "/consulta",
    authenticateToken,
    (req: Request, res: Response) =>
        agenteController.consultar(req, res),
);

// Nueva ruta para el nodo de mantenimiento
agenteRouter.post(
    "/mantenimiento",
    authenticateToken,
    (req: Request, res: Response) =>
        agenteController.mantenimiento(req, res),
);

export default agenteRouter;