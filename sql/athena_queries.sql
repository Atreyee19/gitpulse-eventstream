-- ============================================================
-- 1. SILVER LAYER: Register Partitioned External Table
-- ============================================================
CREATE EXTERNAL TABLE IF NOT EXISTS gitpulse_silver.github_events (
    event_id STRING,
    event_type STRING,
    actor_login STRING,
    repo_name STRING,
    is_public BOOLEAN,
    event_ts TIMESTAMP
)
PARTITIONED BY (dt DATE)
STORED AS PARQUET
LOCATION 's3://gitpulse-777910569870-aps1/warehouse/silver/github_events/';

-- Discover S3 date partitions (dt=YYYY-MM-DD)
MSCK REPAIR TABLE gitpulse_silver.github_events;

-- Verify Silver event counts by day
SELECT dt, COUNT(*) AS event_count
FROM gitpulse_silver.github_events
GROUP BY dt
ORDER BY dt;

-- ============================================================
-- 2. GOLD LAYER: Daily Event Summary (CTAS)
-- ============================================================
-- Note: external_location omitted because the 'gitpulse' Athena
-- workgroup enforces a centralized output location.
CREATE TABLE gitpulse_gold.daily_event_summary
WITH (
    format = 'PARQUET',
    parquet_compression = 'SNAPPY'
) AS
SELECT
    dt,
    event_type,
    COUNT(*) AS total_events,
    COUNT(DISTINCT actor_login) AS unique_users,
    COUNT(DISTINCT repo_name) AS unique_repos
FROM gitpulse_silver.github_events
GROUP BY dt, event_type
ORDER BY dt, total_events DESC;

-- Verify Gold summary table
SELECT *
FROM gitpulse_gold.daily_event_summary
ORDER BY dt DESC, total_events DESC
LIMIT 15;
