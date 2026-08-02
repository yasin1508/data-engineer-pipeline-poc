# iceberg-lab

A POC lab for exploring **Apache Iceberg** with the **Snowflake Horizon Catalog** (Iceberg REST) and **Apache Spark**.

## What this lab provides

| Component | Purpose |
|-----------|---------|
| **MinIO** | S3-compatible object storage for local Iceberg data files |
| **iceberg-rest** | Local Iceberg REST catalog (same protocol as Horizon Catalog) |
| **Spark** | Query engine with Iceberg extensions and REST catalog support |
| **Helm charts** | Optional Kubernetes deployment of the same stack |

Use the **local stack** to learn Iceberg REST catalog mechanics without a Snowflake account. Switch to **Horizon Catalog** configuration when you have Snowflake credentials and a managed Iceberg database.

## Quick start (local)

```bash
cp .env.example .env
make build
make up
make sql          # creates namespace + sample table
make spark-shell  # interactive Spark SQL
```

### Sample queries (local REST catalog)

```sql
CREATE NAMESPACE IF NOT EXISTS local.demo;
CREATE TABLE IF NOT EXISTS local.demo.events (
  id BIGINT,
  event_type STRING,
  ts TIMESTAMP
) USING iceberg;

INSERT INTO local.demo.events VALUES
  (1, 'click', current_timestamp()),
  (2, 'view', current_timestamp());

SELECT * FROM local.demo.events;
```

## Snowflake Horizon Catalog

Horizon Catalog exposes an **Iceberg REST** endpoint backed by Apache Polaris. External Spark jobs authenticate with a **Programmatic Access Token (PAT)** and can read/write Snowflake-managed Iceberg tables with **vended credentials**.

See [docs/horizon-catalog.md](docs/horizon-catalog.md) for setup steps and Spark configuration.

Minimal Spark settings:

```python
spark.conf.set("spark.sql.catalog.horizon", "org.apache.iceberg.spark.SparkCatalog")
spark.conf.set("spark.sql.catalog.horizon.type", "rest")
spark.conf.set("spark.sql.catalog.horizon.uri",
    "https://<account>.snowflakecomputing.com/polaris/api/catalog")
spark.conf.set("spark.sql.catalog.horizon.credential", "<PAT>")
spark.conf.set("spark.sql.catalog.horizon.warehouse", "<CATALOG_NAME>")
spark.conf.set("spark.sql.catalog.horizon.scope", "session:role:<ROLE>")
spark.conf.set("spark.sql.catalog.horizon.header.X-Iceberg-Access-Delegation",
    "vended-credentials")
spark.conf.set("spark.sql.iceberg.vectorization.enabled", "false")
```

## Project layout

```
iceberg-lab/
├── charts/           # Helm: spark, minio, iceberg-rest
├── docker/spark/     # Spark image + Iceberg JARs
├── docs/             # Horizon Catalog guide
├── notebooks/        # Jupyter examples
├── scripts/          # Helper scripts
├── sql/              # Setup and sample SQL
├── docker-compose.yml
└── Makefile
```

## Helm (Kubernetes)

```bash
make helm-install
kubectl -n iceberg-lab port-forward svc/spark 4040:4040
```

## References

- [Snowflake: External query engines + Horizon Catalog](https://docs.snowflake.com/en/user-guide/tables-iceberg-access-using-external-query-engine-snowflake-horizon)
- [Apache Iceberg REST catalog](https://iceberg.apache.org/docs/latest/rest-catalog/)
- [Apache Polaris](https://polaris.apache.org/)
