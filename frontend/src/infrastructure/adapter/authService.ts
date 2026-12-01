// src/infrastructure/adapter/authService.ts
import { environment } from '../../environment';

export async function login(email: string, password : string) {
  console.log("API URL:", environment.apiUrl);
  const res = await fetch(`${environment.apiUrl}/api/usuarios/login`, {
    method: "POST",
    headers: { "Content-Type": "application/json", ...environment.apiHeaders },
    body: JSON.stringify({ email, password  })
  });
  if (!res.ok) throw new Error("Error en login");
  const data = await res.json();
  console.log("Token recibido:", data.token);
  localStorage.setItem("token", data.token);
  console.log("Token guardado en localStorage");
}

// Lee el payload del token guardado (el servidor sigue validando la firma en cada petición)
export function leerSesion(): { id: number; email: string; rol: string } | null {
  try {
    const token = typeof localStorage !== "undefined" ? localStorage.getItem("token") : null;
    if (!token) return null;
    const partes = token.split(".");
    if (partes.length !== 3) return null;
    const payload = JSON.parse(atob(partes[1].replace(/-/g, "+").replace(/_/g, "/")));
    if (typeof payload.exp === "number" && payload.exp * 1000 < Date.now()) return null;
    return payload;
  } catch {
    return null;
  }
}

export function hasSession(): boolean {
  return leerSesion() !== null;
}

export function getRol(): string | null {
  return leerSesion()?.rol?.trim().toLowerCase() ?? null;
}

export function logout(): void {
  localStorage.removeItem("token");
}

export async function getMe() {
  const token = localStorage.getItem("token");
  console.log("Token en getMe:", token);
  console.log("URL en getMe:", `${environment.apiUrl}/api/usuarios/me`);
  const res = await fetch(`${environment.apiUrl}/api/usuarios/me`, {
    headers: { ...environment.apiHeaders, Authorization: `Bearer ${token}` }
  });
  if (!res.ok) throw new Error("Error obteniendo usuario");
  return res.json();
}
