# AI Agent Instructions for AI_Provider

This repository hosts a **LiteLLM Proxy** configuration designed to unify access to various LLM providers (Ollama, Google Gemini, OpenAI) into a single OpenAI-compatible API endpoint. It is specifically tuned for use with VS Code Copilot and other developer tools.

## 🏗 Architecture & Core Components

- **LiteLLM Proxy (`litellm`)**: The main gateway running on port `4000`. It routes requests based on `config/litellm/config.yaml`.
- **Database (`db`)**: PostgreSQL instance for LiteLLM to persist model configurations and logs.
- **Monitoring (`prometheus`)**: Scrapes metrics from LiteLLM on port `9090`.
- **Visualization (`grafana`)**: Dashboards for monitoring system health and LLM usage on port `3000`.
- **Customer Portal (`portal`)**: Self-service API key registration portal on port `3001`.
- **Ollama Integration**: Connects to a local Ollama instance running on the **host machine** via `host.docker.internal:11434`.

## 🚀 Critical Workflows

### Service Management (Taskfile)
We use `Taskfile` to manage common operations.
- **Start Services**: `task up` (or `task docker:up`)
- **Stop Services**: `task down` (or `task docker:down`)
- **Restart LiteLLM**: `task restart` (or `task docker:restart`)
- **View Logs**: `task logs` (or `task docker:logs`)
- **Prune Resources**: `task prune` (or `task docker:prune`)

### Configuration
- **Main Config**: `config/litellm/config.yaml` (Includes other model files).
- **Model Definitions**:
  - `config/litellm/models/ollama.yaml`: Local Ollama models.
  - `config/litellm/models/gemini.yaml`: Google Gemini models.
  - `config/litellm/models/openai.yaml`: OpenAI models.
- **Environment Variables**: Secrets are loaded from `.env`. Use `.env.example` as a template.

### Testing & Verification
- **Run Test Suite**: `task test` (or `task test:models`)
  - Validates connectivity to all configured models.
- **Quick Curl Test**:
  ```bash
  curl -s http://localhost:4000/v1/chat/completions \
    -H "Authorization: Bearer ${LITELLM_MASTER_KEY:-sk-1234}" \
    -d '{"model": "tinyllama", "messages": [{"role": "user", "content": "hi"}]}'
  ```

## 💎 Project Conventions

- **API Key**: The default master key is defined in `.env` (default: `sk-1234`). Use `${LITELLM_MASTER_KEY}` in scripts.
- **Host Networking**: Always use `http://host.docker.internal:11434` to refer to the host's Ollama instance from within Docker containers.
- **Model Naming**: Keep `model_name` simple and lowercase (e.g., `tinyllama`, `gpt-4`) to make them easy to type in client tools.
- **Taskfile**: Always use `task` commands instead of raw `docker compose` commands when possible.

## 🤖 AI Agent & Tooling Guidelines

- **MCP Server Mandate**: You **MUST** use available MCP servers to solve problems efficiently.
  - **`mcp_deepwiki`**: Use for researching libraries, tools, and best practices (e.g., "How to configure Langfuse with LiteLLM?").
  - **`mcp_context7`**: Use for retrieving specific library documentation if DeepWiki is insufficient.
  - **`mcp_copilot_conta`**: Use for inspecting container states if `task logs` is not enough.
  - **`mcp_sequentialthi`**: Use for complex problem-solving that requires multi-step reasoning.
  - **`mcp_memory`**: Use to store and retrieve important project context or user preferences across sessions.
- **Research First**: Before applying changes involving libraries or frameworks, use the `deepwiki` MCP server to search and verify documentation/best practices.
- **Docker Command**: Always use `docker compose` (v2 syntax), never `docker-compose`.

## 📂 Key Files
- `Taskfile.yml`: Task runner configuration (Entry point for all operations).
- `docker-compose.yml`: Service orchestration.
- `config/litellm/config.yaml`: Central model registry and routing logic.
- `portal/app.py`: Customer portal logic.
- `docs/`: Documentation folder.
