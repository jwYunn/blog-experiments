-- Generate 5M synthetic orders (post section 1)
DROP TABLE IF EXISTS orders;
CREATE TABLE orders (
  id          bigint PRIMARY KEY,
  customer_id int     NOT NULL,
  status      text    NOT NULL,
  city        text    NOT NULL,
  country     text    NOT NULL,
  amount      int     NOT NULL,
  created_at  timestamptz NOT NULL
);
SELECT setseed(0.42);
INSERT INTO orders
SELECT g,
       (random()*499999)::int + 1,
       CASE WHEN r < 0.90  THEN 'delivered'
            WHEN r < 0.96  THEN 'shipped'
            WHEN r < 0.99  THEN 'pending'
            WHEN r < 0.9999 THEN 'cancelled'
            ELSE 'refunded' END,
       c.city, c.country,
       (random()*100000)::int,
       timestamptz '2024-01-01' + (g * interval '6 seconds')
FROM generate_series(1, 5000000) g,
     LATERAL (SELECT random() + 0*g AS r, (random()*99 + 0*g)::int AS ci) x,
     LATERAL (SELECT CASE WHEN x.ci < 10 THEN 'KR' WHEN x.ci < 40 THEN 'US' WHEN x.ci < 70 THEN 'JP' ELSE 'DE' END AS country,
                     CASE WHEN x.ci < 10 THEN 'city_kr_' || (x.ci % 10)
                          WHEN x.ci < 40 THEN 'city_us_' || (x.ci % 30)
                          WHEN x.ci < 70 THEN 'city_jp_' || (x.ci % 30)
                          ELSE 'city_de_' || (x.ci % 30) END AS city) c;
CREATE INDEX orders_status_idx      ON orders (status);
CREATE INDEX orders_customer_idx    ON orders (customer_id);
CREATE INDEX orders_created_idx     ON orders (created_at);
VACUUM ANALYZE orders;
SELECT relpages, reltuples FROM pg_class WHERE relname='orders';
SELECT pg_size_pretty(pg_relation_size('orders'));
