import { Router, Request, Response } from "express";
import { ticketApplication } from "../../app/ticketAgenteApplication.js";
import { TicketAdapter } from "../adapter/ticketAgenteAdapter.js";
import { ticketAgenteController } from "../controller/ticketAgenteController.js";
import { authenticateToken, soloAdmin } from "../web/authMiddleware.js";

const ticketAgenteRouter = Router();
const ticketApp = new ticketApplication(new TicketAdapter());
const ticketController = new ticketAgenteController(ticketApp);

// "/mios" debe ir ANTES de "/:id", o Express interpretaría "mios" como un id
ticketAgenteRouter.get("/mios", authenticateToken, (req: Request, res: Response) =>
    ticketController.getMisTickets(req, res));
ticketAgenteRouter.get("/", authenticateToken, soloAdmin, (req: Request, res: Response) =>
    ticketController.getAllTicket(req, res));
ticketAgenteRouter.get("/usuario/:id", authenticateToken, soloAdmin, (req: Request<{ id: string }>, res: Response) =>
    ticketController.getTicketbyUser(req, res));
ticketAgenteRouter.get("/:id", authenticateToken, (req: Request<{ id: string }>, res: Response) =>
    ticketController.getTicketById(req, res));
ticketAgenteRouter.put("/:id", authenticateToken, soloAdmin, (req: Request<{ id: string }>, res: Response) =>
    ticketController.updateTicket(req, res));
ticketAgenteRouter.delete("/:id", authenticateToken, soloAdmin, (req: Request<{ id: string }>, res: Response) =>
    ticketController.deleteTicket(req, res));

export default ticketAgenteRouter;