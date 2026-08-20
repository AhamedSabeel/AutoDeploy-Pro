import os
import logging
from flask import Flask, jsonify
from dotenv import load_dotenv

load_dotenv()

app = Flask(__name__)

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


@app.errorhandler(404)
def not_found(error):
    app.logger.warning("404 - Endpoint not found")
    return jsonify({
        "error": "Endpoint not found"
    }), 404


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
