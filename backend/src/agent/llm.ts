// agent/llm.ts
import type { ZodType } from "zod";
import type { modeloPort } from "../domain/agentePort.js";

// Reintenta si el modelo falla (p. ej. Gemini sobrecargado) o si devuelve un formato que no cumple el esquema
export async function pedirJson<T>(
  modelo: modeloPort,
  prompt: string,
  esquema: ZodType<T>,
  formato?: object,
  intentos = 3,
): Promise<T> {
  let ultimoError: unknown;
  let promptActual = prompt;
  let diagnostico = "";

  for (let intento = 1; intento <= intentos; intento++) {
    try {
      const resultado = esquema.safeParse(await modelo.generarJson(promptActual, formato));
      if (resultado.success) return resultado.data;

      diagnostico = resultado.error.issues
        .map((issue) => `${issue.path.join(".") || "respuesta"}: ${issue.message}`)
        .join("; ");
      ultimoError = new Error(`El modelo devolvió una respuesta con formato inválido: ${diagnostico}`);
    } catch (error) {
      ultimoError = error;
      // Cuota agotada (429): reintentar no sirve, se corta de una vez
      if ((error as { status?: number })?.status === 429) throw error;
    }

    console.warn(`[pedirJson] Intento ${intento}/${intentos} fallido:`, ultimoError instanceof Error ? ultimoError.message : ultimoError);
    if (intento < intentos) {
      promptActual = [
        prompt,
        "La respuesta anterior no cumplió el formato requerido.",
        `Corrige estos problemas y devuelve solo el JSON solicitado: ${diagnostico || (ultimoError instanceof Error ? ultimoError.message : "formato inválido")}`,
      ].join("\n\n");
      await new Promise((r) => setTimeout(r, 1000 * intento));
    }
  }
  throw ultimoError instanceof Error
    ? ultimoError
    : new Error("El modelo no pudo responder");
}
