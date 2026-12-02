export const environment = {
  apiUrl: 'https://sphere-elevating-vertical.ngrok-free.dev',
  // Sin esta cabecera ngrok gratis responde con su página de advertencia en lugar del JSON
  apiHeaders: { 'ngrok-skip-browser-warning': 'true' } as Record<string, string>
};