# Data

The raw CSV files are not stored in this repository. Download them from Kaggle:

- [Formula 1 Race Data](https://www.kaggle.com/datasets/jtrotman/formula-1-race-data)
- [Formula 1 Race Events](https://www.kaggle.com/datasets/jtrotman/formula-1-race-events)

Files used, and the folder `sql/01_staging_import.sql` reads them from (`/Users/Shared/F1/`):

| File | Rows | Staging table |
|---|---|---|
| seasons.csv | 77 | stg_seasons |
| circuits.csv | 78 | stg_circuits |
| races.csv | 1,172 | stg_races |
| drivers.csv | 867 | stg_drivers |
| constructors.csv | 214 | stg_constructors |
| status.csv | 141 | stg_status |
| results.csv | 27,744 | stg_results |
| qualifying.csv | 11,474 | stg_qualifying |
| lap_times.csv | 892,621 | stg_lap_times |
| pit_stops.csv | 23,050 | stg_pit_stops |
| safety_cars.csv | 381 | stg_safety_cars |
| fatal_accidents_drivers.csv | 51 | stg_fatal_accidents |
