# GitPulse Data Dictionary

## Silver Layer (`gitpulse_silver`)
| Table | Format | Purpose | Key Columns |
| --- | --- | --- | --- |
| `events_iceberg` | Iceberg v2 (Parquet) | Deduplicated, parsed GH Archive events | `event_id` (PK), `event_dt`, `event_ts`, `event_type`, `actor_id`, `actor_login`, `repo_id`, `repo_name`, `org_id`, `org_login`, `is_public` |
| `quarantine` | Iceberg v2 (Parquet) | Malformed JSON or missing `event_id` records | `raw_record`, `error_reason`, `ingest_ts` |

## Gold Layer (`gitpulse_gold`)
| Table | Format | Purpose | Key Columns |
| --- | --- | --- | --- |
| `mart_repo_daily_activity` | Iceberg (Parquet) | Daily event rollups by repository | `event_dt`, `repo_id`, `repo_name`, `total_events`, `unique_contributors`, `push_events`, `pr_events`, `issue_events`, `star_events` |
| `mart_event_type_hourly` | Iceberg (Parquet) | Hourly event volume by event type | `event_dt`, `event_hour`, `event_type`, `total_events`, `unique_actors`, `unique_repos` |
| `dim_repo` | Iceberg (Parquet) | SCD Type 2 repository dimension | `repo_id`, `repo_name`, `org_id`, `org_login`, `is_public`, `valid_from`, `valid_to`, `is_current` |
| `mart_top_contributors_daily` | Iceberg (Parquet) | Daily contributor activity (humans & bots) | `event_dt`, `actor_id`, `actor_login`, `total_events`, `repos_touched`, `push_events`, `pr_events`, `issue_events` |
| `mart_org_activity_daily` | Iceberg (Parquet) | Daily activity rollup by organization | `event_dt`, `org_id`, `org_login`, `total_events`, `active_repos`, `unique_contributors` |
