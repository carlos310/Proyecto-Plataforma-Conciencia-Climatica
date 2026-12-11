export interface modeloPort {
  // formato: esquema JSON que debe cumplir la respuesta (opcional; cada adaptador lo aplica a su modelo)
  generarJson(prompt: string, formato?: object): Promise<unknown>;
}
