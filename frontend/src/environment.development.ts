// Se usa con "ng serve" (configuración development; ver fileReplacements en Select-String -Path "frontend/angular.json" -Pattern "maximumWarning","maximumError" -Context 1,1on).
// apiUrl vacío = las peticiones van a /api del mismo origen (localhost:4200) y el servidor de desarrollo
// de Angular las reenvía al backend según proxy.conf.mjs (BACKEND_URL en frontend/.env).
// El build de producción (npm run build, la app Android y server.ts) usa environment.ts con la URL de ngrok.
export const environment = {
  apiUrl: '',
  apiHeaders: { 'ngrok-skip-browser-warning': 'true' } as Record<string, string>
};
