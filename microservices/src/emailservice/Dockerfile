
# Stage 1: Build
FROM python:3.12-slim AS builder

WORKDIR /app

ENV VIRTUAL_ENV=/opt/venv
ENV PATH="/opt/venv/bin:$PATH"

RUN python -m venv $VIRTUAL_ENV

COPY requirements.txt ./

RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir -r requirements.txt


# Stage 2: Runtime
FROM python:3.12-slim AS runtime

WORKDIR /app

ENV VIRTUAL_ENV=/opt/venv
ENV PATH="/opt/venv/bin:$PATH"
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PORT=8080
ENV DISABLE_PROFILER=1

COPY --from=builder /opt/venv /opt/venv

COPY --chown=1000:1000 email_server.py demo_pb2.py demo_pb2_grpc.py logger.py ./
COPY --chown=1000:1000 templates/ ./templates/

USER 1000:1000

EXPOSE 8080

ENTRYPOINT ["python", "email_server.py"]
