#!/usr/bin/env bash
set -euo pipefail

CATALOG_NAME="${CATALOG_NAME:-local}"
CATALOG_URI="${CATALOG_URI:-http://iceberg-rest:8181}"
WAREHOUSE="${WAREHOUSE:-s3://warehouse/}"
S3_ENDPOINT="${S3_ENDPOINT:-http://minio:9000}"
AWS_ACCESS_KEY_ID="${AWS_ACCESS_KEY_ID:-minioadmin}"
AWS_SECRET_ACCESS_KEY="${AWS_SECRET_ACCESS_KEY:-minioadmin}"

export SPARK_CONF_DIR="${SPARK_CONF_DIR:-/opt/spark/conf}"

cat > "${SPARK_CONF_DIR}/spark-defaults.conf" <<EOF
spark.sql.extensions=org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions
spark.sql.catalog.${CATALOG_NAME}=org.apache.iceberg.spark.SparkCatalog
spark.sql.catalog.${CATALOG_NAME}.type=rest
spark.sql.catalog.${CATALOG_NAME}.uri=${CATALOG_URI}
spark.sql.catalog.${CATALOG_NAME}.warehouse=${WAREHOUSE}
spark.sql.catalog.${CATALOG_NAME}.io-impl=org.apache.iceberg.aws.s3.S3FileIO
spark.sql.catalog.${CATALOG_NAME}.s3.endpoint=${S3_ENDPOINT}
spark.sql.catalog.${CATALOG_NAME}.s3.path-style-access=true
spark.sql.catalog.${CATALOG_NAME}.s3.access-key-id=${AWS_ACCESS_KEY_ID}
spark.sql.catalog.${CATALOG_NAME}.s3.secret-access-key=${AWS_SECRET_ACCESS_KEY}
spark.ui.port=4040
EOF

# Horizon Catalog overrides when SNOWFLAKE_ACCOUNT is set
if [[ -n "${SNOWFLAKE_ACCOUNT:-}" ]]; then
  HORIZON_URI="https://${SNOWFLAKE_ACCOUNT}.snowflakecomputing.com/polaris/api/catalog"
  cat >> "${SPARK_CONF_DIR}/spark-defaults.conf" <<EOF
spark.sql.catalog.horizon=org.apache.iceberg.spark.SparkCatalog
spark.sql.catalog.horizon.type=rest
spark.sql.catalog.horizon.uri=${HORIZON_URI}
spark.sql.catalog.horizon.credential=${SNOWFLAKE_PAT:-}
spark.sql.catalog.horizon.warehouse=${SNOWFLAKE_CATALOG:-}
spark.sql.catalog.horizon.scope=session:role:${SNOWFLAKE_ROLE:-}
spark.sql.catalog.horizon.client.region=${SNOWFLAKE_REGION:-us-east-1}
spark.sql.catalog.horizon.header.X-Iceberg-Access-Delegation=vended-credentials
spark.sql.iceberg.vectorization.enabled=false
EOF
fi

exec "$@"
