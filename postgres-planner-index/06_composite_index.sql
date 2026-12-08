-- Section 5 (3): column order in a composite index
SET max_parallel_workers_per_gather = 0;
CREATE INDEX orders_status_created_idx ON orders (status, created_at);
CREATE INDEX orders_created_status_idx ON orders (created_at, status);
ANALYZE orders;
SELECT relname, pg_size_pretty(pg_relation_size(oid)) FROM pg_class WHERE relname LIKE 'orders_%_idx';
\set q 'SELECT count(*) FROM orders WHERE status = ''pending'' AND created_at >= ''2024-03-01'' AND created_at < ''2024-04-01'''
-- Isolate each index: inside a transaction, keep only one and drop the rest
BEGIN;
DROP INDEX orders_created_status_idx; DROP INDEX orders_created_idx; DROP INDEX orders_status_idx;
EXPLAIN (ANALYZE, BUFFERS) :q;
EXPLAIN (ANALYZE, BUFFERS) :q;
ROLLBACK;
BEGIN;
DROP INDEX orders_status_created_idx; DROP INDEX orders_created_idx; DROP INDEX orders_status_idx;
EXPLAIN (ANALYZE, BUFFERS) :q;
EXPLAIN (ANALYZE, BUFFERS) :q;
ROLLBACK;
DROP INDEX IF EXISTS orders_status_created_idx; DROP INDEX IF EXISTS orders_created_status_idx;
