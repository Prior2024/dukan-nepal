# backend/Dockerfile
FROM python:3.11-slim

WORKDIR /app

# Copy from backend/ folder (since context = project root)
COPY backend/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy backend/app → into container's /app
COPY backend/app ./app

# Copy .env from project root
COPY .env .

ENV PYTHONUNBUFFERED=1

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]