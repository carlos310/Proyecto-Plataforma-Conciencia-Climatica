// agent/nodos/responder.ts
import type { modeloPort } from "../../domain/agentePort.js";
import { promptAsesor } from "../prompts.js";
import { FORMATO_RESPUESTA_MODELO, RespuestaModeloSchema, type LineaPedido, type Respuesta } from "../schemas.js";
import type { EstadoAgenteTipo } from "../states.js";
import { pedirJson } from "../llm.js";

// Nodo responder: pide al modelo la asesoría con el catálogo como contexto y arma la respuesta final.
export const crearNodoResponder = (modelo: modeloPort) =>
  async (estado: EstadoAgenteTipo): Promise<{ respuesta: Respuesta }> => {
    const catalogo = estado.catalogo ?? [];
    const porId = new Map(catalogo.map((p) => [p.id, p]));

    // Pedido actual del usuario con nombre y precio reales; se ignoran productos que ya no estén activos
    const pedido: LineaPedido[] = (estado.pedido ?? []).flatMap(({ id, cantidad }) => {
      const producto = porId.get(id);
      if (!producto) return [];
      return [{
        id,
        nombre: producto.nombre,
        categoria: producto.categoria,
        cantidad,
        precio: producto.precio,
        subtotal: Math.round(producto.precio * cantidad * 100) / 100,
      }];
    });

    const salida = await pedirJson(
      modelo,
      promptAsesor(estado.mensaje, catalogo, pedido),
      RespuestaModeloSchema,
      FORMATO_RESPUESTA_MODELO,
    );

    // Solo se aceptan ids que existen en el catálogo (sin repetir). Nombre, precio, medidas, etc.
    // salen de la base de datos, nunca del modelo.
    const vistos = new Set<number>();
    const productosCatalogo = salida.productosCatalogo.flatMap(({ id, motivo }) => {
      const producto = porId.get(Number(id));
      if (!producto || vistos.has(producto.id)) return [];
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
