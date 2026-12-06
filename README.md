# SWIMS Database: Smart Water Infrastructure Management System

PostgreSQL backend for the SWIMS desktop application (Python + PyQt6).

**Module:** DCOMP 114 – Database Systems (Group Project, joint with OOP 1)
**Institution:** Limkokwing University of Creative Technology, Sierra Leone
**Examiner:** Sheik Umar Kanu
**Group members:** _Add names and student IDs here_

---

## Contents

1. [Overview](#1-overview)
2. [How the database supports the OOP 1 application](#2-how-the-database-supports-the-oop-1-application)
3. [Database design](#3-database-design)

4. [Setup instructions](#5-setup-instructions)
5. [Main features](#6-main-features)
6. [SQL queries](#7-sql-queries)
8. [Sample data](#8-sample-data)
9. [Database testing results](#9-database-testing-results)

---

## 1. Overview

SWIMS helps a water authority or community water committee monitor and maintain its storage and distribution assets. The **water tank** is the centre of the design. Each tank belongs to a community, carries sensors, is controlled by one valve, has a log of every inflow and usage event, and has equipment that technicians inspect, calibrate, repair or replace.

When a tank falls below **35% of capacity**, the database raises a `LOW_WATER` alert by itself. When the level recovers, the alert is closed automatically.

The database covers seven communities: New England Ville, Tengeh Town, Waterloo, Wellington, Calaba Town, Kissy and Aberdeen.

**Objectives**

- Store communities, tanks, sensors, valves, equipment and technicians in related tables with enforced integrity.
- Record every inflow and usage event so each tank's level can be audited.
- Detect low-water situations automatically and resolve them when levels recover.
- Keep a complete maintenance history linking technicians to equipment.
- Provide queries and views that answer everyday operational questions.

**Technology:** PostgreSQL, administered with pgAdmin 4. Diagrams drawn in draw.io.

---

## 2. How the database supports the OOP 1 application

The PyQt6 application (`main.py`) talks to PostgreSQL through `PostgresRepository`, using `psycopg2`. When the app starts, it checks that the expected tables and columns exist and stops with a clear error if any are missing. Every screen reads and writes the database.

| App screen | Database tables / objects used | Operations |
|---|---|---|
| Dashboard | `communities`, `water_tanks`, `alerts` | Totals, tank-health chart, latest unresolved alerts |
| Communities | `communities`, `water_tanks` | Create, read, update, delete. Deleting is blocked while a community still has tanks |
| Tank management | `water_tanks`, `communities`, `sensor_readings`, `valves` | CRUD, search, community filter. Flow comes from the latest flow-sensor reading and valve state from `valves` |
| Sensors | `sensors`, `sensor_readings`, `water_tanks` | CRUD. Saving a sensor also inserts a new reading |
| Alerts | `alerts`, `water_tanks` | List alerts, **Mark resolved** |
| Transactions | `water_transactions`, `water_tanks` | CRUD for inflow and usage records |
| Equipment | `equipment`, `water_tanks` | CRUD |
| Valves | `valves`, `water_tanks` | CRUD |
| Maintenance | `maintenance`, `equipment`, `technicians` | CRUD with technician and equipment lookups |
| Technicians | `technicians` | CRUD |
| Reports | All of the above | Export PDF and Excel reports; each list screen can export CSV |

**Connection settings.** Copy `.env.example` to `.env` and fill in the values, or set one connection string:

```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=smart_water_infrastructure_management_system
DB_USER=postgres
DB_PASSWORD=your_password
# or:  SWIMS_DATABASE_URL=postgresql://user:password@localhost:5432/dbname
```

If no database settings are present, the app opens in **demo mode** with sample data and shows "DEMO DATA" in the header. When it connects to PostgreSQL, the header shows "POSTGRESQL CONNECTED".

**Behaviour handled in the database, not the app.** Low-water alerts are created and resolved by triggers. The two stored procedures keep tank levels and the transaction log in step. Because these rules live in the database, they apply whichever tool updates the data.

---

## 3. Database design





```mermaid
erDiagram
    COMMUNITIES ||--o{ WATER_TANKS : "has"
    WATER_TANKS ||--o{ SENSORS : "monitored by"
    SENSORS ||--o{ SENSOR_READINGS : "produces"
    WATER_TANKS ||--o| VALVES : "controlled by"
    WATER_TANKS ||--o{ ALERTS : "raises"
    WATER_TANKS ||--o{ WATER_TRANSACTIONS : "records"
    WATER_TANKS ||--o{ EQUIPMENT : "houses"
    TECHNICIANS ||--o{ MAINTENANCE : "performs"
    EQUIPMENT ||--o{ MAINTENANCE : "receives"

    COMMUNITIES {
        int community_id PK
        varchar community_name
        int household_count
        varchar location
    }
    WATER_TANKS {
        int tank_id PK
        int community_id FK
        varchar tank_code UK
        decimal capacity_litres
        decimal current_level
        date installation_date
        varchar status
    }
    SENSORS {
        int sensor_id PK
        int tank_id FK
        varchar sensor_code UK
        varchar sensor_type
        date installation_date
        varchar status
    }
    SENSOR_READINGS {
        int reading_id PK
        int sensor_id FK
        decimal reading_value
        varchar reading_unit
        timestamp reading_time
        varchar status
    }
    VALVES {
        int valve_id PK
        int tank_id FK
        varchar valve_code UK
        varchar valve_status
        date installation_date
    }
    ALERTS {
        int alert_id PK
        int tank_id FK
        varchar alert_type
        text alert_message
        timestamp alert_date
        boolean resolved
    }
    WATER_TRANSACTIONS {
        int transaction_id PK
        int tank_id FK
        varchar transaction_type
        decimal litres
        timestamp transaction_date
        decimal level_after
    }
    EQUIPMENT {
        int equipment_id PK
        int tank_id FK
        varchar equipment_name
        varchar equipment_type
        date installation_date
        varchar status
    }
    TECHNICIANS {
        int technician_id PK
        varchar first_name
        varchar last_name
        varchar phone_number
        varchar email
        varchar specialisation
    }
    MAINTENANCE {
        int maintenance_id PK
        int technician_id FK
        int equipment_id FK
        varchar maintenance_type
        date maintenance_date
        text notes
        varchar status
    }
```

### 3.2 Tables

| Table | Purpose |
|---|---|
| `communities` | The seven served communities, with household count and location |
| `water_tanks` | Central table: code, capacity, current level, installation date and status |
| `sensors` | Ultrasonic and flow sensors installed on each tank |
| `sensor_readings` | Time-stamped measurements (% level or L/min) with a status such as NORMAL or WARNING |
| `valves` | The single control valve of each tank, OPEN or CLOSED |
| `alerts` | Low-water, usage, flow, inspection and system alerts, and whether each is resolved |
| `water_transactions` | Log of every INFLOW and USAGE event with litres moved and the resulting level |
| `equipment` | Physical assets (sensors, valves) attached to a tank, with their condition |
| `technicians` | Technician contact details and specialisation |
| `maintenance` | Junction table: which technician performed which work on which equipment, and when |
| `users` | Application accounts (`username`, `password_hash`, `role`, `is_active`). Created for authentication; see [section 10](#10-known-limitations-and-planned-improvements) |

The core schema has **10 tables**. The `users` table is an addition for login.

### 3.3 Relationships

| Relationship | Cardinality | Implemented by |
|---|---|---|
| Community – Water Tank | One to many | `water_tanks.community_id` → `communities` |
| Water Tank – Sensor | One to many | `sensors.tank_id` → `water_tanks` |
| Sensor – Sensor Reading | One to many | `sensor_readings.sensor_id` → `sensors` |
| Water Tank – Valve | One to one | `valves.tank_id` is both `UNIQUE` and a foreign key |
| Water Tank – Alert | One to many | `alerts.tank_id` → `water_tanks` |
| Water Tank – Water Transaction | One to many | `water_transactions.tank_id` → `water_tanks` |
| Water Tank – Equipment | One to many | `equipment.tank_id` → `water_tanks` |
| Technician – Maintenance | One to many | `maintenance.technician_id` → `technicians` |
| Equipment – Maintenance | One to many | `maintenance.equipment_id` → `equipment` |

`maintenance` resolves the many-to-many association between technicians and equipment.

### 3.4 Business rules

- Every tank belongs to exactly one community and has a unique tank code.
- Every sensor is attached to one tank, and every reading belongs to one sensor.
- A tank has at most one valve, and a valve is either `OPEN` or `CLOSED`.
- A water transaction is either an `INFLOW` or a `USAGE` and is always tied to a tank.
- A tank is in a low-water condition when its current level is below **35%** of capacity.
- An alert is created unresolved (`resolved = FALSE`) and is later marked resolved.
- A maintenance record must reference both a technician and an item of equipment.

### 3.5 Data types and constraints

| Constraint | Where used | Purpose |
|---|---|---|
| `PRIMARY KEY` | All tables (`SERIAL` surrogate keys) | Uniquely identifies each row |
| `FOREIGN KEY` | Nine named constraints, e.g. `fk_tank_community`, `fk_sensor_tank`, `fk_maintenance_equipment` | Rejects child rows whose parent does not exist |
| `UNIQUE` | `tank_code`, `sensor_code`, `valve_code`, `valves.tank_id`, `users.username` | Prevents duplicate codes; enforces one valve per tank |
| `NOT NULL` | Names, codes, capacity, level, alert fields, reading values and more | Mandatory data is always present |
| `CHECK` | `valve_status IN ('OPEN','CLOSED')`, `transaction_type IN ('INFLOW','USAGE')` | Restricts columns to valid values |
| `DEFAULT` | `alerts.resolved = FALSE`, `users.is_active = TRUE`, `users.created_at = CURRENT_TIMESTAMP` | Sensible starting values |

Data types: `SERIAL` for keys, `VARCHAR` sized to content, `DECIMAL(10,2)` for volumes and readings (no floating-point rounding), `DATE` for calendar dates, `TIMESTAMP` for event times, `BOOLEAN` for the alert flag, and `TEXT` for alert messages and maintenance notes.

No `ON DELETE` or `ON UPDATE` actions are set, so PostgreSQL refuses to delete a parent row that still has children. This protects history: a tank with sensors, alerts or transactions cannot be deleted by accident. The app's **Delete tank** action removes the child records first inside a single transaction.

### 3.6 Normalisation (up to 3NF)

- **1NF:** all columns hold single, atomic values, and every table has a primary key.
- **2NF:** every table uses a single-column surrogate key, so there are no partial dependencies.
- **3NF:** descriptive data lives in one place. Community details are held in `communities` and not repeated on tanks. Technician details are held in `technicians` and not repeated on maintenance rows. Non-key columns depend only on their table's key.

Two deliberate choices are worth knowing about:

- `water_transactions.level_after` stores a snapshot of the tank level at the time of the event. This is an audit record, not redundant data.
- Sensors and valves also appear as rows in `equipment`, with no link between the copies. See [section 10](#10-known-limitations-and-planned-improvements).

---


---

## 4. Setup instructions

### Requirements

- PostgreSQL 13 or later (the scripts use `CREATE PROCEDURE`, which needs PostgreSQL 11+)
- pgAdmin 4 (optional) or the `psql` command-line tool
- Python 3.10+ for the application

### Step 1: Create the database

```bash
psql -U postgres -c "CREATE DATABASE smart_water_infrastructure_management_system;"
```

### Step 2: Run the scripts in order

```bash
psql -U postgres -d smart_water_infrastructure_management_system -f sql/01_create_tables.sql
psql -U postgres -d smart_water_infrastructure_management_system -f sql/02_sample_data.sql
psql -U postgres -d smart_water_infrastructure_management_system -f sql/03_queries.sql
psql -U postgres -d smart_water_infrastructure_management_system -f sql/04_views.sql
psql -U postgres -d smart_water_infrastructure_management_system -f sql/05_triggers_procedures.sql
psql -U postgres -d smart_water_infrastructure_management_system -f sql/06_indexes_and_transactions.sql
```

In pgAdmin 4, open the **Query Tool** on the database and run each file in the same order.

> `07_testing.sql` changes data (it updates tank levels and calls the procedures). Run it only when you want to repeat the tests. To start clean, drop and recreate the database and repeat steps 1 and 2.

### Step 3: Connect the application

```bash
cd path/to/project
pip install -r requirements.txt
copy .env.example .env      # Windows (use cp on macOS/Linux)
# edit .env with your PostgreSQL details
py main.py
```

The header should show **POSTGRESQL CONNECTED**. If it shows an error about missing tables or columns, one of the scripts was skipped.

### Step 4: Check the setup

```sql
SELECT COUNT(*) FROM water_tanks;      -- expect 7
SELECT * FROM vw_tank_status;
SELECT tablename, indexname FROM pg_indexes WHERE schemaname = 'public' AND indexname LIKE 'idx_%';
```

---

## 5. Main features

### 5.1 Views

| View | Purpose | Join |
|---|---|---|
| `vw_tank_status` | Community, tank code and current level in one line per tank | INNER JOIN |
| `vw_maintenance_history` | Technician names, equipment, maintenance type and date | INNER JOIN (3 tables) |
| `vw_tank_alerts` | Every tank with its alerts, including tanks with none | LEFT JOIN |
| `vw_alert_details` | Every alert with its tank code | RIGHT JOIN |

### 5.2 Triggers

Both are `AFTER UPDATE ... FOR EACH ROW` triggers on `water_tanks`.

| Trigger | Function | Condition | Action |
|---|---|---|---|
| `trg_low_water_alert` | `create_low_water_alert()` | `current_level < capacity_litres × 0.35` | Inserts a `LOW_WATER` alert ("Tank level below 35%") with `resolved = FALSE` |
| `trg_resolve_low_water_alert` | `resolve_low_water_alert()` | `current_level >= capacity_litres × 0.35` | Marks that tank's unresolved `LOW_WATER` alerts as resolved |

The two conditions cannot both be true for one update, so the order in which PostgreSQL fires them does not matter.

### 5.3 Stored procedures

| Procedure | Effect |
|---|---|
| `process_water_usage(p_tank_id INT, p_litres_used DECIMAL)` | Subtracts litres from the tank and inserts a `USAGE` row with the new level |
| `refill_tank(p_tank_id INT, p_litres_added DECIMAL)` | Adds litres to the tank and inserts an `INFLOW` row with the new level |

```sql
CALL process_water_usage(2, 3000);
CALL refill_tank(2, 5000);
```

Each procedure updates the tank and writes its audit record in one transaction. The update also fires the triggers, so a usage event that pushes a tank below 35% raises an alert, and a refill that lifts it back resolves the alert.



### 5.5 Transactions (`BEGIN`, `COMMIT`, `ROLLBACK`)

`06_indexes_and_transactions.sql` demonstrates three cases:

1. **COMMIT:** a usage event and a refill are recorded together, and both are saved.
2. **ROLLBACK:** a tank level is wrongly set to 0, then the transaction is rolled back and the level is unchanged.
3. **SAVEPOINT:** a bad insert fails on `fk_tank_community`, the transaction rolls back to the savepoint, and the earlier refill is still committed.

The app also uses transactions: deleting a tank, saving a sensor and deleting a record each run inside a single transaction with rollback on error.

---

## 6. SQL queries

Eight queries are in `sql/03_queries.sql`.

| # | Business question | Technique |
|---|---|---|
| 1 | Which tank serves which community, and what are its level and status? | INNER JOIN |
| 2 | Which sensors monitor each tank? | INNER JOIN |
| 3 | What are the sensors reporting, and in what units? | INNER JOIN |
| 4 | Who maintained which equipment, what was done and when? | Multi-table INNER JOIN |
| 5 | List every tank with its alerts, including tanks with none | LEFT JOIN |
| 6 | Which communities are below the 35% critical threshold? | INNER JOIN with a calculated `WHERE` |
| 7 | Which alerts still need action? | Boolean filter (`resolved = FALSE`) |
| 8 | Show every alert with its tank | RIGHT JOIN |

Example (Query 6):

```sql
SELECT c.community_name, w.tank_code, w.current_level, w.capacity_litres
FROM communities c
INNER JOIN water_tanks w ON c.community_id = w.community_id
WHERE w.current_level < (w.capacity_litres * 0.35);
```

With the sample data this returns **CAL-T1** (Calaba Town): 17,000 L of 50,000 L is 34%, below the 17,500 L threshold.

---

## 7. Sample data

Each of the ten core tables holds **7 rows (70 rows in total)**, covering all seven communities. Highlights:

- Tank **CAL-T1** (Calaba Town) is in `MAINTENANCE` status at 34%, with its valve `CLOSED` and its flow sensor under repair.
- Tank **TEN-T1** (Tengeh Town) is at 40% and has an open `LOW_WATER` alert.
- Sensors are a mix of ultrasonic (level in %) and flow (L/min).
- Seven technicians have different specialisations (valves, sensors, flow systems, inspections).
- Alerts, transactions and maintenance records are dated October to November 2026.

---

## 8. Database testing results

Tests were run in pgAdmin 4 against a local PostgreSQL server. Screenshots are in `docs/screenshots/`.

| # | Test | Statement | Expected | Result |
|---|---|---|---|---|
| 1 | Foreign key enforcement | Insert tanks for community IDs that do not exist | Rejected with error 23503 naming `fk_tank_community` | Pass |
| 2 | Sample data loaded | `SELECT * FROM communities / water_tanks / technicians` | 7 rows in each table | Pass |
| 3 | View `vw_tank_status` | `SELECT * FROM vw_tank_status;` | One row per tank | Pass |
| 4 | View `vw_maintenance_history` | `SELECT * FROM vw_maintenance_history;` | Seven maintenance records with technician and equipment | Pass |
| 5 | View `vw_tank_alerts` (LEFT JOIN) | `SELECT * FROM vw_tank_alerts;` | 8 rows, including WEL-T1 with no alerts | Pass |
| 6 | View `vw_alert_details` (RIGHT JOIN) | `SELECT * FROM vw_alert_details;` | 7 rows, one per alert | Pass |
| 7 | Trigger 1: create alert | `UPDATE water_tanks SET current_level = 10000 WHERE tank_id = 1;` | New `LOW_WATER` alert for tank 1 | Pass (alert 15 created) |
| 8 | Trigger 2: resolve alert | `UPDATE water_tanks SET current_level = 30000 WHERE tank_id = 2;` | Tank 2's open `LOW_WATER` alert resolved | Pass (alert 8 resolved) |
| 9 | Procedure `process_water_usage` | `CALL process_water_usage(2, 3000);` | Level falls by 3,000 L; `USAGE` row logged | Pass (called twice: `level_after` 27,000 then 24,000) |
| 10 | Procedure `refill_tank` | `CALL refill_tank(2, 5000);` | `INFLOW` row of 5,000 L; level rises | _Add screenshot of the result_ |
| 11 | Indexes | `SELECT ... FROM pg_indexes WHERE indexname LIKE 'idx_%';` | Nine indexes listed | _Run `06_indexes_and_transactions.sql` and add screenshot_ |
| 12 | Transactions | The three blocks in `06_indexes_and_transactions.sql` | Commit saves, rollback restores, savepoint keeps the refill | _Run and add screenshots_ |

**Note on identifiers.** The database was rebuilt more than once during development, so alert and transaction IDs in the screenshots start at 8 and 15 rather than 1.

---

