import os
import redis
from flask import Flask, jsonify

app = Flask(__name__)

redis_host = os.getenv("REDIS_HOST", "redis")
redis_port = int(os.getenv("REDIS_PORT", 6379))
r = redis.Redis(host=redis_host, port=redis_port, decode_responses=True)


@app.route("/")
def index():
    count = r.incr("visitas")
    return jsonify({"mensagem": "CP02 - FIAP Cloud & Docker", "visitas": count})


@app.route("/health")
def health():
    try:
        r.ping()
        return jsonify({"status": "ok", "redis": "conectado"}), 200
    except Exception as e:
        return jsonify({"status": "erro", "detalhe": str(e)}), 503


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
