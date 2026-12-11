import { describe, expect, it, vi } from 'vitest';
import type { modeloPort } from '../src/domain/agentePort.js';
import { pedirJson } from '../src/agent/llm.js';
import { RespuestaModeloSchema } from '../src/agent/schemas.js';

describe('pedirJson', () => {
  it('reintenta indicando los campos que no cumplieron el schema', async () => {
    const modelo: modeloPort = {
      generarJson: vi
        .fn()
        .mockResolvedValueOnce({ resumen: 123, recomendaciones: [] })
        .mockResolvedValueOnce({
          resumen: 'Entendí tu consulta.',
          recomendaciones: ['Revisar el espacio disponible.'],
          productosCatalogo: [],
          sugerenciasExternas: [],
        }),
    };

    const respuesta = await pedirJson(modelo, 'prompt original', RespuestaModeloSchema);

    expect(respuesta.resumen).toBe('Entendí tu consulta.');
    expect(modelo.generarJson).toHaveBeenNthCalledWith(
      2,
      expect.stringContaining('resumen:'),
      undefined,
    );
  });

  it('incluye el detalle de validación tras agotar los intentos', async () => {
    const modelo: modeloPort = {
      generarJson: vi.fn().mockResolvedValue({
        resumen: 123,
        recomendaciones: [],
        productosCatalogo: [],
        sugerenciasExternas: [],
      }),
    };

    await expect(pedirJson(modelo, 'prompt original', RespuestaModeloSchema))
      .rejects.toThrow(/resumen:/);
    expect(modelo.generarJson).toHaveBeenCalledTimes(3);
  });
});
