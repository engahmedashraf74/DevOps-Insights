# Stage 1: Build
FROM eclipse-temurin:21-jdk-jammy AS builder

WORKDIR /workspace

COPY gradlew .
COPY gradle ./gradle
COPY settings.gradle build.gradle ./
COPY src ./src

RUN chmod +x ./gradlew

RUN ./gradlew --no-daemon clean installDist

# Stage 2: Runtime
FROM eclipse-temurin:21-jre-jammy AS runtime

WORKDIR /app

COPY --from=builder --chown=1000:1000 /workspace/build/install/hipstershop/ ./

ENV PORT=9555

USER 1000:1000

EXPOSE 9555

CMD ["java", "-cp", "lib/*", "hipstershop.AdService"]