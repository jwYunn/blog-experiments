-- Section 4 (1)(2): sampling error and stale statistics (run last: it changes status data)
SET max_parallel_workers_per_gather = 0;
DROP INDEX IF EXISTS orders_status_created_idx; DROP INDEX IF EXISTS orders_created_status_idx;
VACUUM ANALYZE orders;
\set q 'SELECT sum(amount) FROM orders WHERE status = ''refunded'''
EXPLAIN (ANALYZE, BUFFERS) :q;
-- Mass refund: mark ~20% of rows as refunded
UPDATE orders SET status = 'refunded' WHERE customer_id % 5 = 0;
VACUUM orders;  -- statistics (ANALYZE) are NOT refreshed
EXPLAIN (ANALYZE, BUFFERS) :q;
EXPLAIN (ANALYZE, BUFFERS) :q;
ANALYZE orders;
SELECT most_common_vals, most_common_freqs FROM pg_stats WHERE tablename='orders' AND attname='status';
EXPLAIN (ANALYZE, BUFFERS) :q;
EXPLAIN (ANALYZE, BUFFERS) :q;
