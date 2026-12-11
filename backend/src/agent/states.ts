// Estados: define lo que recuerda el agente
// Historial de mensajes, recordar funciones como enviar a un asesor, nombre del usuario, etc...

// agent/states.ts
import { Annotation } from "@langchain/langgraph";
import type { AlertaStock } from "./nodes/validarStock.js";
import type {
  ItemPedidoEntrada,
  MantenimientoRespuesta,
  ProductoCatalogo,
  Respuesta,
} from "./schemas.js";

export const EstadoAgente = Annotation.Root({
  modo: Annotation<"consulta" | "mantenimiento">(),
  mensaje: Annotation<string>(),
  // Productos que el usuario ya tiene en su pedido (solo id y cantidad; el resto sale del catálogo)
  pedido: Annotation<ItemPedidoEntrada[]>(),
  // Productos activos leídos de la base de datos (nodo cargarCatalogo y filtrados por validarStock)
  catalogo: Annotation<ProductoCatalogo[]>(),
  // Alertas generadas al validar existencias reales contra el pedido del usuario (nodo validarStock)
  alertasStock: Annotation<AlertaStock[]>(),
  respuesta: Annotation<Respuesta>(),
  mantenimiento: Annotation<MantenimientoRespuesta | undefined>(),
});

export type EstadoAgenteTipo = typeof EstadoAgente.State;