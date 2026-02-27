---
name: ai-img-combiner
description: Combine, merge, or blend multiple photos into a single AI-generated image via the aiimgcombiner.com API. Supports wedding photos, couple avatars, hairstyle preview, birthday doodles, photo collages, and general photo merging. Executes upload → combine → status-poll workflow via curl.
---

# AI Image Combiner Skill

Powered by **[aiimgcombiner.com](https://aiimgcombiner.com)** — invoke the REST API via curl to upload images, submit a combine task, and poll for the result URL.

## Prerequisites

- `API_KEY`: created at [aiimgcombiner.com](https://aiimgcombiner.com) → Settings → API Keys
- `curl` available in the shell environment

## Use Cases

| Scenario | Tool Page | `stylePrompt` example |
|---|---|---|
| Merge any two photos | [combine-two-photos](https://aiimgcombiner.com/combine-two-photos) | `"Blend these photos into one seamless image."` |
| Multi-photo collage | [photo-collage-maker](https://aiimgcombiner.com/photo-collage-maker) | `"Create a beautiful photo collage."` |
| Wedding photo merge | [wedding-photo-combiner](https://aiimgcombiner.com/wedding-photo-combiner) | `"Combine these wedding portraits naturally."` |
| Couple avatar | [ai-couple-avatar-maker](https://aiimgcombiner.com/ai-couple-avatar-maker) | `"Generate a matching couple profile picture."` |
| Hairstyle preview | [ai-hairstyle-changer](https://aiimgcombiner.com/ai-hairstyle-changer) | `"Apply this hairstyle to the portrait."` |
| Birthday doodle art | [ai-birthday-doodle-maker](https://aiimgcombiner.com/ai-birthday-doodle-maker) | `"Turn this photo into birthday doodle art."` |

## Standard Workflow

### Step 1 — Upload image(s)

Repeat for each source image. Returns a CDN URL used in the next step.

```bash
UPLOAD=$(curl -sS -X POST https://aiimgcombiner.com/api/open/v1/upload \
  -H "Authorization: Bearer $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "filename": "photo.webp",
    "mimeType": "image/webp",
    "dataBase64": "<BASE64_ENCODED_IMAGE>"
  }')

IMAGE_URL=$(echo "$UPLOAD" | jq -r '.url')
```

Request fields:

| Field | Required | Notes |
|---|---|---|
| `mimeType` | ✅ | e.g. `image/webp`, `image/jpeg` |
| `dataBase64` | ✅ | base64-encoded raw image bytes |
| `filename` | optional | used as CDN filename hint |

### Step 2 — Submit combine task

```bash
TASK=$(curl -sS -X POST https://aiimgcombiner.com/api/open/v1/tasks/image-combine \
  -H "Authorization: Bearer $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "payload": {
      "imageUrls": ["<URL_1>", "<URL_2>"],
      "stylePrompt": "Blend these portraits into a couple avatar with soft lighting.",
      "quality": "normal"
    }
  }')

JOB_ID=$(echo "$TASK" | jq -r '.jobId')
```

Request fields:

| Field | Required | Notes |
|---|---|---|
| `payload.imageUrls` | ✅ | array of CDN URLs, min 2 |
| `payload.stylePrompt` | ✅ | natural language description of the desired result |
| `payload.toolType` | optional | preset tool identifier (alternative to `stylePrompt`) |
| `payload.quality` | optional | `"normal"` (default) or `"high"` |

### Step 3 — Poll task status

Poll every 2–5 seconds until `status === "completed"`.

```bash
curl -sS "https://aiimgcombiner.com/api/open/v1/tasks/$JOB_ID" \
  -H "Authorization: Bearer $API_KEY"
```

Response when complete:

```json
{
  "status": "completed",
  "result": {
    "resultUrl": "https://cdn.aiimgcombiner.com/output/..."
  }
}
```

## Error Handling

| Code | Meaning | Action |
|---|---|---|
| `401` | Invalid or missing API Key | Prompt user to verify their API key |
| `402` | Insufficient credits | Direct user to [aiimgcombiner.com/pricing](https://aiimgcombiner.com/pricing) |
| `404` | Task not found or wrong key | Verify `JOB_ID` and key ownership |
| `500` | Server error | Retry after a short delay |

## Best Practices

- Convert images to WebP and compress to ≤2 MB before upload.
- Poll every 2–5 seconds; never burst-poll.
- Use `quality: "high"` only for final output; `"normal"` is faster and cheaper.
- Store `resultUrl` promptly — CDN links may expire after 24 hours.
- Use a dedicated API Key per project for clean auditing and easy revocation.
