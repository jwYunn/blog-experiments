-- Section 3 (5): Index Only Scan and the visibility map
CREATE EXTENSION IF NOT EXISTS pg_visibility;
ALTER TABLE orders SET (autovacuum_enabled = off);  -- keep autovacuum from restoring the VM mid-experiment
SET max_parallel_workers_per_gather = 0;
SELECT * FROM pg_visibility_map_summary('orders');
EXPLAIN (ANALYZE, BUFFERS) SELECT count(*) FROM orders WHERE customer_id <= 25000;
EXPLAIN (ANALYZE, BUFFERS) SELECT count(*) FROM orders WHERE customer_id <= 25000;
UPDATE orders SET amount = amount + 1 WHERE id % 20 = 0;
SELECT * FROM pg_visibility_map_summary('orders');
EXPLAIN (ANALYZE, BUFFERS) SELECT count(*) FROM orders WHERE customer_id <= 25000;
EXPLAIN (ANALYZE, BUFFERS) SELECT count(*) FROM orders WHERE customer_id <= 25000;
VACUUM orders;
SELECT * FROM pg_visibility_map_summary('orders');
EXPLAIN (ANALYZE, BUFFERS) SELECT count(*) FROM orders WHERE customer_id <= 25000;
