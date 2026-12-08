// agent/llm.ts
import type { ZodType } from "zod";
import type { modeloPort } from "../domain/agentePort.js";

export async function pedirJson<T>(modelo: modeloPort, prompt: string, esquema: ZodType<T>): Promise<T> {
  for (let intento = 1; intento <= 2; intento++) {
    const resultado = esquema.safeParse(await modelo.generarJson(prompt));
    if (resultado.success) return resultado.data;
  }
  throw new Error("El modelo devolvió una respuesta con formato inválido");
}