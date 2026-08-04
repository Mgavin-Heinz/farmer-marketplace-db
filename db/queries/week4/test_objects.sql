-- =============================================================
-- Week 4 - Testing views, routines and triggers
-- TC-18 to TC-22
-- Run each block on its own after loading db/functions/*.sql
-- =============================================================


-- -------------------------------------------------------------
-- Views
-- -------------------------------------------------------------

-- TC-18: only available listings appear
SELECT * FROM vw_available_listings ORDER BY farmer_name, product_name;

-- Proof: this must return 0 rows
SELECT COUNT(*) AS "ShouldBeZero"
  FROM vw_available_listings v
  JOIN produce_listings pl ON pl.listing_id = v.listing_id
 WHERE pl.is_available = FALSE;

SELECT * FROM vw_farmer_ratings    ORDER BY calculated_rating DESC;
SELECT * FROM vw_dashboard_summary;


-- -------------------------------------------------------------
-- Routines
-- -------------------------------------------------------------

-- TC-19: valid insert returns the new farmer_id
SELECT add_farmer('Nadia Isaacs', 'nadia@rivierplaas.co.za',
                  '0731112233', 'Rivier Plaas', 'Worcester', 2) AS new_farmer_id;

SELECT * FROM farmers WHERE email = 'nadia@rivierplaas.co.za';


-- Valid listing
SELECT add_listing(1, 'Carrots', 1, 14.50, 80.00, '2026-08-10', 'Bunched') AS new_listing_id;


-- Scalar UDF
SELECT get_full_name('Thabo', 'Mokoena')  AS "Combined",
       get_full_name('  Nomsa ', NULL)    AS "HandlesNull";


-- Table-valued UDF
SELECT * FROM get_farmer_listings(1);


-- -------------------------------------------------------------
-- Negative tests - each should RAISE EXCEPTION.
-- Run one at a time and screenshot the error.
-- -------------------------------------------------------------

-- TC-20: price of zero is rejected, no row inserted
-- SELECT add_listing(1, 'Carrots', 1, 0, 80.00, '2026-08-10');

-- Product name shorter than 3 characters
-- SELECT add_listing(1, 'Ca', 1, 14.50, 80.00, '2026-08-10');

-- Duplicate email
-- SELECT add_farmer('Copy Cat', 'nadia@rivierplaas.co.za',
--                   '0730000000', 'Copy Farm', 'Worcester', 2);


-- -------------------------------------------------------------
-- Triggers
-- -------------------------------------------------------------

-- TC-21: order larger than available stock is rejected by the
-- BEFORE INSERT trigger. Check the stock first, then exceed it.
SELECT listing_id, product_name, quantity_kg FROM produce_listings WHERE listing_id = 2;

-- INSERT INTO orders (buyer_id, listing_id, quantity_ordered, total_price, status_id)
-- VALUES (1, 2, 99999, 0, 1);          -- expect: order rejected

-- Valid order through the function instead
SELECT place_order(1, 2, 25.00, 'Weekly stock') AS new_order_id;

SELECT o.order_id, b.full_name, pl.product_name,
       o.quantity_ordered, o.total_price, os.status_name
  FROM orders o
  JOIN buyers b            ON b.buyer_id   = o.buyer_id
  JOIN produce_listings pl ON pl.listing_id = o.listing_id
  JOIN order_statuses os   ON os.status_id = o.status_id
 ORDER BY o.order_id DESC LIMIT 1;


-- TC-22: price change writes a price_history row automatically
SELECT COUNT(*) AS "BeforeCount" FROM price_history WHERE listing_id = 5;

UPDATE produce_listings SET price_per_kg = 17.99 WHERE listing_id = 5;

SELECT COUNT(*) AS "AfterCount" FROM price_history WHERE listing_id = 5;

SELECT * FROM price_history WHERE listing_id = 5 ORDER BY changed_at DESC;


-- Rating trigger: posting a review refreshes farmers.rating
SELECT farmer_id, full_name, rating FROM farmers WHERE farmer_id = 3;

INSERT INTO reviews (buyer_id, farmer_id, order_id, rating, comment)
VALUES (3, 3, 3, 5, 'Great sweet potatoes, well packed.');

SELECT farmer_id, full_name, rating FROM farmers WHERE farmer_id = 3;


-- -------------------------------------------------------------
-- Object inventory - useful screenshot for the submission
-- -------------------------------------------------------------

SELECT table_name AS "View"
  FROM information_schema.views
 WHERE table_schema = 'public'
 ORDER BY table_name;

SELECT routine_name AS "Routine", data_type AS "Returns"
  FROM information_schema.routines
 WHERE routine_schema = 'public'
 ORDER BY routine_name;

SELECT tgname AS "Trigger", tgrelid::regclass AS "OnTable"
  FROM pg_trigger
 WHERE NOT tgisinternal
 ORDER BY 2, 1;
