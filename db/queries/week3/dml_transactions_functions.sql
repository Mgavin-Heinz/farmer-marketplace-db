-- =============================================================
-- Week 3 - DML, transactions and built-in functions
-- TC-12 to TC-17
-- Run each block on its own in the pgAdmin Query Tool.
-- =============================================================


-- -------------------------------------------------------------
-- 1. INSERT  (TC-12)
-- -------------------------------------------------------------

INSERT INTO farmers (full_name, email, phone_number, farm_name, location, province_id)
VALUES
    ('Lerato Khumalo', 'lerato@veldfarm.co.za',   '0723334444',
     'Veld Farm',       'Bethlehem',   7),
    ('Johan Steyn',    'johan@karoogroen.co.za',  '0716667777',
     'Karoo Groen',     'Graaff-Reinet', 9),
    ('Zanele Mabaso',  'zanele@ithembafarm.co.za','0788889999',
     'Ithemba Farm',    'Nelspruit',   5);

INSERT INTO produce_listings (farmer_id, product_name, category_id,
                              price_per_kg, quantity_kg, harvest_date, description)
VALUES
    (6, 'Potatoes',   1, 11.50, 400.00, '2026-08-05', 'Washed, 10kg bags'),
    (6, 'Onions',     1,  9.75, 350.00, '2026-08-05', NULL),
    (7, 'Lucerne',    3,  6.40, 800.00, '2026-07-18', 'Baled'),
    (8, 'Bananas',    2, 26.00, 150.00, '2026-08-02', 'Ripening room ready'),
    (8, 'Macadamias', 5, 95.00,  60.00, '2026-07-12', 'Cracked, grade 1');

-- Confirm the generated IDs
SELECT farmer_id, full_name, created_at FROM farmers ORDER BY farmer_id DESC LIMIT 3;


-- -------------------------------------------------------------
-- 2. UPDATE  (TC-13)
-- -------------------------------------------------------------

UPDATE farmers
   SET location = 'Clarens'
 WHERE email = 'lerato@veldfarm.co.za';

UPDATE produce_listings
   SET price_per_kg = 20.00
 WHERE listing_id = 1;

SELECT listing_id, product_name, price_per_kg FROM produce_listings WHERE listing_id = 1;


-- -------------------------------------------------------------
-- 3. Soft delete  (TC-14, FR-01.8)
-- Listings whose harvest is more than 30 days old are closed,
-- not removed - the row survives for reporting and order history.
-- -------------------------------------------------------------

UPDATE produce_listings
   SET is_available = FALSE
 WHERE harvest_date < CURRENT_DATE - INTERVAL '30 days'
   AND is_available = TRUE;

SELECT listing_id, product_name, harvest_date, is_available
  FROM produce_listings
 ORDER BY is_available, harvest_date;


-- -------------------------------------------------------------
-- 4. Transactions  (TC-15, NFR-02)
-- -------------------------------------------------------------

-- 4a. Successful path: price change plus its history row, committed together
--
-- NOTE: this manual INSERT is the Week 3 way of doing it. Once the
-- Week 4 trigger trg_log_price_change exists, the UPDATE alone
-- writes the history row, and running this block would log the
-- change twice. After Week 4, drop the INSERT from this block.
BEGIN;

    UPDATE produce_listings
       SET price_per_kg = 24.00
     WHERE listing_id = 3;

    INSERT INTO price_history (listing_id, old_price, new_price, changed_by)
    VALUES (3, 45.00, 24.00, CURRENT_USER);

COMMIT;

SELECT * FROM price_history WHERE listing_id = 3;


-- 4b. Failure path: the second statement violates a CHECK, so
-- ROLLBACK discards the first one too. Verify afterwards that
-- the price is unchanged and no history row was written.
BEGIN;

    UPDATE produce_listings
       SET price_per_kg = 30.00
     WHERE listing_id = 4;

    -- This fails: price_per_kg must be > 0
    UPDATE produce_listings
       SET price_per_kg = -1.00
     WHERE listing_id = 4;

ROLLBACK;

SELECT listing_id, price_per_kg FROM produce_listings WHERE listing_id = 4;


-- -------------------------------------------------------------
-- 5. Built-in functions
-- -------------------------------------------------------------

-- String functions
SELECT product_name          AS "Produce",
       LENGTH(product_name)  AS "NameLength",
       UPPER(product_name)   AS "Upper",
       LEFT(product_name, 3) AS "Prefix"
  FROM produce_listings
 ORDER BY LENGTH(product_name) DESC;


-- Date functions - days since harvest
SELECT product_name                              AS "Produce",
       harvest_date                              AS "Harvested",
       CURRENT_DATE - harvest_date               AS "DaysSinceHarvest",
       AGE(CURRENT_DATE, harvest_date)           AS "Age",
       DATE_PART('month', harvest_date)          AS "HarvestMonth"
  FROM produce_listings
 ORDER BY harvest_date;


-- TC-17: revenue per category
SELECT c.category_name                        AS "Category",
       COUNT(pl.listing_id)                   AS "Listings",
       ROUND(AVG(pl.price_per_kg), 2)         AS "AvgPricePerKg",
       SUM(pl.price_per_kg * pl.quantity_kg)  AS "TotalStockValue"
  FROM produce_listings pl
  JOIN categories c ON c.category_id = pl.category_id
 GROUP BY c.category_name
 HAVING COUNT(pl.listing_id) > 0
 ORDER BY "TotalStockValue" DESC;


-- COALESCE for missing descriptions
SELECT product_name                                AS "Produce",
       COALESCE(description, 'No description') AS "Description"
  FROM produce_listings
 ORDER BY product_name;


-- Type conversion / casting
SELECT '2026-08-15'::DATE                             AS "CastWithColons",
       CAST('2026-08-15' AS DATE)                     AS "CastWithKeyword",
       ('2026-08-15'::DATE - CURRENT_DATE)            AS "DaysAway",
       (price_per_kg * quantity_kg)::NUMERIC(12,2)    AS "StockValue",
       price_per_kg::TEXT || ' per kg'                AS "PriceLabel"
  FROM produce_listings
 ORDER BY listing_id
 LIMIT 5;


-- -------------------------------------------------------------
-- 6. Negative test  (TC-16) - run alone, expect a check_violation
-- -------------------------------------------------------------

-- UPDATE produce_listings SET quantity_kg = -2 WHERE listing_id = 1;
