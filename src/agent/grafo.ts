// agent/grafo.ts
import type { modeloPort } from "../domain/agentePort.js";
import { promptAsesor } from "./prompts.js";

export function graph(deps: { modelo: modeloPort }) {
  return {
    async invoke(entrada: { mensaje: string }) {
      const mensaje = entrada.mensaje.trim();
      if (!mensaje) throw new Error("El mensaje no puede estar vacío");
      return { respuesta: await deps.modelo.generarJson(promptAsesor(mensaje)) };
    },
  };
}

export type Grafo = ReturnType<typeof graph>;