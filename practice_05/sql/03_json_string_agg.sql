SET TIME ZONE 'UTC';

-- Завдання 3.1. Характеристики ноутбуків

SELECT
    product_id,
    name,
    COALESCE(attributes ->> 'chip', attributes ->> 'cpu') AS processor,
    (attributes ->> 'ram_gb')::int AS ram_gb,
    (attributes ->> 'storage_gb')::int AS storage_gb,
    (attributes ->> 'screen_in')::float AS screen_in
FROM shop.products
WHERE category_id = 8
ORDER BY ram_gb DESC, storage_gb DESC, product_id;


-- Завдання 3.2. Великі планшети

SELECT
    product_id,
    name,
    attributes ->> 'chip' AS chip,
    (attributes ->> 'screen_in')::float AS screen_in,
    (attributes ->> 'storage_gb')::int AS storage_gb
FROM shop.products
WHERE category_id = 9
    AND (attributes ->> 'screen_in')::float >= 11
    AND (attributes ->> 'storage_gb')::int >= 256
ORDER BY screen_in DESC, storage_gb DESC, product_id;


-- Завдання 3.3. Годинники з мобільним звʼязком

SELECT
    product_id,
    name,
    attributes ->> 'color' AS color
FROM shop.products
WHERE category_id = 4
    AND (
        attributes @> '{"lte": true}'
        OR attributes @> '{"cellular": true}'
    )
ORDER BY product_id;


-- Завдання 3.4. Картки зовнішніх SSD для партнера

SELECT
    p.product_id,
    JSONB_BUILD_OBJECT(
        'sku', p.sku,
        'name', p.name,
        'brand', b.name,
        'storage_gb', p.attributes -> 'storage_gb',
        'read_mbps', p.attributes -> 'read_mbps',
        'interface', p.attributes -> 'interface'
    ) AS card
FROM shop.products AS p
JOIN shop.brands AS b
    ON b.brand_id = p.brand_id
WHERE p.category_id = 22
ORDER BY p.product_id;


-- Завдання 3.5. Склад замовлення одним рядком

SELECT
    o.order_id,
    COUNT(oi.product_id) AS items_cnt,
    STRING_AGG(p.name, '; ' ORDER BY p.sku) AS products
FROM shop.orders AS o
JOIN shop.order_items AS oi
    ON oi.order_id = o.order_id
JOIN shop.products AS p
    ON p.product_id = oi.product_id
WHERE o.created_at >= '2025-12-24'
    AND o.created_at < '2025-12-25'
    AND o.country_code = 'PL'
GROUP BY o.order_id
ORDER BY o.order_id;


-- Завдання 3.6. Категорії кожного бренду

SELECT
    b.brand_id,
    b.name AS brand_name,
    COUNT(p.product_id) AS products_cnt,
    STRING_AGG(DISTINCT c.name, ', ' ORDER BY c.name) AS categories
FROM shop.brands AS b
JOIN shop.products AS p
    ON p.brand_id = b.brand_id
JOIN shop.categories AS c
    ON p.category_id = c.category_id
GROUP BY b.brand_id, b.name
ORDER BY b.brand_id;