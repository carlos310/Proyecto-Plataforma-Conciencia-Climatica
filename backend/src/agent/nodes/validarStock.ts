// agent/nodes/validarStock.ts
import type { ProductoCatalogo } from "../schemas.js";
import type { EstadoAgenteTipo } from "../states.js";

export interface AlertaStock {
  id: number;
  nombre: string;
  solicitado: number;
  disponible: number;
  motivo: "SIN_STOCK" | "STOCK_INSUFICIENTE";
}

// Valida el pedido contra el catálogo cargado previamente y conserva solo productos disponibles.
export const crearNodoValidarStock = () =>
  async (estado: EstadoAgenteTipo): Promise<{
    catalogo: ProductoCatalogo[];
    alertasStock: AlertaStock[];
  }> => {
    const catalogoActualizado = estado.catalogo ?? [];
    const porId = new Map(catalogoActualizado.map((p) => [p.id, p]));
    const alertasStock: AlertaStock[] = [];

    for (const item of estado.pedido ?? []) {
      const prod = porId.get(item.id);
      const stockDisponible = prod ? Number(prod.stock ?? 0) : 0;

      if (!prod || stockDisponible <= 0) {
        alertasStock.push({
          id: item.id,
          nombre: prod?.nombre ?? `Producto #${item.id}`,
          solicitado: item.cantidad,
          disponible: 0,
          motivo: "SIN_STOCK",
        });
      } else if (item.cantidad > stockDisponible) {
        alertasStock.push({
          id: item.id,
          nombre: prod.nombre,
          solicitado: item.cantidad,
          disponible: stockDisponible,
          motivo: "STOCK_INSUFICIENTE",
        });
      }
    }

    const catalogoDisponible = catalogoActualizado.filter(
      (p: ProductoCatalogo) => Number(p.stock ?? 0) > 0,
    );

    return {
      catalogo: catalogoDisponible,
      alertasStock,
    };
  };