"""Section 3 (2): compare how the plan changes with correlation when reading the same fraction of rows.

Usage: python3 03_sweep_correlation.py customer_id   # correlation ~0
       python3 03_sweep_correlation.py created_at    # correlation 1
Connection settings follow the standard psql env vars (PGHOST, PGPORT, PGUSER, PGDATABASE).
"""
import json, os, shlex, subprocess, sys

# To use the psql inside the container instead of a local one:
#   PSQL="docker compose exec -T pg psql -U postgres" python3 ...
PSQL = shlex.split(os.environ.get("PSQL", "psql"))

N = 5_000_000
PRE = "SET max_parallel_workers_per_gather = 0;"


def explain(sql):
    out = subprocess.run(PSQL + ["-qAt", "-c", PRE, "-c", "EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON) " + sql],
                         capture_output=True, text=True, check=True).stdout
    return json.loads(out[out.index("["):])[0]


col = sys.argv[1]
for pct in [0.01, 0.1, 0.5, 1, 2, 3, 5, 7, 10, 15, 20, 30, 50]:
    if col == "customer_id":
        cond = f"customer_id <= {int(500_000 * pct / 100)}"
    else:
        cond = f"created_at < timestamptz '2024-01-01' + interval '{int(N * pct / 100) * 6} seconds'"
    sql = f"SELECT sum(amount) FROM orders WHERE {cond}"
    explain(sql)            # warm the cache
    p = explain(sql)        # record the second run
    scan = p["Plan"]["Plans"][0]
    top = p["Plan"]
    bufs = top.get("Shared Hit Blocks", 0) + top.get("Shared Read Blocks", 0)
    print(f"{pct}%\t{scan['Node Type']}\test={scan['Plan Rows']}\tact={scan['Actual Rows']}"
          f"\tcost={top['Total Cost']}\t{p['Execution Time']:.1f}ms\tbuffers={bufs}")
