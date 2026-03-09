DELIMITER $$

CREATE PROCEDURE GenerateEcommerceData()
BEGIN
    DECLARE i INT DEFAULT 1;
    
    -- Step 1: Seed 1000 Users and Products
    WHILE i <= 1000 DO
        INSERT INTO users (email, full_name) VALUES (CONCAT('user', i, '@example.com'), CONCAT('User ', i));
        INSERT INTO products (sku, name, price) VALUES (CONCAT('SKU-', i), CONCAT('Product ', i), RAND() * 100);
        SET i = i + 1;
    END WHILE;

    -- Step 2: Generate Orders, Items, and Heavy Reviews
    SET i = 1;
    -- Running this 150,000 times with a 6KB review text should push us near 1GB
    WHILE i <= 150000 DO
        -- Create an order for a random user
        INSERT INTO orders (user_id, total_amount) VALUES (FLOOR(1 + RAND() * 1000), RAND() * 500);
        
        -- Add an item to that order
        INSERT INTO order_items (order_id, product_id, quantity, price_at_time) 
        VALUES (LAST_INSERT_ID(), FLOOR(1 + RAND() * 1000), 1, 19.99);

        -- Add a massively heavy review to bloat the database size
        INSERT INTO product_reviews (product_id, user_id, rating, review_text)
        VALUES (
            FLOOR(1 + RAND() * 1000), 
            FLOOR(1 + RAND() * 1000), 
            FLOOR(1 + RAND() * 5), 
            REPEAT('GREAT-PRODUCT-WOULD-BUY-AGAIN-', 200) -- ~6000 bytes per review
        );
        
        SET i = i + 1;
        
        -- Commit in batches so we don't lock up your local MySQL memory
        IF MOD(i, 5000) = 0 THEN
            COMMIT;
        END IF;
    END WHILE;
END$$

DELIMITER ;

-- Execute the data build (Grab a coffee, this will take a few minutes)
CALL GenerateEcommerceData();