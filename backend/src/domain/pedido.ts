// Pedido que un usuario arma con el Asesor y que se registra como venta + factura pendiente de pago

// Lo que envía el cliente: solo producto y cantidad (precios y nombres salen de la base de datos)
export interface ItemSolicitado {
    id: number;
    cantidad: number;
}

export interface LineaFactura {
    productoId: number;
    nombre: string;
    categoria: string;
    cantidad: number;
    precioUnitario: number;
    subtotal: number;
}

// Resultado de registrar el pedido: la factura guardada (estado PENDIENTE)
export interface PedidoFacturado {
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

// Error de datos del pedido (producto inexistente, sin stock...): se responde 400 con este mensaje
export class PedidoInvalidoError extends Error {}
