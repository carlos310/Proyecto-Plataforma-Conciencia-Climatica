// Tipos del asesor con IA (backend: POST /api/agente/consulta y GET /api/ticket-agente/mios)

// Producto de Aqua Nova recomendado por el agente (datos tomados de la base de datos)
export interface ProductoRecomendado {
    id: number;
    nombre: string;
    categoria: string;
    descripcion: string;
    medidas: string;
    material: string;
    precio: number;
    stock: string;
    motivo: string;
}

// Algo útil para el cliente que Aqua Nova NO vende
export interface SugerenciaExterna {
    nombre: string;
    motivo: string;
}

// Respuesta estructurada del agente (backend/src/agent/schemas.ts → Respuesta)
export interface RespuestaAgente {
    resumen: string;
    recomendaciones: string[];
    productosCatalogo: ProductoRecomendado[];
    sugerenciasExternas: SugerenciaExterna[];
}

export interface ResultadoConsulta {
    ticketId: number;
    respuesta: RespuestaAgente;
}

// Cada consulta enviada al agente queda registrada como un ticket
export interface TicketAgente {
    id: number;
    usuarioID: number;
    consulta: string;
    estadoConsulta: 'activa' | 'inactiva' | 'error';
    estadoTicket: boolean;
    fechaCreacionTicket: string;
}

// Producto que el usuario agregó a su pedido desde las recomendaciones del asesor
export interface ItemPedido {
    id: number;
    nombre: string;
    categoria: string;
    precio: number;
    cantidad: number;
    // Máximo según el stock del producto (null si el stock no es un número)
    stockMax: number | null;
}

// Factura guardada en la base de datos al finalizar el pedido (backend: POST /api/pedidos)
export interface LineaFactura {
    productoId: number;
    nombre: string;
    categoria: string;
    cantidad: number;
    precioUnitario: number;
    subtotal: number;
}

export interface FacturaPedido {
    facturaId: number;
    ventaId: number;
    numero: string;
    fecha: string;
    estado: string;
    cliente: string;
    lineas: LineaFactura[];
    cantidad: number;
    total: number;
}

// Mensaje mostrado en la conversación de la pantalla
export interface MensajeChat {
    autor: 'usuario' | 'agente';
    texto: string;
    recomendaciones?: string[];
    productosCatalogo?: ProductoRecomendado[];
    sugerenciasExternas?: SugerenciaExterna[];
    error?: boolean;
    fecha: string;
}
