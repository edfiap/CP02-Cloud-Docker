# ─── STAGE 1: build ───────────────────────────────────────────────────────────
FROM python:3.12-slim AS build

WORKDIR /app

# Ferramentas de build necessárias para compilar dependências C
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    gcc \
    && rm -rf /var/lib/apt/lists/*

# Cria virtualenv isolado para as dependências
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Copia requirements primeiro para aproveitar o cache de camadas
COPY app/requirements.txt ./

RUN python -m pip install --upgrade pip && \
    python -m pip install --no-cache-dir -r requirements.txt

COPY app/ ./

# ─── STAGE 2: runtime (imagem final enxuta) ───────────────────────────────────
FROM python:3.12-slim AS runtime

WORKDIR /app

# Copia apenas o virtualenv pronto do stage de build
COPY --from=build /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Copia o código da aplicação
COPY --from=build /app/ ./

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

EXPOSE 5000

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:5000/health')"

CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "2", "app:app"]
