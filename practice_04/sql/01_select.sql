SET TIME ZONE 'UTC';

-- Завдання 1.1.

SELECT customer_id, first_name, last_name, phone, registered_at FROM shop.customers c 
WHERE c.country_code = 'PL' 
    AND email IS NULL
    AND c.registered_at >= '2025-12-01'
    AND c.registered_at < '2026-01-01'
ORDER BY registered_at DESC, customer_id;

-- Завдання 1.2.

SELECT product_id, sku, name, weight_kg FROM shop.products p 
WHERE (p.sku  ILIKE 'PHN-%' OR p.sku  ILIKE 'TAB-%')
    AND (name ILIKE '%Pro%' AND name NOT ILIKE '%Pro Max%')
ORDER BY p.weight_kg DESC, p.sku ;

-- Завдання 1.3.

SELECT DISTINCT country_code, payment_method, installments_count FROM shop.orders o 
ORDER BY country_code, payment_method, installments_count;

-- Завдання 1.4.


SELECT order_id, created_at, total_amount, payment_method FROM shop.orders o
WHERE country_code = 'UA'
    AND status = 'returned_to_sender'
    AND o.created_at >= '2025-01-01'
    AND o.created_at < '2026-01-01'
    ORDER BY total_amount DESC, o.order_id 
LIMIT 25 OFFSET 50;
    
