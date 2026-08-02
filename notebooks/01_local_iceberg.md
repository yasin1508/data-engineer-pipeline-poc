# Local Iceberg REST catalog

Run `make up` then `make spark-shell` to use this notebook's settings.

## Spark session (local)

```python
from pyspark.sql import SparkSession

spark = (
    SparkSession.builder.appName("iceberg-lab-local")
    .config("spark.sql.extensions",
            "org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions")
    .config("spark.sql.catalog.local", "org.apache.iceberg.spark.SparkCatalog")
    .config("spark.sql.catalog.local.type", "rest")
    .config("spark.sql.catalog.local.uri", "http://iceberg-rest:8181")
    .config("spark.sql.catalog.local.warehouse", "s3://warehouse/")
    .config("spark.sql.catalog.local.io-impl", "org.apache.iceberg.aws.s3.S3FileIO")
    .config("spark.sql.catalog.local.s3.endpoint", "http://minio:9000")
    .config("spark.sql.catalog.local.s3.path-style-access", "true")
    .config("spark.sql.catalog.local.s3.access-key-id", "minioadmin")
    .config("spark.sql.catalog.local.s3.secret-access-key", "minioadmin")
    .getOrCreate()
)
```

## Create and query a table

```python
spark.sql("CREATE NAMESPACE IF NOT EXISTS local.demo")
spark.sql("""
  CREATE TABLE IF NOT EXISTS local.demo.events (
    id BIGINT, event_type STRING, ts TIMESTAMP
  ) USING iceberg
""")
spark.sql("INSERT INTO local.demo.events VALUES (1, 'click', current_timestamp())")
spark.sql("SELECT * FROM local.demo.events").show()
```

## Horizon Catalog

See `docs/horizon-catalog.md` and `notebooks/02_horizon_catalog.py`.
