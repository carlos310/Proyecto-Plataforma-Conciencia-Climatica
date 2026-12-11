import { PedidoService } from './pedido.service';
import type { ProductoRecomendado } from '../../../../src/domain/agente.js';

function producto(id: number, precio: number, stock: string): ProductoRecomendado {
  return { id, nombre: `Producto ${id}`, categoria: 'Cat', descripcion: '', medidas: '', material: '', precio, stock, motivo: '' };
}

describe('PedidoService', () => {
  let pedido: PedidoService;

  beforeEach(() => {
    pedido = new PedidoService();
  });

  it('agrega un producto y suma cantidad si se agrega otra vez', () => {
    const p = producto(1, 90, '10');
    pedido.agregar(p);
    pedido.agregar(p);
    expect(pedido.items.length).toBe(1);
    expect(pedido.cantidadDe(1)).toBe(2);
  });

  it('no deja pasar del stock disponible', () => {
    const p = producto(2, 50, '2');
    pedido.agregar(p);
    pedido.agregar(p);
    pedido.agregar(p);
    expect(pedido.cantidadDe(2)).toBe(2);
    expect(pedido.puedeAgregar(p)).toBe(false);
    pedido.cambiarCantidad(2, 99);
    expect(pedido.cantidadDe(2)).toBe(2);
  });

  it('no permite agregar productos sin stock y no limita si el stock no es un número', () => {
    expect(pedido.puedeAgregar(producto(3, 10, '0'))).toBe(false);
    const sinNumero = producto(4, 10, 'Disponible');
    pedido.agregar(sinNumero);
    pedido.cambiarCantidad(4, 500);
    expect(pedido.cantidadDe(4)).toBe(500);
  });

  it('calcula subtotales y total sin errores de decimales', () => {
    pedido.agregar(producto(5, 0.1, '100'));
    pedido.cambiarCantidad(5, 3);
    pedido.agregar(producto(6, 150, '10'));
    expect(pedido.subtotal(pedido.items[0])).toBe(0.3);
    expect(pedido.total).toBe(150.3);
    expect(pedido.unidades).toBe(4);
  });

  it('quita el producto al bajar la cantidad a 0 y vacía el pedido', () => {
    pedido.agregar(producto(7, 10, '5'));
    pedido.cambiarCantidad(7, 0);
    expect(pedido.items.length).toBe(0);
    pedido.agregar(producto(8, 10, '5'));
    pedido.vaciar();
    expect(pedido.total).toBe(0);
  });
});
