#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${BASE_URL:-https://aiimgcombiner.com}"
API_KEY="${API_KEY:-}"

if [[ -z "$API_KEY" ]]; then
  echo "Please set API_KEY"
  exit 1
fi

# 1) Upload image
UPLOAD_RESPONSE=$(curl -sS -X POST "$BASE_URL/api/open/v1/upload" \
  -H "Authorization: Bearer $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "filename": "input.webp",
    "mimeType": "image/webp",
    "dataBase64": "<BASE64_IMAGE>"
  }')

echo "upload: $UPLOAD_RESPONSE"

# 2) Create task
TASK_RESPONSE=$(curl -sS -X POST "$BASE_URL/api/open/v1/tasks/image-combine" \
  -H "Authorization: Bearer $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "payload": {
      "imageUrls": [
        "https://example.com/a.webp",
        "https://example.com/b.webp"
      ],
      "stylePrompt": "Combine these images naturally into a single cohesive image.",
      "quality": "normal"
    }
  }')

echo "task: $TASK_RESPONSE"

# 3) Query status
# Replace <TASK_ID>
curl -sS "$BASE_URL/api/open/v1/tasks/<TASK_ID>" \
  -H "Authorization: Bearer $API_KEY"
