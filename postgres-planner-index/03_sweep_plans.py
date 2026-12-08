"""3장 (4), 5장 (4): customer_id 범위를 넓혀 가며 Seq / Index / Bitmap 계획을 강제로 돌려 비교한다.

사용법: python3 03_sweep_plans.py            # random_page_cost 기본값(4.0)
        python3 03_sweep_plans.py 1.1        # random_page_cost = 1.1
출력: 조회 비율, 플래너가 고른 계획, 각 계획의 예상 cost / 실행 시간
"""
import json, os, shlex, subprocess, sys

# 로컬 psql 대신 컨테이너 안의 psql을 쓰려면:
#   PSQL="docker compose exec -T pg psql -U postgres" python3 ...
PSQL = shlex.split(os.environ.get("PSQL", "psql"))

PRE = "SET max_parallel_workers_per_gather = 0;"
if len(sys.argv) > 1:
    PRE += f"SET random_page_cost = {float(sys.argv[1])};"

FORCE = {
    "chosen": "",
    "Seq": "SET enable_indexscan = off; SET enable_bitmapscan = off;",
    "Index": "SET enable_seqscan = off; SET enable_bitmapscan = off;",
    "Bitmap": "SET enable_seqscan = off; SET enable_indexscan = off;",
}


def explain(sql, force):
    out = subprocess.run(PSQL + ["-qAt", "-c", PRE + force, "-c", "EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON) " + sql],
                         capture_output=True, text=True, check=True).stdout
    return json.loads(out[out.index("["):])[0]


for hi in [1, 2, 5, 10, 20, 50, 100, 1000, 150000, 175000, 200000, 225000, 250000]:
    sql = f"SELECT sum(amount) FROM orders WHERE customer_id <= {hi}"
    cells = []
    for name, force in FORCE.items():
        explain(sql, force)  # 캐시 워밍
        p = explain(sql, force)
        node = p["Plan"]["Plans"][0]["Node Type"]
        if name == "chosen":
            cells.append(f"chosen={node}")
        else:
            cells.append(f"{name}:{p['Plan']['Total Cost']:.0f}/{p['Execution Time']:.1f}ms")
    print(f"{hi / 5000:.4g}%\t" + "\t".join(cells))
