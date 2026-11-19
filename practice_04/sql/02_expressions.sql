SET TIME ZONE 'UTC';

-- Завдання 2.1.

SELECT 
    order_id, 'Замовлення № ' || order_id as order_label,
    date(created_at) AS order_date,
    total_amount,
    installments_count,
    ROUND(total_amount/installments_count ,2) AS monthly_payment,
    ROUND (installments_count/12.0, 2) AS term_years,
    CASE
        WHEN installments_count <= 4 THEN 'короткий'
        WHEN installments_count <= 6 THEN 'середній'
        ELSE 'довгий'
    END
    AS term_group
    FROM shop.orders 
    WHERE country_code = 'PL'
        AND created_at >= '2025-12-01'
        AND created_at < '2026-01-01'
        AND payment_method = 'installments'
    ORDER BY monthly_payment DESC, order_id;

-- Завдання 2.2.

SELECT 
    shipment_id,  
    order_id,
    tracking_number,
    date(shipped_at) AS shipped_date,
    date(arrived_at) - date(shipped_at)  AS transit_days,
    CASE 
        WHEN returned_at IS NOT NULL THEN 'повернено'
        WHEN received_at IS NOT NULL THEN 'отримано'
        WHEN arrived_at IS NOT NULL THEN  'очікує отримання'
        WHEN shipped_at IS NOT NULL THEN 'у дорозі'
        ELSE 'не відправлено'
    END
    AS state,
    COALESCE(returned_at, received_at, arrived_at, shipped_at, created_at)
    AS last_event_at
FROM shop.shipments  
    WHERE created_at >= '2025-12-25'
        AND created_at < '2026-01-01'
ORDER BY last_event_at DESC, shipment_id;

-- Завдання 2.3.

SELECT 
    customer_id,
    UPPER(first_name) || ' ' || UPPER(last_name) AS full_name,
    COALESCE (email, phone) AS contact,
    CASE
        WHEN email IS NOT NULL THEN 'email'
        ELSE 'телефон'
    END
    AS contact_type,
    EXTRACT(YEAR FROM birth_date)::int AS birth_year,
    current_date - date(registered_at) AS days_registered
FROM shop.customers
    WHERE country_code = 'UA'
    AND (email ILIKE '%@ukr.net' OR email IS NULL)
    AND registered_at >= '2025-12-01'
    AND registered_at < '2026-01-01'
    ORDER BY registered_at, customer_id;

