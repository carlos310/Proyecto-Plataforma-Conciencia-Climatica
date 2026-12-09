import { Injectable } from '@angular/core';
import type { ItemPedido, ProductoRecomendado } from '../../../../src/domain/agente.js';

// Pedido armado con los productos que recomienda el asesor.
// Es compartido por el chat (botón "Agregar") y el panel del pedido; dura mientras la pestaña esté abierta.
@Injectable({ providedIn: 'root' })
export class PedidoService {
  items: ItemPedido[] = [];

  // El stock llega como texto desde la base de datos; si no es un número no se limita la cantidad
  stockMaximo(producto: Pick<ProductoRecomendado, 'stock'>): number | null {
    const stock = Number.parseInt(String(producto.stock), 10);
    return Number.isFinite(stock) ? Math.max(stock, 0) : null;
  }

  cantidadDe(id: number): number {
    return this.items.find((item) => item.id === id)?.cantidad ?? 0;
  }

  puedeAgregar(producto: ProductoRecomendado): boolean {
    const max = this.stockMaximo(producto);
    return max === null || this.cantidadDe(producto.id) < max;
  }

  agregar(producto: ProductoRecomendado) {
    if (!this.puedeAgregar(producto)) return;
    const existente = this.items.find((item) => item.id === producto.id);
    if (existente) {
      existente.cantidad++;
      return;
    }
    this.items.push({
      id: producto.id,
      nombre: producto.nombre,
      categoria: producto.categoria,
      precio: Number(producto.precio),
      cantidad: 1,
      stockMax: this.stockMaximo(producto),
    });
  }

  cambiarCantidad(id: number, cantidad: number) {
    const item = this.items.find((i) => i.id === id);
    if (!item) return;
    const limite = item.stockMax ?? Number.MAX_SAFE_INTEGER;
    const nueva = Math.min(Math.max(Math.trunc(cantidad) || 0, 0), limite);
    if (nueva === 0) this.quitar(id);
    else item.cantidad = nueva;
  }

  quitar(id: number) {
    this.items = this.items.filter((item) => item.id !== id);
  }

  vaciar() {
    this.items = [];
  }

  subtotal(item: ItemPedido): number {
    return Math.round(item.precio * item.cantidad * 100) / 100;
  }

  get total(): number {
    return Math.round(this.items.reduce((suma, item) => suma + item.precio * item.cantidad, 0) * 100) / 100;
  }

  get unidades(): number {
    return this.items.reduce((suma, item) => suma + item.cantidad, 0);
  }
}
