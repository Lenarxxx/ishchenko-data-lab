-- 1.  ERROR: duplicate key value violates unique constraint customers_email_key
INSERT INTO customers (email, full_name, country, city)
VALUES ('olena.koval@example.com', 'Тестовий покупець', 'UA', 'Дніпро');

-- 2. ERROR: new row for relation "products" violates check constraint products_price_check
INSERT INTO products (sku, name, brand, category, price)
VALUES ('TEST-ZERO-PRICE', 'Тестовий товар', 'Test Brand', 'Смартфони', 0);

-- 3. ERROR: insert or update on table "order_items" violates foreign key constraint order_items_product_id_fkey
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (1, 25, 1, 1000.00);

-- 4.ERROR: duplicate key value violates unique constraint order_items_pkey
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (1, 21, 2, 18999.05);

-- 5. ERROR: new row for relation "orders" violates check constraint orders_status_check
UPDATE orders
SET status = 'returned'
WHERE order_id = 1;

-- 6. ERROR: update or delete on table "customers" violates RESTRICT setting of foreign key constraint orders_customer_id_fkey
DELETE FROM customers
WHERE customer_id = 1;