# F1 Data Pipeline in SQL

Formula 1 race data: from raw CSVs to a clean MySQL database

BDM Final Project, Group 10, Rutgers Business School
Abirami Sivakumar and Cylia Yacoub

Raw Formula 1 CSV files are turned into a clean, fully keyed MySQL database, then explored with SQL queries and a Power BI dashboard. Every step that can be done in SQL (import, cleaning, keys, constraints, queries) is done in SQL.

![ER diagram](docs/er_diagram.png)

## Dataset

Formula 1 data from Kaggle, two datasets combined:

- [Formula 1 Race Data](https://www.kaggle.com/datasets/jtrotman/formula-1-race-data)
- [Formula 1 Race Events](https://www.kaggle.com/datasets/jtrotman/formula-1-race-events)

It covers every season from 1950 to the end of 2026. 12 CSV files are used, from 51 rows (fatal accidents) to 892,621 rows (lap times). See [data/README.md](data/README.md) for the file list. The licence terms are on each Kaggle page.

## Folder structure

```
f1-data-pipeline-sql/
├── README.md
├── data/                  CSV list and download links (raw files not stored here)
├── sql/
│   ├── 01_staging_import.sql   load the CSVs into 12 staging tables (all text)
│   ├── 02_cleaning.sql         clean the staging tables in SQL
│   ├── 03_final_tables.sql     create the 13 final tables and copy the data in
│   ├── queries/                complex queries (q1 to q4)
│   └── advanced/               view, index, trigger, constraints (a1 to a4)
├── export/                f1_final.sql.gz, the final database (13 tables)
├── docs/                  ER diagram and data dictionary
├── dashboard/             Power BI dashboard
├── presentation/          slides
└── screenshots/           phpMyAdmin results
```

## Database design

13 tables: `season`, `circuit`, `race`, `driver`, `constructor`, `result`, `qualifying`, `lap_time`, `pit_stop`, `safety_car`, `fatal_accident`, `result_status`, `position_code`.

- **Many-to-many:** driver ↔ race through `result`, `qualifying`, `lap_time` and `pit_stop`; driver ↔ constructor through `result`.
- **One-to-one:** driver ↔ `fatal_accident` (nullable, unique `driver_id`).
- **Lookup tables:** `result_status` (how each driver's race ended) and `position_code` (R, D, E, W, F, N), both used by `result`.
- **Constraints:** primary and foreign keys, NOT NULL, UNIQUE (including `race (year, round)`) and CHECK rules such as `points >= 0`.

## How to rebuild the database

Tested on MAMP with MySQL 8 (port 8889) and phpMyAdmin.

1. Download the CSVs and put them in `/Users/Shared/F1/`.
2. Allow MySQL to read files: create `/Applications/MAMP/conf/my.cnf` containing `[mysqld]` and `secure_file_priv=""`, then restart MAMP.
3. Run `sql/01_staging_import.sql`, then `sql/02_cleaning.sql`, then `sql/03_final_tables.sql` in phpMyAdmin's SQL tab. Each script ends with checks and the expected results.
4. Remove `my.cnf` and restart MAMP when done.

To load the finished database instead, import `export/f1_final.sql.gz` in phpMyAdmin, or run:

```
gunzip -c f1_final.sql.gz | mysql -u root -p -h 127.0.0.1 -P 8889
```

## Cleaning highlights

| What was checked | Before | After |
|---|---|---|
| Race start times saved as the text `\N` | 731 | 0 |
| Result positions saved as the text `\N` | 10,953 | 0 |
| Driver numbers saved as the text `\N` | 802 | 0 |
| Duplicate laps (1988 and 1989 Brazilian GPs loaded twice) | 1,979 | 0 |

Other fixes: a hidden trailing space in "Argentinian", "United States" → "USA", `&amp;` → `&`, lap and qualifying times converted for MySQL's TIME type, two-digit years in accident dates fixed with a 1950 cut-off, and 145 results that had both a position and a letter code.

## Queries

| File | Question | SQL used |
|---|---|---|
| `q1_closest_qualifying.sql` | In which races was the gap between pole and 2nd place the smallest? | CTEs, COALESCE, TIMEDIFF |
| `q2_safety_cars_by_circuit.sql` | At which circuits is the safety car deployed most often per race? | LEFT JOIN, COUNT DISTINCT, HAVING |
| `q3_fastest_lap_per_circuit.sql` | What is the fastest lap at each circuit on the 2026 calendar, and who set it? | ROW_NUMBER() OVER (PARTITION BY), subquery |
| `q4_races_before_fatal_accident.sql` | How many races had drivers started before their fatal accident? | Correlated subquery, date comparison |

## Advanced SQL

| File | What it shows |
|---|---|
| `a1_view.sql` | `best_quali_time` view, reused by Query 1 |
| `a2_index.sql` | Index on `lap_time (lap_ms)`: the 10 fastest laps go from 0.0871 s to 0.0034 s |
| `a3_trigger.sql` | Trigger that blocks a result with no position and no letter code, or with both |
| `a4_constraints.sql` | CHECK, FOREIGN KEY and UNIQUE rules rejecting bad inserts |

## Tools

MAMP (MySQL 8.0, phpMyAdmin), mysqldump, Power BI.
