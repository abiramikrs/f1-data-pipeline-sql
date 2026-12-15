-- F1 Database | BDM Final Project | Step 1: import the raw CSV files
-- Creates the f1 database and one staging table per CSV. Every staging column is text,
-- so the files load exactly as they are; cleaning and real data types come in Step 2.
-- The CSV files are read from /Users/Shared/F1/

DROP DATABASE IF EXISTS f1;   -- lets the script be run again from scratch
CREATE DATABASE f1 CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE f1;

-- ---------- staging tables: one per CSV, same columns as the file ----------

CREATE TABLE stg_seasons (
  year VARCHAR(10),
  url  VARCHAR(255)
);

CREATE TABLE stg_circuits (
  circuitId  VARCHAR(10),
  circuitRef VARCHAR(100),
  name       VARCHAR(255),
  location   VARCHAR(100),
  country    VARCHAR(100),
  lat        VARCHAR(30),
  lng        VARCHAR(30),
  alt        VARCHAR(30),
  url        VARCHAR(255)
);

CREATE TABLE stg_races (
  raceId      VARCHAR(10),
  year        VARCHAR(10),
  round       VARCHAR(10),
  circuitId   VARCHAR(10),
  name        VARCHAR(255),
  date        VARCHAR(30),
  time        VARCHAR(30),
  url         VARCHAR(255),
  fp1_date    VARCHAR(30),
  fp1_time    VARCHAR(30),
  fp2_date    VARCHAR(30),
  fp2_time    VARCHAR(30),
  fp3_date    VARCHAR(30),
  fp3_time    VARCHAR(30),
  quali_date  VARCHAR(30),
  quali_time  VARCHAR(30),
  sprint_date VARCHAR(30),
  sprint_time VARCHAR(30)
);

CREATE TABLE stg_drivers (
  driverId    VARCHAR(10),
  driverRef   VARCHAR(100),
  number      VARCHAR(10),
  code        VARCHAR(10),
  forename    VARCHAR(100),
  surname     VARCHAR(100),
  dob         VARCHAR(30),
  nationality VARCHAR(100),
  url         VARCHAR(255)
);

CREATE TABLE stg_constructors (
  constructorId  VARCHAR(10),
  constructorRef VARCHAR(100),
  name           VARCHAR(255),
  nationality    VARCHAR(100),
  url            VARCHAR(255)
);

CREATE TABLE stg_status (
  statusId VARCHAR(10),
  status   VARCHAR(100)
);

CREATE TABLE stg_results (
  resultId        VARCHAR(10),
  raceId          VARCHAR(10),
  driverId        VARCHAR(10),
  constructorId   VARCHAR(10),
  number          VARCHAR(10),
  grid            VARCHAR(10),
  position        VARCHAR(10),
  positionText    VARCHAR(10),
  positionOrder   VARCHAR(10),
  points          VARCHAR(20),
  laps            VARCHAR(10),
  time            VARCHAR(30),
  milliseconds    VARCHAR(20),
  fastestLap      VARCHAR(10),
  `rank`          VARCHAR(10),
  fastestLapTime  VARCHAR(30),
  fastestLapSpeed VARCHAR(20),
  statusId        VARCHAR(10)
);

CREATE TABLE stg_qualifying (
  qualifyId     VARCHAR(10),
  raceId        VARCHAR(10),
  driverId      VARCHAR(10),
  constructorId VARCHAR(10),
  number        VARCHAR(10),
  position      VARCHAR(10),
  q1            VARCHAR(30),
  q2            VARCHAR(30),
  q3            VARCHAR(30)
);

CREATE TABLE stg_lap_times (
  raceId       VARCHAR(10),
  driverId     VARCHAR(10),
  lap          VARCHAR(10),
  position     VARCHAR(10),
  time         VARCHAR(30),
  milliseconds VARCHAR(20),
  row_id       INT NOT NULL AUTO_INCREMENT,   -- numbers the rows in file order
  PRIMARY KEY (row_id)
);

CREATE TABLE stg_pit_stops (
  raceId       VARCHAR(10),
  driverId     VARCHAR(10),
  stop         VARCHAR(10),
  lap          VARCHAR(10),
  time         VARCHAR(30),
  duration     VARCHAR(30),
  milliseconds VARCHAR(20)
);

CREATE TABLE stg_safety_cars (
  race      VARCHAR(255),
  cause     VARCHAR(100),
  deployed  VARCHAR(10),
  retreated VARCHAR(10),
  full_laps VARCHAR(10)
);

