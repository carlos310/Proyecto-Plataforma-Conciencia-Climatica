import type { ticketAgente } from "../domain/ticketAgente.js";
import type { ticketPort } from "../domain/ticketAgentePort.js";

export class ticketApplication {

    private port: ticketPort;

    constructor(port: ticketPort) {
        this.port = port;
    }

    async createTicket(ticket: Omit<ticketAgente, "id">): Promise<number> {
        return this.port.createTicket(ticket);
    }

    async getTicketById(id: number): Promise<ticketAgente | null> {
        return await this.port.getTicketbyId(id);
    }

    async getAllTicket(): Promise<ticketAgente[]> {
        return await this.port.getAllTicket();
    }

    async getTicketbyUser(idUser: number): Promise<ticketAgente[]> {
        return await this.port.getTicketbyUser(idUser);
    }

    async updateTicket(id: number, ticket: Partial<ticketAgente>): Promise<boolean> {
        const existingTicket = await this.port.getTicketbyId(id);

        if (!existingTicket) {
            throw new Error("No se puede actualizar el ticket porque no está registrado");
        }

        return this.port.updateTicket(id, ticket);
    }

    async deleteTicket(id: number): Promise<boolean> {
        const existingTicket = await this.port.getTicketbyId(id);

        if (!existingTicket) {
            throw new Error("No es posible borrar el ticket porque no existe");
        }

        return await this.port.deleteTicket(id);
    }
}