// agent/nodes/cargarCatalogo.ts
import type { ProductoPort } from "../../domain/productoPort.js";
import type { ProductoCatalogo } from "../schemas.js";

export type CatalogoPort = Pick<ProductoPort, "getProductoAllProducto">;

// Nodo cargarCatalogo: lee los productos activos de la base de datos para que el agente pueda recomendarlos.
// Si la base de datos falla, el agente sigue respondiendo, pero sin productos del catálogo.
export const crearNodoCargarCatalogo = (productos: CatalogoPort) =>
  async (): Promise<{ catalogo: ProductoCatalogo[] }> => {
    try {
      const lista = await productos.getProductoAllProducto();
      return {
        catalogo: lista.map((p) => ({
          id: Number(p.id),
          nombre: p.name,
          categoria: p.category,
          descripcion: p.description,
          medidas: p.measure ?? "",
          material: p.material ?? "",
          precio: Number(p.sellValue), // numeric de Postgres llega como texto
          stock: p.stock,
        })),
      };
    } catch (error) {
      console.warn("[cargarCatalogo] No se pudo leer el catálogo:", error instanceof Error ? error.message : error);
      return { catalogo: [] };
    }
  };
