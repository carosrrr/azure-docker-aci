"""
Simple Flask API for demonstrating Docker + Azure Container Instances.
The focus of this project is the container and infrastructure, not the app.
"""

import os
import time
import socket
from datetime import datetime, timezone
from flask import Flask, jsonify

app = Flask(__name__)
START_TIME = time.time()


@app.route("/")
def home():
    return jsonify({
        "message": "Azure Docker ACI Demo",
        "version": os.getenv("APP_VERSION", "1.0.0"),
        "docs": {
            "health": "/health",
            "info": "/info"
        }
    })


@app.route("/health")
def health():
    """Health check endpoint used by ACI liveness probe."""
    return jsonify({
        "status": "healthy",
        "timestamp": datetime.now(timezone.utc).isoformat()
    })


@app.route("/info")
def info():
    """Returns container metadata for debugging and demo purposes."""
    uptime_seconds = int(time.time() - START_TIME)
    hours = uptime_seconds // 3600
    minutes = (uptime_seconds % 3600) // 60
    seconds = uptime_seconds % 60

    return jsonify({
        "hostname": socket.gethostname(),
        "environment": os.getenv("ENVIRONMENT", "unknown"),
        "version": os.getenv("APP_VERSION", "1.0.0"),
        "python_version": os.sys.version,
        "uptime": f"{hours}h {minutes}m {seconds}s",
        "uptime_seconds": uptime_seconds
    })


if __name__ == "__main__":
    port = int(os.getenv("PORT", "8080"))
    app.run(host="0.0.0.0", port=port)
