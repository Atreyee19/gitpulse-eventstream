### Phase 2: Silver Iceberg ETL (`gitpulse-bronze-to-silver`)
| Check | Result |
| --- | --- |
| Run 1 duration / DPU hours | `1m 10s` / `0.039167` (~$0.02) |
| Run 1 `events_iceberg` count (`2026-11-10`) | `3358` |
| Run 1 `quarantine` count | `0` |
| Run 2 (idempotency re-run) `events_iceberg` count | `3358` (no duplicates) |
