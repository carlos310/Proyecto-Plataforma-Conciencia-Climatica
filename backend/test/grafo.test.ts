import { describe, expect, it, vi } from "vitest";
import { AgenteApplication } from "../src/app/agenteApplication.js";
import type { modeloPort } from "../src/domain/agentePort.js";
import type { Producto } from "../src/domain/producto.js";
import type { CatalogoPort } from "../src/agent/nodes/cargarCatalogo.js";

const productos: Producto[] = [
  {
    id: 1,
    category: "Grifería",
    name: "Aireador",
    description: "Aireador para grifo",
    measure: "Estándar",
    material: "Metal",
    sellValue: 12,
    buyValue: 6,
    stock: "5",
    providerId: 1,
  },
];

function crearCatalogo(): CatalogoPort {
  return {
    getProductoAllProducto: vi.fn().mockResolvedValue(productos),
  };
}

describe("grafo del agente", () => {
  it("ejecuta mantenimiento como rama postcompra y conserva los datos del pedido", async () => {
    const modelo: modeloPort = {
      generarJson: vi.fn().mockResolvedValue({
        resumen: "Cuida tu aireador.",
        instrucciones: [
          {
            producto: "Nombre inventado",
            cantidad: 999,
            instalacion: "Enrosca el aireador.",
            uso: "Abre el grifo gradualmente.",
            mantenimiento: "Limpia el filtro periódicamente.",
          },
        ],
      }),
    };
    const catalogo = crearCatalogo();
    const agente = new AgenteApplication(modelo, catalogo);

    const respuesta = await agente.generarMantenimiento([{ id: 1, cantidad: 2 }]);

    expect(respuesta.resumen).toBe("Cuida tu aireador.");
    expect(respuesta.instrucciones).toEqual([
      {
        producto: "Aireador",
        cantidad: 2,
        instalacion: "Enrosca el aireador.",
        uso: "Abre el grifo gradualmente.",
        mantenimiento: "Limpia el filtro periódicamente.",
      },
    ]);
    expect(modelo.generarJson).toHaveBeenCalledOnce();
    expect(catalogo.getProductoAllProducto).toHaveBeenCalledOnce();
  });

  it("mantiene la rama normal de consulta y respuesta", async () => {
    const modelo: modeloPort = {
      generarJson: vi.fn().mockResolvedValue({
        resumen: "Puedes reducir el consumo.",
        recomendaciones: ["Revisa las fugas."],
        productosCatalogo: [],
        sugerenciasExternas: [],
      }),
    };
    const catalogo = crearCatalogo();
    const agente = new AgenteApplication(modelo, catalogo);

    const estado = await agente.consultarAgente("¿Cómo ahorro agua?", [
      { id: 1, cantidad: 7 },
    ]);

    expect(estado.respuesta.resumen).toBe("Puedes reducir el consumo.");
    expect(estado.mantenimiento).toBeUndefined();
    expect(estado.alertasStock).toEqual([
      {
        id: 1,
        nombre: "Aireador",
        solicitado: 7,
        disponible: 5,
        motivo: "STOCK_INSUFICIENTE",
      },
    ]);
    expect(catalogo.getProductoAllProducto).toHaveBeenCalledOnce();
  });
});
