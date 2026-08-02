#!/usr/bin/env bash
# One-command local lab: build images, start stack, run sample SQL
set -euo pipefail
cd "$(dirname "$0")/.."

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker not found. Install Docker Desktop (Windows) or Docker Engine (Linux/WSL)." >&2
  exit 1
fi

if [[ ! -f .env ]]; then
  cp .env.example .env
  echo "Created .env from .env.example"
fi

echo "==> Building Spark image (first run may take several minutes)..."
docker compose build spark

echo "==> Starting MinIO, iceberg-rest, Spark..."
docker compose up -d

echo "==> Waiting for REST catalog..."
for i in $(seq 1 30); do
  if curl -sf http://localhost:8181/v1/config >/dev/null 2>&1; then
    break
  fi
  sleep 2
done

echo "==> Running sample SQL (local_setup.sql)..."
docker compose exec spark spark-sql \
  -f /opt/sql/local_setup.sql \
  --conf spark.sql.extensions=org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions \
  --conf spark.sql.catalog.local=org.apache.iceberg.spark.SparkCatalog \
  --conf spark.sql.catalog.local.type=rest \
  --conf spark.sql.catalog.local.uri=http://iceberg-rest:8181 \
  --conf spark.sql.catalog.local.warehouse=s3://warehouse/ \
  --conf spark.sql.catalog.local.io-impl=org.apache.iceberg.aws.s3.S3FileIO \
  --conf spark.sql.catalog.local.s3.endpoint=http://minio:9000 \
  --conf spark.sql.catalog.local.s3.path-style-access=true \
  --conf spark.sql.catalog.local.s3.access-key-id=minioadmin \
  --conf spark.sql.catalog.local.s3.secret-access-key=minioadmin

echo ""
echo "Lab is running."
echo "  MinIO console:  http://localhost:9001  (minioadmin / minioadmin)"
echo "  REST catalog:   http://localhost:8181"
echo "  Spark shell:    make spark-shell"
echo "  Stop stack:     make down"
