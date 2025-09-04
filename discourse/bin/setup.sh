#!/bin/bash

# ==============================================================================
# Discourse MVP Setup Script
#
# Description:
#   This script automates the initial configuration of a new Discourse forum
#   based on the project's Phase 0 MVP requirements. It uses the Discourse API
#   to create categories and update site settings.
#
# Dependencies:
#   - curl: For making HTTP requests to the Discourse API.
#   - jq: For parsing the categories.json file.
#
# Usage:
#   DISCOURSE_URL="https://your.forum.com" \
#   DISCOURSE_API_KEY="your_api_key" \
#   DISCOURSE_API_USERNAME="your_api_username" \
#   ./setup.sh
# ==============================================================================

set -e # Exit immediately if a command exits with a non-zero status.

# --- Configuration & Validation ---

# Check for required environment variables
if [ -z "$DISCOURSE_URL" ] || [ -z "$DISCOURSE_API_KEY" ] || [ -z "$DISCOURSE_API_USERNAME" ]; then
  echo "Error: Missing required environment variables."
  echo "Please set DISCOURSE_URL, DISCOURSE_API_KEY, and DISCOURSE_API_USERNAME."
  echo "Usage: DISCOURSE_URL=\"...\" DISCOURSE_API_KEY=\"...\" DISCOURSE_API_USERNAME=\"...\" ./setup.sh"
  exit 1
fi

# Check for dependencies
if ! command -v curl &> /dev/null; then
  echo "Error: 'curl' is not installed. Please install it to continue."
  exit 1
fi
if ! command -v jq &> /dev/null; then
  echo "Error: 'jq' is not installed. Please install it to continue."
  exit 1
fi

# Construct API headers
API_HEADERS=(
  "-H" "Api-Key: ${DISCOURSE_API_KEY}"
  "-H" "Api-Username: ${DISCOURSE_API_USERNAME}"
  "-H" "Content-Type: application/json"
)

# --- Main Script ---

echo "🚀 Starting Discourse MVP Setup for ${DISCOURSE_URL}"

# 1. Enable Invite-Only Mode
echo -n "🔒 Enabling Invite-Only mode... "
INVITE_ONLY_PAYLOAD='{"invite_only": true}'
HTTP_STATUS_INVITE=$(curl -s -w "%{http_code}" -X PUT "${DISCOURSE_URL}/admin/site_settings/invite_only" \
  "${API_HEADERS[@]}" \
  -d "${INVITE_ONLY_PAYLOAD}" \
  -o /dev/null)

if [ "$HTTP_STATUS_INVITE" -eq 200 ]; then
  echo "✅ Done."
else
  echo "❌ Failed (HTTP Status: ${HTTP_STATUS_INVITE}). Please check your API credentials and permissions."
  exit 1
fi

# 2. Create Categories
echo "📚 Creating seed categories from config/categories.json..."

# Determine the absolute path to the config file, relative to the script's location
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &> /dev/null && pwd)
CATEGORIES_FILE="${SCRIPT_DIR}/../config/categories.json"

if [ ! -f "$CATEGORIES_FILE" ]; then
    echo "Error: Cannot find categories file at ${CATEGORIES_FILE}"
    exit 1
fi

jq -c '.categories[]' "$CATEGORIES_FILE" | while read -r category; do
  name=$(echo "$category" | jq -r '.name')
  color=$(echo "$category" | jq -r '.color')
  text_color=$(echo "$category" | jq -r '.text_color')
  slug=$(echo "$category" | jq -r '.slug')
  description=$(echo "$category" | jq -r '.description')

  echo -n "  - Creating category: '${name}'... "

  CATEGORY_PAYLOAD=$(jq -n \
    --arg name "$name" \
    --arg color "$color" \
    --arg text_color "$text_color" \
    --arg slug "$slug" \
    --arg description "$description" \
    '{name: $name, color: $color, text_color: $text_color, slug: $slug, description: $description}')

  HTTP_STATUS_CATEGORY=$(curl -s -w "%{http_code}" -X POST "${DISCOURSE_URL}/categories.json" \
    "${API_HEADERS[@]}" \
    -d "${CATEGORY_PAYLOAD}" \
    -o /dev/null)

  if [ "$HTTP_STATUS_CATEGORY" -eq 200 ]; then
    echo "✅ Done."
  else
    echo "❌ Failed (HTTP Status: ${HTTP_STATUS_CATEGORY}). It might already exist."
  fi
done

echo ""
echo "🎉 Setup script finished!"
echo "Please remember to manually perform the following steps:"
echo "  1. Install and activate the 'modern_minimal' theme from this repository."
echo "  2. Install and enable the 'discourse-solved' plugin."
