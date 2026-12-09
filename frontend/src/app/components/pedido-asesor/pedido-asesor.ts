import { Component, EventEmitter, HostListener, Output } from '@angular/core';
import { DatePipe, DecimalPipe } from '@angular/common';
import { PedidoService } from '../../pages/asesor-agente/pedido.service';
import { registrarPedido } from '../../../../src/infrastructure/adapter/agenteAdapter.js';
import type { FacturaPedido, ItemPedido } from '../../../../src/domain/agente.js';

type Paso = 'pedido' | 'confirmar' | 'factura';

// Panel "Mi pedido" del asesor: lista los productos elegidos, pregunta si quiere agregar algo más
// y, si no, guarda el pedido en la base de datos (venta + factura PENDIENTE de pago) y muestra la factura.
@Component({
  selector: 'app-pedido-asesor',
  imports: [DecimalPipe, DatePipe],
  templateUrl: './pedido-asesor.html',
  styleUrl: './pedido-asesor.css',
})
export class PedidoAsesor {
  // Avisa al chat que el usuario quiere seguir agregando productos
  @Output() seguirComprando = new EventEmitter<void>();

  paso: Paso = 'pedido';
  guardando = false;
  errorGuardar = '';
  // Factura tal como quedó guardada (número, precios y total los calcula el backend)
  factura: FacturaPedido | null = null;

  constructor(public pedido: PedidoService) {}

  finalizar() {
    if (!this.pedido.items.length) return;
    this.errorGuardar = '';
    this.paso = 'confirmar';
  }

  agregarMas() {
    this.paso = 'pedido';
    this.seguirComprando.emit();
  }

  // "No, generar mi factura": guarda el pedido y, si todo sale bien, muestra la factura y vacía el pedido
  async generarFactura() {
    if (this.guardando) return; // evita guardar dos veces con doble clic
    this.guardando = true;
    this.errorGuardar = '';
    try {
      this.factura = await registrarPedido(this.pedido.items);
      this.pedido.vaciar();
      this.paso = 'factura';
    } catch (error) {
      this.errorGuardar = error instanceof Error ? error.message : 'No se pudo guardar la factura. Intenta de nuevo.';
    } finally {
      this.guardando = false;
    }
  }

  subtotal(item: ItemPedido): number {
    return this.pedido.subtotal(item);
  }

  imprimir() {
    globalThis.print();
  }

  cerrar() {
    if (this.guardando) return;
    this.paso = 'pedido';
  }

  @HostListener('document:keydown.escape')
  alPresionarEscape() {
    if (this.paso !== 'pedido') this.cerrar();
  }
}
