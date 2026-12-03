// Proxy de "ng serve": reenvía /api al backend, igual que hace server.ts en producción.
// Lee BACKEND_URL de frontend/.env (por defecto http://localhost:4000).
try {
  process.loadEnvFile('.env');
} catch {
  // Sin frontend/.env se usa el valor por defecto
}

export default {
  '/api': {
    target: process.env.BACKEND_URL ?? 'http://localhost:4000',
    secure: false, // acepta el certificado autofirmado si el backend corre en HTTPS
    changeOrigin: true,
  },
};
