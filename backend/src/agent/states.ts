//Estados: define lo que recuerda el agente
//  Historial de mensajes, recordar funciones como enviar a un asesor, nombre dle usuario, etc...

// agent/states.ts
import { Annotation } from "@langchain/langgraph";

export const EstadoAgente = Annotation.Root({
  mensaje: Annotation<string>(),
  respuesta: Annotation<unknown>(),
});
export type EstadoAgenteTipo = typeof EstadoAgente.State;