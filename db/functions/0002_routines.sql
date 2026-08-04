-- =============================================================
-- 0002_routines.sql  |  Week 4 PL/pgSQL routines & UDFs
-- FarmerMarketDB - PostgreSQL 15+
--
-- PostgreSQL has no separate "stored procedure" object the way
-- SQL Server does: add_farmer() and add_listing() are functions
-- used as procedures. Both validate input and RAISE EXCEPTION
-- on bad data, which aborts the function's transaction so no
-- partial row is written.
-- =============================================================


-- -------------------------------------------------------------
-- add_farmer()  (TC-19, FR-03.1)
-- Inserts a farmer and returns the generated farmer_id.
-- -------------------------------------------------------------

CREATE OR REPLACE FUNCTION add_farmer(
    p_full_name    VARCHAR(150),
    p_email        VARCHAR(255),
    p_phone_number VARCHAR(20),
    p_farm_name    VARCHAR(200),
    p_location     VARCHAR(200),
    p_province_id  INT
) RETURNS INT AS $$
DECLARE
    v_farmer_id INT;
BEGIN
    IF p_full_name IS NULL OR LENGTH(TRIM(p_full_name)) = 0 THEN
        RAISE EXCEPTION 'Farmer name is required.';
    END IF;

    IF POSITION('@' IN COALESCE(p_email, '')) < 2 THEN
        RAISE EXCEPTION 'A valid email address is required. Got: %', p_email;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM provinces WHERE province_id = p_province_id) THEN
        RAISE EXCEPTION 'Province % does not exist.', p_province_id;
    END IF;

    IF EXISTS (SELECT 1 FROM farmers WHERE LOWER(email) = LOWER(p_email)) THEN
        RAISE EXCEPTION 'A farmer with email % is already registered.', p_email;
    END IF;

    INSERT INTO farmers (full_name, email, phone_number,
                         farm_name, location, province_id)
    VALUES (p_full_name, p_email, p_phone_number,
            p_farm_name, p_location, p_province_id)
    RETURNING farmer_id INTO v_farmer_id;

    RETURN v_farmer_id;
END;
$$ LANGUAGE plpgsql;

-- Usage: SELECT add_farmer('Lerato Khumalo','lerato@veld.co.za',
--                          '0723334444','Veld Farm','Bethlehem', 7);


-- -------------------------------------------------------------
-- add_listing()  (TC-20, FR-01.1 / FR-01.2 / FR-01.3)
-- -------------------------------------------------------------

CREATE OR REPLACE FUNCTION add_listing(
    p_farmer_id    INT,
    p_product_name VARCHAR(200),
    p_category_id  INT,
    p_price_per_kg NUMERIC(10,2),
    p_quantity_kg  NUMERIC(10,2),
    p_harvest_date DATE,
    p_description  VARCHAR(500) DEFAULT NULL
) RETURNS INT AS $$
DECLARE
    v_listing_id INT;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM farmers WHERE farmer_id = p_farmer_id) THEN
        RAISE EXCEPTION 'Farmer % does not exist.', p_farmer_id;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM categories WHERE category_id = p_category_id) THEN
        RAISE EXCEPTION 'Category % does not exist.', p_category_id;
    END IF;

    IF p_product_name IS NULL OR LENGTH(p_product_name) < 3 THEN
        RAISE EXCEPTION 'Product name must be at least 3 characters.';
    END IF;

    IF p_price_per_kg IS NULL OR p_price_per_kg <= 0 THEN
        RAISE EXCEPTION 'Price per kg must be greater than zero. Got: %', p_price_per_kg;
    END IF;

    IF p_quantity_kg IS NULL OR p_quantity_kg <= 0 THEN
        RAISE EXCEPTION 'Quantity must be greater than zero. Got: %', p_quantity_kg;
    END IF;

    INSERT INTO produce_listings (farmer_id, product_name, category_id,
                                  price_per_kg, quantity_kg,
                                  harvest_date, description)
    VALUES (p_farmer_id, p_product_name, p_category_id,
            p_price_per_kg, p_quantity_kg,
            p_harvest_date, p_description)
    RETURNING listing_id INTO v_listing_id;

    RETURN v_listing_id;
END;
$$ LANGUAGE plpgsql;

-- Usage:      SELECT add_listing(1,'Carrots',1,14.50,80,'2026-08-10');
-- TC-20 test: SELECT add_listing(1,'Carrots',1,0,80,'2026-08-10');  -- must fail


