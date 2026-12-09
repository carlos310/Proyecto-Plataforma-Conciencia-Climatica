import { Component, ElementRef, OnInit, ViewChild } from '@angular/core';
import { DatePipe, DecimalPipe } from '@angular/common';
import { FormsModule } from '@angular/forms';
import type { MensajeChat, ProductoRecomendado, TicketAgente } from '../../../../src/domain/agente.js';
import { PedidoAsesor } from '../../components/pedido-asesor/pedido-asesor';
import { PedidoService } from './pedido.service';
import {
  MENSAJE_MAX,
  MENSAJE_MIN,
  consultarAgente,
  obtenerMisConsultas,
} from '../../../../src/infrastructure/adapter/agenteAdapter.js';

// Chat con el asesor de IA (Gemini + LangGraph en el backend).
// Cada mensaje enviado crea un ticket; el panel lateral muestra las consultas anteriores del usuario.
@Component({
  selector: 'app-asesor-agente',
  imports: [FormsModule, DatePipe, DecimalPipe, PedidoAsesor],
  templateUrl: './asesor-agente.html',
  styleUrl: './asesor-agente.css',
})
export class AsesorAgente implements OnInit {
  @ViewChild('conversacion') conversacion?: ElementRef<HTMLElement>;
  @ViewChild('cajaTexto') cajaTexto?: ElementRef<HTMLTextAreaElement>;

  constructor(public pedido: PedidoService) {}

  readonly max = MENSAJE_MAX;
  // Preguntas sobre el pedido que se ofrecen cuando ya hay productos agregados
  readonly sugerenciasPedido = [
    '¿Qué más necesito para complementar mi pedido?',
    '¿Mi pedido sirve para lo que necesito?',
  ];

  readonly sugerencias = [
    'Quiero ahorrar agua en mi casa, somos 4 personas',
    'Tengo un restaurante y quiero recoger agua lluvia',
    '¿Cómo puedo detectar fugas en las tuberías?',
  ];

  mensajes: MensajeChat[] = [];
  texto = '';
  enviando = false;
  historial: TicketAgente[] = [];
  errorHistorial = '';

  ngOnInit() {
    void this.cargarHistorial();
  }

  get textoValido(): boolean {
    const largo = this.texto.trim().length;
    return largo >= MENSAJE_MIN && largo <= MENSAJE_MAX;
  }

  async cargarHistorial() {
    try {
      // Más recientes primero
      this.historial = (await obtenerMisConsultas()).sort((a, b) => b.id - a.id);
      this.errorHistorial = '';
    } catch (error) {
      this.errorHistorial = error instanceof Error ? error.message : 'No se pudo cargar el historial';
    }
  }

  usarSugerencia(sugerencia: string) {
    this.texto = sugerencia;
    void this.enviar();
  }

  // Reutiliza una consulta anterior del historial
  repetir(ticket: TicketAgente) {
    this.texto = ticket.consulta;
  }

  // Enter envía; Shift + Enter hace salto de línea
  alPresionarTecla(evento: KeyboardEvent) {
    if (evento.key === 'Enter' && !evento.shiftKey) {
      evento.preventDefault();
      void this.enviar();
    }
  }

  async enviar() {
    const mensaje = this.texto.trim();
    if (this.enviando || !this.textoValido) return;

    this.mensajes.push({ autor: 'usuario', texto: mensaje, fecha: new Date().toISOString() });
    this.texto = '';
    this.enviando = true;
    this.bajarAlFinal();

    try {
      // El asesor recibe el pedido actual para responder teniendo en cuenta lo que ya eligió
      const { respuesta } = await consultarAgente(mensaje, this.pedido.items);
      this.mensajes.push({
        autor: 'agente',
        texto: respuesta.resumen,
        recomendaciones: respuesta.recomendaciones,
        productosCatalogo: respuesta.productosCatalogo ?? [],
        sugerenciasExternas: respuesta.sugerenciasExternas ?? [],
        fecha: new Date().toISOString(),
      });
    } catch (error) {
      this.mensajes.push({
        autor: 'agente',
        texto: error instanceof Error ? error.message : 'El asesor no pudo responder. Intenta de nuevo.',
        error: true,
        fecha: new Date().toISOString(),
      });
    } finally {
      this.enviando = false;
      this.bajarAlFinal();
      void this.cargarHistorial();
    }
  }

  limpiar() {
    this.mensajes = [];
  }

  agregarAlPedido(producto: ProductoRecomendado) {
    this.pedido.agregar(producto);
  }

  // El usuario respondió "Sí, quiero agregar algo más" en la validación final del pedido
  seguirComprando() {
    this.mensajes.push({
      autor: 'agente',
      texto: '¡Claro! Cuéntame qué más necesitas y te recomiendo productos de nuestro catálogo para agregarlos a tu pedido.',
      fecha: new Date().toISOString(),
    });
    this.bajarAlFinal();
    setTimeout(() => this.cajaTexto?.nativeElement.focus());
  }

  private bajarAlFinal() {
    setTimeout(() => {
      const el = this.conversacion?.nativeElement;
      if (el) el.scrollTop = el.scrollHeight;
    });
  }
}
