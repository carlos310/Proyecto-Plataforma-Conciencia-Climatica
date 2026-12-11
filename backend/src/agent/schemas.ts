// agent/schemas.ts
import { z } from "zod";

// Lo que devuelve el modelo. Los productos del catálogo se piden solo por id:
// nombre, precio y demás datos se completan después desde la base de datos (no se confía en el modelo).
export const RespuestaModeloSchema = z.object({
  resumen: z.string(),
  recomendaciones: z.array(z.string()),
  productosCatalogo: z.array(z.object({ id: z.number(), motivo: z.string() })),
  sugerenciasExternas: z.array(z.object({ nombre: z.string(), motivo: z.string() })),
});
export type RespuestaModelo = z.infer<typeof RespuestaModeloSchema>;

// Mismo formato en el esquema JSON que entiende Gemini (responseSchema), para que no invente otras claves
export const FORMATO_RESPUESTA_MODELO = {
  type: "OBJECT",
  properties: {
    resumen: { type: "STRING" },
    recomendaciones: { type: "ARRAY", items: { type: "STRING" } },
    productosCatalogo: {
      type: "ARRAY",
      items: {
        type: "OBJECT",
        properties: { id: { type: "INTEGER" }, motivo: { type: "STRING" } },
        required: ["id", "motivo"],
      },
    },
    sugerenciasExternas: {
      type: "ARRAY",
      items: {
        type: "OBJECT",
        properties: { nombre: { type: "STRING" }, motivo: { type: "STRING" } },
        required: ["nombre", "motivo"],
      },
    },
  },
  required: ["resumen", "recomendaciones", "productosCatalogo", "sugerenciasExternas"],
} as const;

// Producto del catálogo tal como se le muestra al modelo y se devuelve al cliente
export interface ProductoCatalogo {
  id: number;
  nombre: string;
  categoria: string;
  descripcion: string;
  medidas: string;
  material: string;
  precio: number;
  stock: string;
}

// Pedido que envía el frontend: solo id y cantidad (no se confía en nombres ni precios del cliente)
export const ItemPedidoEntradaSchema = z.object({
  id: z.number().int().positive(),
  cantidad: z.number().int().min(1).max(1000),
});
export type ItemPedidoEntrada = z.infer<typeof ItemPedidoEntradaSchema>;
export const PedidoEntradaSchema = z.array(ItemPedidoEntradaSchema).max(50);

// Línea del pedido ya resuelta con los datos reales del catálogo
export interface LineaPedido {
  id: number;
  nombre: string;
  categoria: string;
  cantidad: number;
  precio: number;
  subtotal: number;
}

// Respuesta final del agente (la que recibe el frontend)
export interface Respuesta {
  resumen: string;
  recomendaciones: string[];
  productosCatalogo: (ProductoCatalogo & { motivo: string })[];
  sugerenciasExternas: { nombre: string; motivo: string }[];
}

export const PerfilSchema = z.object({
  tipoCliente: z.enum(["hogar", "restaurante", "obra", "otro"]).nullable(),
  personas: z.number().nullable(),
  faltantes: z.array(z.string()),
});
export type Perfil = z.infer<typeof PerfilSchema>;
export const MantenimientoModeloSchema = z.object({
  resumen: z.string(),

  instrucciones: z.array(
    z.object({
      producto: z.string(),
      cantidad: z.number().int().positive(),
      instalacion: z.string(),
      uso: z.string(),
      mantenimiento: z.string(),
    }),
  ),
});

export const FORMATO_MANTENIMIENTO_MODELO = {
  type: "OBJECT",

  properties: {
    resumen: {
      type: "STRING",
    },

    instrucciones: {
      type: "ARRAY",

      items: {
        type: "OBJECT",

        properties: {
          producto: {
            type: "STRING",
          },

          cantidad: {
            type: "INTEGER",
          },

          instalacion: {
            type: "STRING",
          },

          uso: {
            type: "STRING",
          },

          mantenimiento: {
            type: "STRING",
          },
        },

        required: [
          "producto",
          "cantidad",
          "instalacion",
          "uso",
          "mantenimiento",
        ],
      },
    },
  },

  required: ["resumen", "instrucciones"],
} as const;

export type MantenimientoRespuesta = z.infer<
  typeof MantenimientoModeloSchema
>;