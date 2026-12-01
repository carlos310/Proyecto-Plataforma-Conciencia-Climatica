// Punto de entrada del backend: conecta a la base de datos y levanta la API.
// Ejecutar desde la carpeta backend/:  npm run dev  (o npm start)
import dotenv from "dotenv";
import fs from "fs";
import https from "https";
import { connectDB } from "./infrastructure/config/data-base.js";
import envs from "./infrastructure/config/environment-vars.js";
import { createApp } from "./httpApp.js";

dotenv.config();
const app = createApp();

// Start server
connectDB().then(() => {
  const port = envs.PORT || 4000;

  // Si existen cert.pem y key.pem en backend/, la API arranca en HTTPS; si no, en HTTP
  if (fs.existsSync('./cert.pem') && fs.existsSync('./key.pem')) {
    const cert = fs.readFileSync('./cert.pem');
    const key = fs.readFileSync('./key.pem');
    https.createServer({ cert, key }, app).listen(port, () => {
      console.log(`Backend (API) escuchando en https://localhost:${port}`);
    });
  } else {
    app.listen(port, () => {
      console.log(`Backend (API) escuchando en http://localhost:${port}`);
    });
  }
});
