-- Horizon Catalog examples (run against Snowflake-managed Iceberg tables)
-- Prerequisites: Spark session configured per docs/horizon-catalog.md

-- List namespaces in the Horizon catalog
SHOW NAMESPACES IN horizon;

-- Query a Snowflake-managed Iceberg table
-- SELECT * FROM horizon.<schema>.<table> LIMIT 10;

-- Write to a Snowflake-managed Iceberg table (requires write grants + GA feature)
-- INSERT INTO horizon.<schema>.<table> VALUES (...);

-- Time travel
-- SELECT * FROM horizon.<schema>.<table> FOR SYSTEM_TIME AS OF TIMESTAMP '2026-01-01 00:00:00';
