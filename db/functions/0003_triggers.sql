-- =============================================================
-- 0003_triggers.sql  |  Week 4 triggers
-- FarmerMarketDB - PostgreSQL 15+
--
-- A PostgreSQL trigger is two objects: a function returning
-- TRIGGER, and the trigger itself that binds that function to a
-- table and an event. Run after 0002_routines.sql.
-- =============================================================


-- -------------------------------------------------------------
-- 1. Stock guard  (TC-21, FR-02.2, NFR-04)
-- BEFORE INSERT on orders: reject any order larger than the
-- listing's available stock. Also fills in total_price when the
-- caller leaves it at zero, so direct INSERTs stay consistent.
-- -------------------------------------------------------------

CREATE OR REPLACE FUNCTION check_order_quantity() RETURNS TRIGGER AS $$
DECLARE
    v_available_qty NUMERIC(10,2);
    v_price         NUMERIC(10,2);
    v_available     BOOLEAN;
BEGIN
    SELECT quantity_kg, price_per_kg, is_available
      INTO v_available_qty, v_price, v_available
      FROM produce_listings
     WHERE listing_id = NEW.listing_id;

    IF v_available_qty IS NULL THEN
        RAISE EXCEPTION 'Listing % does not exist.', NEW.listing_id;
    END IF;

    IF NOT v_available THEN
        RAISE EXCEPTION 'Listing % is no longer available.', NEW.listing_id;
    END IF;

    IF NEW.quantity_ordered > v_available_qty THEN
        RAISE EXCEPTION
            'Order rejected: % kg requested but only % kg available on listing %.',
            NEW.quantity_ordered, v_available_qty, NEW.listing_id;
    END IF;

    IF NEW.total_price IS NULL OR NEW.total_price = 0 THEN
        NEW.total_price := NEW.quantity_ordered * v_price;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_check_order_quantity ON orders;

CREATE TRIGGER trg_check_order_quantity
BEFORE INSERT ON orders
FOR EACH ROW
EXECUTE FUNCTION check_order_quantity();


-- -------------------------------------------------------------
-- 2. Price history logger  (TC-22, FR-01.7)
-- AFTER UPDATE on produce_listings: write a price_history row
-- whenever price_per_kg actually changes. IS DISTINCT FROM
-- handles NULLs safely, unlike <>.
-- -------------------------------------------------------------

CREATE OR REPLACE FUNCTION log_price_change() RETURNS TRIGGER AS $$
BEGIN
    IF NEW.price_per_kg IS DISTINCT FROM OLD.price_per_kg THEN
        INSERT INTO price_history (listing_id, old_price, new_price, changed_by)
        VALUES (OLD.listing_id, OLD.price_per_kg, NEW.price_per_kg, CURRENT_USER);
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_log_price_change ON produce_listings;

CREATE TRIGGER trg_log_price_change
AFTER UPDATE ON produce_listings
FOR EACH ROW
EXECUTE FUNCTION log_price_change();


-- -------------------------------------------------------------
-- 3. Farmer rating recalculation  (FR-04.3)
-- AFTER INSERT/UPDATE/DELETE on reviews: refresh the cached
-- average on farmers.rating. COALESCE handles the last review
-- being deleted, which would otherwise write NULL.
-- -------------------------------------------------------------

CREATE OR REPLACE FUNCTION refresh_farmer_rating() RETURNS TRIGGER AS $$
DECLARE
    v_farmer_id INT := COALESCE(NEW.farmer_id, OLD.farmer_id);
BEGIN
    UPDATE farmers f
       SET rating = COALESCE((SELECT ROUND(AVG(r.rating), 2)
                                FROM reviews r
                               WHERE r.farmer_id = v_farmer_id), 0.00)
     WHERE f.farmer_id = v_farmer_id;

    RETURN NULL;   -- AFTER trigger: return value is ignored
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_refresh_farmer_rating ON reviews;

CREATE TRIGGER trg_refresh_farmer_rating
AFTER INSERT OR UPDATE OR DELETE ON reviews
FOR EACH ROW
EXECUTE FUNCTION refresh_farmer_rating();
