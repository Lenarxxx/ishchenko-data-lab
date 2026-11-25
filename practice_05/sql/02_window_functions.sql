SET TIME ZONE 'UTC';

-- Завдання 2.1. Частка замовлення в денній виручці

SELECT
    order_id,
    created_at::date AS order_date,
    total_amount,
    SUM(total_amount) OVER (
        PARTITION BY created_at::date
    ) AS day_amount,
    ROUND(
        total_amount / NULLIF(
            SUM(total_amount) OVER (
                PARTITION BY created_at::date
            ), 0
        ) * 100, 2
    ) AS share_pct
FROM shop.orders
WHERE country_code = 'PL'
    AND created_at >= '2025-12-01'
    AND created_at < '2025-12-04'
    AND status <> 'cancelled'
ORDER BY order_date, share_pct DESC, order_id;


-- Завдання 2.2. Виручка від початку місяця

SELECT
    country_code,
    created_at::date AS order_date,
    SUM(total_amount) AS amount,
    SUM(SUM(total_amount)) OVER (
        PARTITION BY country_code
        ORDER BY created_at::date
    ) AS running_amount
FROM shop.orders
WHERE created_at >= '2025-12-01'
    AND created_at < '2026-01-01'
    AND status <> 'cancelled'
GROUP BY country_code, order_date
ORDER BY country_code, order_date;


-- Завдання 2.3. Ковзне середнє за тиждень

SELECT
    created_at::date AS order_date,
    SUM(total_amount) AS amount,
    ROUND(
        AVG(SUM(total_amount)) OVER (
            ORDER BY created_at::date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ), 2
    ) AS avg_7d
FROM shop.orders
WHERE created_at >= '2025-12-01'
    AND created_at < '2026-01-01'
    AND status <> 'cancelled'
    AND country_code = 'PL'
GROUP BY order_date
ORDER BY order_date;


-- Завдання 2.4. Перша й остання ціна року

SELECT
    pp.product_id,
    pp.valid_from,
    pp.price,
    FIRST_VALUE(pp.price) OVER (
        PARTITION BY pp.product_id
        ORDER BY pp.valid_from
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS first_price,
    LAST_VALUE(pp.price) OVER (
        PARTITION BY pp.product_id
        ORDER BY pp.valid_from
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS last_price
FROM shop.product_prices AS pp
JOIN shop.products AS p
    ON p.product_id = pp.product_id
WHERE pp.country_code = 'PL'
    AND p.category_id = 9
    AND pp.valid_from >= '2025-01-01'
    AND pp.valid_from < '2026-01-01'
    AND pp.price IS NOT NULL
ORDER BY pp.product_id, pp.valid_from;


-- Завдання 2.5. Рейтинг ноутбуків за вагою

SELECT
    product_id,
    name,
    weight_kg,
    RANK() OVER (
        ORDER BY weight_kg
    ) AS weight_rank,
    DENSE_RANK() OVER (
        ORDER BY weight_kg
    ) AS weight_dense_rank
FROM shop.products
WHERE category_id = 8
ORDER BY weight_kg, product_id;


-- Завдання 2.6. Зміна виручки від місяця до місяця

WITH monthly AS (
    SELECT
        country_code,
        DATE_TRUNC('month', created_at)::date AS month,
        SUM(total_amount) AS amount
    FROM shop.orders
    WHERE created_at >= '2025-01-01'
        AND created_at < '2026-01-01'
        AND status <> 'cancelled'
    GROUP BY country_code, month
),
with_prev AS (
    SELECT
        country_code,
        month,
        amount,
        LAG(amount) OVER (
            PARTITION BY country_code
            ORDER BY month
        ) AS prev_amount
    FROM monthly
)
SELECT
    country_code,
    month,
    amount,
    prev_amount,
    ROUND(
        (amount - prev_amount) / NULLIF(prev_amount, 0) * 100, 1
    ) AS change_pct
FROM with_prev
ORDER BY country_code, month;


-- Завдання 2.7. Три найпопулярніші товари кожної категорії

WITH product_sales AS (
    SELECT
        p.category_id,
        c.name AS category_name,
        p.product_id,
        p.name AS product_name,
        SUM(oi.quantity) AS units_sold
    FROM shop.order_items AS oi
    JOIN shop.orders AS o
        ON o.order_id = oi.order_id
    JOIN shop.products AS p
        ON p.product_id = oi.product_id
    JOIN shop.categories AS c
        ON c.category_id = p.category_id
    WHERE o.status <> 'cancelled'
        AND o.created_at >= '2025-12-01'
        AND o.created_at < '2026-01-01'
        AND o.country_code = 'UA'
    GROUP BY p.category_id, c.name, p.product_id, p.name
),
ranked_products AS (
    SELECT
        category_id,
        category_name,
        product_id,
        product_name,
        ROW_NUMBER() OVER (
            PARTITION BY category_id
            ORDER BY units_sold DESC, product_id
        ) AS place,
        units_sold
    FROM product_sales
)
SELECT
    category_id,
    category_name,
    place,
    product_id,
    product_name,
    units_sold
FROM ranked_products
WHERE place <= 3
ORDER BY category_id, place;


-- Завдання 2.8. Останній оплачений внесок розстрочки

WITH ranked_payments AS (
    SELECT
        order_id,
        payment_id,
        installment_no,
        amount,
        created_at,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY created_at DESC, payment_id DESC
        ) AS rn
    FROM shop.payments
    WHERE status = 'succeeded'
        AND payment_type = 'payment'
)
SELECT
    o.order_id,
    rp.payment_id,
    rp.installment_no,
    rp.amount,
    rp.created_at
FROM shop.orders AS o
JOIN ranked_payments AS rp
    ON rp.order_id = o.order_id
WHERE o.country_code = 'PL'
    AND o.created_at >= '2025-10-01'
    AND o.created_at < '2025-11-01'
    AND rp.rn = 1
    AND o.payment_method = 'installments'
ORDER BY o.order_id;
