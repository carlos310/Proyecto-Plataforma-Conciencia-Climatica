import type { modeloPort } from "../../domain/agentePort.js";

export function graph(deps: { modelo: modeloPort }) {
  return {
    async invoke(entrada: { mensaje: string }) {
      if (!entrada.mensaje.trim()) {
        throw new Error("El mensaje no puede estar vacío");
      }

      const prompt = [
        "Eres un asistente de educación y conciencia climática.",
        "Responde en español, de forma clara y útil.",
        "Devuelve un resumen de la consulta y una lista de recomendaciones prácticas.",
        `Consulta del usuario: ${entrada.mensaje.trim()}`,
      ].join("\n\n");

      return { respuesta: await deps.modelo.generarJson(prompt) };
    },
  };
}

export type Grafo = ReturnType<typeof graph>;