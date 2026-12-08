-- Section 1: an index exists, yet the plan is a Seq Scan
SET max_parallel_workers_per_gather = 0;
SELECT count(*) FROM orders;  -- warm the cache
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE status = 'delivered';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE status = 'refunded';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE status = 'cancelled';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE status = 'pending';

-- What if we force the index? (diagnostics only)
SET enable_seqscan = off;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE status = 'delivered';
SET enable_bitmapscan = off;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE status = 'delivered';
RESET ALL;
