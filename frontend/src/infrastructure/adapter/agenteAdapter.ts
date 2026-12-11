// src/infrastructure/adapter/agenteAdapter.ts

// Llamadas al asesor con IA del backend.
// Todas las rutas exigen sesión mediante token.

import { environment } from '../../environment';

import type {
  FacturaPedido,
  MantenimientoPedido,
  ResultadoConsulta,
  TicketAgente,
} from '../../domain/agente';

const BASE_URL = `${environment.apiUrl}/api`;

// Límites que valida el backend
export const MENSAJE_MIN = 3;
export const MENSAJE_MAX = 1000;

function cabeceras(): Record<string, string> {
  const token = localStorage.getItem('token');

  return {
    'Content-Type': 'application/json',
    ...environment.apiHeaders,
    ...(token
      ? {
          Authorization: `Bearer ${token}`,
        }
      : {}),
  };
}

// Traduce el código de error del backend
async function errorDe(res: Response): Promise<Error> {
  const cuerpo: { error?: string } =
    await res.json().catch(() => ({}));

  if (res.status === 401 || res.status === 403) {
    return new Error(
      'Tu sesión expiró. Vuelve a iniciar sesión para hablar con el asesor.',
    );
  }

  if (res.status === 504 || res.status === 502) {
    return new Error(
      'No hay conexión con el servidor. Intenta de nuevo en un momento.',
    );
  }

  return new Error(
    cuerpo.error ??
      'El asesor no pudo responder. Intenta de nuevo.',
  );
}

// POST /api/agente/consulta
//
// Envía una consulta al agente.
// El pedido es opcional y solo se envían los identificadores
// y las cantidades.
export async function consultarAgente(
  mensaje: string,
  pedido: { id: number; cantidad: number }[] = [],
): Promise<ResultadoConsulta> {
  const res = await fetch(
    `${BASE_URL}/agente/consulta`,
    {
      method: 'POST',
      headers: cabeceras(),
      body: JSON.stringify({
        mensaje,
        pedido: pedido.map(({ id, cantidad }) => ({
          id,
          cantidad,
        })),
      }),
    },
  );

  if (!res.ok) {
    throw await errorDe(res);
  }

  return res.json();
}

// POST /api/pedidos
//
// Guarda el pedido como venta y factura pendiente de pago.
// El backend calcula los precios y el total con la base de datos.
export async function registrarPedido(
  items: { id: number; cantidad: number }[],
): Promise<FacturaPedido> {
  const res = await fetch(
    `${BASE_URL}/pedidos`,
    {
      method: 'POST',
      headers: cabeceras(),
      body: JSON.stringify({
        items: items.map(({ id, cantidad }) => ({
          id,
          cantidad,
        })),
      }),
    },
  );

  if (!res.ok) {
    throw await errorDe(res);
  }

  return res.json();
}

// POST /api/agente/mantenimiento
//
// Genera instrucciones para los productos
// que ya fueron confirmados en el pedido.
export async function generarMantenimiento(
  items: { id: number; cantidad: number }[],
): Promise<MantenimientoPedido> {
  const res = await fetch(
    `${BASE_URL}/agente/mantenimiento`,
    {
      method: 'POST',
      headers: cabeceras(),
      body: JSON.stringify({
        pedido: items.map(({ id, cantidad }) => ({
          id,
          cantidad,
        })),
      }),
    },
  );

  if (!res.ok) {
    throw await errorDe(res);
  }

  return res.json();
}

// GET /api/ticket-agente/mios
//
// Obtiene las consultas anteriores del usuario.
export async function obtenerMisConsultas(): Promise<
  TicketAgente[]
> {
  const res = await fetch(
    `${BASE_URL}/ticket-agente/mios`,
    {
      headers: cabeceras(),
    },
  );

  if (!res.ok) {
    throw await errorDe(res);
  }

  return res.json();
}