
-- Завдання 1. Історія дій користувача

EXPLAIN ANALYZE
SELECT event_id,
       event_type,
       event_time,
       product_id
FROM site_events
WHERE user_id = 1234
ORDER BY event_time;

-- Так, у плані є Parallel Seq Scan.

CREATE INDEX site_events_user_id_idx
ON site_events (user_id);

EXPLAIN ANALYZE
SELECT event_id,
       event_type,
       event_time,
       product_id
FROM site_events
WHERE user_id = 1234
ORDER BY event_time;

-- Ні, використано Bitmap Index Scan.


-- Завдання 2. Останні помилки оплати

EXPLAIN ANALYZE
SELECT event_id,
       user_id,
       event_time
FROM site_events
WHERE event_type = 'payment_failed'
ORDER BY event_time DESC
LIMIT 30;

-- Так, у плані є вузол Sort.

CREATE INDEX site_events_type_time_idx
ON site_events (event_type, event_time);

EXPLAIN ANALYZE
SELECT event_id,
       user_id,
       event_time
FROM site_events
WHERE event_type = 'payment_failed'
ORDER BY event_time DESC
LIMIT 30;

-- Ні, вузол Sort відсутній.


-- Завдання 3. Події за один день

CREATE INDEX site_events_event_time_idx
ON site_events (event_time);

EXPLAIN ANALYZE
SELECT event_id,
       user_id,
       event_type,
       event_time
FROM site_events
WHERE date(event_time) = '2025-11-28';

-- Умова на дату міститься у Filter.

EXPLAIN ANALYZE
SELECT event_id,
       user_id,
       event_type,
       event_time
FROM site_events
WHERE event_time >= '2025-11-28'
  AND event_time < '2025-11-29';

-- Умова на дату міститься в Index Cond.


-- Завдання 4. Компактний індекс на часі

CREATE INDEX site_events_event_time_brin
ON site_events USING BRIN (event_time);

SELECT pg_size_pretty(pg_relation_size('site_events_event_time_idx')) AS btree_size,
       pg_size_pretty(pg_relation_size('site_events_event_time_brin')) AS brin_size;

-- BRIN менший за B-tree.


-- Завдання 5. Пошук за кампанією

EXPLAIN ANALYZE
SELECT event_id,
       user_id,
       event_type,
       event_time
FROM site_events
WHERE properties @> '{"campaign": "black_friday"}';

-- Так, у плані є Parallel Seq Scan.

CREATE INDEX site_events_properties_idx
ON site_events USING GIN (properties);

EXPLAIN ANALYZE
SELECT event_id,
       user_id,
       event_type,
       event_time
FROM site_events
WHERE properties @> '{"campaign": "black_friday"}';

-- Ні, використано Bitmap Index Scan.
