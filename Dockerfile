# ════════════════════════════════════════════════════════════════
#  One Joyería — imagen para publicar en Render
#  Construye Angular, lo mete dentro de Spring Boot y arranca el JAR.
#  No lleva contraseñas: Render las entrega como variables de entorno.
# ════════════════════════════════════════════════════════════════

# 1) Frontend: compilar Angular
FROM node:22-bookworm-slim AS frontend-build
WORKDIR /app
COPY frontend/package*.json ./
RUN npm ci
COPY frontend/ ./
RUN npx ng build --configuration production

# 2) Backend: copiar Angular a /static y generar el JAR
FROM maven:3.9-eclipse-temurin-21 AS backend-build
WORKDIR /app
COPY backend/ ./
COPY --from=frontend-build /app/dist/onejoyeria-frontend/browser/ src/main/resources/static/
RUN mvn -B -DskipTests clean package

# 3) Imagen final: sólo Java y el JAR
FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=backend-build /app/target/one-joyeria-1.0.0.jar app.jar
EXPOSE 8089
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=55.0", "-jar", "app.jar"]
