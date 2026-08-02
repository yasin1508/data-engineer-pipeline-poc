#!/usr/bin/env bash
# Build Spark image with Iceberg JARs
set -euo pipefail
cd "$(dirname "$0")/.."
docker build -t iceberg-lab-spark:latest docker/spark
echo "Built iceberg-lab-spark:latest"
