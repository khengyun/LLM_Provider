# 🛡️ Admin UI & Customer Portal Guide

This guide explains how to use the Admin UI for managing the LiteLLM Proxy and the Customer Portal for self-service API key generation.

## 🖥️ Admin UI (LiteLLM)

The Admin UI allows you to manage keys, view logs, and track spending.

- **URL**: `http://localhost:4000/ui`
- **Default Credentials**:
  - **Username**: `admin`
  - **Password**: `sk-1234` (or the value of `LITELLM_MASTER_KEY` in `.env`)

### Key Features

1. **Virtual Keys**:
   - Create new API keys with specific budgets and rate limits.
   - Revoke or expire existing keys.
   - View key usage statistics.

2. **Models**:
   - View all configured models.
   - Test model connectivity directly from the UI.

3. **Logging**:
   - View detailed request/response logs (if `detailed_debug` is enabled).
   - Track latency and errors.

---

## 🏪 Customer Portal

The Customer Portal is a custom-built web application that allows users to self-register and receive a free tier API key.

- **URL**: `http://localhost:3001`
- **Source Code**: `portal/`

### How It Works

1. **User Registration**:
   - User visits the portal and enters their email address.
   - The portal backend (`portal/app.py`) sends a request to the LiteLLM Admin API (`/key/generate`) using the Master Key.

2. **Key Generation**:
   - A new Virtual Key is created with the following default limits (configurable in `portal/app.py`):
     - **Budget**: $1.00 USD
     - **Duration**: 30 days
     - **Models**: `gpt-4o-mini`, `gemini-2.5-flash` (Cost-effective models)

3. **Display**:
   - The new API key is displayed to the user once.
   - Users can copy the key and use it immediately in their applications.

### Customization

To change the default limits for new users, edit `portal/app.py`:

```python
# portal/app.py

payload = {
    "user_id": email,
    "max_budget": 5.0, # Change budget here (e.g., $5.00)
    "duration": "30d", # Change duration here
    "models": ["gpt-4o", "gemini-pro"], # Add/remove allowed models
    "metadata": {
        "plan": "free_tier",
        "source": "self_registration"
    }
}
```

After making changes, rebuild the portal:

```bash
task down
task up --build
```

---

## 📊 Monitoring (Grafana)

- **URL**: `http://localhost:3000`
- **Credentials**: `admin` / `admin`

### Dashboards

1. **LiteLLM Prod v2**:
   - Real-time request traffic.
   - Latency metrics.
   - Error rates by model.
   - Spend tracking by key/team.

2. **Prometheus 2.0 Overview**:
   - System health of the monitoring stack itself.

3. **Docker / Postgres** (If imported):
   - Container resource usage (CPU/RAM).
   - Database performance metrics.
