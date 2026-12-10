// Aplicación Express del frontend: entrega la app de Angular compilada y reenvía /api al backend.
// Está separada de server.ts para poder probarla en los tests con carpetas y backends de prueba.
// @ts-ignore: express se proporciona en el entorno de ejecución del frontend
import express, { type NextFunction, type Request, type Response } from "express";
import path from "node:path";
// @ts-ignore: el proxy se proporciona junto con las dependencias del frontend
import { createProxyMiddleware } from "http-proxy-middleware";

export interface FrontendAppOptions {
  /** Carpeta con el build de Angular (la que contiene index.html) */
  distDir: string;
  /** URL del backend, por ejemplo http://localhost:4000 o https://localhost:4000 */
  backendUrl: string;
}

export function createFrontendApp({ distDir, backendUrl }: FrontendAppOptions) {
  const app = express();
  const indexHtml = path.join(path.resolve(distDir), "index.html");

  // Todo lo que empiece por /api se envía al backend tal cual (misma ruta, query, cabeceras y cuerpo)
  app.use(createProxyMiddleware({
    target: backendUrl,
    changeOrigin: true,
    pathFilter: "/api",
    secure: false, // acepta el certificado autofirmado si el backend corre en HTTPS (cert.pem)
  }));

  // Archivos de Angular (index.html, js, css, imágenes)
  app.use(express.static(distDir));

  // Rutas de Angular (/productos, /facturas...) no son archivos: se responde con index.html
  app.use((req, res, next) => {
    if (req.method !== "GET" && req.method !== "HEAD") return next();
    res.sendFile(indexHtml);
  });

  return app;
}
