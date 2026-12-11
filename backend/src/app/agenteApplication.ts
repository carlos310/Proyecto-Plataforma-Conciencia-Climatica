import type { modeloPort } from "../domain/agentePort.js";
import { graph, type Grafo } from "../agent/grafo.js";
import type { CatalogoPort } from "../agent/nodes/cargarCatalogo.js";

import type {
  ItemPedidoEntrada,
  MantenimientoRespuesta,
} from "../agent/schemas.js";

export class AgenteApplication {
  private grafo: Grafo;

  constructor(
    modelo: modeloPort,
    catalogo: CatalogoPort,
  ) {
    this.grafo = graph({
      modelo,
      catalogo,
    });
  }

  // Consulta normal del agente.
  // Se mantiene el funcionamiento que ya existía.
  async consultarAgente(
    mensaje: string,
    pedido: ItemPedidoEntrada[] = [],
  ) {
    const texto = mensaje.trim();

    if (!texto) {
      throw new Error("El mensaje no puede estar vacío");
    }

    return this.grafo.invoke({
      modo: "consulta",
      mensaje: texto,
      pedido,
    });
  }

  async generarMantenimiento(
    pedido: ItemPedidoEntrada[],
  ): Promise<MantenimientoRespuesta> {
    const estado = await this.grafo.invoke({
      modo: "mantenimiento",
      mensaje: "",
      pedido,
    });

    if (!estado.mantenimiento) {
      throw new Error("El grafo no generó las instrucciones de mantenimiento");
    }

    return estado.mantenimiento;
  }
}