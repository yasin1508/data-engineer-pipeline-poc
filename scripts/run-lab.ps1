# Run iceberg-lab on Windows (Docker Desktop + PowerShell)
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot\..

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Error "Docker not found. Install Docker Desktop and enable WSL2 integration."
}

if (-not (Test-Path .env)) {
    Copy-Item .env.example .env
    Write-Host "Created .env from .env.example"
}

Write-Host "==> Building Spark image (first run may take several minutes)..."
docker compose build spark

Write-Host "==> Starting MinIO, iceberg-rest, Spark..."
docker compose up -d

Write-Host "==> Waiting for REST catalog..."
$ready = $false
for ($i = 0; $i -lt 30; $i++) {
    try {
        Invoke-WebRequest -Uri "http://localhost:8181/v1/config" -UseBasicParsing -TimeoutSec 2 | Out-Null
        $ready = $true
        break
    } catch { Start-Sleep -Seconds 2 }
}
if (-not $ready) { Write-Warning "REST catalog may still be starting..." }

Write-Host "==> Running sample SQL..."
docker compose exec spark spark-sql `
  -f /opt/sql/local_setup.sql `
  --conf spark.sql.extensions=org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions `
  --conf spark.sql.catalog.local=org.apache.iceberg.spark.SparkCatalog `
  --conf spark.sql.catalog.local.type=rest `
  --conf spark.sql.catalog.local.uri=http://iceberg-rest:8181 `
  --conf spark.sql.catalog.local.warehouse=s3://warehouse/ `
  --conf spark.sql.catalog.local.io-impl=org.apache.iceberg.aws.s3.S3FileIO `
  --conf spark.sql.catalog.local.s3.endpoint=http://minio:9000 `
  --conf spark.sql.catalog.local.s3.path-style-access=true `
  --conf spark.sql.catalog.local.s3.access-key-id=minioadmin `
  --conf spark.sql.catalog.local.s3.secret-access-key=minioadmin

Write-Host ""
Write-Host "Lab is running."
Write-Host "  MinIO console:  http://localhost:9001  (minioadmin / minioadmin)"
Write-Host "  REST catalog:   http://localhost:8181"
Write-Host "  Spark shell:    docker compose exec spark spark-sql"
Write-Host "  Stop stack:     docker compose down"
