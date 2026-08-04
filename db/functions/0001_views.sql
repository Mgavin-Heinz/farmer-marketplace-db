-- =============================================================
-- 0001_views.sql  |  Week 4 views
-- FarmerMarketDB - PostgreSQL 15+
-- Run after all migrations. Re-runnable (CREATE OR REPLACE).
-- =============================================================


-- -------------------------------------------------------------
-- vw_available_listings  (TC-18, FR-01.4)
-- Only listings that are currently available, joined to their
-- farmer and category.
-- -------------------------------------------------------------

CREATE OR REPLACE VIEW vw_available_listings AS
SELECT pl.listing_id,
       pl.product_name,
       c.category_name,
       pl.price_per_kg,
       pl.quantity_kg,
       pl.harvest_date,
       f.farmer_id,
       f.full_name  AS farmer_name,
       f.farm_name,
       f.location,
       p.province_name,
       f.rating     AS farmer_rating
  FROM produce_listings pl
  JOIN farmers    f ON f.farmer_id   = pl.farmer_id
  JOIN categories c ON c.category_id = pl.category_id
  JOIN provinces  p ON p.province_id = f.province_id
 WHERE pl.is_available = TRUE;


-- -------------------------------------------------------------
-- vw_farmer_ratings
-- Farmer, farm, stored rating, and live review aggregates.
-- LEFT JOIN so farmers with no reviews still appear.
-- -------------------------------------------------------------

CREATE OR REPLACE VIEW vw_farmer_ratings AS
SELECT f.farmer_id,
       f.full_name AS farmer_name,
       f.farm_name,
       f.rating    AS stored_rating,
       COUNT(r.review_id)                        AS total_reviews,
       COALESCE(ROUND(AVG(r.rating), 2), 0.00)   AS calculated_rating
  FROM farmers f
  LEFT JOIN reviews r ON r.farmer_id = f.farmer_id
 GROUP BY f.farmer_id, f.full_name, f.farm_name, f.rating;


-- -------------------------------------------------------------
-- vw_dashboard_summary  (FR-05.1)
-- One row per category with listing counts and price stats.
-- -------------------------------------------------------------

CREATE OR REPLACE VIEW vw_dashboard_summary AS
SELECT c.category_name,
       COUNT(pl.listing_id)                                          AS total_listings,
       COUNT(pl.listing_id) FILTER (WHERE pl.is_available)           AS active_listings,
       COALESCE(ROUND(AVG(pl.price_per_kg), 2), 0.00)                AS avg_price_per_kg,
       COALESCE(SUM(pl.quantity_kg), 0)                              AS total_quantity_kg,
       COALESCE(SUM(pl.price_per_kg * pl.quantity_kg), 0)            AS total_stock_value
  FROM categories c
  LEFT JOIN produce_listings pl ON pl.category_id = c.category_id
 GROUP BY c.category_name
 ORDER BY c.category_name;
