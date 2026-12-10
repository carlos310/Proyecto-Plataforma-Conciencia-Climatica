// agent/grafo.ts
import { StateGraph, START, END } from "@langchain/langgraph";
import type { modeloPort } from "../domain/agentePort.js";
import { EstadoAgente } from "./states.js";
import { crearNodoResponder } from "./nodes/responder.js";
import { crearNodoCargarCatalogo, type CatalogoPort } from "./nodes/cargarCatalogo.js";
import { crearNodoValidarStock } from "./nodes/validarStock.js";

// Flujo: leer el catálogo de la base de datos → validar stock en tiempo real → responder con el modelo
export function graph(deps: { modelo: modeloPort; catalogo: CatalogoPort }) {
  return new StateGraph(EstadoAgente)
    .addNode("cargarCatalogo", crearNodoCargarCatalogo(deps.catalogo))
    .addNode("validarStock", crearNodoValidarStock(deps.catalogo))
    .addNode("responder", crearNodoResponder(deps.modelo))
    .addEdge(START, "cargarCatalogo")
    .addEdge("cargarCatalogo", "validarStock")
    .addEdge("validarStock", "responder")
    .addEdge("responder", END)
    .compile();
}

export type Grafo = ReturnType<typeof graph>;