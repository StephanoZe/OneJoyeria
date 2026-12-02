/**
 * Dirección de la API del backend Spring Boot.
 *
 * Es una ruta relativa: las pantallas y la API salen del mismo servidor.
 * - Publicado (Render) o con el JAR: Spring Boot entrega Angular y responde en /api.
 * - Con "npm start": ng serve reenvía /api al backend en http://localhost:8089
 *   (ver proxy.conf.json), así que no hace falta cambiar nada.
 */
export const environment = {
  apiUrl: '/api',
};