-- -------------------------------------------------------------
-- get_full_name()  -  scalar user-defined function
-- -------------------------------------------------------------

CREATE OR REPLACE FUNCTION get_full_name(p_first TEXT, p_last TEXT)
RETURNS TEXT AS $$
BEGIN
    RETURN TRIM(BOTH ' ' FROM CONCAT_WS(' ', NULLIF(TRIM(p_first), ''),
                                             NULLIF(TRIM(p_last),  '')));
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- Usage: SELECT get_full_name('Thabo','Mokoena');


-- -------------------------------------------------------------
-- get_farmer_listings()  -  table-valued function
-- -------------------------------------------------------------

CREATE OR REPLACE FUNCTION get_farmer_listings(p_farmer_id INT)
RETURNS TABLE (
    listing_id    INT,
    product_name  VARCHAR(200),
    category_name VARCHAR(100),
    price_per_kg  NUMERIC(10,2),
    quantity_kg   NUMERIC(10,2),
    is_available  BOOLEAN,
    harvest_date  DATE
) AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM farmers f WHERE f.farmer_id = p_farmer_id) THEN
        RAISE EXCEPTION 'Farmer % does not exist.', p_farmer_id;
    END IF;

    RETURN QUERY
    SELECT pl.listing_id,
           pl.product_name,
           c.category_name,
           pl.price_per_kg,
           pl.quantity_kg,
           pl.is_available,
           pl.harvest_date
      FROM produce_listings pl
      JOIN categories c ON c.category_id = pl.category_id
     WHERE pl.farmer_id = p_farmer_id
     ORDER BY pl.date_listed DESC;
END;
$$ LANGUAGE plpgsql;

-- Usage: SELECT * FROM get_farmer_listings(1);


-- -------------------------------------------------------------
-- place_order()  (FR-02.1, used by the C# app in Weeks 5-6)
-- Checks stock, inserts the order, reduces listing quantity.
-- The whole body runs in one transaction, so a RAISE EXCEPTION
-- anywhere rolls back every statement above it.
-- -------------------------------------------------------------

CREATE OR REPLACE FUNCTION place_order(
    p_buyer_id         INT,
    p_listing_id       INT,
    p_quantity_ordered NUMERIC(10,2),
    p_notes            VARCHAR(500) DEFAULT NULL
) RETURNS INT AS $$
DECLARE
    v_available_qty NUMERIC(10,2);
    v_price         NUMERIC(10,2);
    v_new_order_id  INT;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM buyers WHERE buyer_id = p_buyer_id) THEN
        RAISE EXCEPTION 'Buyer % does not exist.', p_buyer_id;
    END IF;

    SELECT quantity_kg, price_per_kg
      INTO v_available_qty, v_price
      FROM produce_listings
     WHERE listing_id = p_listing_id
       AND is_available = TRUE;

    IF v_available_qty IS NULL THEN
        RAISE EXCEPTION 'Listing % not found or unavailable.', p_listing_id;
    END IF;

    IF p_quantity_ordered > v_available_qty THEN
        RAISE EXCEPTION 'Quantity ordered (%) exceeds available stock (%).',
                        p_quantity_ordered, v_available_qty;
    END IF;

    INSERT INTO orders (buyer_id, listing_id, quantity_ordered,
                        total_price, status_id, notes)
    VALUES (p_buyer_id, p_listing_id, p_quantity_ordered,
            p_quantity_ordered * v_price, 1, p_notes)
    RETURNING order_id INTO v_new_order_id;

    -- EDGE CASE: the spec puts CHECK (quantity_kg > 0) on the table,
    -- so an order that clears the whole listing would violate it.
    -- Ordering exactly the remaining stock therefore closes the
    -- listing instead of writing a zero quantity.
    IF p_quantity_ordered = v_available_qty THEN
        UPDATE produce_listings
           SET is_available = FALSE
         WHERE listing_id = p_listing_id;
    ELSE
        UPDATE produce_listings
           SET quantity_kg = quantity_kg - p_quantity_ordered
         WHERE listing_id = p_listing_id;
    END IF;

    RETURN v_new_order_id;
END;
$$ LANGUAGE plpgsql;

-- Usage: SELECT place_order(1, 4, 2.5, 'Deliver Tuesday');
