import type { ticketApplication } from "./ticketAgenteApplication.js";
import type { AgenteApplication } from "./agenteApplication.js";

import type {
  ItemPedidoEntrada,
  MantenimientoRespuesta,
} from "../agent/schemas.js";

export class AsesoriaApplication {
  constructor(
    private tickets: ticketApplication,
    private agente: AgenteApplication,
  ) {}

  async asesorar(
    usuarioID: number,
    mensaje: string,
    pedido: ItemPedidoEntrada[] = [],
  ) {
    const ticketId = await this.tickets.createTicket({
      usuarioID,
      consulta: mensaje,
      estadoConsulta: "activa",
      estadoTicket: true,
      fechaCreacionTicket: new Date(),
    });

    try {
      const { respuesta } =
        await this.agente.consultarAgente(
          mensaje,
          pedido,
        );

      return {
        ticketId,
        respuesta,
      };
    } catch (error) {
      await this.tickets.updateTicket(
        ticketId,
        {
          estadoConsulta: "error",
        },
      );

      throw error;
    }
  }

  async mantenimiento(
    pedido: ItemPedidoEntrada[],
  ): Promise<MantenimientoRespuesta> {
    return this.agente.generarMantenimiento(pedido);
  }
}