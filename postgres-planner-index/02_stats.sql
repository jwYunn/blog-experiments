-- Section 2: the numbers the planner sees
SELECT relpages, reltuples FROM pg_class WHERE relname = 'orders';

SELECT most_common_vals, most_common_freqs, correlation
FROM pg_stats WHERE tablename = 'orders' AND attname = 'status';

SELECT histogram_bounds FROM pg_stats
WHERE tablename = 'orders' AND attname = 'customer_id';

SELECT attname, n_distinct, correlation
FROM pg_stats WHERE tablename = 'orders' ORDER BY attname;

-- Check the histogram estimate: compare estimated rows with a hand calculation
SET max_parallel_workers_per_gather = 0;
EXPLAIN SELECT sum(amount) FROM orders WHERE customer_id <= 150000;
