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
│  ├─ migrations/   one numbered file per schema change, applied in order
│  ├─ functions/    PL/pgSQL functions and triggers (Week 4)
│  ├─ seed/         lookup + sample data INSERT scripts
│  └─ queries/      week-by-week query deliverables
├─ app/             C# console project (Week 5)
├─ docs/            ERD export, SRS, test report
├─ .github/workflows/   CI pipelines (Week 4 onward)
├─ .gitignore
└─ README.md
```

## Setup

1. Install PostgreSQL 15+ and pgAdmin 4.
2. From the default `postgres` database, create the project database:

   ```sql
   CREATE DATABASE farmermarketdb;
   ```

3. Connect to `farmermarketdb`, then run the migrations in order, followed by the seed scripts:

   ```
   db/migrations/0001_init.sql
   db/seed/0001_lookups.sql
   db/seed/0002_farmers_listings.sql
   ```

   Or from psql:

   ```bash
   psql -U postgres -d farmermarketdb -f db/migrations/0001_init.sql
   psql -U postgres -d farmermarketdb -f db/seed/0001_lookups.sql
   psql -U postgres -d farmermarketdb -f db/seed/0002_farmers_listings.sql
   ```

4. Verify with the queries in `db/queries/week1/basic_selects.sql`.

## Progress

| Week | Scope | Status |
|---|---|---|
| 1 | ERD, lookups, `farmers`, `produce_listings`, basic SELECTs | ✅ |
| 2 | `buyers`, `orders`, `reviews`, `price_history`, joins, set operators | ⬜ |
| 3 | INSERT/UPDATE/DELETE, transactions, constraints, built-in functions | ⬜ |
| 4 | Views, PL/pgSQL routines, UDFs, triggers, CI pipeline | ⬜ |
| 5 | C# console app via Npgsql, CRUD | ⬜ |
| 6 | Full integration, indexing, roles, backup/restore, release | ⬜ |

## Schema (9 tables)

`provinces`, `categories`, `order_statuses`, `buyer_types`, `farmers`, `produce_listings`, `buyers`, `orders`, `reviews`, `price_history`

Order lifecycle: Pending → Confirmed → Collected → Cancelled.
