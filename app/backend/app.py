import os
from flask import Flask, jsonify

app = Flask(__name__)

@app.route("/health")
def health():
    return jsonify({"status": "healthy"}), 200

@app.route("/")
def index():
    app_env = os.getenv("APP_ENV", "not-set")
    has_secret = bool(os.getenv("APP_SECRET"))
    return jsonify({
        "service": "PulseTrack API",
        "environment": app_env,
        "secret_loaded": has_secret
    }), 200

@app.route("/simulate-error")
def simulate_error():
    return jsonify({"error": "Simulated 500 Internal Server Error"}), 500

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)