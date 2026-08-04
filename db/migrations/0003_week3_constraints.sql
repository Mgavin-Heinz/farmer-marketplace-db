-- =============================================================
-- 0003_week3_constraints.sql  |  Week 3 constraint additions
-- FarmerMarketDB - PostgreSQL 15+
--
-- Weeks 1-2 already carry the core PK/FK/UNIQUE/CHECK/DEFAULT
-- constraints. This migration adds the extra business rules
-- required by the Week 3 activity, plus the performance indexes
-- that Week 6 verifies with EXPLAIN ANALYZE.
--
-- Every statement is written to be re-runnable: constraints are
-- dropped first, indexes use IF NOT EXISTS.
-- =============================================================


-- -------------------------------------------------------------
-- 1. Additional CHECK constraints
-- -------------------------------------------------------------

-- quantity_kg > 0 already exists from 0001_init.sql. Named here
-- explicitly so it can be pointed at in the Formative 1 write-up.
ALTER TABLE produce_listings DROP CONSTRAINT IF EXISTS chk_listings_quantity_positive;
ALTER TABLE produce_listings
    ADD CONSTRAINT chk_listings_quantity_positive
    CHECK (quantity_kg > 0);

-- A listing may not be dated into the far future.
ALTER TABLE produce_listings DROP CONSTRAINT IF EXISTS chk_listings_harvest_sane;
ALTER TABLE produce_listings
    ADD CONSTRAINT chk_listings_harvest_sane
    CHECK (harvest_date <= CURRENT_DATE + INTERVAL '1 year');

-- Basic email shape check on both parties.
ALTER TABLE farmers DROP CONSTRAINT IF EXISTS chk_farmers_email_shape;
ALTER TABLE farmers
    ADD CONSTRAINT chk_farmers_email_shape
    CHECK (POSITION('@' IN email) > 1);

ALTER TABLE buyers DROP CONSTRAINT IF EXISTS chk_buyers_email_shape;
ALTER TABLE buyers
    ADD CONSTRAINT chk_buyers_email_shape
    CHECK (POSITION('@' IN email) > 1);

-- An order cannot be collected before it was placed.
ALTER TABLE orders DROP CONSTRAINT IF EXISTS chk_orders_collection_after_order;
ALTER TABLE orders
    ADD CONSTRAINT chk_orders_collection_after_order
    CHECK (collection_date IS NULL OR collection_date >= order_date);

-- A price change must actually change the price.
ALTER TABLE price_history DROP CONSTRAINT IF EXISTS chk_price_history_changed;
ALTER TABLE price_history
    ADD CONSTRAINT chk_price_history_changed
    CHECK (old_price IS DISTINCT FROM new_price);


-- -------------------------------------------------------------
-- 2. Additional DEFAULT constraints
-- -------------------------------------------------------------

-- is_verified defaults FALSE (restated from Week 1 for the audit trail).
ALTER TABLE farmers      ALTER COLUMN is_verified  SET DEFAULT FALSE;

-- New orders start life as Pending (status_id = 1).
ALTER TABLE orders       ALTER COLUMN status_id    SET DEFAULT 1;

-- New listings are available unless stated otherwise.
ALTER TABLE produce_listings ALTER COLUMN is_available SET DEFAULT TRUE;


-- -------------------------------------------------------------
-- 3. Performance indexes (verified in Week 6 with EXPLAIN ANALYZE)
-- -------------------------------------------------------------

CREATE INDEX IF NOT EXISTS idx_orders_order_date     ON orders(order_date);
CREATE INDEX IF NOT EXISTS idx_listings_category     ON produce_listings(category_id);
CREATE INDEX IF NOT EXISTS idx_listings_price        ON produce_listings(price_per_kg);
CREATE INDEX IF NOT EXISTS idx_farmers_province      ON farmers(province_id);
CREATE INDEX IF NOT EXISTS idx_price_history_listing ON price_history(listing_id);
