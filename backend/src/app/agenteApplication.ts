import type { modeloPort } from "../domain/agentePort.js";
import { graph, type Grafo } from "../agent/grafo.js";
import type { CatalogoPort } from "../agent/nodes/cargarCatalogo.js";
import { crearNodoMantenimiento } from "../agent/nodes/mantenimiento.js";

import type {
  ItemPedidoEntrada,
  MantenimientoRespuesta,
  ProductoCatalogo,
} from "../agent/schemas.js";

export class AgenteApplication {
  private grafo: Grafo;

  private readonly modelo: modeloPort;
  private readonly catalogo: CatalogoPort;

  constructor(
    modelo: modeloPort,
    catalogo: CatalogoPort,
  ) {
    this.grafo = graph({
      modelo,
      catalogo,
    });

    this.modelo = modelo;
    this.catalogo = catalogo;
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
      mensaje: texto,
      pedido,
    });
  }

  async generarMantenimiento(
    pedido: ItemPedidoEntrada[],
  ): Promise<MantenimientoRespuesta> {
    // Obtiene los productos reales desde la base de datos
    const lista = await this.catalogo.getProductoAllProducto();

  
    const catalogo: ProductoCatalogo[] = lista.map((producto) => ({
      id: Number(producto.id),
      nombre: producto.name,
      categoria: producto.category,
      descripcion: producto.description,
      medidas: producto.measure ?? "",
      material: producto.material ?? "",
      precio: Number(producto.sellValue),
      stock: String(producto.stock ?? "0"),
    }));

    const nodoMantenimiento = crearNodoMantenimiento(
      this.modelo,
      catalogo,
    );

    return nodoMantenimiento(pedido);
  }
}