

# Stage 1: Build
FROM node:22-bookworm-slim AS builder

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    make \
    g++ \
    && rm -rf /var/lib/apt/lists/*

ENV PYTHON=/usr/bin/python3

COPY package.json package-lock.json ./

RUN npm ci --omit=dev

COPY server.js ./
COPY proto/ ./proto/
COPY data/ ./data/


# Stage 2: Runtime
FROM node:22-bookworm-slim AS runtime

WORKDIR /app

ENV NODE_ENV=production
ENV PORT=7000
ENV DISABLE_PROFILER=1

COPY --from=builder --chown=1000:1000 /app/node_modules/ ./node_modules/
COPY --from=builder --chown=1000:1000 /app/server.js ./
COPY --from=builder --chown=1000:1000 /app/proto/ ./proto/
COPY --from=builder --chown=1000:1000 /app/data/ ./data/

USER 1000:1000

EXPOSE 7000

CMD ["node", "server.js"]
