# Architecture & Design Decisions

| Decision | Choice | Alternative Rejected | Reason |
| :--- | :--- | :--- | :--- |
| Table format | Apache Iceberg (format-version=2) | Plain Parquet / Iceberg v3 | ACID `MERGE INTO` enables idempotent reruns, schema evolution, compaction, and time travel; pinned to v2 because Athena cannot read Iceberg v3. |
| Compute engine | AWS Glue (PySpark) | Amazon EMR | Serverless, billed per second, and supported on the AWS Free plan (EMR is Paid plan only). |
| Ingestion | AWS Lambda (HTTP stream to S3) | EC2 / always-on server | Zero idle cost, natural hourly retries and backfill, and well within Free Tier limits. |
| Processing cadence | Daily Glue batch (24 files/run) | Hourly Glue run | Avoids 1-minute minimum billing and cluster startup overhead per hour. |
| Schema management | Explicit DDL in Git | Glue Crawlers | Keeps schemas version-controlled and avoids crawler 10-minute minimum billing. |
| Gold layer | Athena SQL | Dedicated warehouse / Spark | Pay-per-byte-scanned with centralized workgroup output and a 1 GB scan limit. |
| Networking | No VPC | Lambda/Glue inside VPC | Public data source needs no private network; avoids hourly NAT gateway charges. |
| Orchestration | Local/Codespaces Airflow or AWS Step Functions | Amazon MWAA | MWAA is not supported on the AWS Free plan and adds unnecessary cost. |
