# Stage 1: build
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app

COPY pom.xml ./pom.xml
RUN mvn -q -N -f pom.xml install

COPY gateway/pom.xml ./gateway/pom.xml
WORKDIR /app/gateway
RUN mvn -q dependency:go-offline

COPY gateway/src ./src
RUN mvn -q -DskipTests package

# Stage 2: runtime
FROM eclipse-temurin:17-jre-alpine
RUN addgroup -S app && adduser -S app -G app
WORKDIR /app
COPY --from=build /app/gateway/target/gateway-0.0.1-SNAPSHOT.jar app.jar
USER app
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]