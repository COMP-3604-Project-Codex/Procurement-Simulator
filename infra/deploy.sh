#!/usr/bin/env bash
set -euo pipefail

# Load .env variables into the current shell session
if [ -f .env ]; then
  set -a
  source .env
  set +a
fi

echo "1. Running pre-deployment validation and what-if preview..."
if az deployment group validate \
     --resource-group "$RESOURCE_GROUP" \
     --template-file "$TEMPLATE_FILE" \
     --output none && \
   az deployment group what-if \
     --resource-group "$RESOURCE_GROUP" \
     --template-file "$TEMPLATE_FILE"; 

then
  echo "2. Validation and what-if passed! Deploying resources..."
  az deployment group create \
    --resource-group "$RESOURCE_GROUP" \
    --template-file "$TEMPLATE_FILE"
else
  echo "Deployment skipped: validation or what-if failed." >&2
  exit 1
fi