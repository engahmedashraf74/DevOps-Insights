
# Stage 1: Build
FROM golang:1.27.1 AS builder

WORKDIR /src

COPY go.mod go.sum ./

RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux go build \
    -trimpath \
    -ldflags="-s -w" \
    -o /out/frontend .


# Stage 2: Runtime
FROM gcr.io/distroless/static-debian12:nonroot AS runtime

WORKDIR /app

COPY --from=builder --chown=1000:1000 /out/frontend ./frontend
COPY --chown=1000:1000 templates/ ./templates/
COPY --chown=1000:1000 static/ ./static/

ENV PORT=8080
ENV ENABLE_TRACING=0

USER 1000:1000

EXPOSE 8080

ENTRYPOINT ["/app/frontend"]
