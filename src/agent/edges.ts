export const despuesDeEntender = (s:EstadoAgente) =>
    s.faltantes.length >0 ? "pedirDatos" : "Recomendar";