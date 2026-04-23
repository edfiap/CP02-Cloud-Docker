# CP02 – Cloud & Docker | FIAP

Aplicação Python containerizada com Flask e Redis, utilizando Docker Compose para orquestração de serviços, multi-stage build para otimização da imagem e Docker Hub como registry de distribuição.

---

## Estrutura do Projeto

```
CP02/
├── app/
│   ├── app.py               # Aplicação Flask com endpoints REST e integração Redis
│   └── requirements.txt     # Dependências Python (Flask, Redis, Gunicorn)
├── compose.yaml             # Orquestração da stack com redes, volumes e limites de recursos
├── Dockerfile               # Multi-stage build (build + runtime)
├── .dockerignore            # Exclusão de arquivos desnecessários no contexto de build
└── README.md
```

---

## LAB 1 – Orquestração com Docker Compose

### Arquitetura da Stack

| Serviço    | Imagem              | Porta  | Função                        |
|------------|---------------------|--------|-------------------------------|
| `cp02-app` | cp02-app:latest     | 5000   | API Flask + Gunicorn          |
| `cp02-redis` | redis:7.2-alpine  | 6379   | Cache e persistência de dados |

### Configurações Aplicadas

| Parâmetro           | Valor          | Descrição                                          |
|---------------------|----------------|----------------------------------------------------|
| `cpus`              | 0.5            | Limite de CPU por serviço                          |
| `memory`            | 512M           | Limite de memória por serviço                      |
| `restart`           | unless-stopped | Reinício automático exceto quando parado manualmente|
| `stop_grace_period` | 20s            | Tempo de espera para encerramento gracioso         |
| `networks`          | cp02-network   | Rede bridge isolada para comunicação entre serviços|
| `volumes`           | redis-data     | Volume nomeado para persistência dos dados Redis   |

### Execução

```bash
# Inicializar a stack completa com build da imagem
docker compose up -d --build

# Verificar status e saúde dos containers
docker compose ps

# Monitorar consumo de recursos (CPU e memória)
docker stats --no-stream

# Inspecionar logs da aplicação
docker compose logs app

# Encerrar a stack
docker compose down

# Encerrar e remover volumes
docker compose down -v
```

### Endpoints da Aplicação

| Método | Rota      | Descrição                                          |
|--------|-----------|----------------------------------------------------|
| GET    | `/`       | Retorna mensagem e contador de visitas via Redis   |
| GET    | `/health` | Verifica disponibilidade da aplicação e conexão Redis |

---

## LAB 2 – Dockerfile com Multi-stage Build e Registry

### Estratégia de Build

O `Dockerfile` adota a abordagem de **multi-stage build** dividida em dois estágios:

- **Stage `build`:** instala ferramentas de compilação (`gcc`, `build-essential`), cria um ambiente virtual Python (`venv`) e instala as dependências de forma isolada
- **Stage `runtime`:** parte de uma imagem limpa `python:3.12-slim`, copia apenas o `venv` compilado e o código-fonte, descartando todas as ferramentas de build

Essa abordagem resulta em uma imagem final enxuta de **~47 MB**, sem ferramentas desnecessárias em produção, reduzindo a superfície de ataque e o tempo de pull.

### Build e Publicação

```bash
# Build da imagem com multi-stage
docker build -t rm565486/cp02-app:latest .

# Autenticação no Docker Hub via Personal Access Token (PAT)
docker login -u rm565486

# Aplicar tag de versão semântica
docker tag rm565486/cp02-app:latest rm565486/cp02-app:v1.0

# Push das tags para o registry
docker push rm565486/cp02-app:latest
docker push rm565486/cp02-app:v1.0
```

### Imagem Publicada

| Registry   | Repositório              | Tags            |
|------------|--------------------------|-----------------|
| Docker Hub | rm565486/cp02-app        | `latest`, `v1.0`|

```bash
# Pull da imagem publicada
docker pull rm565486/cp02-app:latest
```

---

## Tecnologias Utilizadas

| Tecnologia     | Versão       | Função                        |
|----------------|--------------|-------------------------------|
| Python         | 3.12-slim    | Runtime da aplicação          |
| Flask          | 3.1.0        | Framework web                 |
| Gunicorn       | 23.0.0       | Servidor WSGI de produção     |
| Redis          | 7.2-alpine   | Cache e armazenamento em memória|
| Docker Compose | v2           | Orquestração local de containers|
