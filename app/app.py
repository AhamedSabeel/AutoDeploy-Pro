import os
import logging
from flask import Flask, jsonify
from dotenv import load_dotenv
from prometheus_client import Counter, Gauge, generate_latest, CONTENT_TYPE_LATEST

load_dotenv()

app = Flask(__name__)

REQUEST_COUNT = Counter(
    "autodeploy_http_requests_total",
    "Total HTTP requests"
)


HEALTH_STATUS = Gauge(
    "autodeploy_health_status",
    "Application health status"
)

@app.before_request
def count_request():
    REQUEST_COUNT.inc()

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s"
)

APP_NAME = os.getenv("APP_NAME", "AutoDeploy Pro")
APP_VERSION = os.getenv("APP_VERSION", "1.0.0")


@app.route("/")
def home():
    app.logger.info("Main endpoint accessed")
    return jsonify({
        "application": APP_NAME,
        "version": APP_VERSION,
        "status": "Running"
    })



@app.route("/health")
def health():
    app.logger.info("Health check requested")

    HEALTH_STATUS.set(1)

    return jsonify({
        "status": "healthy",
        "application": APP_NAME,
        "version": APP_VERSION
    }), 200



@app.route("/version")
def version():
    app.logger.info("Version endpoint accessed")
    return jsonify({
        "application": APP_NAME,
        "version": APP_VERSION
    })



@app.route("/metrics")
def metrics():
    return generate_latest(), 200, {
        "Content-Type": CONTENT_TYPE_LATEST
    }


@app.errorhandler(404)
def not_found(error):
    app.logger.warning("404 - Endpoint not found")
    return jsonify({
        "error": "Endpoint not found"
    }), 404


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
