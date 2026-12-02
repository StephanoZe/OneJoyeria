# One Joyería — Backend (Spring Boot)

API REST del sistema de inventario de One Joyería. La consume el frontend Angular (`OneJoyeria_Frontend`) y se prueba con Postman o Thunder Client.

- **Puerto:** `PORT` en Render, 8089 en tu PC → `http://localhost:8089/api/...`
- **Base de datos:** MySQL (datos de conexión en variables de entorno) o H2 en tu PC
- **Login de prueba:** usuario `admin`, contraseña `admin`

## Cómo ejecutarlo

Ver el `README.md` de la carpeta principal. En resumen:
- Doble clic en `ejecutar.bat` (usa el Maven Wrapper `mvnw.cmd`, no hace falta instalar Maven).
- Sin la variable `DB_URL` usa una base H2 en la carpeta `data/`. Con `DB_URL`, `DB_USER` y `DB_PASSWORD` se conecta a MySQL.
- Cuando aparezca `Started OneJoyeriaApplication`, prueba `http://localhost:8089/api/productos`.

La primera vez Hibernate crea las tablas (`ddl-auto=update`) y se cargan datos de ejemplo: 5 tipos de joya, 5 materiales, 4 proveedores, 20 piezas y 20 movimientos.

## Piezas principales (para explicar el código)

| Archivo | Qué hace |
|---|---|
| `modelo/Producto.java` | Entidad JPA de la pieza. `estado()` calcula **Disponible**, **Stock bajo** o **Agotado** a partir del stock y del mínimo, como el `estadoAcademico` del ejemplo de alumnos. |
| `repositorio/ProductoRepositorio.java` | Extiende `JpaRepository<Producto, Long>`: CRUD sin escribir SQL, más consultas por nombre de método (`findByCodigoAndActivoTrue`). |
| `servicio/InventarioServicio.java` | Reglas de negocio: validaciones, entradas y salidas (no deja el stock en negativo), panel y reportes. |
| `controlador/ProductoControlador.java` | Endpoints REST con `ResponseEntity`: 200, 201 Created, 204 No Content, 400, 404 y 409. |
| `config/CorsConfig.java` | **CORS:** permite que Angular (`http://localhost:4200` o una URL `*.app.github.dev` de Codespaces) llame a la API. Los orígenes están en `app.cors.origenes`. |
| `excepcion/ManejadorErrores.java` | Convierte los errores en JSON `{ "mensaje": "..." }`. |
| `application.properties` | Puerto y base de datos desde variables de entorno (`PORT`, `DB_URL`, `DB_USER`, `DB_PASSWORD`), `ddl-auto=update`, usuario admin y orígenes CORS. |
| `config/SpaConfig.java` | Entrega las pantallas de Angular y responde `index.html` en sus rutas (`/inventario`, `/reportes`...) para que no den 404 al recargar. |

## Endpoints

| Método | Ruta | Resultado |
|---|---|---|
| POST | `/api/auth/login` | 200 con el usuario, o 401 |
| GET | `/api/panel` | Datos del panel |
| GET | `/api/productos?busqueda=&categoriaId=&estado=` | Lista de piezas (200) |
| GET | `/api/productos/{codigo}` | Pieza (200) o 404 |
| POST | `/api/productos` | 201 Created (409 si el código ya existe) |
| PUT | `/api/productos/{codigo}` | 200 OK o 404 |
| DELETE | `/api/productos/{codigo}` | 204 No Content o 404 |
| GET / POST | `/api/productos/{codigo}/movimientos` | Historial / registrar entrada o salida (201) |
| GET | `/api/productos/alertas`, `/api/productos/resumen` | Alertas e indicadores |
| GET | `/api/movimientos?desde=&hasta=&categoriaId=` | Entradas y salidas del periodo |
| GET | `/api/categorias`, `/api/materiales` | Listas de apoyo |
| GET / POST | `/api/proveedores` | Lista / registrar (201) |
| GET / PUT / DELETE | `/api/proveedores/{id}` | Ficha, edición, baja (204) o 404 |
| GET | `/api/reportes/movimientos/excel`, `/api/reportes/inventario/excel` | Descarga de Excel |

## Pruebas con Postman o Thunder Client

Importa `postman/OneJoyeria_Java_API.postman_collection.json` (Thunder Client también acepta colecciones de Postman: *Collections > menú > Import*). La variable `baseUrl` ya apunta a `http://localhost:8089`. Con **Run collection** deben pasar 38 peticiones con 87 verificaciones; se puede repetir sin dañar los datos.

## En GitHub Codespaces

1. Dentro de `backend`: `chmod +x mvnw` (solo la primera vez) y `./mvnw spring-boot:run`.
2. En otra terminal, dentro de `frontend`: `npm install` y `npm start`. `ng serve` reenvía `/api` al backend.
3. En la pestaña **Puertos**, abre el puerto **4200** en el navegador. Para probar la API con Postman, usa la URL del puerto **8089**.
