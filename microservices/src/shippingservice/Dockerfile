
FROM golang:1.27.1 AS builder

WORKDIR /src

COPY go.mod go.sum ./

RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux go build \
    -trimpath \
    -ldflags="-s -w" \
    -o /out/shippingservice .

FROM gcr.io/distroless/static-debian12:nonroot AS runtime

WORKDIR /app

COPY --from=builder --chown=1000:1000 /out/shippingservice ./shippingservice

ENV PORT=50051
ENV DISABLE_PROFILER=1

USER 1000:1000

EXPOSE 50051

ENTRYPOINT ["/app/shippingservice"]
