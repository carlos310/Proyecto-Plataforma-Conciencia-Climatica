import type { modeloPort } from "../domain/agentePort.js";
import { graph, type Grafo } from "../agent/grafo.js";
import type { CatalogoPort } from "../agent/nodes/cargarCatalogo.js";
import type { ItemPedidoEntrada } from "../agent/schemas.js";

export class AgenteApplication {
    private grafo: Grafo;

    constructor(modelo: modeloPort, catalogo: CatalogoPort) {
        this.grafo = graph({ modelo, catalogo });
    }

    // pedido: productos que el usuario ya agregó a su pedido (id y cantidad)
    async consultarAgente(mensaje: string, pedido: ItemPedidoEntrada[] = []) {
    const texto = mensaje.trim();
    if (!texto) throw new Error("El mensaje no puede estar vacío");
    return this.grafo.invoke({ mensaje: texto, pedido });
    }
}
