#!/usr/bin/env bash
# Generate spark-submit args for Horizon Catalog from .env
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ ! -f .env ]]; then
  echo "Copy .env.example to .env and fill in Snowflake credentials." >&2
  exit 1
fi

set -a
source .env
set +a

: "${SNOWFLAKE_ACCOUNT:?Set SNOWFLAKE_ACCOUNT in .env}"
: "${SNOWFLAKE_PAT:?Set SNOWFLAKE_PAT in .env}"
: "${SNOWFLAKE_CATALOG:?Set SNOWFLAKE_CATALOG in .env}"
: "${SNOWFLAKE_ROLE:?Set SNOWFLAKE_ROLE in .env}"

HORIZON_URI="https://${SNOWFLAKE_ACCOUNT}.snowflakecomputing.com/polaris/api/catalog"

cat <<EOF
--conf spark.sql.extensions=org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions
--conf spark.sql.catalog.horizon=org.apache.iceberg.spark.SparkCatalog
--conf spark.sql.catalog.horizon.type=rest
--conf spark.sql.catalog.horizon.uri=${HORIZON_URI}
--conf spark.sql.catalog.horizon.credential=${SNOWFLAKE_PAT}
--conf spark.sql.catalog.horizon.warehouse=${SNOWFLAKE_CATALOG}
--conf spark.sql.catalog.horizon.scope=session:role:${SNOWFLAKE_ROLE}
--conf spark.sql.catalog.horizon.client.region=${SNOWFLAKE_REGION:-us-east-1}
--conf spark.sql.catalog.horizon.header.X-Iceberg-Access-Delegation=vended-credentials
--conf spark.sql.iceberg.vectorization.enabled=false
EOF
