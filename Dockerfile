# === STAGE 1: BUILD (Compilación del JAR) ===
FROM maven:3.9.5-eclipse-temurin-21 AS builder

# Establecemos el directorio de trabajo dentro del contenedor
WORKDIR /app

# Argumento para el nombre del servicio (ruta de la subcarpeta)
ARG SERVICE_NAME

# Copiamos SOLO la subcarpeta del microservicio que se está construyendo
# y la renombramos a 'module' dentro del contenedor para simplificar.
COPY ${SERVICE_NAME} /app/module

# Comando para entrar a la carpeta del módulo y construir el JAR.
# Esto resuelve el error de "MissingProjectException"
RUN cd module && mvn clean package -DskipTests

# === STAGE 2: RUN (Ejecución del JAR) ===
FROM eclipse-temurin:21-jre-jammy

WORKDIR /app

# Copia el JAR generado desde el Stage 1, que ahora está en /app/module/target/*.jar
# Usamos 'module' porque así se llama la carpeta donde construimos en el Stage 1.
COPY --from=builder /app/module/target/*.jar app.jar

# Define el punto de entrada para ejecutar la aplicación
ENTRYPOINT ["java", "-jar", "app.jar"]