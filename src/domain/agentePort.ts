export interface RespuestaModelo {
    resumen: string;
    recomendaciones: string[];
}

export interface modeloPort {
    generarJson(prompt: string): Promise<RespuestaModelo>;
}