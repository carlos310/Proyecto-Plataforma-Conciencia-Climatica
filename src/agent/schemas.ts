// agent/schemas.ts
import { z } from "zod";

export const RespuestaSchema = z.object({
  resumen: z.string(),
  recomendaciones: z.array(z.string()),
});
export type Respuesta = z.infer<typeof RespuestaSchema>;

export const PerfilSchema = z.object({
  tipoCliente: z.enum(["hogar", "restaurante", "obra", "otro"]).nullable(),
  personas: z.number().nullable(),
  faltantes: z.array(z.string()),
});
export type Perfil = z.infer<typeof PerfilSchema>;