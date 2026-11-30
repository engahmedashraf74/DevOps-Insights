
# Stage 1: Runtime
FROM python:3.12-slim

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PIP_NO_CACHE_DIR=1

COPY requirements.txt ./

RUN pip install --no-cache-dir -r requirements.txt

COPY --chown=1000:1000 locustfile.py ./

USER 1000:1000

CMD ["sh", "-c", "locust -f locustfile.py --host=http://${FRONTEND_ADDR} --headless -u ${USERS} -r ${RATE}"]
