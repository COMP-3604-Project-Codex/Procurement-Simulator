#!/usr/bin/env bash
set -euo pipefail

# Load .env variables into the current shell session
if [ -f .env ]; then
  set -a
  source .env
  set +a
fi

# Stop early with a clear message if a required value is missing
: "${RESOURCE_GROUP:?RESOURCE_GROUP is not set in .env}"
: "${TEMPLATE_FILE:?TEMPLATE_FILE is not set in .env}"
: "${ADMIN_SOURCE_IP:?ADMIN_SOURCE_IP is not set in .env}"

PARAMS=(
  --parameters adminSourceIp="$ADMIN_SOURCE_IP"
)

echo "1. Validating template..."
az deployment group validate \
  --resource-group "$RESOURCE_GROUP" \
  --template-file "$TEMPLATE_FILE" \
  "${PARAMS[@]}" \
  --output none

echo "2. Previewing changes (what-if)..."
az deployment group what-if \
  --resource-group "$RESOURCE_GROUP" \
  --template-file "$TEMPLATE_FILE" \
  "${PARAMS[@]}"

# what-if only shows the preview. This pause lets you actually read it.
read -r -p "3. Deploy these changes? [y/N] " answer
if [[ "$answer" =~ ^[Yy]$ ]]; then
  echo "Deploying resources..."
  az deployment group create \
    --resource-group "$RESOURCE_GROUP" \
    --template-file "$TEMPLATE_FILE" \
    "${PARAMS[@]}"
else
  echo "Deployment cancelled. Nothing was changed."
  exit 0
fi