CREATE TABLE stg_fatal_accidents (
  driver           VARCHAR(100),
  age              VARCHAR(10),
  date_of_accident VARCHAR(30),
  event            VARCHAR(255),
  car              VARCHAR(100),
  session          VARCHAR(50)
);

-- ---------- load the files exactly as they are ----------
-- ESCAPED BY '' keeps \N as text; it is turned into NULL in the cleaning step

LOAD DATA INFILE '/Users/Shared/F1/seasons.csv'
INTO TABLE stg_seasons
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
IGNORE 1 LINES;

LOAD DATA INFILE '/Users/Shared/F1/circuits.csv'
INTO TABLE stg_circuits
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
IGNORE 1 LINES;

LOAD DATA INFILE '/Users/Shared/F1/races.csv'
INTO TABLE stg_races
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
IGNORE 1 LINES;

LOAD DATA INFILE '/Users/Shared/F1/drivers.csv'
INTO TABLE stg_drivers
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
IGNORE 1 LINES;

LOAD DATA INFILE '/Users/Shared/F1/constructors.csv'
INTO TABLE stg_constructors
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
IGNORE 1 LINES;

LOAD DATA INFILE '/Users/Shared/F1/status.csv'
INTO TABLE stg_status
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
IGNORE 1 LINES;

LOAD DATA INFILE '/Users/Shared/F1/results.csv'
INTO TABLE stg_results
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
IGNORE 1 LINES;

LOAD DATA INFILE '/Users/Shared/F1/qualifying.csv'
INTO TABLE stg_qualifying
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
IGNORE 1 LINES;

LOAD DATA INFILE '/Users/Shared/F1/lap_times.csv'
INTO TABLE stg_lap_times
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
IGNORE 1 LINES
(raceId, driverId, lap, position, time, milliseconds);   -- row_id fills itself

LOAD DATA INFILE '/Users/Shared/F1/pit_stops.csv'
INTO TABLE stg_pit_stops
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
IGNORE 1 LINES;

LOAD DATA INFILE '/Users/Shared/F1/safety_cars.csv'
INTO TABLE stg_safety_cars
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
IGNORE 1 LINES;

LOAD DATA INFILE '/Users/Shared/F1/fatal_accidents_drivers.csv'
INTO TABLE stg_fatal_accidents
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
IGNORE 1 LINES;

-- ---------- checks ----------

-- 1. Row counts: "loaded" must equal "expected" on every row
SELECT 'stg_seasons' AS staging_table, COUNT(*) AS loaded, 77 AS expected FROM stg_seasons
UNION ALL SELECT 'stg_circuits', COUNT(*), 78 FROM stg_circuits
UNION ALL SELECT 'stg_races', COUNT(*), 1172 FROM stg_races
UNION ALL SELECT 'stg_drivers', COUNT(*), 867 FROM stg_drivers
UNION ALL SELECT 'stg_constructors', COUNT(*), 214 FROM stg_constructors
UNION ALL SELECT 'stg_status', COUNT(*), 141 FROM stg_status
UNION ALL SELECT 'stg_results', COUNT(*), 27744 FROM stg_results
UNION ALL SELECT 'stg_qualifying', COUNT(*), 11474 FROM stg_qualifying
UNION ALL SELECT 'stg_lap_times', COUNT(*), 892621 FROM stg_lap_times
UNION ALL SELECT 'stg_pit_stops', COUNT(*), 23050 FROM stg_pit_stops
UNION ALL SELECT 'stg_safety_cars', COUNT(*), 381 FROM stg_safety_cars
UNION ALL SELECT 'stg_fatal_accidents', COUNT(*), 51 FROM stg_fatal_accidents;

-- 2. \N was kept as text (cleaning turns it into NULL later): expect 731, 10953, 802
SELECT
  (SELECT COUNT(*) FROM stg_races   WHERE time     = '\\N') AS races_time_N,
  (SELECT COUNT(*) FROM stg_results WHERE position = '\\N') AS results_position_N,
  (SELECT COUNT(*) FROM stg_drivers WHERE number   = '\\N') AS drivers_number_N;

-- 3. Accented letters and a comma inside quotes loaded correctly
--    expect: Kimi Räikkönen, and the Long Beach url ending in "Long_Beach,_California"
SELECT forename, surname FROM stg_drivers WHERE driverRef = 'raikkonen';
SELECT circuitRef, url FROM stg_circuits WHERE url LIKE '%,%';
