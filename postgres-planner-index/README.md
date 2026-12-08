# Why doesn't the PostgreSQL planner use my index? Experiment scripts

Scripts that reproduce the EXPLAIN output and numbers in the blog post "Why doesn't the planner use my index?".

## Environment

The numbers in the post were measured in the environment below. Execution times vary with hardware and cache state. The points where the plan switches and the estimated rows should come out nearly the same.

- PostgreSQL 16.15 (Ubuntu 24.04), 4 vCPU / 16GB
- shared_buffers 256MB, jit off, max_parallel_workers_per_gather 0
- Execution times are from the second run, with a warm cache

## Running

You don't need psql installed locally. The scripts use the psql inside the container.

```bash
docker compose up -d
alias dpsql='docker compose exec -T pg psql'
export PSQL="docker compose exec -T pg psql -U postgres"   # for the Python scripts

dpsql -f 00_setup.sql                      # ~15s to 1min, 365MB
dpsql -f 01_first_scene.sql
dpsql -f 02_stats.sql
python3 03_sweep_correlation.py customer_id
python3 03_sweep_correlation.py created_at
python3 03_sweep_plans.py
python3 03_sweep_plans.py 1.1
dpsql -f 04_index_only_scan.sql
dpsql -f 05_correlated_columns.sql
dpsql -f 06_composite_index.sql
dpsql -f 07_stale_stats.sql                # run last: it changes status data

docker compose down                        # clean up
```

If you have psql locally, you can also connect with `PGHOST=localhost PGPORT=5433 PGUSER=postgres PGPASSWORD=postgres` and run `psql -f ...`. In that case, don't set the PSQL env var.

If port 5433 is already in use, start with `PG_PORT=5434 docker compose up -d`.

`results-mac/` holds the raw outputs used in the post, measured on Apple M4 / Docker Desktop (PostgreSQL 16.6).

Run the files in order. 04 UPDATEs rows, 05 creates the customers table and extended statistics, and 07 changes the status distribution. To start over, run again from 00.

## Files and post sections

| File | Section | What it shows |
| --- | --- | --- |
| 00_setup.sql | 1 | 5M rows in orders, 3 indexes |
| 01_first_scene.sql | 1 | Plan per status value, comparison forced with enable_* |
| 02_stats.sql | 2 | pg_class, MCV, histogram, correlation |
| 03_sweep_correlation.py | 3 (2) | Same fraction of rows read via created_at vs customer_id |
| 03_sweep_plans.py | 3 (4), 5 (4) | Seq / Index / Bitmap crossover points, random_page_cost 1.1 |
| 04_index_only_scan.sql | 3 (5) | Visibility map and Heap Fetches |
| 05_correlated_columns.sql | 4 (3), 5 (2) | city/country underestimation, CREATE STATISTICS |
| 06_composite_index.sql | 5 (3) | (status, created_at) vs (created_at, status) |
| 07_stale_stats.sql | 4 (1)(2) | Sampling error, stale statistics after a bulk UPDATE |

## Notes

- `setseed(0.42)` fixes the random data, but the ANALYZE sample differs on every run. So the estimated rows for the rare value (refunded) can come out as 1 instead of 500. That is exactly the effect described in section 4 (1).
