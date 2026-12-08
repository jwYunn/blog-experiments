-- 1장: 인덱스가 있는데 Seq Scan이 나온 장면
SET max_parallel_workers_per_gather = 0;
SELECT count(*) FROM orders;  -- 캐시 워밍
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE status = 'delivered';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE status = 'refunded';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE status = 'cancelled';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE status = 'pending';

-- 인덱스를 강제로 태우면? (진단용)
SET enable_seqscan = off;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE status = 'delivered';
SET enable_bitmapscan = off;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE status = 'delivered';
RESET ALL;
