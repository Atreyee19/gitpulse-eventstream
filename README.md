
# GitPulse — Serverless AWS Data Engineering Pipeline

An end-to-end, idempotent Medallion data lakehouse built on AWS using **GH Archive** event data, **Apache Iceberg v2**, **AWS Glue 6.0 (PySpark)**, **AWS Lambda**, **AWS Step Functions**, and **Amazon Athena** in `ap-south-1` (Mumbai).

## Architecture

```text
GH Archive (Hourly JSON.gz)
        │
        ▼
AWS Lambda (gitpulse-ingest-github) ──► S3 Bronze (Raw JSON.gz)
        │
        ▼
AWS Step Functions (gitpulse-pipeline)
        │
        ▼
AWS Glue 6.0 PySpark ETL (gitpulse-bronze-to-silver)
   ├── Valid events  ──► Silver Iceberg (events_iceberg, MERGE INTO)
   └── Malformed     ──► Silver Quarantine (quarantine)
        │
        ▼
Amazon Athena SQL
   ├── Gold Marts (5 Iceberg Tables)
   └── Data Quality Suite (5 Automated Checks)
