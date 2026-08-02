.PHONY: help build up down logs spark-shell sql clean run-lab

COMPOSE := docker compose -f docker-compose.yml
SPARK_IMAGE := iceberg-lab-spark:latest

help:
	@echo "iceberg-lab — Iceberg + Horizon Catalog POC"
	@echo ""
	@echo "  make build        Build Spark Docker image"
	@echo "  make up           Start MinIO, REST catalog, Spark"
	@echo "  make down         Stop all services"
	@echo "  make logs         Tail service logs"
	@echo "  make spark-shell  Open Spark SQL shell (local REST catalog)"
	@echo "  make sql          Run sample SQL via spark-sql"
	@echo "  make helm-install Install charts to local Kubernetes"
	@echo "  make helm-uninstall Remove Helm releases"
	@echo "  make clean        Stop services and remove volumes"

build:
	docker build -t $(SPARK_IMAGE) docker/spark

up:
	$(COMPOSE) up -d
	@echo "MinIO console: http://localhost:9001 (minioadmin / minioadmin)"
	@echo "REST catalog:  http://localhost:8181"
	@echo "Spark UI:      http://localhost:4040 (after spark-shell)"

down:
	$(COMPOSE) down

logs:
	$(COMPOSE) logs -f

spark-shell:
	$(COMPOSE) exec spark spark-sql \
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

sql:
	$(COMPOSE) exec spark spark-sql \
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

helm-install:
	helm upgrade --install minio charts/minio -n iceberg-lab --create-namespace
	helm upgrade --install iceberg-rest charts/iceberg-rest -n iceberg-lab
	helm upgrade --install spark charts/spark -n iceberg-lab

helm-uninstall:
	helm uninstall spark iceberg-rest minio -n iceberg-lab || true

clean:
	$(COMPOSE) down -v

run-lab:
	./scripts/run-lab.sh
