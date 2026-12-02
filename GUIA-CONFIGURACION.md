# Guía de configuración: Aqua Nova en un equipo nuevo

Esta guía explica cómo dejar funcionando Aqua Nova en otro computador a partir de esta rama, tanto en el **navegador web** como en la **app Android (Capacitor)**.

## Estructura del proyecto

El frontend y el backend son **dos proyectos independientes**, cada uno con su propio `package.json`, su propio `server.ts` y sus propias dependencias:

```
aquanova/
├── backend/                 API (Express + TypeORM + PostgreSQL)
│   ├── src/server.ts        punto de entrada: conecta a la BD y levanta la API (puerto 4000)
│   ├── src/httpApp.ts       rutas /api, CORS y middlewares
│   ├── src/app/  src/domain/  src/infrastructure/
│   ├── test/                tests de la API
│   ├── .env                 datos de la base de datos (no se sube a Git)
│   └── cert.pem / key.pem   certificado HTTPS opcional (no se sube a Git)
│
└── frontend/                App Angular + Capacitor (Android)
    ├── server.ts            punto de entrada: sirve la app compilada y reenvía /api al backend (puerto 8080)
    ├── server/app.ts        lógica del servidor del frontend
    ├── server/app.test.ts   tests del servidor del frontend
    ├── proxy.conf.mjs       reenvío de /api cuando se usa ng serve
    ├── .env                 BACKEND_URL y PORT (no se sube a Git; ver .env.example)
    ├── src/                 código de Angular
    └── android/             proyecto Android
```

Todos los comandos se ejecutan **dentro de `backend/` o de `frontend/`**, nunca en la raíz.

## Cómo funciona

```
Celular / otro PC / app Android
            │
            ▼
   ngrok (https://TU-DOMINIO.ngrok-free.dev)
            │
            ▼
frontend/server.ts  :8080 ──── /api/... ────► backend/src/server.ts  :4000 ──► PostgreSQL
 (entrega la app)            (proxy)             (solo la API)
```

- ngrok apunta al **servidor del frontend** (puerto 8080). Ese servidor entrega la app y reenvía las peticiones `/api` al backend.
- El build de producción (`npm run build`) y la app Android llaman a la URL pública de ngrok, definida en `frontend/src/environment.ts`.
- Con `ng serve` (desarrollo) la app llama a `/api` en `localhost:4200` y Angular la reenvía al backend. No hace falta ngrok.
- Si en `backend/` existen `cert.pem` y `key.pem`, la API arranca en **HTTPS**; si no, en **HTTP**. El frontend sabe cuál usar por `BACKEND_URL` en `frontend/.env`.

Para compartir la app con un link vas a tener **tres terminales abiertas**:

| Terminal | Carpeta | Qué corre | Comando |
|---|---|---|---|
| 1 | `backend` | API | `npm run dev` |
| 2 | `frontend` | Compila y sirve la app | `npm run start:prod` |
| 3 | cualquiera | Túnel ngrok | `ngrok http 8080 --url=<tu-dominio>` |

La app Android se ejecuta desde Android Studio.

---

## 1. Programas necesarios

| Programa | Versión probada | Para qué |
|---|---|---|
| Node.js | 24.x (npm 11) | Backend y frontend |
| Git | 2.x | Clonar la rama (trae Git Bash) |
| PostgreSQL | 16 o superior | Base de datos |
| ngrok | 3.x | Túnel público |
| OpenSSL | 3.x o superior | Certificado HTTPS del backend (opcional) |
| Android Studio | Reciente, con un emulador creado | App Android |

Para comprobar lo que ya tienes instalado:

```powershell
node -v
npm -v
git --version
ngrok version
openssl version
```

## 2. Clonar la rama e instalar dependencias

Cada proyecto instala sus propias dependencias:

```powershell
git clone https://github.com/carlos310/Proyecto-Plataforma-Conciencia-Climatica.git
cd Proyecto-Plataforma-Conciencia-Climatica
git checkout <nombre-de-la-rama>

cd backend
npm install
cd ..\frontend
npm install
```

## 3. Base de datos

1. Instala PostgreSQL y anota el usuario, la contraseña y el puerto que configures.
2. Crea la base de datos y, dentro de ella, el esquema **`aqua_nova`**. El backend lo busca con ese nombre exacto.
3. Crea las tablas e importa los datos. El repositorio no incluye un script SQL, así que pide al equipo un respaldo (`.sql` o `.backup`) y restáuralo con pgAdmin o con `psql`.

