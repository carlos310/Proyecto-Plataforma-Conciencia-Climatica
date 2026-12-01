import { GoogleGenAI, Type } from "@google/genai";
import type { modeloPort, RespuestaModelo } from "../../domain/agentePort.js";
import envs from "../config/environment-vars.js";

function isRespuestaModelo(value: unknown): value is RespuestaModelo {
    if (typeof value !== "object" || value === null || Array.isArray(value)) {
        return false;
    }

    const respuesta = value as Record<string, unknown>;
    return typeof respuesta["resumen"] === "string"
        && Array.isArray(respuesta["recomendaciones"])
        && respuesta["recomendaciones"].every(item => typeof item === "string");
}

export class GeminiModeloAdapter implements modeloPort {
    private cliente?: GoogleGenAI;

    private getCliente(): GoogleGenAI {
        if (this.cliente) return this.cliente;

        const apiKey = envs.GEMINI_API_KEY?.trim();
        if (!apiKey) {
            throw new Error("Falta configurar GEMINI_API_KEY para consultar el agente");
        }

        this.cliente = new GoogleGenAI({ apiKey });
        return this.cliente;
    }

    async generarJson(prompt: string): Promise<RespuestaModelo> {
        const model = envs.GEMINI_MODEL?.trim();
        if (!model) {
            throw new Error("Falta configurar GEMINI_MODEL para consultar el agente");
        }

        const response = await this.getCliente().models.generateContent({
            model,
            contents: prompt,
            config: {
                responseMimeType: "application/json",
                responseSchema: {
                    type: Type.OBJECT,
                    properties: {
                        resumen: { type: Type.STRING },
                        recomendaciones: {
                            type: Type.ARRAY,
                            items: { type: Type.STRING },
                        },
                    },
                    required: ["resumen", "recomendaciones"],
                    propertyOrdering: ["resumen", "recomendaciones"],
                },
            },
        });

        const texto = response.text;
        if (!texto) {
            throw new Error("Gemini devolvió una respuesta vacía");
        }

        let resultado: unknown;
        try {
            resultado = JSON.parse(texto);
        } catch (error) {
            throw new Error("Gemini devolvió una respuesta JSON inválida", { cause: error });
        }

        if (!isRespuestaModelo(resultado)) {
            throw new Error("La respuesta de Gemini no cumple el formato esperado");
        }

        return resultado;
    }
}
