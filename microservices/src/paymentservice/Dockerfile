# Stage 1: Runtime
FROM node:22-bookworm-slim

WORKDIR /app

ENV NODE_ENV=production
ENV PORT=50051
ENV PYTHONDONTWRITEBYTECODE=1

COPY package.json package-lock.json ./

RUN npm ci --omit=dev \
    && npm cache clean --force

COPY --chown=1000:1000 index.js server.js charge.js logger.js ./
COPY --chown=1000:1000 proto/ ./proto/

USER 1000:1000

EXPOSE 50051

CMD ["node", "index.js"]