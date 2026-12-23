# Project 01 — Containerized Spring Boot Microservices Foundation

Four Spring Boot microservices (catalog, inventory, order, gateway) communicating over HTTP, backed by PostgreSQL, containerized with multi-stage non-root Dockerfiles, orchestrated by Docker Compose, with correlation IDs, validation, exception handling, unit tests, and Testcontainers integration tests.

## Services

| Service | Port | DB | Responsibility |
|---|---|---|---|
| gateway | 8080 | — | Single entry point; routes /api/products, /api/orders, /api/inventory |
| catalog | 8081 | catalog | Products (SKU, name, description, price) |
| inventory | 8083 | inventory | Stock per SKU |
| order | 8082 | orderdb | Orders with items; calls inventory over HTTP to reserve stock |

## Architecture
client → gateway:8080
├── /api/products → catalog:8081 → postgres/catalog
├── /api/orders → order:8082 → postgres/orderdb
│ └── HTTP → inventory:8083 → postgres/inventory
└── /api/inventory → inventory:8083


Each service owns its database (database-per-service). Order calls inventory synchronously; event-driven replacement is Project 07.

## Prerequisites

- WSL 2 (Ubuntu) with JDK 17, Maven 3.9.x
- Docker Desktop with WSL integration
- Spring Boot 4.2.0, Spring Cloud 2026.0.1 (gateway)

## Setup

cd 01-spring-microservices
docker compose up -d --build

Wait until docker compose ps shows all five containers Up (ms-test-postgres healthy).

Execution
Run with Docker Compose (default):
docker compose up -d

Local (without Docker for the apps; only Postgres in Docker):
docker compose up -d postgres
cd catalog && mvn spring-boot:run -Dspring-boot.run.profiles=local

Validation
./smoke-test.sh

Or manually:

curl http://localhost:8080/actuator/health
curl -X POST http://localhost:8080/api/products -H "Content-Type: application/json" \
  -d '{"sku":"SKU-1","name":"Widget","description":"d","price":1.50}'
curl -X POST http://localhost:8080/api/inventory -H "Content-Type: application/json" \
  -d '{"sku":"SKU-1","quantity":5}'
curl -X POST http://localhost:8080/api/orders -H "Content-Type: application/json" \
  -d '{"customerId":"c1","items":[{"sku":"SKU-1","quantity":2}]}'
curl http://localhost:8080/api/inventory/SKU-1   # quantity should be 3

Tests: mvn test (unit + Testcontainers integration, 12 tests).

Cleanup
docker compose down -v        # stop containers + delete the postgres volume
docker images | grep ms-test- | awk '{print $3}' | xargs -r docker rmi

Design decisions
- Database-per-service: each service owns its schema; no cross-service DB access.
- No shared code module: each service is independently buildable; the correlation ID filter is duplicated by design (documented trade-off for independence).
- Parent POM only for versions: microservices-parent manages versions/plugins; no code is shared.
- Correlation ID: gateway generates/preserves X-Correlation-ID, propagates via headers; each service stores it in MDC for log correlation.
- Multi-stage Dockerfile: builder stage (Maven+JDK) → runtime stage (JRE Alpine, non-root app user, uid 100). Cache-friendly: dependency:go-offline layer cached unless pom.xml changes.
- Compose overrides via profiles: service URLs in application-docker.properties, no env overrides needed.