# Snowflake Horizon Catalog + Spark

This guide covers connecting Spark to **Snowflake Horizon Catalog** — Snowflake's Iceberg REST catalog endpoint for Snowflake-managed Iceberg tables.

## Prerequisites

1. Snowflake account with Horizon Catalog enabled
2. A Snowflake-managed Iceberg database (catalog) and tables
3. Role with access to the Iceberg REST service (e.g. `HORIZON_REST_SRV_ACCOUNT_ROLE`)
4. Programmatic Access Token (PAT) for authentication

## Snowflake setup (summary)

```sql
-- Create PAT in Snowflake UI: Admin → Authentication → Programmatic Access Tokens

-- Grant role access to your Iceberg catalog/database
GRANT USAGE ON DATABASE <catalog_name> TO ROLE <role>;
GRANT USAGE ON ALL SCHEMAS IN DATABASE <catalog_name> TO ROLE <role>;
GRANT SELECT ON ALL TABLES IN SCHEMA <catalog_name>.<schema> TO ROLE <role>;
-- For writes (GA):
GRANT INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA <catalog_name>.<schema> TO ROLE <role>;
```

## REST endpoint

```
https://<org-account>.snowflakecomputing.com/polaris/api/catalog
```

Replace `<org-account>` with your Snowflake account identifier (e.g. `MYORG-MYACCOUNT`).

## Spark configuration

Copy `.env.example` to `.env` and set:

| Variable | Description |
|----------|-------------|
| `SNOWFLAKE_ACCOUNT` | Org-account identifier |
| `SNOWFLAKE_REGION` | Account region (for credential vending) |
| `SNOWFLAKE_ROLE` | Role for `session:role:` scope |
| `SNOWFLAKE_CATALOG` | Iceberg database / catalog name |
| `SNOWFLAKE_PAT` | Programmatic Access Token |

Generate spark-submit flags:

```bash
./scripts/horizon-spark-conf.sh
```

Or set env vars and use the Spark container entrypoint (see `docker/spark/entrypoint.sh`).

### PySpark example

```python
from pyspark.sql import SparkSession

account = "ORG-ACCOUNT"
pat = "..."
catalog = "ICEBERG_TEST_DB"
role = "HORIZON_REST_SRV_ACCOUNT_ROLE"
region = "us-east-1"

spark = (
    SparkSession.builder.appName("horizon-iceberg")
    .config("spark.sql.extensions",
            "org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions")
    .config("spark.sql.catalog.horizon", "org.apache.iceberg.spark.SparkCatalog")
    .config("spark.sql.catalog.horizon.type", "rest")
    .config("spark.sql.catalog.horizon.uri",
            f"https://{account}.snowflakecomputing.com/polaris/api/catalog")
    .config("spark.sql.catalog.horizon.credential", pat)
    .config("spark.sql.catalog.horizon.warehouse", catalog)
    .config("spark.sql.catalog.horizon.scope", f"session:role:{role}")
    .config("spark.sql.catalog.horizon.client.region", region)
    .config("spark.sql.catalog.horizon.header.X-Iceberg-Access-Delegation",
            "vended-credentials")
    .config("spark.sql.iceberg.vectorization.enabled", "false")
    .getOrCreate()
)

df = spark.sql("SELECT * FROM horizon.public.my_table LIMIT 10")
df.show()
```

## Key concepts

### Vended credentials

The `X-Iceberg-Access-Delegation: vended-credentials` header tells Horizon to issue temporary cloud storage credentials to Spark. You do not configure S3/GCS/Azure keys in Spark for Snowflake-managed tables.

### Vectorization

Disable Iceberg vectorized reads for REST catalog compatibility:

```
spark.sql.iceberg.vectorization.enabled=false
```

### Local vs Horizon

| | Local stack | Horizon Catalog |
|---|-------------|-----------------|
| Catalog URI | `http://iceberg-rest:8181` | `https://<account>.snowflakecomputing.com/polaris/api/catalog` |
| Auth | MinIO static keys | PAT + OAuth2 |
| Storage | MinIO (explicit S3 config) | Vended credentials |
| Catalog name in Spark | `local` | `horizon` |

## Troubleshooting

| Issue | Check |
|-------|-------|
| 401 Unauthorized | PAT validity, role scope, token not expired |
| Cannot read files | Region mismatch, vended-credentials header missing |
| Table not found | `warehouse` = Snowflake database name; use `horizon.<schema>.<table>` |
| Write failures | Write grants on role; external write feature enabled on account |

## References

- [Snowflake: External query engines + Horizon Catalog](https://docs.snowflake.com/en/user-guide/tables-iceberg-access-using-external-query-engine-snowflake-horizon)
- [Iceberg REST catalog spec](https://iceberg.apache.org/docs/latest/rest-catalog/)
