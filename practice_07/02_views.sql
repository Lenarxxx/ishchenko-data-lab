-- Завдання 1. Джерело трафіку як колонка

CREATE VIEW events_flat AS
SELECT
    event_id,
    user_id,
    event_type,
    event_time,
    product_id,
    properties ->> 'source' AS source 
FROM site_events;

SELECT
    source,
    COUNT(*) AS events_cnt 
FROM events_flat
GROUP BY SOURCE
ORDER BY events_cnt DESC;

EXPLAIN 
SELECT
    source,
    COUNT(*) AS events_cnt 
FROM events_flat
GROUP BY SOURCE
ORDER BY events_cnt DESC;

-- База читає таблицю site_events, а не представлення events_flat.

-- Завдання 2. Події за днями

CREATE VIEW daily_events AS
SELECT 
    event_time::date AS event_date,
    event_type,
    COUNT(*) AS events_cnt 
FROM site_events
GROUP BY event_type, event_date;

SELECT
    event_date,
    event_type,
    events_cnt 
FROM daily_events
WHERE event_date >= '2025-11-28'
    AND event_date < '2025-12-01'
    ORDER BY event_date, event_type;


