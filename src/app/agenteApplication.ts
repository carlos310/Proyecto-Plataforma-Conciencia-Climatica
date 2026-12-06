import type { modeloPort } from "../domain/agentePort.js";
import { graph, type Grafo } from "../agent/grafo.js";

export class AgenteApplication {
    private grafo: Grafo;

    constructor(modelo: modeloPort) {
        this.grafo = graph({ modelo });
    }

    async consultarAgente(mensaje: string): Promise<Awaited<ReturnType<Grafo["invoke"]>>> {
        return this.grafo.invoke({ mensaje });
    }
}
