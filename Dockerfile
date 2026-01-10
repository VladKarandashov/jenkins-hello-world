FROM maven:3.9.9-eclipse-temurin-21-alpine AS builder
WORKDIR /builder
COPY pom.xml .
COPY src ./src
RUN mvn clean install

FROM bellsoft/liberica-runtime-container:jre-21-slim-musl
WORKDIR /app
COPY --from=builder /builder/target/jenkins-hello-world-1.0.0.jar app.jar
ENTRYPOINT ["java", "-jar", "app.jar"]