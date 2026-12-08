import { GoogleGenAI, Type } from '@google/genai';
import type { modeloPort } from '../../domain/agentePort.js';
import envs from '../config/environment-vars.js';

function isRespuestaModelo(value: unknown) {
  if (typeof value !== 'object' || value === null || Array.isArray(value)) {
    return false;
  }

  const respuesta = value as Record<string, unknown>;
  return (
    typeof respuesta['resumen'] === 'string' &&
    Array.isArray(respuesta['recomendaciones']) &&
    respuesta['recomendaciones'].every((item) => typeof item === 'string')
  );
}

export class GeminiModeloAdapter implements modeloPort {
  private cliente?: GoogleGenAI;

  private getCliente(): GoogleGenAI {
    if (this.cliente) return this.cliente;

    const apiKey = envs.GEMINI_API_KEY?.trim();
    if (!apiKey) {
      throw new Error('Falta configurar GEMINI_API_KEY para consultar el agente');
    }

    this.cliente = new GoogleGenAI({ apiKey });
    return this.cliente;
  }

  async generarJson(prompt: string): Promise<unknown> {
    const model = envs.GEMINI_MODEL?.trim();
    if (!model) {
      throw new Error('Falta configurar GEMINI_MODEL para consultar el agente');
    }

    const response = await this.getCliente().models.generateContent({
      model,
      contents: prompt,
      config: { responseMimeType: 'application/json' },
    });
    return JSON.parse(response.text ?? '');
  }
}
