-- =============================================================
-- 0003_buyers_orders.sql  |  Week 2+ sample data
-- 5 buyers, 6 orders, 3 reviews
-- Requires 0002_week2_tables.sql and the earlier seed scripts.
--
-- total_price values are pre-calculated to match
-- quantity_ordered x the listing's price_per_kg.
-- =============================================================

INSERT INTO buyers (full_name, email, phone_number, buyer_type_id, location)
VALUES
    ('Kagiso Mahlangu', 'kagiso@kasispaza.co.za',   '0745551122', 2, 'Mamelodi'),
    ('Elena Ferreira',  'elena@bistroverde.co.za',  '0215554433', 3, 'Cape Town CBD'),
    ('Sipho Ndlovu',    'sipho@ndlovuhome.co.za',   '0836667788', 1, 'Durban North'),
    ('Grace Mtshali',   'grace@sunnydaleschool.org','0129998877', 4, 'Centurion'),
    ('Riaan Botha',     'riaan@bothacatering.co.za','0824443322', 5, 'Paarl');

-- listing 1 Spinach @ 18.50 | listing 3 Grapes @ 45.00
-- listing 5 Sweet Potatoes @ 15.25 | listing 6 Maize @ 8.90
-- listing 7 Avocados @ 55.00 | listing 9 Fresh Milk @ 22.00
-- order_date is set explicitly here so it precedes collection_date;
-- the chk_orders_collection_after_order constraint would reject
-- historical rows that relied on the CURRENT_TIMESTAMP default.
INSERT INTO orders (buyer_id, listing_id, quantity_ordered, total_price,
                    status_id, order_date, collection_date, notes)
VALUES
    (1, 1, 20.00, 370.00, 3, '2026-07-21 08:15', '2026-07-22 09:00', 'Collected from farm gate'),
    (2, 3, 15.00, 675.00, 3, '2026-07-29 16:40', '2026-07-30 07:30', 'For weekend service'),
    (3, 5, 10.00, 152.50, 2, '2026-08-01 11:05', NULL,               'Collecting Saturday'),
    (4, 6, 50.00, 445.00, 1, '2026-08-02 09:20', NULL,               'School feeding scheme'),
    (5, 7,  8.00, 440.00, 1, '2026-08-02 14:00', NULL,               NULL),
    (2, 9, 25.00, 550.00, 4, '2026-07-31 10:10', NULL,               'Cancelled - supplier changed');

-- One review per Collected order only (orders 1 and 2).
INSERT INTO reviews (buyer_id, farmer_id, order_id, rating, comment)
VALUES
    (1, 1, 1, 5, 'Excellent spinach, very fresh. Will order again.'),
    (2, 2, 2, 4, 'Good grapes, slightly late on collection time.');
