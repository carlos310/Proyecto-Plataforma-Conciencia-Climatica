// agent/grafo.ts
import { StateGraph, START, END } from "@langchain/langgraph";
import type { modeloPort } from "../domain/agentePort.js";
import { EstadoAgente } from "./states.js";
import { crearNodoResponder} from "../agent/nodes/responder.js"

export function graph(deps: { modelo: modeloPort }) {
  return new StateGraph(EstadoAgente)
    .addNode("responder", crearNodoResponder(deps.modelo))
    .addEdge(START, "responder")
    .addEdge("responder", END)
    .compile();
}

export type Grafo = ReturnType<typeof graph>;