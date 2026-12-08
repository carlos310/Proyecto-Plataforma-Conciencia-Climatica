// agent/nodos/responder.ts
import type { modeloPort } from "../../domain/agentePort.js";
import { promptAsesor } from "../prompts.js";
import {RespuestaSchema} from "../schemas.js";
import type { EstadoAgenteTipo } from "../states.js";
import {pedirJson} from "../llm.js"

// Nodo responder: utiliza el puerto del agente para obtener un esquema de respuesta con el formato de prompt
export const crearNodoResponder = (modelo: modeloPort) =>
  async (estado: EstadoAgenteTipo) => ({
    respuesta: await pedirJson(modelo, promptAsesor(estado.mensaje), RespuestaSchema),
  });