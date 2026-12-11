import {
  Component,
  EventEmitter,
  HostListener,
  Output,
} from '@angular/core';

import { DatePipe, DecimalPipe } from '@angular/common';

import { PedidoService } from '../../pages/asesor-agente/pedido.service';

import {
  generarMantenimiento,
  registrarPedido,
} from '../../../../src/infrastructure/adapter/agenteAdapter.js';

import type {
  FacturaPedido,
  ItemPedido,
  MantenimientoPedido,
} from '../../../../src/domain/agente.js';

type Paso = 'pedido' | 'confirmar' | 'factura';

// Panel "Mi pedido" del asesor.
// Lista los productos, registra la factura y genera
// instrucciones personalizadas de mantenimiento.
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

  // Factura guardada por el backend
  factura: FacturaPedido | null = null;

  // Respuesta generada por el nodo de mantenimiento
  mantenimiento: MantenimientoPedido | null = null;

  // Error independiente del nodo de mantenimiento
  errorMantenimiento = '';

  constructor(public pedido: PedidoService) {}

  finalizar() {
    if (!this.pedido.items.length) {
      return;
    }

    this.errorGuardar = '';
    this.paso = 'confirmar';
  }

  agregarMas() {
    this.paso = 'pedido';
    this.seguirComprando.emit();
  }

  // Primero guarda la factura.
  // Después ejecuta el nodo de mantenimiento.
  async generarFactura() {
    if (this.guardando) {
      return;
    }

    this.guardando = true;
    this.errorGuardar = '';
    this.errorMantenimiento = '';
    this.mantenimiento = null;

    try {
      // Solo enviamos el id y la cantidad.
      // El backend valida los precios y los datos reales.
      const itemsConfirmados = this.pedido.items.map(
        ({ id, cantidad }) => ({
          id,
          cantidad,
        }),
      );

      // Paso 1: registrar la factura
      this.factura = await registrarPedido(
        itemsConfirmados,
      );

      // Paso 2: ejecutar el nodo de mantenimiento
      try {
        this.mantenimiento =
          await generarMantenimiento(
            itemsConfirmados,
          );
      } catch (error) {
        // La factura ya fue creada.
        // Si falla la IA, la factura se sigue mostrando.
        this.mantenimiento = null;

        this.errorMantenimiento =
          error instanceof Error
            ? error.message
            : 'No se pudieron generar las instrucciones de mantenimiento.';
      }

      // Limpiar el pedido después de registrar la factura
      this.pedido.vaciar();

      // Mostrar la factura y las instrucciones
      this.paso = 'factura';
    } catch (error) {
      this.errorGuardar =
        error instanceof Error
          ? error.message
          : 'No se pudo guardar la factura. Intenta de nuevo.';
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
    if (this.guardando) {
      return;
    }

    this.paso = 'pedido';
  }

  @HostListener('document:keydown.escape')
  alPresionarEscape() {
    if (this.paso !== 'pedido') {
      this.cerrar();
    }
  }
}