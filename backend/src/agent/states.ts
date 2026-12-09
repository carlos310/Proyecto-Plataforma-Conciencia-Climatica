//Estados: define lo que recuerda el agente
//  Historial de mensajes, recordar funciones como enviar a un asesor, nombre dle usuario, etc...

// agent/states.ts
import { Annotation } from "@langchain/langgraph";
import type { ItemPedidoEntrada, ProductoCatalogo, Respuesta } from "./schemas.js";

export const EstadoAgente = Annotation.Root({
  mensaje: Annotation<string>(),
  // Productos que el usuario ya tiene en su pedido (solo id y cantidad; el resto sale del catálogo)
  pedido: Annotation<ItemPedidoEntrada[]>(),
  // Productos activos leídos de la base de datos (nodo cargarCatalogo)
  catalogo: Annotation<ProductoCatalogo[]>(),
  respuesta: Annotation<Respuesta>(),
});
export type EstadoAgenteTipo = typeof EstadoAgente.State;
