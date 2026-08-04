-- =============================================================
-- Week 2 - Filtering, sorting, joins and set operators
-- TC-06 to TC-11
-- Run each block on its own in the pgAdmin Query Tool and
-- screenshot the grid for the test evidence document.
-- =============================================================


-- -------------------------------------------------------------
-- Filtering & sorting
-- -------------------------------------------------------------

-- TC-08: listings priced between R10 and R50
SELECT product_name AS "Produce",
       price_per_kg AS "PricePerKg"
  FROM produce_listings
 WHERE price_per_kg BETWEEN 10 AND 50
 ORDER BY price_per_kg;


-- Product names starting with a given letter
SELECT product_name AS "Produce",
       harvest_date AS "Harvested"
  FROM produce_listings
 WHERE product_name LIKE 'S%'
 ORDER BY product_name;


-- Newest harvest first, aliased price column
SELECT product_name AS "Produce",
       price_per_kg AS "PricePerKg",
       harvest_date AS "HarvestDate"
  FROM produce_listings
 ORDER BY harvest_date DESC;


-- -------------------------------------------------------------
-- Joins
-- -------------------------------------------------------------

-- TC-06: three-table INNER JOIN - listing, farmer, category
SELECT pl.product_name  AS "Produce",
       f.full_name      AS "Farmer",
       p.province_name  AS "Province",
       c.category_name  AS "Category",
       pl.price_per_kg  AS "PricePerKg"
  FROM produce_listings pl
  INNER JOIN farmers    f ON f.farmer_id   = pl.farmer_id
  INNER JOIN categories c ON c.category_id = pl.category_id
  INNER JOIN provinces  p ON p.province_id = f.province_id
 ORDER BY f.full_name, pl.product_name;


-- TC-07: LEFT JOIN - every farmer, including those with no listings
-- (NULLs in the listing columns prove the join type)
SELECT f.full_name     AS "Farmer",
       f.farm_name     AS "Farm",
       pl.product_name AS "Produce",
       pl.price_per_kg AS "PricePerKg"
  FROM farmers f
  LEFT JOIN produce_listings pl ON pl.farmer_id = f.farmer_id
 ORDER BY f.full_name, pl.product_name;


-- Buyers who have placed at least one order
SELECT DISTINCT b.full_name AS "Buyer",
       bt.type_name         AS "BuyerType",
       b.location           AS "Location"
  FROM buyers b
  INNER JOIN orders      o  ON o.buyer_id      = b.buyer_id
  INNER JOIN buyer_types bt ON bt.buyer_type_id = b.buyer_type_id
 ORDER BY b.full_name;


-- Full order detail - five-table join
SELECT o.order_id        AS "Order",
       b.full_name       AS "Buyer",
       pl.product_name   AS "Produce",
       f.full_name       AS "Farmer",
       o.quantity_ordered AS "Kg",
       o.total_price     AS "Total",
       os.status_name    AS "Status"
  FROM orders o
  JOIN buyers           b  ON b.buyer_id   = o.buyer_id
  JOIN produce_listings pl ON pl.listing_id = o.listing_id
  JOIN farmers          f  ON f.farmer_id  = pl.farmer_id
  JOIN order_statuses   os ON os.status_id = o.status_id
 ORDER BY o.order_id;


-- -------------------------------------------------------------
-- Set operators
-- UNION removes duplicates, UNION ALL keeps them,
-- INTERSECT returns rows in both, EXCEPT returns rows in the
-- first result but not the second.
-- -------------------------------------------------------------

-- TC-09: deduplicated contact list
SELECT email FROM farmers
UNION
SELECT email FROM buyers
ORDER BY email;


-- Same query with duplicates retained - compare the row counts
SELECT email FROM farmers
UNION ALL
SELECT email FROM buyers
ORDER BY email;


-- TC-10: addresses registered as both farmer and buyer
SELECT email FROM farmers
INTERSECT
SELECT email FROM buyers;


-- TC-11: farmer-only addresses (data-quality check)
SELECT email FROM farmers
EXCEPT
SELECT email FROM buyers
ORDER BY email;
