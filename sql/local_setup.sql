-- Local REST catalog setup (run via: make sql)

CREATE NAMESPACE IF NOT EXISTS local.demo;

CREATE TABLE IF NOT EXISTS local.demo.events (
  id          BIGINT,
  event_type  STRING,
  ts          TIMESTAMP
) USING iceberg;

INSERT INTO local.demo.events VALUES
  (1, 'click', current_timestamp()),
  (2, 'view',  current_timestamp()),
  (3, 'purchase', current_timestamp());

SELECT event_type, count(*) AS cnt
FROM local.demo.events
GROUP BY event_type
ORDER BY cnt DESC;
