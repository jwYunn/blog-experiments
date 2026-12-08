-- Section 4 (3), Section 5 (2): correlated columns and CREATE STATISTICS
SET max_parallel_workers_per_gather = 0;
DROP TABLE IF EXISTS customers;
CREATE TABLE customers AS SELECT g AS id, 'name_' || g AS name, (random()*4)::int AS tier FROM generate_series(1,500000) g;
ALTER TABLE customers ADD PRIMARY KEY (id);
CREATE INDEX orders_city_idx ON orders (city);
ANALYZE customers; ANALYZE orders;
SELECT count(*) FILTER (WHERE city='city_kr_3') AS city_rows, count(*) FILTER (WHERE country='KR') AS kr_rows, count(*) FILTER (WHERE city='city_kr_3' AND country='KR') AS both_rows FROM orders;
EXPLAIN (ANALYZE, BUFFERS) SELECT count(*) FROM orders WHERE city = 'city_kr_3' AND country = 'KR';
EXPLAIN (ANALYZE, BUFFERS) SELECT c.tier, count(*) FROM orders o JOIN customers c ON c.id = o.customer_id WHERE o.city = 'city_kr_3' AND o.country = 'KR' GROUP BY c.tier;
\set q 'SELECT c.tier, count(*) FROM orders o JOIN customers c ON c.id = o.customer_id WHERE o.city = ''city_kr_3'' AND o.country = ''KR'' AND o.created_at >= ''2024-03-01'' AND o.created_at < ''2024-04-01'' GROUP BY c.tier'
EXPLAIN (ANALYZE, BUFFERS) :q;
EXPLAIN (ANALYZE, BUFFERS) :q;
CREATE STATISTICS orders_city_country (dependencies, mcv) ON city, country FROM orders;
ANALYZE orders;
EXPLAIN (ANALYZE, BUFFERS) :q;
EXPLAIN (ANALYZE, BUFFERS) :q;
SELECT dependencies FROM pg_stats_ext WHERE statistics_name = 'orders_city_country';
EXPLAIN SELECT count(*) FROM orders WHERE city = 'city_kr_3' AND country = 'KR';
EXPLAIN SELECT count(*) FROM orders WHERE city = 'city_kr_3' AND country = 'US';
