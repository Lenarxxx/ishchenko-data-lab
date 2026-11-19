SET TIME ZONE 'UTC';

-- Завдання 4.1.

SELECT 
c.name AS country,
b.name AS brand,
COUNT(DISTINCT o.order_id) AS orders_cnt,
SUM(oi.quantity) AS units_sold,
SUM(oi.quantity * oi.unit_price) AS revenue 
FROM shop.countries c 
JOIN shop.orders o ON o.country_code = c.country_code
JOIN shop.order_items oi ON oi.order_id = o.order_id 
JOIN shop.products p ON p.product_id = oi.product_id 
JOIN shop.brands b ON b.brand_id = p.brand_id 
WHERE o.status = 'received'
    AND o.created_at >= '2025-10-01'
    AND o.created_at < '2026-01-01'
GROUP BY country, brand
ORDER BY country, revenue DESC, brand;

-- Завдання 4.2.

SELECT  
p.product_id,
p.sku,
p.name,
b.name AS brand,
c.name AS category 
FROM shop.products p 
JOIN shop.brands b ON b.brand_id = p.brand_id 
JOIN shop.categories c ON c.category_id = p.category_id 
LEFT JOIN shop.order_items oi ON oi.product_id = p.product_id 
WHERE oi.product_id  IS NULL 
ORDER BY p.product_id;

-- Завдання 4.3.

SELECT 
c.category_id, 
c.name AS category ,
pa.name AS parent,
COUNT(p.product_id) AS products_cnt 
FROM shop.categories c 
LEFT JOIN shop.categories pa ON pa.category_id = c.parent_id 
LEFT JOIN shop.products p ON p.category_id = c.category_id 
GROUP BY c.category_id, c.name, pa.name
ORDER BY c.category_id;

-- Завдання 4.4.

SELECT 
c.name AS country,
c2.name AS carrier,
COUNT(o.order_id) AS orders_cnt
FROM shop.countries c 
CROSS JOIN shop.carriers c2
LEFT JOIN shop.orders o ON o.country_code = c.country_code 
    AND o.carrier_id = c2.carrier_id 
    AND o.created_at >= '2025-12-01'
    AND o.created_at < '2026-01-01'
GROUP BY c.name, c2.name
ORDER BY country, carrier;

