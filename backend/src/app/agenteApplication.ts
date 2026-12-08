import type { modeloPort } from "../domain/agentePort.js";
import { graph, type Grafo } from "../agent/grafo.js";

export class AgenteApplication {
    private grafo: Grafo;

    constructor(modelo: modeloPort) {
        this.grafo = graph({ modelo });
    }

    async consultarAgente(mensaje: string) {
    const texto = mensaje.trim();
    if (!texto) throw new Error("El mensaje no puede estar vacío");
    return this.grafo.invoke({ mensaje: texto });
    }
}
