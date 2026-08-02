#!/usr/bin/env bash
# Start local MinIO + REST catalog + Spark stack
set -euo pipefail
cd "$(dirname "$0")/.."
docker compose up -d
echo "Stack started. MinIO console: http://localhost:9001"
