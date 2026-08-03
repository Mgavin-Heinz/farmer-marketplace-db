-- =============================================================
-- 0001_lookups.sql  |  Seed data for the four lookup tables
-- =============================================================

INSERT INTO provinces (province_name) VALUES
    ('Gauteng'), ('Western Cape'), ('KwaZulu-Natal'),
    ('Limpopo'), ('Mpumalanga'), ('North West'),
    ('Free State'), ('Northern Cape'), ('Eastern Cape');

INSERT INTO categories (category_name) VALUES
    ('Vegetables'), ('Fruit'), ('Grain'), ('Dairy'), ('Other');

INSERT INTO order_statuses (status_name) VALUES
    ('Pending'), ('Confirmed'), ('Collected'), ('Cancelled');

INSERT INTO buyer_types (type_name) VALUES
    ('Individual'), ('SpazaShop'), ('Restaurant'), ('School'), ('Other');
