#!/bin/bash

# Script để test tất cả các Ollama models trong LiteLLM
# Sử dụng: ./test_all_models.sh

API_KEY="${LITELLM_MASTER_KEY:-sk-1234}"
BASE_URL="http://localhost:4000"

echo "================================"
echo "  LiteLLM Model Testing Suite   "
echo "================================"
echo ""

# Test function
test_model() {
    local model=$1
    local prompt=$2
    echo "🔍 Testing: $model"
    
    response=$(curl -s -X POST $BASE_URL/chat/completions \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $API_KEY" \
        -d "{\"model\": \"$model\", \"messages\": [{\"role\": \"user\", \"content\": \"$prompt\"}], \"max_tokens\": 100}")
    
    # Check if response contains error
    if echo "$response" | grep -q "\"error\""; then
        error_msg=$(echo "$response" | jq -r '.error.message' 2>/dev/null || echo "Unknown error")
        echo "❌ FAILED: $error_msg"
    else
        content=$(echo "$response" | jq -r '.choices[0].message.content' 2>/dev/null)
        if [ -z "$content" ] || [ "$content" == "null" ]; then
            echo "⚠️  WARNING: Empty response"
        else
            echo "✅ SUCCESS"
            echo "   Response: ${content:0:100}..."
        fi
    fi
    echo ""
}

echo "===== OLLAMA LOCAL MODELS ====="
echo ""

test_model "tinyllama" "Hello! Who are you?"
test_model "gemma3-1b" "What is the capital of France?"
test_model "gpt-oss-20b" "Write a haiku about AI"
test_model "devstral" "Write Python code to sort a list"
test_model "jan-nano" "Explain machine learning in one sentence"

echo ""
echo "===== EMBEDDINGS MODELS ====="
echo ""

# Test embedding models (có thể cần endpoint khác)
echo "🔍 Testing: embeddinggemma (embedding model)"
embed_response=$(curl -s -X POST $BASE_URL/embeddings \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $API_KEY" \
    -d '{"model": "embeddinggemma", "input": "Hello world"}')

if echo "$embed_response" | grep -q "\"error\""; then
    echo "❌ FAILED"
else
    echo "✅ SUCCESS (Embedding generated)"
fi
echo ""

echo "===== SUMMARY ====="
echo "Test completed!"
echo ""
echo "To test individual models:"
echo "curl -X POST $BASE_URL/chat/completions \\"
echo "  -H 'Content-Type: application/json' \\"
echo "  -H 'Authorization: Bearer $API_KEY' \\"
echo "  -d '{\"model\": \"MODEL_NAME\", \"messages\": [{\"role\": \"user\", \"content\": \"Your prompt\"}]}'"
echo ""
echo "Available endpoints:"
echo "  - Chat: $BASE_URL/chat/completions"
echo "  - Embeddings: $BASE_URL/embeddings"
echo "  - Models: $BASE_URL/v1/models"
echo "  - Health: $BASE_URL/health"
