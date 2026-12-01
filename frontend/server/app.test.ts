// Tests del servidor del frontend (server/app.ts):
// - entrega los archivos de Angular y responde index.html en las rutas de la app
// - reenvía /api al backend sin alterar ruta, query, cabeceras ni cuerpo
// Se usan una carpeta dist de prueba y un backend falso que devuelve lo que recibe.
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import express from "express";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import type { Server } from "node:http";
import type { AddressInfo } from "node:net";
import { createFrontendApp } from "./app.js";

const INDEX_HTML = "<!doctype html><html><body><app-root></app-root></body></html>";
const MAIN_JS = "console.log('app');";

let distDir: string;
let backend: Server;
let backendUrl: string;
let frontend: Server;
let frontUrl: string;

function listen(app: express.Express): Promise<{ server: Server; url: string }> {
  return new Promise((resolve) => {
    const server = app.listen(0, () => {
      resolve({ server, url: `http://127.0.0.1:${(server.address() as AddressInfo).port}` });
    });
  });
}

function close(server: Server | undefined): Promise<void> {
  return new Promise((resolve) => (server ? server.close(() => resolve()) : resolve()));
}

beforeAll(async () => {
  // Build de Angular de prueba
  distDir = fs.mkdtempSync(path.join(os.tmpdir(), "aquanova-dist-"));
  fs.writeFileSync(path.join(distDir, "index.html"), INDEX_HTML);
  fs.writeFileSync(path.join(distDir, "main.js"), MAIN_JS);

  // Backend falso: responde con lo que le llegó
  const fake = express();
  fake.use(express.json());
  fake.get("/api/no-existe", (_req, res) => { res.status(404).json({ error: "no encontrado" }); });
  fake.all(/^\/api\/.*/, (req, res) => {
    res.json({
      method: req.method,
      url: req.originalUrl,
      authorization: req.headers["authorization"] ?? null,
      ngrokHeader: req.headers["ngrok-skip-browser-warning"] ?? null,
      body: req.body ?? null,
    });
  });
  ({ server: backend, url: backendUrl } = await listen(fake));

  ({ server: frontend, url: frontUrl } = await listen(createFrontendApp({ distDir, backendUrl })));
});

afterAll(async () => {
  await close(frontend);
  await close(backend);
  fs.rmSync(distDir, { recursive: true, force: true });
});

describe("archivos de Angular", () => {
  it("GET / entrega index.html", async () => {
    const res = await fetch(`${frontUrl}/`);
    expect(res.status).toBe(200);
    expect(res.headers.get("content-type")).toContain("text/html");
    expect(await res.text()).toBe(INDEX_HTML);
  });

  it("entrega los archivos estáticos con su tipo", async () => {
    const res = await fetch(`${frontUrl}/main.js`);
    expect(res.status).toBe(200);
    expect(res.headers.get("content-type")).toContain("javascript");
    expect(await res.text()).toBe(MAIN_JS);
  });

  it.each(["/productos", "/facturas/crear", "/usuarios/editar/5"])(
    "la ruta de Angular %s responde index.html (recarga de página)",
    async (ruta) => {
      const res = await fetch(`${frontUrl}${ruta}`);
      expect(res.status).toBe(200);
      expect(await res.text()).toBe(INDEX_HTML);
    },
  );

  it("un POST fuera de /api no devuelve index.html", async () => {
    const res = await fetch(`${frontUrl}/productos`, { method: "POST" });
    expect(res.status).toBe(404);
  });
});

describe("proxy /api hacia el backend", () => {
  it("reenvía GET con la ruta y la query completas", async () => {
    const res = await fetch(`${frontUrl}/api/productos?categoria=agua&page=2`);
    expect(res.status).toBe(200);
    const data = await res.json();
    expect(data.method).toBe("GET");
    expect(data.url).toBe("/api/productos?categoria=agua&page=2");
  });

  it("reenvía las cabeceras Authorization y ngrok-skip-browser-warning", async () => {
    const res = await fetch(`${frontUrl}/api/usuarios/me`, {
      headers: { Authorization: "Bearer abc123", "ngrok-skip-browser-warning": "true" },
    });
    const data = await res.json();
    expect(data.authorization).toBe("Bearer abc123");
    expect(data.ngrokHeader).toBe("true");
  });

  it("reenvía el cuerpo JSON de un POST (login)", async () => {
    const body = { email: "ana@correo.com", password: "secreta" };
    const res = await fetch(`${frontUrl}/api/usuarios/login`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(body),
    });
    const data = await res.json();
    expect(data.method).toBe("POST");
    expect(data.url).toBe("/api/usuarios/login");
    expect(data.body).toEqual(body);
  });

  it.each(["PUT", "DELETE"])("reenvía %s", async (method) => {
    const res = await fetch(`${frontUrl}/api/productos/7`, { method });
    const data = await res.json();
    expect(data.method).toBe(method);
    expect(data.url).toBe("/api/productos/7");
  });

  it("devuelve la respuesta de error del backend tal cual (no index.html)", async () => {
    const res = await fetch(`${frontUrl}/api/no-existe`);
    expect(res.status).toBe(404);
    expect(await res.json()).toEqual({ error: "no encontrado" });
  });

  it("si el backend está apagado responde con error de gateway, no con index.html", async () => {
    // Puerto donde no escucha nadie: se abre y se cierra un servidor para obtenerlo
    const { server, url } = await listen(express());
    await close(server);
    const { server: front2, url: front2Url } = await listen(createFrontendApp({ distDir, backendUrl: url }));
    try {
      const res = await fetch(`${front2Url}/api/productos`);
      expect(res.status).toBeGreaterThanOrEqual(502);
      expect(res.status).toBeLessThanOrEqual(504);
      expect(await res.text()).not.toContain("<app-root>");
    } finally {
      await close(front2);
    }
  });
});
