-- 4장 (1)(2): 표본 오차와 낡은 통계 (status 데이터를 바꾸므로 마지막에 실행)
SET max_parallel_workers_per_gather = 0;
DROP INDEX IF EXISTS orders_status_created_idx; DROP INDEX IF EXISTS orders_created_status_idx;
VACUUM ANALYZE orders;
\set q 'SELECT sum(amount) FROM orders WHERE status = ''refunded'''
EXPLAIN (ANALYZE, BUFFERS) :q;
-- 대량 환불: 무작위 20%를 refunded로
UPDATE orders SET status = 'refunded' WHERE customer_id % 5 = 0;
VACUUM orders;  -- 통계(ANALYZE)는 갱신하지 않음
EXPLAIN (ANALYZE, BUFFERS) :q;
EXPLAIN (ANALYZE, BUFFERS) :q;
ANALYZE orders;
SELECT most_common_vals, most_common_freqs FROM pg_stats WHERE tablename='orders' AND attname='status';
EXPLAIN (ANALYZE, BUFFERS) :q;
EXPLAIN (ANALYZE, BUFFERS) :q;
