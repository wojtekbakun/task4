# ---- Build Stage ----
# Use Maven base image from the Docker Hub
FROM maven:3.8.3-openjdk-11-slim AS build

# Set the current working directory inside the image
WORKDIR /app

# Copy the source code to the container
COPY src /app/src
COPY pom.xml /app

# Maven Central rate-limits shared CI runners (HTTP 429), so dependencies
# are downloaded from Google's official Maven Central mirror
COPY maven-settings.xml /app

# Package the application
RUN mvn -B -s maven-settings.xml clean install -DskipTests

# ---- Deploy Stage ----
# openjdk:11-jdk-slim was removed from Docker Hub, so we use the Eclipse Temurin JRE
FROM eclipse-temurin:11-jre

# Run the application as an unprivileged user instead of root
RUN groupadd --system app && useradd --system --gid app --no-create-home app

# Copy the built JAR from the build stage
COPY --from=build /app/target/thymeleaf-0.0.1-SNAPSHOT.jar /app.jar

USER app
EXPOSE 8080

# Run the application
ENTRYPOINT ["java", "-jar", "/app.jar"]