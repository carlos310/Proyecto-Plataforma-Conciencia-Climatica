import { modeloPort } from "../../domain/agentePort";

export const nodoEntender = (modelo:modeloPort) =>
    async (s: EstadoAgente) =>{

        const texto = await.modelo.generarJson(prompt(s.mensaje, s.perfil));
        const respuesta = EntendimeintoSchema.parse(texto);

        return{
            perfil: mezclarPerfil(s.perfil, respuesta.perfil),
            faltantes: respuesta.faltantes,
            supuestos: respuesta.supuestos,
            resumen: respuesta.resumen,
        };

    };