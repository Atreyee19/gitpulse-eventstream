-- Phase 4: Data Quality Validation Suite
-- Verified run: all 5 checks returned 0 failing rows (1.232 sec)

SELECT 'silver_null_event_id' AS check_name, COUNT(*) AS failing_rows
FROM gitpulse_silver.events_iceberg
WHERE event_id IS NULL

UNION ALL

SELECT 'silver_duplicate_event_id' AS check_name, COUNT(*) AS failing_rows
FROM (
    SELECT event_id
    FROM gitpulse_silver.events_iceberg
    GROUP BY event_id
    HAVING COUNT(*) > 1
)

UNION ALL

SELECT 'silver_quarantine_rows' AS check_name, COUNT(*) AS failing_rows
FROM gitpulse_silver.quarantine

UNION ALL

SELECT 'gold_dim_repo_duplicate_current' AS check_name, COUNT(*) AS failing_rows
FROM (
    SELECT repo_id
    FROM gitpulse_gold.dim_repo
    WHERE is_current = true
    GROUP BY repo_id
    HAVING COUNT(*) > 1
)

UNION ALL

SELECT 'gold_mart_negative_events' AS check_name, COUNT(*) AS failing_rows
FROM gitpulse_gold.mart_repo_daily_activity
WHERE total_events < 0;
