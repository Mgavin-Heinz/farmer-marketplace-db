-- =============================================================
-- Week 1 - Basic SELECT queries (Class Activity 1 + TC-01 to TC-05)
-- Run these one at a time in the pgAdmin Query Tool and
-- screenshot the output for the PM-02 test evidence document.
-- =============================================================

-- Literal SELECT (no table involved)
SELECT 'Hello', 123, NOW();


-- TC-01: all farmers, all columns
SELECT * FROM farmers;


-- Farmers in the Western Cape, alphabetically, with aliases
SELECT full_name AS "Farmer",
       farm_name AS "Farm",
       location  AS "Town"
  FROM farmers
 WHERE province_id = 2
 ORDER BY full_name;


-- TC-04: only currently available listings
SELECT product_name AS "Produce",
       price_per_kg AS "PricePerKg",
       quantity_kg  AS "AvailableKg"
  FROM produce_listings
 WHERE is_available = TRUE
 ORDER BY price_per_kg DESC;


-- TC-05: Fruit listings only (joined to categories)
SELECT pl.product_name AS "Produce",
       c.category_name AS "Category",
       pl.price_per_kg AS "PricePerKg"
  FROM produce_listings pl
  JOIN categories c ON c.category_id = pl.category_id
 WHERE pl.category_id = 2
 ORDER BY pl.product_name;


-- =============================================================
-- Negative tests - these are SUPPOSED to fail.
-- Run each on its own and screenshot the error message.
-- =============================================================

-- TC-02: duplicate email -> unique_violation
-- INSERT INTO farmers (full_name, email, phone_number, farm_name, location, province_id)
-- VALUES ('Duplicate Test', 'thabo@greenacres.co.za', '0700000000',
--         'Test Farm', 'Pretoria', 1);

-- TC-03: negative price -> check_violation
-- INSERT INTO produce_listings
--     (farmer_id, product_name, category_id, price_per_kg, quantity_kg, harvest_date)
-- VALUES (1, 'Cabbage', 1, -5.00, 50.00, '2026-08-01');
