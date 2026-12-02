# One Joyería — Sistema de control de inventario

Aplicación web para el inventario de una joyería: piezas, entradas y salidas de stock, alertas de reposición, proveedores y reportes en PDF y Excel.

| Carpeta | Contenido |
|---|---|
| `backend/` | API REST en **Spring Boot** (Java 17+). También entrega las pantallas de Angular ya compiladas. |
| `frontend/` | Pantallas en **Angular**. |
| `Dockerfile` | Receta para publicar en **Render**: compila Angular, lo mete en el backend y arranca el JAR. |

**Usuario de prueba:** `admin` / `admin`

## Cómo funciona publicado

```
Navegador ──HTTPS──▶ Render (Tomcat): pantallas de Angular + API REST /api
                                    └──JDBC con TLS──▶ MySQL remoto (Clever Cloud)
git push ──▶ GitHub ──▶ Render construye la imagen con el Dockerfile y publica
```

Angular se sirve desde el mismo servidor que la API y llama a `/api` con una ruta relativa, así que no necesita CORS. Las credenciales de la base de datos no están en el código: Render las entrega como variables de entorno.

## Variables de entorno

| Variable | Ejemplo | Para qué |
|---|---|---|
| `DB_URL` | `jdbc:mysql://HOST:3306/BASE?sslMode=REQUIRED` | Conexión a MySQL |
| `DB_USER` | usuario del MySQL | |
| `DB_PASSWORD` | clave del MySQL | |
| `PORT` | la asigna Render | En tu PC, si no existe, se usa 8089 |

Si no se define `DB_URL`, el backend usa una base **H2** en la carpeta `backend/data` (útil para trabajar en tu PC sin MySQL). Las tablas y los datos de ejemplo se crean solos la primera vez.

## Ejecutar en tu PC

Requisitos: **Java 17 o superior** (recomendado 21) y **Node.js 22**. No hace falta instalar Maven: el proyecto trae el Maven Wrapper (`mvnw`).

**Opción A — para desarrollar (dos terminales):**
1. `backend\ejecutar.bat` → API en `http://localhost:8089/api`
2. En `frontend`: `npm install` (la primera vez) y `npm start` → abrir `http://localhost:4200`
   (`ng serve` reenvía `/api` al backend con `proxy.conf.json`).

**Opción B — todo junto, como en Render:**
`empaquetar-y-ejecutar.bat` compila Angular, lo copia dentro del backend, genera el JAR y lo arranca. Abrir `http://localhost:8089`.

En Linux o Codespaces, usar `./mvnw` en lugar de `mvnw.cmd`.

## Pruebas

- **Unitarias (JUnit 5 + Mockito):** `backend\ver-pruebas.bat`, o `mvnw.cmd test` dentro de `backend`.
- **API (Postman):** importar `backend/postman/OneJoyeria_Java_API.postman_collection.json` y usar *Run collection*. Para probar la versión publicada, cambiar la variable `baseUrl` por la URL de Render.
