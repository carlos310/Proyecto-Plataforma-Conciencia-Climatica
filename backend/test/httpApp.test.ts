// Tests de la API del backend (httpApp.ts) sin base de datos:
// se levanta la app en un puerto libre y se prueban CORS, autenticación, permisos y que ya no entrega el frontend.
import { afterAll, beforeAll, describe, expect, it, vi } from "vitest";
import type { Server } from "node:http";
import type { AddressInfo } from "node:net";
import { createApp, ALLOWED_ORIGINS } from "../src/httpApp.js";
import { AuthAppplication } from "../src/app/AuthApplication.js";

vi.hoisted(() => {
  if (!process.env["JWT_SECRET"]) {
    process.env["JWT_SECRET"] = "integration-test-secret";
  }
});

vi.mock("../src/infrastructure/adapter/userAdapter.js", () => ({
  UserAdapter: class {
    async getUserById() {
      return { id: 1, rol: "cliente" };
    }
  },
}));

const NGROK_ORIGIN = "https://sphere-elevating-vertical.ngrok-free.dev";
let server: Server;
let baseUrl: string;

beforeAll(async () => {
  vi.spyOn(console, "log").mockImplementation(() => {}); // silencia el log de cada petición
  server = createApp().listen(0);
  await new Promise<void>((resolve) => server.once("listening", () => resolve()));
  baseUrl = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;
});

afterAll(async () => {
  await new Promise<void>((resolve) => server.close(() => resolve()));
  vi.restoreAllMocks();
});

function preflight(path: string, origin: string, method = "GET") {
  return fetch(`${baseUrl}${path}`, {
    method: "OPTIONS",
    headers: {
      Origin: origin,
      "Access-Control-Request-Method": method,
      "Access-Control-Request-Headers": "authorization,content-type,ngrok-skip-browser-warning",
    },
  });
}

describe("CORS", () => {
  it.each([
    ["ngrok", NGROK_ORIGIN],
    ["ng serve", "http://localhost:4200"],
    ["server.ts del frontend", "http://localhost:8080"],
    ["frontend en Docker", "http://localhost:8082"],
    ["app Android (Capacitor)", "https://localhost"],
  ])("permite el origen de %s con las cabeceras que usa el front", async (_nombre, origin) => {
    const res = await preflight("/api/productos", origin, "POST");
    expect(res.status).toBe(204);
    expect(res.headers.get("access-control-allow-origin")).toBe(origin);
    const allowed = res.headers.get("access-control-allow-headers") ?? "";
    expect(allowed).toContain("ngrok-skip-browser-warning");
    expect(allowed).toContain("Authorization");
    expect(res.headers.get("access-control-allow-methods")).toContain("POST");
  });

  it("no autoriza orígenes desconocidos", async () => {
    const res = await preflight("/api/productos", "http://sitio-desconocido.example");
    expect(res.headers.get("access-control-allow-origin")).toBeNull();
  });

  it("la lista de orígenes incluye la URL de ngrok", () => {
    expect(ALLOWED_ORIGINS).toContain(NGROK_ORIGIN);
  });
});

describe("autenticación y permisos (sin tocar la base de datos)", () => {
  it("rechaza /api/usuarios/me sin token con 401", async () => {
    const res = await fetch(`${baseUrl}/api/usuarios/me`);
    expect(res.status).toBe(401);
    expect(await res.json()).toEqual({ error: "ERROR EN AUTENTICACIÓN" });
  });

  it("rechaza un token inválido con 403", async () => {
    const res = await fetch(`${baseUrl}/api/usuarios/me`, {
      headers: { Authorization: "Bearer token-falso" },
    });
    expect(res.status).toBe(403);
    expect(await res.json()).toEqual({ error: "Token invalido o expirado" });
  });

  it("rechaza con 403 a un usuario sin rol admin en una ruta solo para admin", async () => {
    const token = AuthAppplication.generateToken({ id: 1, rol: "cliente" });
    const res = await fetch(`${baseUrl}/api/usuarios/users`, {
      headers: { Authorization: `Bearer ${token}` },
    });
    expect(res.status).toBe(403);
    expect(await res.json()).toEqual({ error: "No tienes permisos para esta acción" });
  });

  it.each([
    "/api/productos", "/api/ingresos/ingresos", "/api/gastos/gastos", "/api/costos/costos",
    "/api/compras", "/api/proveedores", "/api/clientes", "/api/empleados", "/api/ventas", "/api/facturas",
  ])("POST %s está montada y protegida (401 sin token)", async (ruta) => {
    const res = await fetch(`${baseUrl}${ruta}`, { method: "POST" });
    expect(res.status).toBe(401);
  });

  it.each([
    ["POST", "/api/agente/consulta"],
    ["POST", "/api/pedidos"],
    ["GET", "/api/ticket-agente/mios"],
  ])("%s %s está montada y protegida (401 sin token)", async (method, ruta) => {
    const res = await fetch(`${baseUrl}${ruta}`, { method });
    expect(res.status).toBe(401);
  });
});

describe("el backend ya no entrega el frontend", () => {
  it.each(["/", "/index.html", "/productos"])("GET %s responde 404", async (ruta) => {
    const res = await fetch(`${baseUrl}${ruta}`);
    expect(res.status).toBe(404);
  });

  it("una ruta /api inexistente responde 404", async () => {
    const res = await fetch(`${baseUrl}/api/no-existe`);
    expect(res.status).toBe(404);
  });
});
