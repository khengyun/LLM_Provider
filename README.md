# AI Provider Gateway

This project provides a unified API gateway for various LLM providers (Ollama, Gemini, OpenAI) using LiteLLM, designed for use with VS Code Copilot and other developer tools.

## 🏗 High-Level Architecture

```mermaid
graph TD
    Client[VS Code / Clients] -->|API Request| Proxy[LiteLLM Proxy :4000]
    Portal[Customer Portal :3001] -->|Admin API| Proxy
    
    subgraph Infrastructure
        Proxy -->|Logs/Config| DB[(PostgreSQL)]
        Proxy -->|Local Inference| Ollama[Ollama :11434]
        Proxy -->|Cloud Inference| External[OpenAI / Gemini / Anthropic]
    end
    
    subgraph Monitoring
        Prometheus[Prometheus :9090] -->|Scrape Metrics| Proxy
        Grafana[Grafana :3000] -->|Query Data| Prometheus
        PostgresExp[Postgres Exporter] -->|Scrape DB| DB
        Prometheus -->|Scrape| PostgresExp
        cAdvisor[cAdvisor] -->|Monitor Containers| Docker[Docker Engine]
        Prometheus -->|Scrape| cAdvisor
    end
```

## Project Structure

```text
.
├── config/                 # Configuration files
│   ├── litellm/           # LiteLLM specific config
│   ├── prometheus/        # Monitoring config
│   └── grafana/           # Grafana provisioning (datasources, dashboards)
├── docs/                   # Documentation and guides
├── scripts/                # Helper scripts and tests
├── services/               # System services (systemd, etc.)
├── tasks/                  # Taskfile definitions
├── portal/                 # Customer Portal source code
├── docker-compose.yml      # Service orchestration
└── Taskfile.yml           # Task runner configuration
```

## Getting Started

### Prerequisites

- Docker & Docker Compose
- [Task](https://taskfile.dev/) (optional, but recommended)

### Setup

1. Copy the example environment file:

   ```bash
   cp .env.example .env
   ```

2. Edit `.env` and add your API keys (OpenAI, Gemini, etc.) and change the default passwords.

### Usage

We use `Taskfile` to manage common operations.

- **Start Services**:

  ```bash
  task up
  ```

- **Stop Services**:

  ```bash
  task down
  ```

- **Restart LiteLLM** (after config changes):

  ```bash
  task restart
  ```

- **View Logs**:

  ```bash
  task logs
  ```

- **Run Tests**:

  ```bash
  task test
  ```

## Customer Portal

A self-registration portal is available at `http://localhost:3001`.
Users can enter their email to receive a free tier API key.

- **Source Code**: `portal/`
- **Configuration**: `portal/app.py` (Edit `payload` to change free tier limits)

## Configuration

- **LiteLLM**: Edit `config/litellm/config.yaml` to add or modify models.
- **Prometheus**: Edit `config/prometheus/prometheus.yml` for monitoring settings.
- **Grafana**: Access at `http://localhost:3000` (User: `admin`, Password: `admin`). Dashboards can be provisioned in `config/grafana/provisioning/dashboards`.

## Documentation

- [VS Code Configuration](docs/README_VSCODE.md)
- [User Guide](docs/USER_GUIDE.md)
- [Admin UI Guide](docs/ADMIN_UI_GUIDE.md)
