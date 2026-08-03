-- =============================================================
-- 0002_farmers_listings.sql  |  Week 1 sample data
-- 5 farmers, 10 produce listings
-- Requires 0001_lookups.sql to have run first.
-- =============================================================

INSERT INTO farmers
    (full_name, email, phone_number, farm_name, location, province_id, rating, is_verified)
VALUES
    ('Thabo Mokoena',  'thabo@greenacres.co.za',   '0721234567',
     'Green Acres',            'Soshanguve',   1, 4.50, TRUE),
    ('Nomsa Dlamini',  'nomsa@sunrise.co.za',      '0837654321',
     'Sunrise Produce',        'Stellenbosch', 2, 4.20, TRUE),
    ('Pieter van Wyk', 'pieter@kloofvalley.co.za', '0794567890',
     'Kloof Valley Farm',      'Howick',       3, 3.80, FALSE),
    ('Ayanda Nkosi',   'ayanda@freshfields.co.za', '0611239876',
     'Fresh Fields',           'Tzaneen',      4, 4.90, TRUE),
    ('Sarah Petersen', 'sarah@boslaan.co.za',      '0762345678',
     'Boslaan Smallholding',   'Paarl',        2, 0.00, FALSE);

INSERT INTO produce_listings
    (farmer_id, product_name, category_id, price_per_kg, quantity_kg,
     is_available, harvest_date, description)
VALUES
    (1, 'Spinach',         1, 18.50,  120.00, TRUE,  '2026-07-20', 'Freshly cut bunches'),
    (1, 'Butternut',       1, 12.00,  300.00, TRUE,  '2026-07-15', NULL),
    (2, 'Table Grapes',    2, 45.00,   80.00, TRUE,  '2026-07-28', 'Crimson seedless'),
    (2, 'Plums',           2, 32.75,   65.50, TRUE,  '2026-07-25', NULL),
    (3, 'Sweet Potatoes',  1, 15.25,  250.00, TRUE,  '2026-07-10', 'Orange flesh'),
    (3, 'Maize',           3,  8.90, 1000.00, TRUE,  '2026-06-30', 'White maize, dried'),
    (4, 'Avocados',        2, 55.00,   40.00, TRUE,  '2026-07-29', 'Hass, ready to ripen'),
    (4, 'Mangoes',         2, 38.40,   90.00, FALSE, '2026-06-15', 'Season ended'),
    (5, 'Fresh Milk',      4, 22.00,  200.00, TRUE,  '2026-08-01', 'Unpasteurised, collect same day'),
    (5, 'Free-range Eggs', 5, 48.00,   30.00, TRUE,  '2026-08-01', 'Sold per kg, roughly 16 eggs');