> El backend no crea las tablas por su cuenta (`synchronize: false`). Si faltan, el backend arranca pero las consultas fallan.

## 4. Archivos `.env`

Los archivos `.env` no se suben a Git. Hay uno por proyecto.

**`backend/.env`**, con tus datos de PostgreSQL:

```env
PORT=4000
DB_HOST=localhost
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=tu_contraseña
DB_NAME=nombre_de_tu_base
```

**`frontend/.env`** (copia `frontend/.env.example`):

```env
# https:// si creaste cert.pem y key.pem en backend/ (paso 5); si no, http://
BACKEND_URL=https://localhost:4000
PORT=8080
```

## 5. Certificado HTTPS para el backend (opcional)

Si quieres que la API corra en HTTPS, genera el certificado **dentro de `backend/`**.

**En PowerShell:**

```powershell
cd ruta\a\aquanova\backend
$env:OPENSSL_CONF = ""
openssl req -x509 -newkey rsa:4096 -nodes -out cert.pem -keyout key.pem -days 365 -subj "/C=CO/ST=State/L=City/O=Aqua Nova/CN=localhost"
ls *.pem
```

Debes ver `cert.pem` y `key.pem`. Luego pon `BACKEND_URL=https://localhost:4000` en `frontend/.env`.

> **¿Por qué `$env:OPENSSL_CONF = ""`?** Si PostgreSQL está instalado, su configuración de OpenSSL apunta a un archivo que no existe y aparece el error `Can't open "C:\Program Files\PostgreSQL\psqlODBC\etc\openssl.cnf"`. Esa línea lo evita. Solo dura mientras esa ventana de PowerShell esté abierta.

> **Importante:** `key.pem` es una clave privada. Cada equipo genera la suya y **no se sube a Git** (`.gitignore` ya incluye `*.pem`).

Si te saltas este paso, la API corre en HTTP: usa `BACKEND_URL=http://localhost:4000`.

## 6. Configurar ngrok

### 6.1 Cuenta y token (solo la primera vez)

1. Crea una cuenta gratis en ngrok.com.
2. En el panel, copia tu **Authtoken** y regístralo:

   ```powershell
   ngrok config add-authtoken TU_TOKEN
   ```

3. En el panel, en **Domains**, copia tu dominio estático gratuito. Tiene la forma `algo-algo-algo.ngrok-free.dev`.

### 6.2 Poner tu dominio en el proyecto

Cada cuenta de ngrok tiene su propio dominio, así que hay que cambiarlo en **dos archivos**:

**`frontend/src/environment.ts`**:

```ts
export const environment = {
  apiUrl: 'https://TU-DOMINIO.ngrok-free.dev',
  apiHeaders: { 'ngrok-skip-browser-warning': 'true' } as Record<string, string>
};
```

**`backend/src/httpApp.ts`**, en la lista `ALLOWED_ORIGINS`:

```ts
export const ALLOWED_ORIGINS = [
  "http://localhost:4200",          // ng serve
  "http://localhost:8080",          // server.ts del frontend
  "http://localhost:8082",          // frontend en Docker
  "https://localhost",              // app Android (Capacitor)
  "http://192.168.1.7:4000",
  "https://TU-DOMINIO.ngrok-free.dev"
];
```

> **No quites la cabecera `ngrok-skip-browser-warning`.** Sin ella, ngrok gratis devuelve su página de advertencia (error `ERR_NGROK_6024`) en vez de los datos.

> **Si usas la misma cuenta de ngrok que otra persona:** el dominio solo puede estar en línea desde **un computador a la vez**.

## 7. Ejecutar todo

### Terminal 1: Backend (API)

```powershell
cd backend
npm run dev
```

Espera ver:

```
connectado a la base de datos
Backend (API) escuchando en https://localhost:4000    (o http:// si no creaste el certificado)
```

### Terminal 2: Frontend

```powershell
cd frontend
npm run start:prod
```

Compila Angular (`dist/browser`) y levanta el servidor del frontend. Espera ver:

```
Frontend escuchando en http://localhost:8080  (API reenviada a https://localhost:4000)
```

> Si ya compilaste y no cambiaste el frontend, basta con `npm run serve`.

### Terminal 3: ngrok

Siempre apunta al **frontend** (puerto 8080, en HTTP), sin importar si la API usa HTTPS:

```powershell
ngrok http 8080 --url=TU-DOMINIO.ngrok-free.dev
```

Espera ver `Session Status: online` y `Forwarding https://TU-DOMINIO.ngrok-free.dev -> http://localhost:8080`.

