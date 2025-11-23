# 🚀 LiteLLM User Guide for GitHub Copilot

## ✅ Current Status

### Operational:
- ✅ LiteLLM Proxy running at `http://localhost:4000`
- ✅ OpenAI models (gpt-4.1, gpt-5, o1, o3...) - Using your API key
- ✅ VS Code settings configured correctly

### Needs Attention:
- ⚠️ Ollama models (tinyllama, gemma3) - Network configuration required
- ⚠️ Gemini models - Valid API key required

---

## 🎓 How It Works

### System Architecture:

```
GitHub Copilot in VS Code
        ↓
   HTTP Request to localhost:4000/v1/chat/completions
        ↓
   LiteLLM Proxy receives request
        ↓
   Router decides which model handles it:
        ├─→ gpt-4.1 → Calls OpenAI API with your key
        ├─→ gemini-2.5-flash → Calls Google AI API
        └─→ tinyllama → Calls local Ollama (if network fixed)
        ↓
   Returns response to VS Code
```

### Technical Details:

1. **VS Code Settings** (`settings.json`):

   ```json
   {
     "github.copilot.chat.byok.ollamaEndpoint": "http://localhost:4000",
     "github.copilot.chat.azureModels": {
       "gpt-4.1": {
         "name": "gpt-4.1",
         "url": "http://localhost:4000/v1",
         "toolCalling": true,
         "thinking": true,
         "maxInputTokens": 128000,
         "maxOutputTokens": 16384
       }
     }
   ```

   **Explanation:**
   - `url: "http://localhost:4000/v1"` - VS Code calls LiteLLM proxy
   - When you select "gpt-4.1" in Copilot Chat
   - VS Code sends request to: `http://localhost:4000/v1/chat/completions`
   - Header: `Authorization: Bearer <your_key_from_settings>`

2. **LiteLLM Proxy Config** (`config.yaml`):

   ```yaml
   model_list:
     - model_name: gpt-4.1
       litellm_params:
         model: openai/gpt-4.1
         api_key: os.environ/OPENAI_API_KEY
   ```
   
   **Explanation:**
   - When receiving request with model="gpt-4.1"
   - LiteLLM reads `OPENAI_API_KEY` from `.env` file
   - Forwards request to OpenAI API
   - Returns response to VS Code

---

## 📚 Using Specific Models

### 1️⃣ OpenAI Models (Operational ✅)

**Models Available:**
- `gpt-4.1`, `gpt-4.1-mini`, `gpt-4.1-nano`
- `gpt-5`, `gpt-5-mini`, `gpt-5-nano`, `gpt-5-pro`
- `gpt-4o`, `gpt-4o-mini`
- `o1`, `o1-mini`, `o1-pro`
- `o3`, `o3-mini`, `o3-pro`, `o4-mini`

**How to Use:**
1. Open Copilot Chat (`Ctrl+Alt+I`)
2. Click the model name at the top
3. Select `gpt-4.1` (or any other model)
4. Chat!

### 2️⃣ Google Gemini Models (Needs Key ⚠️)

**Models Available:**
- `gemini-2.5-flash-lite`
- `gemini-2.5-flash`
- `gemini-2.5-pro`

**Fix:**
1. Get API key: <https://makersuite.google.com/app/apikey>
2. Edit `.env` file:
   ```bash
   GEMINI_API_KEY=AIzaSy...
   ```
3. Restart LiteLLM:
   ```bash
   task restart
   ```

### 3️⃣ Ollama Models (Needs Network Fix ⚠️)

**Models Available:**
- `tinyllama`
- `gemma3-1b`
- `devstral`
- `gpt-oss-20b`
- `jan-nano`

**Fix:**
1. Ensure Ollama is running on host machine
2. Ensure Ollama is listening on `0.0.0.0:11434` (not just localhost)
   - Linux: Edit systemd service `Environment="OLLAMA_HOST=0.0.0.0"`
   - Mac/Windows: Check tray icon settings
3. Restart LiteLLM:
   ```bash
   task restart
   ```

---

## 🛠 Troubleshooting

### 1. "Connection Refused"
- Check if LiteLLM is running: `task logs`
- Check if port 4000 is free

### 2. "Invalid API Key"
- Check `.env` file
- Ensure you restarted LiteLLM after changing `.env`

### 3. "Model not found"
- Check `config/litellm/config.yaml` (or `models/*.yaml`)
- Ensure `model_name` matches what you selected in VS Code
