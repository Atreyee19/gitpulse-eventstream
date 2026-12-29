# GitPulse EventStream

Serverless AWS Medallion Data Lakehouse ingesting, transforming, and analyzing live GitHub events—built on AWS Free Tier with cost guardrails.

## Architecture

```text
EventBridge (Schedule)
        │
        ▼
AWS Lambda (gitpulse-ingest-github)
        │  Raw JSON
        ▼
Amazon S3 — Bronze Layer (bronze/)
        │
        ▼
AWS Glue PySpark Job (gitpulse-bronze-to-silver)
        │  Cleaned, Deduplicated, Partitioned Snappy Parquet (dt=YYYY-MM-DD)
        ▼
Amazon S3 — Silver Layer (warehouse/silver/github_events/)
        │
        ▼
Amazon Athena (gitpulse_silver → gitpulse_gold)
        │  CTAS Aggregation (Snappy Parquet)
        ▼
Gold Table: gitpulse_gold.daily_event_summary
