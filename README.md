# Proyecto-Plataforma-Conciencia-Climatica

## Dependencias del agente

Las dependencias del agente se administran desde `backend/package.json`:

```powershell
npm --prefix backend install
```

## Estructura de carpetas para el agente

```text
proyecto/
├── frontend/
│   └── src/
│       ├── app/               # Aplicación Angular
│       ├── domain/            # Tipos y contratos usados por el frontend
│       └── infrastructure/    # Adaptadores y servicios HTTP
└── backend/
    ├── postman/               # Colección y entorno de pruebas de la API
    └── src/
        ├── agent/             # Grafo LangGraph, prompts, estados y nodos
        ├── app/               # Casos de uso
        ├── domain/            # Entidades de dominio y puertos
        ├── infrastructure/    # Adaptadores, controladores, entidades, rutas y migraciones
        ├── httpApp.ts         # Registro de rutas y configuración HTTP
        └── server.ts          # Punto de entrada del backend
```

# En la base de datos

Es importante cambiar la tabla de productos en PostgreSQL, se pueden utilizar distintos métodos

1.  Utilizar una tabla intermedia stg.producto

        1.1. Quitar todas las relaciones de pruebas que se hayan podido hacer con la tabla de productos.

            `TRUNCATE TABLE nombreTabla RESTART IDENTITY CASCADE;`

        1.2  Utilizar este bloque de código

            ```sql

                -- 1) Alterar la tabla: solo agregar y ampliar, no se pierde nada

                    ALTER TABLE aqua_nova.productos
                    ADD COLUMN IF NOT EXISTS prod_codigo varchar(20) UNIQUE,
                    ADD COLUMN IF NOT EXISTS prod_material varchar(150),
                    ADD COLUMN IF NOT EXISTS prod_medidas text,
                    ADD COLUMN IF NOT EXISTS prod_activo boolean NOT NULL DEFAULT true;

                    ALTER TABLE aqua_nova.productos
                    ALTER COLUMN prod_nombre TYPE varchar(150),
                    ALTER COLUMN prod_descripcion TYPE text,
                    ALTER COLUMN prod_categoria TYPE varchar(60);

                -- 2) Tabla de paso (staging) para recibir el CSV tal cual
                CREATE TABLE aqua_nova.stg_productos (
                referencia text, category text, name text, description text, measure text,
                material text, sellvalue numeric, buyvalue numeric, stock integer, providerid integer
                );

                -- 3) Cargar el archivo (todo en una sola línea; en Windows usa barras /)
                \copy aqua_nova.stg_productos FROM 'C:/ruta/Productos_Catalogo_limpio.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', QUOTE '"', ENCODING 'UTF8');

                -- 4) Pasar a la tabla real
                INSERT INTO aqua_nova.productos
                (prod_codigo, prod_categoria, prod_nombre, prod_descripcion, prod_medidas,
                prod_material, prod_precio_venta, prod_precio_compra, prod_stock, prov_id)
                SELECT referencia, category, name, description, measure,
                material, sellvalue, buyvalue, stock::text, providerid
                FROM aqua_nova.stg_productos;
            ```

   1.3 DROP a la tabla de Staging

2. Eliminar y crear de nuevo la tabla de productos

   2.1 Eliminar la tabla Productos

   2.2 Crear el archivo utilizando un Copy para traer la información

## Cambios en la infraestructura de la aplicación

Apartir de este punto se debe estructurar las nuevas variables dentro de la entidad para que TypeORM lo interprete, adaptadores y controladores.

# Conexión a la APIKEY de Gemini

Configura `GEMINI_API_KEY` y `GEMINI_MODEL` en `backend/.env`. No publiques ni incluyas la clave en el repositorio.

## Tabla ticketAgente

Con el propósito de mantener auditoría sobre las acciones frente al agente, se creó una tabla ticket y toda su estructura dentro de la arquitectura de la aplicación. Esto ayuda a que se conserven los "tickets" de cada uso con su correspondiente marca de tiempo en caso de que la aplicación quiera mostrar un historial de conversaciones o auditorías de seguridad.

## Adaptación al modelo

Se creó adaptador, puerto, adaptador, controlador y rutas API para separar la responsabilidad de invocar al modelo del ticket que se crea cuando el cliente inicia una conversación.

## Documentación de referencia
- https://docs.langchain.com/oss/javascript/langgraph/quickstart
- https://www.xjavascript.com/blog/langgraph-typescript/
- https://dev.to/fabrikapp/how-to-implement-a-langchain-langgraph-in-typescript-in-5-minutes-21mh
