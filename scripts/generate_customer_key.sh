#!/bin/bash

# Script tạo API Key cho khách hàng với giới hạn ngân sách
# Sử dụng: ./generate_customer_key.sh <email_khach> <ngan_sach_usd>

EMAIL=$1
BUDGET=$2
MASTER_KEY="${LITELLM_MASTER_KEY:-sk-1234}" # Lấy từ .env hoặc mặc định
BASE_URL="http://localhost:4000"

if [ -z "$EMAIL" ] || [ -z "$BUDGET" ]; then
  echo "Usage: ./generate_customer_key.sh <email> <budget_usd>"
  echo "Example: ./generate_customer_key.sh khachhang@gmail.com 10"
  exit 1
fi

echo "Creating key for $EMAIL with budget $$BUDGET..."

curl -X POST "$BASE_URL/key/generate" \
  -H "Authorization: Bearer $MASTER_KEY" \
  -H "Content-Type: application/json" \
  -d "{
    \"user_id\": \"$EMAIL\",
    \"max_budget\": $BUDGET,
    \"duration\": \"30d\",
    \"models\": [\"gpt-4o\", \"gemini-2.5-flash\"], 
    \"metadata\": {\"plan\": \"basic\"}
  }" | jq '.'
