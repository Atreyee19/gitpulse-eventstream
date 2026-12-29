-- Phase 3: Gold Layer Iceberg Marts & SCD Type 2 Dimension
-- Source: gitpulse_silver.events_iceberg

CREATE DATABASE IF NOT EXISTS gitpulse_gold;

-- 1. Daily Repository Activity Mart
CREATE TABLE gitpulse_gold.mart_repo_daily_activity
WITH (
    table_type = 'ICEBERG',
    format = 'PARQUET',
    location = 's3://gitpulse-777910569870-aps1/warehouse/gold/mart_repo_daily_activity/',
    is_external = false
) AS
SELECT
    event_dt,
    repo_id,
    repo_name,
    COUNT(*) AS total_events,
    COUNT(DISTINCT actor_id) AS unique_contributors,
    SUM(CASE WHEN event_type = 'PushEvent' THEN 1 ELSE 0 END) AS push_events,
    SUM(CASE WHEN event_type = 'PullRequestEvent' THEN 1 ELSE 0 END) AS pr_events,
    SUM(CASE WHEN event_type = 'IssuesEvent' THEN 1 ELSE 0 END) AS issue_events,
    SUM(CASE WHEN event_type = 'WatchEvent' THEN 1 ELSE 0 END) AS star_events
FROM gitpulse_silver.events_iceberg
GROUP BY event_dt, repo_id, repo_name;

-- Verify mart_repo_daily_activity
SELECT *
FROM gitpulse_gold.mart_repo_daily_activity
ORDER BY total_events DESC
LIMIT 10;


-- 2. Hourly Event Type Volume Mart
CREATE TABLE gitpulse_gold.mart_event_type_hourly
WITH (
    table_type = 'ICEBERG',
    format = 'PARQUET',
    location = 's3://gitpulse-777910569870-aps1/warehouse/gold/mart_event_type_hourly/',
    is_external = false
) AS
SELECT
    event_dt,
    EXTRACT(HOUR FROM event_ts) AS event_hour,
    event_type,
    COUNT(*) AS total_events,
    COUNT(DISTINCT actor_id) AS unique_actors,
    COUNT(DISTINCT repo_id) AS unique_repos
FROM gitpulse_silver.events_iceberg
GROUP BY event_dt, EXTRACT(HOUR FROM event_ts), event_type;

-- Verify mart_event_type_hourly
SELECT *
FROM gitpulse_gold.mart_event_type_hourly
ORDER BY event_hour, total_events DESC
LIMIT 10;


-- 3. Repository Dimension (SCD Type 2)
CREATE TABLE gitpulse_gold.dim_repo
WITH (
    table_type = 'ICEBERG',
    format = 'PARQUET',
    location = 's3://gitpulse-777910569870-aps1/warehouse/gold/dim_repo/',
    is_external = false
) AS
SELECT
    repo_id,
    repo_name,
    org_id,
    org_login,
    is_public,
    MIN(event_ts) AS valid_from,
    CAST(NULL AS timestamp) AS valid_to,
    true AS is_current
FROM gitpulse_silver.events_iceberg
GROUP BY repo_id, repo_name, org_id, org_login, is_public;

-- Verify dim_repo
SELECT COUNT(*) AS total_repos, COUNT(DISTINCT repo_id) AS unique_repo_ids
FROM gitpulse_gold.dim_repo
WHERE is_current = true;
-- 4. Top Contributors Daily Mart
CREATE TABLE gitpulse_gold.mart_top_contributors_daily
WITH (
    table_type = 'ICEBERG',
    format = 'PARQUET',
    location = 's3://gitpulse-777910569870-aps1/warehouse/gold/mart_top_contributors_daily/',
    is_external = false
) AS
SELECT
    event_dt,
    actor_id,
    actor_login,
    COUNT(*) AS total_events,
    COUNT(DISTINCT repo_id) AS repos_touched,
    SUM(CASE WHEN event_type = 'PushEvent' THEN 1 ELSE 0 END) AS push_events,
    SUM(CASE WHEN event_type = 'PullRequestEvent' THEN 1 ELSE 0 END) AS pr_events,
    SUM(CASE WHEN event_type = 'IssuesEvent' THEN 1 ELSE 0 END) AS issue_events
FROM gitpulse_silver.events_iceberg
GROUP BY event_dt, actor_id, actor_login;

-- 5. Organization Activity Daily Mart
CREATE TABLE gitpulse_gold.mart_org_activity_daily
WITH (
    table_type = 'ICEBERG',
    format = 'PARQUET',
    location = 's3://gitpulse-777910569870-aps1/warehouse/gold/mart_org_activity_daily/',
    is_external = false
) AS
SELECT
    event_dt,
    org_id,
    org_login,
    COUNT(*) AS total_events,
    COUNT(DISTINCT repo_id) AS active_repos,
    COUNT(DISTINCT actor_id) AS unique_contributors
FROM gitpulse_silver.events_iceberg
WHERE org_id IS NOT NULL
GROUP BY event_dt, org_id, org_login;
