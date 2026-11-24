SET TIME ZONE 'UTC';

-- Завдання 1.1. Найбільші замовлення місяця

WITH average AS (
    SELECT AVG(o.total_amount) AS avg_amount
    FROM shop.orders AS o
    WHERE o.country_code = 'PL'
        AND o.created_at >= '2025-12-01'
        AND o.created_at < '2026-01-01'
)
SELECT
    o.order_id,
    o.created_at,
    o.total_amount,
    (
        SELECT ROUND(a.avg_amount, 2)
        FROM average AS a
    ) AS avg_amount
FROM shop.orders AS o
WHERE o.country_code = 'PL'
    AND o.created_at >= '2025-12-01'
    AND o.created_at < '2026-01-01'
    AND o.total_amount > 5 * (
        SELECT a.avg_amount
        FROM average AS a
    )
ORDER BY o.total_amount DESC, o.order_id;

            
-- Завдання 1.2. Повторні покупки за рік

WITH per_customer AS (
    SELECT
        p.customer_id,
        p.country_code,
        COUNT(*) AS orders_cnt
    FROM shop.orders AS p
    WHERE p.created_at >= '2025-01-01'
        AND p.created_at < '2026-01-01'
    GROUP BY p.country_code, p.customer_id
)
SELECT
    pr.country_code,
    COUNT(*) AS customers_cnt,
    COUNT(*) FILTER (WHERE pr.orders_cnt >= 2) AS repeat_customers_cnt,
    ROUND(AVG(pr.orders_cnt), 2) AS avg_orders
FROM per_customer AS pr
GROUP BY pr.country_code
ORDER BY pr.country_code;


-- Завдання 1.3. Покупці з поверненими посилками

SELECT c.customer_id,
        c.first_name,
        c.last_name,
        c.phone
FROM shop.customers c
WHERE 
    EXISTS (SELECT 1 FROM shop.orders AS o
    WHERE  o.customer_id  = c.customer_id 
    AND o.status = 'returned_to_sender'
    AND o.created_at >= '2025-11-01'
    AND o.created_at < '2025-12-01'
    AND o.country_code = 'UA')
ORDER BY c.customer_id;

-- Завдання 1.4. Товари, важчі за середній у своїй категорії

WITH category_avg AS (
    SELECT
        p.category_id,
        AVG(p.weight_kg) AS category_avg_weight
    FROM shop.products AS p
    WHERE p.category_id IN (8, 9)
    GROUP BY p.category_id
)

SELECT
    p.product_id,
    p.sku,
    p.name,
    p.category_id,
    p.weight_kg,
    ROUND((
        SELECT ca.category_avg_weight
        FROM category_avg AS ca
        WHERE ca.category_id = p.category_id
    ), 3) AS category_avg_weight
FROM shop.products AS p
WHERE p.category_id IN (8, 9)
    AND p.weight_kg > (
        SELECT ca.category_avg_weight
        FROM category_avg AS ca
        WHERE ca.category_id = p.category_id
    )
ORDER BY p.category_id, p.weight_kg DESC, p.product_id;


-- Завдання 1.5. Точки видачі без замовлень

SELECT
    pp.point_id,
    pp.point_type,
    pp.number,
    pp.address
FROM shop.pickup_points AS pp
JOIN shop.cities AS c ON c.city_id = pp.city_id
WHERE c.name = 'Ужгород'
    AND NOT EXISTS (SELECT 1 FROM shop.orders o
    WHERE o.created_at >= '2025-12-01'
        AND o.created_at < '2026-01-01'
        AND o.pickup_point_id = pp.point_id ) 
ORDER BY pp.point_id;


-- Завдання 1.6. Дні з продажами вище середнього

WITH daily_sales AS (
    SELECT
        DATE_TRUNC('day', o.created_at)::date AS order_date,
        COUNT(*) AS daily_count,
        SUM(o.total_amount) AS daily_amount
    FROM shop.orders AS o
    WHERE o.status <> 'cancelled'
        AND o.created_at >= '2025-12-01'
        AND o.created_at < '2026-01-01'
        AND o.country_code = 'PL'
    GROUP BY DATE_TRUNC('day', o.created_at)::date
)
SELECT
    ds.order_date,
    ds.daily_count AS orders_cnt,
    ds.daily_amount AS amount,
    ROUND((
        SELECT AVG(d.daily_amount)
        FROM daily_sales AS d
    ), 2) AS avg_daily_amount
FROM daily_sales AS ds
WHERE ds.daily_amount > (
    SELECT AVG(d.daily_amount)
    FROM daily_sales AS d
)
ORDER BY ds.order_date;

-- Завдання 1.7. Товари в розділах каталогу

WITH RECURSIVE tree AS (
    SELECT
        c2.category_id AS section_id,
        c2.name AS section_name,
        c2.category_id AS category_id
    FROM shop.categories AS c
    JOIN shop.categories AS c2
        ON c.category_id = c2.parent_id
    WHERE c.parent_id IS NULL

    UNION ALL

    SELECT
        t.section_id,
        t.section_name,
        c3.category_id
    FROM shop.categories AS c3
    JOIN tree AS t
        ON c3.parent_id = t.category_id
)
SELECT
    t.section_id,
    t.section_name,
    COUNT(p.product_id) AS products_cnt
FROM tree AS t
LEFT JOIN shop.products AS p
    ON p.category_id = t.category_id
GROUP BY
    t.section_id,
    t.section_name
ORDER BY
    products_cnt DESC,
    t.section_id;
