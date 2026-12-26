"""Small API used to demonstrate automated DevSecOps checks."""
from flask import Flask, jsonify, request
import os

app = Flask(__name__)
app.config["MAX_CONTENT_LENGTH"] = 1024 * 1024

@app.get("/health")
def health():
    return jsonify(status="ok", service="secure-demo-api")

@app.get("/api/v1/profile")
def profile():
    # Demo response only: no real user data or credentials are stored.
    return jsonify(user={"id": 101, "name": "Demo User", "role": "viewer"})

@app.post("/api/v1/echo")
def echo():
    payload = request.get_json(silent=True) or {}
    message = str(payload.get("message", ""))[:200]
    return jsonify(message=message, length=len(message))

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.getenv("PORT", "5000")))
