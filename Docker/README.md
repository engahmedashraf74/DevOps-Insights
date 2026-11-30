# Docker Documentation – Online Boutique

## 1. Overview

This directory documents the Docker implementation of the Online Boutique microservices application.

The project uses Docker and Docker Compose to containerize application services, manage service communication, and simplify local deployment.

## 2. Docker Architecture

```mermaid
flowchart TB
    User([User]) --> Frontend

    subgraph Docker["Docker Compose Environment"]
        Frontend["Frontend :8080"]

        subgraph Services["Microservices"]
            Ad["Ad Service :9555"]
            Cart["Cart Service :7070"]
            Checkout["Checkout Service :5050"]
            Currency["Currency Service :7000"]
            Email["Email Service :8080"]
            Payment["Payment Service :50051"]
            Catalog["Product Catalog :3550"]
            Recommendation["Recommendation Service :8080"]
            Shipping["Shipping Service :50051"]
        end

        Redis[("Redis :6379")]
        LoadGen["Load Generator"]
    end

    Frontend --> Ad
    Frontend --> Cart
    Frontend --> Checkout
    Frontend --> Currency
    Frontend --> Catalog
    Frontend --> Recommendation
    Frontend --> Shipping

    Cart --> Redis
    Checkout --> Cart
    Checkout --> Currency
    Checkout --> Payment
    Checkout --> Shipping
    Checkout --> Email
    Checkout --> Catalog
    Recommendation --> Catalog

    LoadGen -.-> Frontend
```

## 3. Docker Images

For the complete list of Docker images, tags, ports, and registry information, see:

[Docker Images Documentation](images.md)

## 4. Docker Implementation

The project includes:

- Individual Dockerfiles for the microservices.
- Multi-stage Docker builds where applicable.
- Lightweight base images.
- Non-root container execution where configured.
- Docker Compose for multi-container orchestration.
- A dedicated Docker network for service communication.
- Redis health checks.
- A separate Load Generator profile for performance testing.

## 5. Running the Application

Build and start the application:

```bash
docker compose up -d --build
```

Check running containers:

```bash
docker compose ps
```

View logs:

```bash
docker compose logs -f
```

Stop the application:

```bash
docker compose down
```

Run the Load Generator:

```bash
docker compose --profile loadtest up -d
```

## 6. Application Access

Frontend:

```text
http://localhost:8080
```

## 7. Docker Hub

Docker images will be published to Docker Hub.

**Docker Hub Profile:**

https://hub.docker.com/u/muhammedhassan21

Image repository links and tags will be added after publishing.

## 8. Notes

- Shopping Assistant Service is not currently included in Docker Compose because its Google Cloud dependencies require further migration.
- Load Generator runs under the optional `loadtest` profile.
- The application services communicate through the internal Docker Compose network.

## 9. Project Repository

GitHub:

https://github.com/engahmedashraf74/DevOps-Insights