Ya puedes abrir `https://TU-DOMINIO.ngrok-free.dev` desde cualquier celular o PC. La primera vez, ngrok gratis muestra una página de advertencia: pulsa **Visit Site**.

### Desarrollo diario (sin ngrok)

Para programar con recarga automática solo necesitas la terminal 1 y:

```powershell
cd frontend
npm start
```

Abre `http://localhost:4200`. Angular reenvía `/api` al backend según `BACKEND_URL` de `frontend/.env`.

## 8. App Android (Capacitor)

Cada vez que cambies código del frontend, o la primera vez:

```powershell
cd frontend
npm run build
npx cap sync
npx cap open android
```

`npx cap open android` abre el proyecto en Android Studio. Ahí:

1. Espera a que termine la sincronización de Gradle (barra inferior).
2. Elige un emulador o un celular conectado por USB.
3. Presiona **Run ▶** o **Shift + F10**.

La app usa la URL pública de ngrok, así que necesita las **tres terminales** del paso 7 corriendo (backend, frontend y ngrok).

## 9. Tests

```powershell
# API del backend (no necesita la base de datos)
cd backend
npm test

# Servidor del frontend (entrega de la app y proxy /api)
cd frontend
npm run test:server
```

## 10. Verificación

Con las tres terminales corriendo:

- [ ] `https://TU-DOMINIO.ngrok-free.dev` abre la app y el login funciona.
- [ ] Productos, facturas y demás entidades se ven, y puedes crear un registro.
- [ ] **Android:** el login funciona y se ven las entidades.
- [ ] En la terminal 1 aparecen líneas como `GET /api/productos -> 200`.

Para probar sin abrir la app, en Git Bash:

```bash
curl -H "ngrok-skip-browser-warning: 1" https://TU-DOMINIO.ngrok-free.dev/api/productos
```

Debe devolver un JSON con los productos.

## 11. Problemas comunes

| Síntoma | Causa | Solución |
|---|---|---|
| `Failed to fetch` en el login | ngrok o el frontend están apagados | Revisa las terminales 2 y 3. Si ves `ERR_NGROK_3200` / *endpoint is offline*, vuelve a lanzar ngrok. |
| Las peticiones `/api` responden **502/504** | El servidor del frontend no alcanza la API | Revisa que el backend esté corriendo y que `BACKEND_URL` en `frontend/.env` use `https://` o `http://` según el paso 5. |
| Login funciona, pero las entidades no cargan | Falta la cabecera `ngrok-skip-browser-warning` | Revisa `frontend/src/environment.ts` y `allowedHeaders` en `backend/src/httpApp.ts`. |
| Error de CORS en la consola | El origen no está en `ALLOWED_ORIGINS` | Agrégalo en `backend/src/httpApp.ts`. El backend se reinicia solo al guardar. |
| `No se encontró ...dist/browser/index.html` | No se compiló el frontend | Ejecuta `npm run build` en `frontend/` (o usa `npm run start:prod`). |
| `EADDRINUSE` en el puerto 4000 u 8080 | Otro proceso usa el puerto | Ejecuta `netstat -ano \| findstr :4000`, copia el PID y luego `taskkill /PID <PID> /F`. |
| `Port 4200 is already in use` | Ya hay un `ng serve` abierto | Cierra la otra terminal o usa `npm start -- --port 4201`. Si cambias el puerto, agrégalo al CORS. |
| `Can't open ...psqlODBC\etc\openssl.cnf` | Conflicto entre OpenSSL y PostgreSQL | Ejecuta `$env:OPENSSL_CONF = ""` antes de `openssl` (paso 5). |
| La app Android muestra una versión vieja | No se sincronizó tras compilar | En `frontend/`: `npm run build` y `npx cap sync`, y vuelve a darle Run. |
| `connectado a la base de datos` no aparece | Datos de `backend/.env` incorrectos o PostgreSQL apagado | Revisa usuario, contraseña, puerto y nombre de la base, y que el esquema `aqua_nova` exista. |

## Resumen rápido (después de la primera configuración)

```powershell
# Terminal 1 — API
cd backend
npm run dev

# Terminal 2 — Frontend (compila y sirve en :8080)
cd frontend
npm run start:prod

# Terminal 3 — Link público
ngrok http 8080 --url=TU-DOMINIO.ngrok-free.dev
# Abrir: https://TU-DOMINIO.ngrok-free.dev

# Desarrollo (solo terminal 1 + esto)
cd frontend
npm start            # http://localhost:4200

# Android (cuando cambie el frontend)
cd frontend
npm run build
npx cap sync
npx cap open android
```
