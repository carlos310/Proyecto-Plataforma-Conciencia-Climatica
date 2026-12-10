import { Component, OnInit } from '@angular/core';
import { Producto } from '../../../domain/producto';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { environment } from '../../../environment';
import { hasSession } from '../../../infrastructure/adapter/authService';
import { consultarAgente } from '../../../infrastructure/adapter/agenteAdapter';

interface MensajeChat {
  autor: 'usuario' | 'agente';
  texto: string;
  recomendaciones?: string[];
  ticketId?: number;
}

@Component({
  selector: 'app-productos-dashboard',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink],
  templateUrl: './productos-dashboard.html',
  styleUrls: ['./productos-dashboard.css'],
})
export class ProductosDashboard implements OnInit {
  productos: Producto[] = [];
  sesionActiva = hasSession();
  pregunta = '';
  consultando = false;
  errorAgente = '';
  mensajes: MensajeChat[] = [
    {
      autor: 'agente',
      texto: '¡Hola! Puedo ayudarte a resolver dudas sobre productos. ¿Qué necesitas?',
    },
  ];

  async ngOnInit() {
    try {
    if (typeof window !== 'undefined' && typeof localStorage !== 'undefined') {
      const res = await fetch(`${environment.apiUrl}/api/productos`, { headers: environment.apiHeaders });
      if (!res.ok) throw new Error("Error obteniendo productos");
      this.productos = await res.json();
    }
  } catch (error) {
    console.error("Error cargando productos", error);
  }
  }

  async enviarConsulta(): Promise<void> {
    const mensaje = this.pregunta.trim();
    if (this.consultando || mensaje.length < 3 || mensaje.length > 1000) {
      return;
    }

    this.mensajes.push({ autor: 'usuario', texto: mensaje });
    this.pregunta = '';
    this.errorAgente = '';
    this.consultando = true;

    try {
      const resultado = await consultarAgente(mensaje);
      this.mensajes.push({
        autor: 'agente',
        texto: resultado.respuesta.resumen,
        recomendaciones: resultado.respuesta.recomendaciones,
        ticketId: resultado.ticketId,
      });
    } catch (error) {
      this.errorAgente =
        error instanceof Error ? error.message : 'No se pudo consultar al agente.';
    } finally {
      this.consultando = false;
    }
  }
}
