// agent/nodes/responder.ts
import type { modeloPort } from "../../domain/agentePort.js";
import { promptAsesor } from "../prompts.js";
import { FORMATO_RESPUESTA_MODELO, RespuestaModeloSchema, type LineaPedido, type Respuesta } from "../schemas.js";
import type { EstadoAgenteTipo } from "../states.js";
import { pedirJson } from "../llm.js";

// Nodo responder: pide al modelo la asesoría con el catálogo y stock validado como contexto, y arma la respuesta final.
export const crearNodoResponder = (modelo: modeloPort) =>
  async (estado: EstadoAgenteTipo): Promise<{ respuesta: Respuesta }> => {
    const catalogo = estado.catalogo ?? [];
    const alertasStock = estado.alertasStock ?? [];
    const porId = new Map(catalogo.map((p) => [p.id, p]));

    // Pedido actual del usuario con nombre, precio y stock reales; se ignoran productos inactivos o sin stock
    const pedido: LineaPedido[] = (estado.pedido ?? []).flatMap(({ id, cantidad }) => {
      const producto = porId.get(id);
      const stockDisponible = producto ? Number(producto.stock ?? 0) : 0;
      if (!producto || stockDisponible <= 0) return [];
      const cantidadValida = Math.min(cantidad, stockDisponible);
      return [{
        id,
        nombre: producto.nombre,
        categoria: producto.categoria,
        cantidad: cantidadValida,
        precio: producto.precio,
        subtotal: Math.round(producto.precio * cantidadValida * 100) / 100,
      }];
    });

    const salida = await pedirJson(
      modelo,
      promptAsesor(estado.mensaje, catalogo, pedido, alertasStock),
      RespuestaModeloSchema,
      FORMATO_RESPUESTA_MODELO,
    );

    // Solo se aceptan ids que existen en el catálogo con stock > 0 (sin repetir).
    // Nombre, precio, medidas, stock, etc. salen de la base de datos, nunca del modelo.
    const vistos = new Set<number>();
    const productosCatalogo = salida.productosCatalogo.flatMap(({ id, motivo }) => {
      const producto = porId.get(Number(id));
      const stockDisponible = producto ? Number(producto.stock ?? 0) : 0;
      if (!producto || stockDisponible <= 0 || vistos.has(producto.id)) return [];
      vistos.add(producto.id);
      return [{ ...producto, motivo }];
    });

    return {
      respuesta: {
        resumen: salida.resumen,
        recomendaciones: salida.recomendaciones,
        productosCatalogo,
        sugerenciasExternas: salida.sugerenciasExternas,
      },
    };
  };