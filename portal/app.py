import os
import requests
from flask import Flask, render_template, request, flash

app = Flask(__name__)
app.secret_key = os.environ.get("FLASK_SECRET_KEY", "super-secret-key")

LITELLM_MASTER_KEY = os.environ.get("LITELLM_MASTER_KEY", "sk-1234")
LITELLM_API_BASE = os.environ.get("LITELLM_API_BASE", "http://litellm:4000")

@app.route('/', methods=['GET', 'POST'])
def index():
    new_key = None
    error = None
    
    if request.method == 'POST':
        email = request.form.get('email')
        
        if not email:
            error = "Vui lòng nhập Email"
        else:
            try:
                # Call LiteLLM API to generate key
                headers = {
                    "Authorization": f"Bearer {LITELLM_MASTER_KEY}",
                    "Content-Type": "application/json"
                }
                
                # Default Free Tier Config
                payload = {
                    "user_id": email,
                    "max_budget": 1.0, # Free $1
                    "duration": "30d",
                    "models": ["gpt-4o-mini", "gemini-2.5-flash"], # Only cheap models
                    "metadata": {
                        "plan": "free_tier",
                        "source": "self_registration"
                    }
                }
                
                response = requests.post(f"{LITELLM_API_BASE}/key/generate", json=payload, headers=headers)
                
                if response.status_code == 200:
                    data = response.json()
                    new_key = data.get('key')
                else:
                    error = f"Lỗi hệ thống: {response.text}"
                    
            except Exception as e:
                error = f"Không thể kết nối đến máy chủ AI: {str(e)}"

    return render_template('index.html', new_key=new_key, error=error)

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
