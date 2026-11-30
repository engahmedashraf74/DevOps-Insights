
# Stage 1: Build
FROM golang:1.27.1 AS builder

WORKDIR /src

COPY go.mod go.sum ./

RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux go build \
    -trimpath \
    -ldflags="-s -w" \
    -o /out/checkoutservice .


# Stage 2: Runtime
FROM gcr.io/distroless/static-debian12:nonroot AS runtime

WORKDIR /

COPY --from=builder --chown=1000:1000 /out/checkoutservice ./checkoutservice

ENV PORT=5050

USER 1000:1000

EXPOSE 5050

ENTRYPOINT ["/checkoutservice"]
