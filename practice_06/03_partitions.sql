
-- Завдання 6.1. Таблиця за кварталами

CREATE TABLE events_by_quarter (
    event_id bigint NOT NULL,
    user_id integer NOT NULL,
    event_type text NOT NULL,
    event_time timestamp NOT NULL,
    product_id integer NOT NULL,
    properties jsonb NOT NULL,
    PRIMARY KEY (event_id, event_time)
)
PARTITION BY RANGE (event_time);

CREATE TABLE events_2025_q1 PARTITION OF events_by_quarter
    FOR VALUES FROM ('2025-01-01') TO ('2025-04-01');

CREATE TABLE events_2025_q2 PARTITION OF events_by_quarter
    FOR VALUES FROM ('2025-04-01') TO ('2025-07-01');

CREATE TABLE events_2025_q3 PARTITION OF events_by_quarter
    FOR VALUES FROM ('2025-07-01') TO ('2025-10-01');

CREATE TABLE events_2025_q4 PARTITION OF events_by_quarter
    FOR VALUES FROM ('2025-10-01') TO ('2026-01-01');

INSERT INTO events_by_quarter
SELECT *
FROM site_events;

SELECT tableoid::regclass::text AS partition_name,
       COUNT(*) AS events_cnt
FROM events_by_quarter
GROUP BY partition_name
ORDER BY partition_name;


-- Завдання 6.2. Відсікання партицій

EXPLAIN ANALYZE
SELECT event_type,
       COUNT(*) AS events_cnt
FROM events_by_quarter
WHERE event_time >= '2025-03-01'
  AND event_time < '2025-04-01'
GROUP BY event_type;

-- 1 партиція: events_2025_q1.

EXPLAIN ANALYZE
SELECT event_type,
       COUNT(*) AS events_cnt
FROM events_by_quarter
GROUP BY event_type;

-- 4 партиції: events_2025_q1, events_2025_q2, events_2025_q3, events_2025_q4.
