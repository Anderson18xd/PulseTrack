import os
import uuid
from datetime import datetime, timezone
import boto3
from flask import Flask, jsonify, request
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

dynamodb = boto3.resource("dynamodb", region_name=os.getenv("AWS_REGION", "us-east-1"))
s3 = boto3.client("s3", region_name=os.getenv("AWS_REGION", "us-east-1"))

TABLE_NAME = os.getenv("DYNAMODB_TABLE", "")
UPLOAD_BUCKET = os.getenv("UPLOAD_BUCKET", "")

@app.route("/health")
def health():
    return jsonify({"status": "healthy"}), 200

@app.route("/")
def index():
    return jsonify({
        "service": "PulseTrack API",
        "environment": os.getenv("APP_ENV", "not-set"),
        "secret_loaded": bool(os.getenv("APP_SECRET")),
        "version": "v2.0.0"
    }), 200

@app.route("/events", methods=["POST"])
def create_event():
    data = request.get_json(silent=True) or {}
    item = {
        "PK": f"EVENT#{uuid.uuid4().hex[:8]}",
        "SK": datetime.now(timezone.utc).isoformat(),
        "message": data.get("message", "ping"),
        "status": "PENDING"
    }
    dynamodb.Table(TABLE_NAME).put_item(Item=item)
    return jsonify(item), 201

@app.route("/events", methods=["GET"])
def list_events():
    resp = dynamodb.Table(TABLE_NAME).scan(Limit=20)
    return jsonify(resp.get("Items", [])), 200

@app.route("/upload", methods=["POST"])
def upload_file():
    key = f"uploads/{uuid.uuid4().hex[:8]}.txt"
    content = (request.get_json(silent=True) or {}).get("content", "archivo de prueba")
    s3.put_object(Bucket=UPLOAD_BUCKET, Key=key, Body=content.encode("utf-8"))
    return jsonify({"uploaded": key}), 201

@app.route("/simulate-error")
def simulate_error():
    return jsonify({"error": "Simulated 500 Internal Server Error"}), 500

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)