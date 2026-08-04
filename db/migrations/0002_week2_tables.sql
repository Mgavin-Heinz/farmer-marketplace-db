-- =============================================================
-- 0002_week2_tables.sql  |  Week 2 schema
-- FarmerMarketDB - PostgreSQL 15+
--
-- Adds the four remaining core tables:
--   buyers, orders, reviews, price_history
-- Requires 0001_init.sql to have run first.
-- =============================================================

DROP TABLE IF EXISTS price_history CASCADE;
DROP TABLE IF EXISTS reviews CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS buyers CASCADE;


-- -------------------------------------------------------------
-- buyers
-- -------------------------------------------------------------

CREATE TABLE buyers (
    buyer_id      SERIAL        PRIMARY KEY,
    full_name     VARCHAR(150)  NOT NULL,
    email         VARCHAR(255)  NOT NULL UNIQUE,
    phone_number  VARCHAR(20)   NOT NULL,
    buyer_type_id INT           NOT NULL REFERENCES buyer_types(buyer_type_id),
    location      VARCHAR(200)  NOT NULL,
    created_at    TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP
);


-- -------------------------------------------------------------
-- orders
-- -------------------------------------------------------------

CREATE TABLE orders (
    order_id         SERIAL         PRIMARY KEY,
    buyer_id         INT            NOT NULL REFERENCES buyers(buyer_id),
    listing_id       INT            NOT NULL REFERENCES produce_listings(listing_id),
    quantity_ordered NUMERIC(10,2)  NOT NULL CHECK (quantity_ordered > 0),
    total_price      NUMERIC(12,2)  NOT NULL CHECK (total_price >= 0),
    status_id        INT            NOT NULL REFERENCES order_statuses(status_id),
    order_date       TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    collection_date  TIMESTAMP      NULL,
    notes            VARCHAR(500)   NULL
);


-- -------------------------------------------------------------
-- reviews
-- One review per order, enforced by the UNIQUE constraint.
-- -------------------------------------------------------------

CREATE TABLE reviews (
    review_id   SERIAL         PRIMARY KEY,
    buyer_id    INT            NOT NULL REFERENCES buyers(buyer_id),
    farmer_id   INT            NOT NULL REFERENCES farmers(farmer_id),
    order_id    INT            NOT NULL UNIQUE REFERENCES orders(order_id),
    rating      SMALLINT       NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment     VARCHAR(1000)  NULL,
    date_posted TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP
);


-- -------------------------------------------------------------
-- price_history
-- Populated automatically by the Week 4 trigger.
-- -------------------------------------------------------------

CREATE TABLE price_history (
    history_id SERIAL         PRIMARY KEY,
    listing_id INT            NOT NULL REFERENCES produce_listings(listing_id),
    old_price  NUMERIC(10,2)  NOT NULL,
    new_price  NUMERIC(10,2)  NOT NULL,
    changed_at TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    changed_by VARCHAR(150)   NULL
);
