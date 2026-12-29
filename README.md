# GitPulse — Serverless AWS Data Engineering Pipeline

An end-to-end, idempotent Medallion data lakehouse built on AWS using **GH Archive** event data, **Apache Iceberg v2**, **AWS Glue 6.0 (PySpark)**, **AWS Lambda**, **AWS Step Functions**, and **Amazon Athena** in `ap-south-1` (Mumbai).

---

## Architecture

```text
GH Archive (Hourly JSON.gz)
   │
   ▼
Lambda (gitpulse-ingest-github)
   │
   ▼
S3 Bronze (Raw JSON.gz)
   │
   ▼
Step Functions (gitpulse-pipeline)
   │
   ▼
Glue 6.0 ETL (gitpulse-bronze-to-silver)
   ├── Valid     ──► Silver (events_iceberg)
   └── Malformed ──► Silver (quarantine)
   │
   ▼
Athena SQL
   ├── Gold Marts (5 Iceberg tables)
   └── DQ Checks (sql/dq_checks.sql)
```

---

## Key Features & Engineering Highlights

* **Idempotent Ingestion:** `gitpulse-ingest-github` (Lambda, Python 3.15) accepts a target UTC hour (`{"hour": "YYYY-MM-DD-H"}` with no leading zero), skips already-ingested hours, and fails fast on HTTP 404.
* **ACID Lakehouse & Quarantine Pattern:** AWS Glue 6.0 (PySpark) reads Bronze JSON using `PERMISSIVE` parsing, routes malformed records to `gitpulse_silver.quarantine`, and upserts valid records into `gitpulse_silver.events_iceberg` via Iceberg `MERGE INTO`. Proven idempotent with a stable row count (`3,358` before and after re-run).
* **Orchestration & Retry Logic:** End-to-end execution automated via AWS Step Functions (`gitpulse-pipeline`, Standard workflow) chaining Lambda ingestion into the Glue Silver ETL job with exponential backoff retries.
* **Cost & Governance Guardrails:** Configured with S3 lifecycle rules on `gitpulse-777910569870-aps1` (`bronze/`, `silver/`, `gold/`, `warehouse/`) and an Athena 1 GB query scan cap in `ap-south-1`.

---

## Tech Stack

* **Storage:** Amazon S3 (`gitpulse-777910569870-aps1`)
* **Ingestion:** AWS Lambda (`gitpulse-ingest-github`, Python 3.15)
* **Orchestration:** AWS Step Functions (`gitpulse-pipeline`, Standard workflow)
* **Transformation & Lakehouse:** AWS Glue 6.0 (PySpark) + Apache Iceberg v2 (Parquet)
* **Query & Analytics:** Amazon Athena SQL

---

## Gold Layer Data Model (Apache Iceberg)

All 5 analytical and dimensional tables are built and queried via Amazon Athena (`sql/gold_marts.sql`):

| Table | Type | Description |
| :--- | :--- | :--- |
| `gitpulse_gold.dim_repo` | SCD Type 2 Dimension | Repository metadata dimension (`2,963` unique repos) |
| `gitpulse_gold.mart_repo_daily_activity` | Analytical Mart | Daily event rollups by repository |
| `gitpulse_gold.mart_event_type_hourly` | Analytical Mart | Hourly event volume by event type |
| `gitpulse_gold.mart_top_contributors_daily` | Analytical Mart | Daily contributor activity surfacing bot vs. human traffic (e.g., `github-actions[bot]`, `dependabot[bot]`, `coderabbitai[bot]`, `Copilot`) |
| `gitpulse_gold.mart_org_activity_daily` | Analytical Mart | Daily activity rollup by organization (e.g., `PostHog`, `TauCetiProject`, `IBM`, `microsoft`, `dotnet`) |

---

## Verified Data Quality Checks (`sql/dq_checks.sql`)

All 5 automated checks passed in `1.232 sec` with zero failing rows:

| Check Name | Failing Rows | Status |
| :--- | :---: | :---: |
| `silver_null_event_id` | 0 | PASS |
| `silver_duplicate_event_id` | 0 | PASS |
| `silver_quarantine_rows` | 0 | PASS |
| `gold_dim_repo_duplicate_current` | 0 | PASS |
| `gold_mart_negative_events` | 0 | PASS |

---

## How to Run the Pipeline

1. Open **AWS Step Functions → State machines → `gitpulse-pipeline`**.
2. Click **Start execution**.
3. Pass a target UTC hour as input (no leading zero on the hour):
   ```json
   {
     "hour": "2026-11-10-13"
   }
   ```
4. Once both **`IngestGHArchive`** and **`RunBronzeToSilverGlue`** succeed, run `sql/dq_checks.sql` and query the Gold marts in **Amazon Athena**.

---

## Repository Structure

```text
├── README.md                        # Project overview, architecture, metrics, and runbook
├── docs/
│   └── data_dictionary.md           # Column-level documentation for Silver and Gold tables
├── orchestration/
│   └── state_machine.json           # AWS Step Functions ASL definition
└── sql/
    ├── gold_marts.sql               # Athena DDL for all 5 Gold Iceberg marts
    └── dq_checks.sql                # Data Quality validation suite
```
