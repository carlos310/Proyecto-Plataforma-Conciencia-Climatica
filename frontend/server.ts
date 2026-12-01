// Punto de entrada del frontend: sirve la app compilada (dist/browser) y reenvía /api al backend.
// Ejecutar desde la carpeta frontend/:  npm run serve   (o npm run start:prod para compilar y servir)
//
// Variables (opcionales, se pueden poner en frontend/.env):
//   PORT         puerto de este servidor             (por defecto 8080)
//   BACKEND_URL  dónde está la API del backend       (por defecto http://localhost:4000)
//   DIST_DIR     carpeta del build de Angular         (por defecto dist/browser)
import fs from "node:fs";
import path from "node:path";
import { createFrontendApp } from "./server/app.js";

try {
  process.loadEnvFile(".env");
} catch {
  // Sin frontend/.env se usan los valores por defecto
}

const PORT = Number(process.env["PORT"] ?? 8080);
const BACKEND_URL = process.env["BACKEND_URL"] ?? "http://localhost:4000";
const distDir = path.resolve(process.env["DIST_DIR"] ?? "dist/browser");

if (!fs.existsSync(path.join(distDir, "index.html"))) {
  console.warn(`No se encontró ${path.join(distDir, "index.html")}. Ejecuta primero "npm run build".`);
}

createFrontendApp({ distDir, backendUrl: BACKEND_URL }).listen(PORT, () => {
  console.log(`Frontend escuchando en http://localhost:${PORT}  (API reenviada a ${BACKEND_URL})`);
});
