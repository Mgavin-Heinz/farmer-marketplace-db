-- =============================================================
-- 0001_init.sql  |  Week 1 schema (DDL only)
-- FarmerMarketDB - PostgreSQL 15+
--
-- Creates the four lookup tables plus farmers and
-- produce_listings. Seed data lives in db/seed/ so that the CI
-- pipeline can run migrations and seeds as separate steps.
--
-- Run CREATE DATABASE from the default "postgres" database,
-- then connect to farmermarketdb before running the rest:
--   CREATE DATABASE farmermarketdb;
--   \c farmermarketdb
-- =============================================================

DROP TABLE IF EXISTS produce_listings CASCADE;
DROP TABLE IF EXISTS farmers CASCADE;
DROP TABLE IF EXISTS buyer_types CASCADE;
DROP TABLE IF EXISTS order_statuses CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS provinces CASCADE;


-- -------------------------------------------------------------
-- Lookup tables
-- -------------------------------------------------------------

CREATE TABLE provinces (
    province_id   SERIAL        PRIMARY KEY,
    province_name VARCHAR(100)  NOT NULL UNIQUE
);

CREATE TABLE categories (
    category_id   SERIAL        PRIMARY KEY,
    category_name VARCHAR(100)  NOT NULL UNIQUE
);

CREATE TABLE order_statuses (
    status_id     SERIAL        PRIMARY KEY,
    status_name   VARCHAR(50)   NOT NULL UNIQUE
);

CREATE TABLE buyer_types (
    buyer_type_id SERIAL        PRIMARY KEY,
    type_name     VARCHAR(100)  NOT NULL UNIQUE
);


-- -------------------------------------------------------------
-- farmers
-- -------------------------------------------------------------

CREATE TABLE farmers (
    farmer_id    SERIAL         PRIMARY KEY,
    full_name    VARCHAR(150)   NOT NULL,
    email        VARCHAR(255)   NOT NULL UNIQUE,
    phone_number VARCHAR(20)    NOT NULL,
    farm_name    VARCHAR(200)   NOT NULL,
    location     VARCHAR(200)   NOT NULL,
    province_id  INT            NOT NULL REFERENCES provinces(province_id),
    rating       NUMERIC(3,2)   NOT NULL DEFAULT 0.00
                                CHECK (rating BETWEEN 0.00 AND 5.00),
    is_verified  BOOLEAN        NOT NULL DEFAULT FALSE,
    created_at   TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP
);


-- -------------------------------------------------------------
-- produce_listings
-- -------------------------------------------------------------

CREATE TABLE produce_listings (
    listing_id   SERIAL         PRIMARY KEY,
    farmer_id    INT            NOT NULL REFERENCES farmers(farmer_id),
    product_name VARCHAR(200)   NOT NULL
                                CHECK (LENGTH(product_name) >= 3),
    category_id  INT            NOT NULL REFERENCES categories(category_id),
    price_per_kg NUMERIC(10,2)  NOT NULL CHECK (price_per_kg > 0),
    quantity_kg  NUMERIC(10,2)  NOT NULL CHECK (quantity_kg > 0),
    is_available BOOLEAN        NOT NULL DEFAULT TRUE,
    harvest_date DATE           NOT NULL,
    date_listed  TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    description  VARCHAR(500)   NULL
);
