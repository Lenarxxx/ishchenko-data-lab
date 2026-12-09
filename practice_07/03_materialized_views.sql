-- Завдання 3. Матеріалізоване представлення

CREATE MATERIALIZED VIEW source_stats_mv AS
SELECT 
    source,
    COUNT(*) AS  events_cnt 
FROM events_flat 
GROUP BY source;

EXPLAIN ANALYZE 
SELECT
    source,
    COUNT(*) AS events_cnt 
FROM events_flat
GROUP BY SOURCE
ORDER BY events_cnt DESC;

-- Execution Time: 47.179 ms

EXPLAIN ANALYZE
SELECT 
    source,
    events_cnt
FROM source_stats_mv
ORDER BY events_cnt DESC;

-- Execution Time: 0.024 ms
-- Запит до source_stats_mv виконався швидше

-- Завдання 4. Застарілі дані

INSERT INTO site_events (event_id, user_id, event_type, event_time, product_id, properties)
VALUES (500001, 1234, 'page_view',   '2026-01-05 10:00', 15, '{"source": "tiktok", "campaign": "launch"}'),
       (500002, 1234, 'add_to_cart', '2026-01-05 10:02', 15, '{"source": "tiktok", "campaign": "launch"}'),
       (500003, 1234, 'checkout',    '2026-01-05 10:05', 15, '{"source": "tiktok", "campaign": "launch"}');

SELECT 
    source,
    COUNT(*) AS events_cnt    
FROM events_flat
WHERE source = 'tiktok'
GROUP BY source;

-- В результаті є tiktok

SELECT 
    source,
    events_cnt    
FROM source_stats_mv 
WHERE source = 'tiktok';

-- В результаті немає tiktok

REFRESH MATERIALIZED VIEW source_stats_mv;

SELECT 
    source,
    events_cnt    
FROM source_stats_mv 
WHERE source = 'tiktok';

-- В результаті є tiktok

-- Завдання 5.1. Унікальний індекс

REFRESH MATERIALIZED VIEW CONCURRENTLY source_stats_mv;

-- SQL Error [55000]: ERROR: cannot refresh materialized view "public.source_stats_mv" concurrently
-- Hint: Create a unique index with no WHERE clause on one or more columns of the materialized view.
  
CREATE UNIQUE INDEX source_stats_mv_key ON source_stats_mv (source);

-- Завдання 5.2. Нове джерело без зупинки дашборда

INSERT INTO site_events (event_id, user_id, event_type, event_time, product_id, properties)
VALUES (500004, 2001, 'page_view', '2026-01-06 18:30', 42, '{"source": "instagram", "campaign": "launch"}');

REFRESH MATERIALIZED VIEW CONCURRENTLY source_stats_mv;

SELECT 
    source,
    events_cnt 
FROM source_stats_mv
ORDER BY source;
    


