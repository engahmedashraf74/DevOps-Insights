
FROM python:3.12-slim AS builder

WORKDIR /app

ENV VIRTUAL_ENV=/opt/venv
ENV PATH="/opt/venv/bin:$PATH"

RUN python -m venv $VIRTUAL_ENV

COPY requirements.txt ./

RUN pip install --no-cache-dir -r requirements.txt


FROM python:3.12-slim AS runtime

WORKDIR /app

ENV VIRTUAL_ENV=/opt/venv
ENV PATH="/opt/venv/bin:$PATH"
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

RUN groupadd --gid 1000 app \
    && useradd --uid 1000 --gid 1000 --no-create-home app

COPY --from=builder /opt/venv /opt/venv

COPY --chown=1000:1000 shoppingassistantservice.py ./

USER 1000:1000

EXPOSE 8080

ENTRYPOINT ["python", "shoppingassistantservice.py"]
