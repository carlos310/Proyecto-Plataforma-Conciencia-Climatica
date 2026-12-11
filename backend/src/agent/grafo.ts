// agent/grafo.ts
import { StateGraph, START, END } from "@langchain/langgraph";
import type { modeloPort } from "../domain/agentePort.js";
import { EstadoAgente } from "./states.js";
import { crearNodoResponder } from "./nodes/responder.js";
import { crearNodoCargarCatalogo, type CatalogoPort } from "./nodes/cargarCatalogo.js";
import { crearNodoValidarStock } from "./nodes/validarStock.js";
import { crearNodoMantenimiento } from "./nodes/mantenimiento.js";

// Flujo normal: cargar catálogo → validar stock → responder.
// Las instrucciones postcompra reutilizan el catálogo y siguen una rama independiente.
export function graph(deps: { modelo: modeloPort; catalogo: CatalogoPort }) {
  return new StateGraph(EstadoAgente)
    .addNode("cargarCatalogo", crearNodoCargarCatalogo(deps.catalogo))
    .addNode("validarStock", crearNodoValidarStock())
    .addNode("responder", crearNodoResponder(deps.modelo))
    .addNode("generarMantenimiento", crearNodoMantenimiento(deps.modelo))
    .addEdge(START, "cargarCatalogo")
    .addConditionalEdges(
      "cargarCatalogo",
      (estado) =>
        estado.modo === "mantenimiento"
          ? "generarMantenimiento"
          : "validarStock",
      {
        generarMantenimiento: "generarMantenimiento",
        validarStock: "validarStock",
      },
    )
    .addEdge("validarStock", "responder")
    .addEdge("responder", END)
    .addEdge("generarMantenimiento", END)
    .compile();
}

export type Grafo = ReturnType<typeof graph>;