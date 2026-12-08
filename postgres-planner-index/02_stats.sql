-- 2장: 플래너가 보는 숫자
SELECT relpages, reltuples FROM pg_class WHERE relname = 'orders';

SELECT most_common_vals, most_common_freqs, correlation
FROM pg_stats WHERE tablename = 'orders' AND attname = 'status';

SELECT histogram_bounds FROM pg_stats
WHERE tablename = 'orders' AND attname = 'customer_id';

SELECT attname, n_distinct, correlation
FROM pg_stats WHERE tablename = 'orders' ORDER BY attname;

-- 히스토그램 추정 확인: 예상 rows를 손 계산 값과 비교
SET max_parallel_workers_per_gather = 0;
EXPLAIN SELECT sum(amount) FROM orders WHERE customer_id <= 150000;
