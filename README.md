# Farmer Marketplace DB

Smallholder Farmer Produce Marketplace database — MDB622 (Database Manipulation), Occupational Certificate: Software Engineer (NQF 6).

A PostgreSQL database that gives smallholder farmers a direct channel to buyers: it stores farmers and their farms, produce listings, buyers and orders, reviews and ratings, and a full price-change history.

## Stack

| Component | Technology |
|---|---|
| Database | PostgreSQL 15+ |
| Query language | Standard SQL + PL/pgSQL |
| Client | pgAdmin 4 (primary), DBeaver optional |
| App layer (Week 5–6) | C# console app via Npgsql |
| CI | GitHub Actions |

## Repository layout

```
farmer-marketplace-db/
├─ db/
│  ├─ migrations/   schema changes, applied in numbered order
│  ├─ functions/    views, PL/pgSQL routines and triggers (Week 4)
│  ├─ seed/         lookup + sample data INSERT scripts
│  └─ queries/      week-by-week query deliverables
├─ app/             C# console project (Week 5)
├─ docs/            ERD export, SRS, test report
├─ .github/workflows/   CI pipelines (Week 4 onward)
├─ .gitignore
└─ README.md
```

## Setup

From the default `postgres` database:

```sql
CREATE DATABASE farmermarketdb;
```

Connect to `farmermarketdb`, then run these **in order**:

```
db/migrations/0001_init.sql              -- lookups, farmers, produce_listings
db/migrations/0002_week2_tables.sql      -- buyers, orders, reviews, price_history
db/migrations/0003_week3_constraints.sql -- extra constraints + indexes
db/seed/0001_lookups.sql
db/seed/0002_farmers_listings.sql
db/seed/0003_buyers_orders.sql
db/functions/0001_views.sql              -- Week 4
db/functions/0002_routines.sql
db/functions/0003_triggers.sql
```

Or from psql:

```bash
for f in db/migrations/*.sql db/seed/*.sql db/functions/*.sql; do
  psql -U postgres -d farmermarketdb -v ON_ERROR_STOP=1 -f "$f"
done
```

Migrations must run before seeds, and seeds before functions — the seed scripts
would otherwise fire the Week 4 triggers while loading historical data.

After a build you should have **10 tables, 3 views, 8 routines, 3 triggers**:

```sql
SELECT 'tables',   COUNT(*) FROM information_schema.tables
  WHERE table_schema='public' AND table_type='BASE TABLE'
UNION ALL SELECT 'views',    COUNT(*) FROM information_schema.views
  WHERE table_schema='public'
UNION ALL SELECT 'routines', COUNT(*) FROM information_schema.routines
  WHERE routine_schema='public'
UNION ALL SELECT 'triggers', COUNT(*) FROM pg_trigger WHERE NOT tgisinternal;
```

## Database objects

**Tables (10)** — `provinces`, `categories`, `order_statuses`, `buyer_types`, `farmers`, `produce_listings`, `buyers`, `orders`, `reviews`, `price_history`

**Views (3)** — `vw_available_listings`, `vw_farmer_ratings`, `vw_dashboard_summary`

**Routines (5 + 3 trigger functions)** — `add_farmer()`, `add_listing()`, `get_full_name()`, `get_farmer_listings()`, `place_order()`

**Triggers (3)** — `trg_check_order_quantity` (stock guard on orders), `trg_log_price_change` (price history), `trg_refresh_farmer_rating` (average rating)

Order lifecycle: Pending → Confirmed → Collected → Cancelled.

## Progress

| Week | Scope | Status |
|---|---|---|
| 1 | ERD, lookups, `farmers`, `produce_listings`, basic SELECTs | ✅ |
| 2 | `buyers`, `orders`, `reviews`, `price_history`, joins, set operators | ✅ |
| 3 | DML, transactions, constraints, built-in functions | ✅ |
| 4 | Views, PL/pgSQL routines, UDFs, triggers | ✅ |
| 4 | CI pipeline (`.github/workflows/db-ci.yml`) | ⬜ |
| 5 | C# console app via Npgsql, CRUD | ⬜ |
| 6 | Full integration, roles, backup/restore, release | ⬜ |

Still outstanding regardless of week: the Draw.io ERD, the normalisation (1NF–3NF) write-up, and the PM-02 test evidence document — all belong in `docs/`.
