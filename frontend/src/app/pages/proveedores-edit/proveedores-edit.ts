import { Component } from '@angular/core';
import { FormsModule } from '@angular/forms';
import {
  obtenerPorId,
  actualizarRegistro
} from '../../../../src/infrastructure/adapter/consultasAdapter.js';

@Component({
  selector: 'app-proveedores-edit',
  standalone: true,
  imports: [FormsModule],
  templateUrl: './proveedores-edit.html',
  styleUrl: './proveedores-edit.css',
})
export class ProveedoresEditComponent {
  id: number | null = null;
  mensaje = '';
  registro: any = null;

  formData = {
    nombre: '',
    email: '',
    telefono: '',
    direccion: '',
    ciudad: '',
    pais: '',
    contacto: '',
    estado: 'activo'
  };

  async buscar() {
    if (!this.id) {
      this.mensaje = 'Por favor ingresa un ID';
      return;
    }

    try {
      this.mensaje = '';

      this.registro = await obtenerPorId<any>(
        'proveedores',
        this.id
      );

      if (!this.registro) {
        this.mensaje = 'Proveedor no encontrado';
        return;
      }

      this.formData = {
        nombre: this.registro.nombre ?? '',
        email: this.registro.email ?? '',
        telefono: this.registro.telefono ?? '',
        direccion: this.registro.direccion ?? '',
        ciudad: this.registro.ciudad ?? '',
        pais: this.registro.pais ?? '',
        contacto: this.registro.contacto ?? '',
        estado: String(this.registro.estado ?? 'activo').toLowerCase()
      };
    } catch (error) {
      this.mensaje =
        error instanceof Error
          ? error.message
          : 'Error buscando el proveedor';
    }
  }

  async guardar() {
    if (!this.registro) {
      this.mensaje = 'Debes buscar un proveedor primero';
      return;
    }

    try {
      this.mensaje = '';

      // Enviamos únicamente los campos editables.
      // No se envía el id porque el backend lo recibe en la URL.
      const datos = {
        nombre: this.formData.nombre.trim(),
        email: this.formData.email.trim(),
        telefono: this.formData.telefono.trim(),
        direccion: this.formData.direccion.trim(),
        ciudad: this.formData.ciudad.trim(),
        pais: this.formData.pais.trim(),
        contacto: this.formData.contacto.trim(),
        estado: this.formData.estado.toLowerCase()
      };

      await actualizarRegistro(
        'proveedores',
        this.registro.id,
        datos
      );

      this.mensaje = 'Proveedor actualizado con éxito';

      // Actualizamos el registro mostrado.
      this.registro = {
        ...this.registro,
        ...datos
      };
    } catch (error) {
      this.mensaje =
        error instanceof Error
          ? error.message
          : 'Error guardando el proveedor';
    }
  }
}