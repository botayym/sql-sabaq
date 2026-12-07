# Hotel Booking Management System
### Case 04 – SQL Course Project

Халықаралық қонақүйлер желісін басқару жүйесі.

**Student:** Akbota Aitzhan  
**Year:** 2026

---

## How to run

1. Create a project on Neon.tech (or any PostgreSQL)
2. Run `database/01_create_tables.sql`
3. Run `database/02_insert_data.sql`
4. Run `database/03_constraints.sql`
5. Execute queries from the `queries/` folder

---

## Project structure

```
database/
  01_create_tables.sql
  02_insert_data.sql
  03_constraints.sql

docs/
  project_brief.md
  database_documentation.md

queries/
  01_basic_queries.sql
  02_analytics.sql

presentation/
```

---

## Main analytics

- Occupancy Rate
- Average Length of Stay
- Cancelled Bookings
- Seasonal Revenue

Useful views:

```sql
SELECT * FROM v_available_rooms;
SELECT * FROM v_current_occupancy;
SELECT * FROM v_guest_history;
SELECT * FROM v_revenue_by_hotel;
```
