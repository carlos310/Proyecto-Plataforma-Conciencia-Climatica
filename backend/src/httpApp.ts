// Aplicación Express del backend: solo la API (/api/...).
// Está separada de server.ts para poder probarla en los tests sin conectar a la base de datos ni abrir un puerto fijo.
import express from "express";
import cors from "cors";

// Routers
import userRouter from "./infrastructure/routes/UserRoutes.js";
import productoRouter from "./infrastructure/routes/ProductoRoutes.js";
import ingresoRouter from "./infrastructure/routes/IngresosRoutes.js";
import gastoRouter from "./infrastructure/routes/GastosRoutes.js";
import costoRouter from "./infrastructure/routes/CostosRoutes.js";
import compraRouter from "./infrastructure/routes/ComprasRoutes.js";
import proveedorRouter from "./infrastructure/routes/ProveedorRoutes.js";
import clienteRouter from "./infrastructure/routes/ClienteRoutes.js";
import empleadoRouter from "./infrastructure/routes/EmpleadoRoutes.js";
import ventaRouter from "./infrastructure/routes/VentaRoutes.js";
import facturaRouter from "./infrastructure/routes/FacturaRoutes.js";
import agenteRouter from "./infrastructure/routes/AgenteRoutes.js";
import ticketAgenteRouter from "./infrastructure/routes/TicketAgenteRoutes.js";
import pedidoRouter from "./infrastructure/routes/PedidoRoutes.js";

// Orígenes que pueden llamar a la API desde el navegador
export const ALLOWED_ORIGINS = [
  "http://localhost:4200",                          // frontend con ng serve
  "http://localhost:8080",                          // frontend con su server.ts (npm run serve)
  "http://localhost:8082",                          // frontend en Docker
  "https://localhost",                              // app Android (Capacitor)
  "http://192.168.1.7:4000",
  "https://sphere-elevating-vertical.ngrok-free.dev" // URL pública de ngrok
];

export function createApp() {
  const app = express();

  // CORS primero, antes que todo
  app.use(cors({
    origin: ALLOWED_ORIGINS,
    methods: ["GET", "POST", "PUT", "DELETE", "OPTIONS"],
    allowedHeaders: ["Content-Type", "Authorization", "ngrok-skip-browser-warning"],
    credentials: true
  }));

  // Log de cada solicitud: método, ruta, código de respuesta y tiempo (para ver en la terminal lo que llega del front)
  app.use((req, res, next) => {
    const inicio = Date.now();
    res.on("finish", () => {
      console.log(`[${new Date().toLocaleTimeString()}] ${req.method} ${req.originalUrl} -> ${res.statusCode} (${Date.now() - inicio} ms)`);
    });
    next();
  });
  app.use(express.json());
  app.use(express.urlencoded({ extended: true }));

  // API routes
  app.use("/api/usuarios", userRouter);
  app.use("/api/productos", productoRouter);
  app.use("/api/ingresos", ingresoRouter);
  app.use("/api/gastos", gastoRouter);
  app.use("/api/costos", costoRouter);
  app.use("/api/compras", compraRouter);
  app.use("/api/proveedores", proveedorRouter);
  app.use("/api/clientes", clienteRouter);
  app.use("/api/empleados", empleadoRouter);
  app.use("/api/ventas", ventaRouter);
  app.use("/api/facturas", facturaRouter);
  app.use("/api/agente", agenteRouter);
  app.use("/api/ticket-agente", ticketAgenteRouter);
  app.use("/api/pedidos", pedidoRouter);

  // El frontend ya no se entrega desde aquí: lo sirve frontend/server.ts (o ng serve / nginx)
  return app;
}
