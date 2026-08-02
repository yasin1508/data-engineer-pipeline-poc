"""
Horizon Catalog + Spark POC notebook script.

Run inside the Spark container with Snowflake env vars set:
  docker compose exec spark python /opt/notebooks/02_horizon_catalog.py

Requires .env values: SNOWFLAKE_ACCOUNT, SNOWFLAKE_PAT, SNOWFLAKE_CATALOG,
SNOWFLAKE_ROLE, SNOWFLAKE_REGION
"""
import os
import sys

required = ["SNOWFLAKE_ACCOUNT", "SNOWFLAKE_PAT", "SNOWFLAKE_CATALOG", "SNOWFLAKE_ROLE"]
missing = [k for k in required if not os.environ.get(k)]
if missing:
    sys.exit(f"Set env vars: {', '.join(missing)}")

from pyspark.sql import SparkSession

account = os.environ["SNOWFLAKE_ACCOUNT"]
pat = os.environ["SNOWFLAKE_PAT"]
catalog = os.environ["SNOWFLAKE_CATALOG"]
role = os.environ["SNOWFLAKE_ROLE"]
region = os.environ.get("SNOWFLAKE_REGION", "us-east-1")
schema = os.environ.get("SNOWFLAKE_SCHEMA", "PUBLIC")
table = os.environ.get("SNOWFLAKE_TABLE", "")

uri = f"https://{account}.snowflakecomputing.com/polaris/api/catalog"

spark = (
    SparkSession.builder.appName("horizon-iceberg-poc")
    .config(
        "spark.sql.extensions",
        "org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions",
    )
    .config("spark.sql.catalog.horizon", "org.apache.iceberg.spark.SparkCatalog")
    .config("spark.sql.catalog.horizon.type", "rest")
    .config("spark.sql.catalog.horizon.uri", uri)
    .config("spark.sql.catalog.horizon.credential", pat)
    .config("spark.sql.catalog.horizon.warehouse", catalog)
    .config("spark.sql.catalog.horizon.scope", f"session:role:{role}")
    .config("spark.sql.catalog.horizon.client.region", region)
    .config(
        "spark.sql.catalog.horizon.header.X-Iceberg-Access-Delegation",
        "vended-credentials",
    )
    .config("spark.sql.iceberg.vectorization.enabled", "false")
    .getOrCreate()
)

print("Namespaces:", spark.sql("SHOW NAMESPACES IN horizon").collect())

if table:
    fq = f"horizon.{schema}.{table}"
    print(f"Sample from {fq}:")
    spark.sql(f"SELECT * FROM {fq} LIMIT 5").show()

spark.stop()
