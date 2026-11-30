
FROM golang:1.27.1 AS builder

WORKDIR /src

COPY go.mod go.sum ./

RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux go build \
    -trimpath \
    -ldflags="-s -w" \
    -o /out/productcatalogservice .

FROM gcr.io/distroless/static-debian12:nonroot AS runtime

WORKDIR /app

COPY --from=builder --chown=1000:1000 /out/productcatalogservice ./productcatalogservice

COPY --chown=1000:1000 products.json ./products.json

ENV PORT=3550
ENV DISABLE_PROFILER=1
ENV ENABLE_TRACING=0

USER 1000:1000

EXPOSE 3550

ENTRYPOINT ["/app/productcatalogservice"]
