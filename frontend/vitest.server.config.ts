// Tests del servidor del frontend (server/app.ts). Los tests de Angular se corren aparte con "npm test".
import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    include: ["server/**/*.test.ts"],
    environment: "node",
  },
});
