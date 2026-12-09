// routes/PedidoRoutes.ts
// Pedidos armados con el Asesor: cualquier usuario con sesión registra su pedido como factura pendiente de pago.
import { Router, Request, Response } from "express";
import { PedidoAdapter } from "../adapter/pedidoAdapter.js";
import { PedidoApplication } from "../../app/pedidoApplication.js";
import { PedidoController } from "../controller/pedidoController.js";
import { authenticateToken } from "../web/authMiddleware.js";

const pedidoRouter = Router();
const pedidoController = new PedidoController(new PedidoApplication(new PedidoAdapter()));

pedidoRouter.post("/", authenticateToken, (req: Request, res: Response) => pedidoController.facturar(req, res));

export default pedidoRouter;
