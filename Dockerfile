FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

COPY app/ ./app/
COPY .env.example .env

EXPOSE 5000

ENV APP_NAME="AutoDeploy Pro"
ENV APP_VERSION="1.0.0"

CMD ["python", "app/app.py"]
