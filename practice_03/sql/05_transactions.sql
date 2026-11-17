BEGIN;
SELECT category_id, name FROM categories
WHERE name IN ('Навушники', 'Смартфони', 'Планшети');

INSERT INTO products (sku, name, brand, category_id, price, stock)
VALUES 
    ('APL-APP3', 'AirPods Pro 3', 'Apple', 2, 11999.00, 42),
    ('SMS-S25-256', 'Galaxy S25 256GB', 'Samsung', 1, 35999.00, 20),
    ('GGL-PX10-128', 'Pixel 10 128GB', 'Google', 1, 34999.00, 15),
    ('LNV-TABP12', 'Tab P12', 'Lenovo', 5, 15499.50, 10)
ON CONFLICT (sku)  DO UPDATE 
SET 
    price = EXCLUDED.price, 
    stock = EXCLUDED.stock 
RETURNING sku, OLD.price AS old_price, NEW.price AS new_price; 

SAVEPOINT before_discontinue;

DELETE FROM products WHERE sku = 'JBL-T520BT';

ROLLBACK TO SAVEPOINT before_discontinue;

UPDATE products 
SET is_active = FALSE
WHERE sku = 'JBL-T520BT';

COMMIT;





