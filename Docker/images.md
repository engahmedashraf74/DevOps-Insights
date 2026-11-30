# Docker Images – Online Boutique

## Application Images

| Service | Image | Tag | Port |
|---|---|---|---:|
| Ad Service | online-boutique-adservice | latest | 9555 |
| Cart Service | online-boutique-cartservice | latest | 7070 |
| Checkout Service | online-boutique-checkoutservice | latest | 5050 |
| Currency Service | online-boutique-currencyservice | latest | 7000 |
| Email Service | online-boutique-emailservice | latest | 8080 |
| Frontend | online-boutique-frontend | latest | 8080 |
| Load Generator | online-boutique-loadgenerator | latest | - |
| Payment Service | online-boutique-paymentservice | latest | 50051 |
| Product Catalog | online-boutique-productcatalogservice | latest | 3550 |
| Recommendation Service | online-boutique-recommendationservice | latest | 8080 |
| Shipping Service | online-boutique-shippingservice | latest | 50051 |

## Supporting Images

| Service | Image | Tag |
|---|---|---|
| Redis | redis | 7-alpine |

## Registry Status

- Application images are built locally.
- Docker Hub publishing is pending.
- Image repository links will be added after publishing.

## Docker Hub Profile

https://hub.docker.com/u/muhammedhassan21

## Notes

- Load Generator is available through the optional `loadtest` Docker Compose profile.
- Shopping Assistant Service is not currently included in Docker Compose.
- Image tags and registry links will be updated after publishing to Docker Hub.
