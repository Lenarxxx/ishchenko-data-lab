BEGIN; 
    CREATE TABLE categories (
        category_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
        name text NOT NULL UNIQUE);

    INSERT INTO categories (name)
    SELECT DISTINCT category 
    FROM products
    RETURNING category_id, name;
    
    ALTER TABLE products ADD COLUMN 
        category_id bigint REFERENCES categories (category_id) ON DELETE RESTRICT;
    
    UPDATE products AS p 
    SET category_id = c.category_id
    FROM categories AS c
    WHERE p.category = c.name;
    
    ALTER TABLE products ALTER COLUMN category_id SET NOT NULL;
    
    ALTER TABLE products DROP COLUMN category;
    
COMMIT;
    
