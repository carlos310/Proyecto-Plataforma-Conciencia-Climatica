import { environment } from '../../environment';

export async function login(email: string, password: string) {
  const res = await fetch(
    `${environment.apiUrl}/api/usuarios/login`,
    {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        ...environment.apiHeaders
      },
      body: JSON.stringify({
        email: email.trim(),
        password
      })
    }
  );

  const data = await res.json().catch(() => ({}));

  if (!res.ok) {
    throw new Error(
      data.error ?? `Error en el login. Código: ${res.status}`
    );
  }

  if (!data.token) {
    throw new Error('El backend no devolvió un token de autenticación');
  }

  localStorage.setItem('token', data.token);
}

export function leerSesion(): {
  id: number;
  email: string;
  rol: string;
} | null {
  try {
    const token =
      typeof localStorage !== 'undefined'
        ? localStorage.getItem('token')
        : null;

    if (!token) {
      return null;
    }

    const partes = token.split('.');

    if (partes.length !== 3) {
      return null;
    }

    const payload = JSON.parse(
      atob(
        partes[1]
          .replace(/-/g, '+')
          .replace(/_/g, '/')
      )
    );

    if (
      typeof payload.exp === 'number' &&
      payload.exp * 1000 < Date.now()
    ) {
      return null;
    }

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
  localStorage.removeItem('token');
}

export async function getMe() {
  const token = localStorage.getItem('token');

  const res = await fetch(
    `${environment.apiUrl}/api/usuarios/me`,
    {
      headers: {
        ...environment.apiHeaders,
        Authorization: `Bearer ${token}`
      }
    }
  );

  const data = await res.json().catch(() => ({}));

  if (!res.ok) {
    throw new Error(
      data.error ?? `Error obteniendo el usuario. Código: ${res.status}`
    );
  }

  return data;
}