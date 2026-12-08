# PostgreSQL 플래너는 왜 내 인덱스를 안 쓰는가: 실험 스크립트

블로그 글 "플래너는 왜 내 인덱스를 안 쓰는가"에 나온 EXPLAIN 출력과 수치를 재현하는 스크립트다.

## 환경

글의 수치는 아래 환경에서 측정했다. 실행 시간은 장비와 캐시 상태에 따라 달라진다. 계획이 바뀌는 지점과 예상 rows는 거의 같게 나온다.

- PostgreSQL 16.15 (Ubuntu 24.04), 4 vCPU / 16GB
- shared_buffers 256MB, jit off, max_parallel_workers_per_gather 0
- 실행 시간은 캐시가 데워진 상태의 두 번째 실행 값

## 실행

로컬에 psql을 설치하지 않아도 된다. 컨테이너 안의 psql을 쓴다.

```bash
docker compose up -d
alias dpsql='docker compose exec -T pg psql'
export PSQL="docker compose exec -T pg psql -U postgres"   # 파이썬 스크립트용

dpsql -f 00_setup.sql                      # 약 15초~1분, 365MB
dpsql -f 01_first_scene.sql
dpsql -f 02_stats.sql
python3 03_sweep_correlation.py customer_id
python3 03_sweep_correlation.py created_at
python3 03_sweep_plans.py
python3 03_sweep_plans.py 1.1
dpsql -f 04_index_only_scan.sql
dpsql -f 05_correlated_columns.sql
dpsql -f 06_composite_index.sql
dpsql -f 07_stale_stats.sql                # status 데이터를 바꾸므로 마지막에

docker compose down                        # 정리
```

로컬 psql이 있다면 `PGHOST=localhost PGPORT=5433 PGUSER=postgres PGPASSWORD=postgres`로 접속해 `psql -f ...`로 돌려도 된다. 이때 PSQL 환경변수는 설정하지 않는다.

5433 포트가 사용 중이면 `PG_PORT=5434 docker compose up -d`로 띄운다.

`results-mac/`에는 글에 쓴 원본 출력이 있다. Apple M4 / Docker Desktop (PostgreSQL 16.6)에서 측정했다.

순서대로 실행해야 한다. 04는 행을 UPDATE하고, 05는 customers 테이블과 확장 통계를 만들고, 07은 status 분포를 바꾼다. 처음부터 다시 하려면 00부터 다시 실행한다.

## 파일과 글의 대응

| 파일 | 글 | 내용 |
| --- | --- | --- |
| 00_setup.sql | 1장 | orders 500만 건 생성, 인덱스 3개 |
| 01_first_scene.sql | 1장 | status 값별 계획, enable_* 로 강제한 비교 |
| 02_stats.sql | 2장 | pg_class, MCV, 히스토그램, correlation |
| 03_sweep_correlation.py | 3장 (2) | created_at vs customer_id 같은 비율 조회 |
| 03_sweep_plans.py | 3장 (4), 5장 (4) | Seq / Index / Bitmap 교차점, random_page_cost 1.1 |
| 04_index_only_scan.sql | 3장 (5) | visibility map과 Heap Fetches |
| 05_correlated_columns.sql | 4장 (3), 5장 (2) | city/country 과소 추정, CREATE STATISTICS |
| 06_composite_index.sql | 5장 (3) | (status, created_at) vs (created_at, status) |
| 07_stale_stats.sql | 4장 (1)(2) | 표본 오차, 대량 UPDATE 후 낡은 통계 |

## 참고

- `setseed(0.42)`로 난수를 고정했지만 ANALYZE 표본은 실행마다 달라진다. 그래서 희귀값(refunded)의 예상 rows가 500이 아니라 1로 나올 수 있다. 4장 (1)이 바로 그 현상이다.
