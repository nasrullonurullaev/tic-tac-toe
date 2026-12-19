FROM python:3.12-slim
ENV PYTHONUNBUFFERED=1
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt && \
    useradd -m appuser
COPY app app
EXPOSE 8000
# Версию передаёт CI: --build-arg APP_VERSION=<git sha>
ARG APP_VERSION=dev
ENV APP_VERSION=$APP_VERSION
USER appuser
ENTRYPOINT ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]