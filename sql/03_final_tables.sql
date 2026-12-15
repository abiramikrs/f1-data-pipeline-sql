-- F1 Database | BDM Final Project | Step 3: create the final tables and fill them
-- Run after Step 2, in the f1 database. The 13 tables match the ER diagram.
-- Data comes from the cleaned staging tables with INSERT ... SELECT.

USE f1;

-- lets the script be run again from scratch (children first, then parents)
DROP TABLE IF EXISTS fatal_accident, safety_car, pit_stop, lap_time, qualifying, result,
                     position_code, result_status, constructor, driver, race, circuit, season;

-- =====================================================================
-- Parent and lookup tables
-- =====================================================================

CREATE TABLE season (
  year INT NOT NULL,
  url VARCHAR(255) NOT NULL,
  PRIMARY KEY (year)
);

CREATE TABLE circuit (
  circuit_id INT NOT NULL,
  circuit_ref VARCHAR(50) NOT NULL UNIQUE,
  circuit_name VARCHAR(100) NOT NULL,
  location VARCHAR(50) NOT NULL,
  country VARCHAR(50) NOT NULL,
  lat DECIMAL(9,6) NOT NULL,
  lng DECIMAL(9,6) NOT NULL,
  alt INT NOT NULL,
  url VARCHAR(255) NOT NULL,
  PRIMARY KEY (circuit_id)
);

CREATE TABLE race (
  race_id INT NOT NULL,
  year INT NOT NULL,
  round INT NOT NULL,
  circuit_id INT NOT NULL,
  race_name VARCHAR(100) NOT NULL,
  race_date DATE NOT NULL,
  race_time TIME,
  url VARCHAR(255) NOT NULL,
  fp1_date DATE,
  fp1_time TIME,
  fp2_date DATE,
  fp2_time TIME,
  fp3_date DATE,
  fp3_time TIME,
  quali_date DATE,
  quali_time TIME,
  sprint_date DATE,
  sprint_time TIME,
  PRIMARY KEY (race_id),
  FOREIGN KEY (year) REFERENCES season(year),
  FOREIGN KEY (circuit_id) REFERENCES circuit(circuit_id),
  UNIQUE (year, round)
);

CREATE TABLE driver (
  driver_id INT NOT NULL,
  driver_ref VARCHAR(50) NOT NULL UNIQUE,
  permanent_number INT,
  driver_code CHAR(3),
  forename VARCHAR(50) NOT NULL,
  surname VARCHAR(50) NOT NULL,
  dob DATE NOT NULL,
  nationality VARCHAR(30) NOT NULL,
  url VARCHAR(255) NOT NULL,
  PRIMARY KEY (driver_id)
);

CREATE TABLE constructor (
  constructor_id INT NOT NULL,
  constructor_ref VARCHAR(50) NOT NULL UNIQUE,
  constructor_name VARCHAR(100) NOT NULL,
  nationality VARCHAR(30) NOT NULL,
  url VARCHAR(255) NOT NULL,
  PRIMARY KEY (constructor_id)
);

CREATE TABLE result_status (
  status_id INT NOT NULL,
  description VARCHAR(30) NOT NULL,
  PRIMARY KEY (status_id)
);

CREATE TABLE position_code (
  position_code CHAR(1) NOT NULL,
  description VARCHAR(30) NOT NULL,
  PRIMARY KEY (position_code)
);

-- =====================================================================
-- Bridge and child tables
-- =====================================================================

CREATE TABLE result (
  result_id INT NOT NULL,
  race_id INT NOT NULL,
  driver_id INT NOT NULL,
  constructor_id INT NOT NULL,
  car_number INT,
  grid INT,
  finish_position INT,
  position_code CHAR(1),
  position_order INT NOT NULL,
  points DECIMAL(5,2) NOT NULL,
  laps INT NOT NULL,
  total_ms INT,
  fastest_lap INT,
  fastest_lap_rank INT,
  fastest_lap_time TIME(3),
  fastest_lap_speed DECIMAL(7,3),
  status_id INT NOT NULL,
  PRIMARY KEY (result_id),
  FOREIGN KEY (race_id) REFERENCES race(race_id),
  FOREIGN KEY (driver_id) REFERENCES driver(driver_id),
  FOREIGN KEY (constructor_id) REFERENCES constructor(constructor_id),
  FOREIGN KEY (position_code) REFERENCES position_code(position_code),
  FOREIGN KEY (status_id) REFERENCES result_status(status_id),
  CHECK (points >= 0),
  CHECK (laps >= 0)
);

CREATE TABLE qualifying (
  qualify_id INT NOT NULL,
  race_id INT NOT NULL,
  driver_id INT NOT NULL,
  constructor_id INT NOT NULL,
  car_number INT NOT NULL,
  quali_position INT NOT NULL,
  q1 TIME(3),
  q2 TIME(3),
  q3 TIME(3),
  PRIMARY KEY (qualify_id),
  FOREIGN KEY (race_id) REFERENCES race(race_id),
  FOREIGN KEY (driver_id) REFERENCES driver(driver_id),
  FOREIGN KEY (constructor_id) REFERENCES constructor(constructor_id),
  CHECK (quali_position > 0)
);

CREATE TABLE lap_time (
  race_id INT NOT NULL,
  driver_id INT NOT NULL,
  lap INT NOT NULL,
  lap_position INT NOT NULL,
  lap_ms INT NOT NULL,
  PRIMARY KEY (race_id, driver_id, lap),
  FOREIGN KEY (race_id) REFERENCES race(race_id),
  FOREIGN KEY (driver_id) REFERENCES driver(driver_id),
  CHECK (lap > 0),
  CHECK (lap_ms > 0)
);

CREATE TABLE pit_stop (
  race_id INT NOT NULL,
  driver_id INT NOT NULL,
  stop_number INT NOT NULL,
  lap INT NOT NULL,
  stop_time TIME NOT NULL,
  duration_ms INT,
  PRIMARY KEY (race_id, driver_id, stop_number),
  FOREIGN KEY (race_id) REFERENCES race(race_id),
  FOREIGN KEY (driver_id) REFERENCES driver(driver_id),
  CHECK (stop_number > 0)
);

CREATE TABLE safety_car (
  race_id INT NOT NULL,
  deployed_lap INT NOT NULL,
  retreated_lap INT,
  full_laps INT NOT NULL,
  cause VARCHAR(50) NOT NULL,
  PRIMARY KEY (race_id, deployed_lap),
  FOREIGN KEY (race_id) REFERENCES race(race_id),
  CHECK (full_laps >= 0)
);

CREATE TABLE fatal_accident (
  accident_id INT NOT NULL AUTO_INCREMENT,
  driver_id INT UNIQUE,
  race_id INT,
  other_driver_name VARCHAR(60),
  other_event_name VARCHAR(100),
  age INT,
  accident_date DATE NOT NULL,
  car VARCHAR(50) NOT NULL,
  session VARCHAR(20) NOT NULL,
  PRIMARY KEY (accident_id),
  FOREIGN KEY (driver_id) REFERENCES driver(driver_id),
  FOREIGN KEY (race_id) REFERENCES race(race_id)
);

-- =====================================================================
-- Fill the tables (parents first, so every foreign key has a match)
-- =====================================================================

INSERT INTO season (year, url)
SELECT CAST(year AS UNSIGNED), url
FROM stg_seasons;

INSERT INTO circuit (circuit_id, circuit_ref, circuit_name, location, country, lat, lng, alt, url)
SELECT CAST(circuitId AS UNSIGNED), circuitRef, name, location, country,
       CAST(lat AS DECIMAL(9,6)), CAST(lng AS DECIMAL(9,6)), CAST(alt AS SIGNED), url
FROM stg_circuits;

INSERT INTO race (race_id, year, round, circuit_id, race_name, race_date, race_time, url,
                  fp1_date, fp1_time, fp2_date, fp2_time, fp3_date, fp3_time,
                  quali_date, quali_time, sprint_date, sprint_time)
SELECT CAST(raceId AS UNSIGNED), CAST(year AS UNSIGNED), CAST(round AS UNSIGNED), CAST(circuitId AS UNSIGNED),
       name, CAST(date AS DATE), CAST(time AS TIME), url,
       CAST(fp1_date AS DATE), CAST(fp1_time AS TIME), CAST(fp2_date AS DATE), CAST(fp2_time AS TIME),
       CAST(fp3_date AS DATE), CAST(fp3_time AS TIME), CAST(quali_date AS DATE), CAST(quali_time AS TIME),
       CAST(sprint_date AS DATE), CAST(sprint_time AS TIME)
FROM stg_races;

INSERT INTO driver (driver_id, driver_ref, permanent_number, driver_code, forename, surname, dob, nationality, url)
SELECT CAST(driverId AS UNSIGNED), driverRef, CAST(number AS UNSIGNED), code, forename, surname,
       CAST(dob AS DATE), nationality, url
FROM stg_drivers;

INSERT INTO constructor (constructor_id, constructor_ref, constructor_name, nationality, url)
SELECT CAST(constructorId AS UNSIGNED), constructorRef, name, nationality, url
FROM stg_constructors;

INSERT INTO result_status (status_id, description)
SELECT CAST(statusId AS UNSIGNED), status
FROM stg_status;

INSERT INTO position_code VALUES ('R', 'Retired');
INSERT INTO position_code VALUES ('D', 'Disqualified');
INSERT INTO position_code VALUES ('E', 'Excluded');
INSERT INTO position_code VALUES ('W', 'Withdrawn');
INSERT INTO position_code VALUES ('F', 'Failed to qualify');
INSERT INTO position_code VALUES ('N', 'Not classified');

INSERT INTO result (result_id, race_id, driver_id, constructor_id, car_number, grid, finish_position,
                    position_code, position_order, points, laps, total_ms, fastest_lap, fastest_lap_rank,
                    fastest_lap_time, fastest_lap_speed, status_id)
SELECT CAST(resultId AS UNSIGNED), CAST(raceId AS UNSIGNED), CAST(driverId AS UNSIGNED), CAST(constructorId AS UNSIGNED),
       CAST(number AS UNSIGNED), CAST(grid AS UNSIGNED), CAST(position AS UNSIGNED),
       CASE WHEN positionText IN ('R', 'D', 'E', 'W', 'F', 'N') THEN positionText END,   -- letter only
       CAST(positionOrder AS UNSIGNED), CAST(points AS DECIMAL(5,2)), CAST(laps AS UNSIGNED),
       CAST(milliseconds AS UNSIGNED), CAST(fastestLap AS UNSIGNED), CAST(`rank` AS UNSIGNED),
       CAST(fastestLapTime AS TIME(3)), CAST(fastestLapSpeed AS DECIMAL(7,3)), CAST(statusId AS UNSIGNED)
FROM stg_results;

INSERT INTO qualifying (qualify_id, race_id, driver_id, constructor_id, car_number, quali_position, q1, q2, q3)
SELECT CAST(qualifyId AS UNSIGNED), CAST(raceId AS UNSIGNED), CAST(driverId AS UNSIGNED), CAST(constructorId AS UNSIGNED),
       CAST(number AS UNSIGNED), CAST(position AS UNSIGNED),
       CAST(q1 AS TIME(3)), CAST(q2 AS TIME(3)), CAST(q3 AS TIME(3))
FROM stg_qualifying;

INSERT INTO lap_time (race_id, driver_id, lap, lap_position, lap_ms)
SELECT CAST(raceId AS UNSIGNED), CAST(driverId AS UNSIGNED), CAST(lap AS UNSIGNED),
       CAST(position AS UNSIGNED), CAST(milliseconds AS UNSIGNED)
FROM stg_lap_times;

INSERT INTO pit_stop (race_id, driver_id, stop_number, lap, stop_time, duration_ms)
SELECT CAST(raceId AS UNSIGNED), CAST(driverId AS UNSIGNED), CAST(stop AS UNSIGNED), CAST(lap AS UNSIGNED),
       CAST(time AS TIME), CAST(milliseconds AS UNSIGNED)
FROM stg_pit_stops;

-- safety cars name the race in text ("1973 Canadian Grand Prix"): match it to race_id
INSERT INTO safety_car (race_id, deployed_lap, retreated_lap, full_laps, cause)
SELECT CAST(r.raceId AS UNSIGNED), CAST(s.deployed AS UNSIGNED), CAST(s.retreated AS UNSIGNED),
       CAST(s.full_laps AS UNSIGNED), s.cause
FROM stg_safety_cars s
JOIN stg_races r ON CONCAT(r.year, ' ', r.name) = s.race;

-- fatal accidents name the driver and event in text: match them where possible,
-- and keep the text only when there is no match
INSERT INTO fatal_accident (driver_id, race_id, other_driver_name, other_event_name, age, accident_date, car, session)
SELECT CAST(d.driverId AS UNSIGNED),
       CAST(r.raceId AS UNSIGNED),
       CASE WHEN d.driverId IS NULL THEN f.driver END,
       CASE WHEN r.raceId IS NULL THEN f.event END,
       CAST(f.age AS UNSIGNED),
       CAST(f.date_of_accident AS DATE),
       f.car,
       f.session
FROM stg_fatal_accidents f
LEFT JOIN stg_drivers d ON CONCAT(d.forename, ' ', d.surname) = f.driver
LEFT JOIN stg_races r ON CONCAT(r.year, ' ', r.name) = f.event;

-- =====================================================================
-- Checks
-- =====================================================================

-- 1. Row counts: "loaded" must equal "expected" on every row
SELECT 'season' AS final_table, COUNT(*) AS loaded, 77 AS expected FROM season
UNION ALL SELECT 'circuit', COUNT(*), 78 FROM circuit
UNION ALL SELECT 'race', COUNT(*), 1172 FROM race
UNION ALL SELECT 'driver', COUNT(*), 867 FROM driver
UNION ALL SELECT 'constructor', COUNT(*), 214 FROM constructor
UNION ALL SELECT 'result_status', COUNT(*), 141 FROM result_status
UNION ALL SELECT 'position_code', COUNT(*), 6 FROM position_code
UNION ALL SELECT 'result', COUNT(*), 27744 FROM result
UNION ALL SELECT 'qualifying', COUNT(*), 11474 FROM qualifying
UNION ALL SELECT 'lap_time', COUNT(*), 890642 FROM lap_time
UNION ALL SELECT 'pit_stop', COUNT(*), 23050 FROM pit_stop
UNION ALL SELECT 'safety_car', COUNT(*), 381 FROM safety_car
UNION ALL SELECT 'fatal_accident', COUNT(*), 51 FROM fatal_accident;

-- 2. Fatal accidents matched to a driver (expect 42) and to a race (expect 33)
SELECT COUNT(driver_id) AS matched_drivers, COUNT(race_id) AS matched_races
FROM fatal_accident;

-- 3. Every result has a finishing position or a letter code, never both (expect 16648, 11096 and 0)
SELECT COUNT(finish_position) AS with_position,
       COUNT(position_code) AS with_letter_code,
       COUNT(*) - COUNT(finish_position) - COUNT(position_code) AS with_neither
FROM result;

-- 4. Spot check: one race result with names instead of IDs
SELECT r.race_name, r.year, d.surname, c.constructor_name, res.finish_position,
       res.fastest_lap_time, s.description
FROM result res
JOIN race r ON r.race_id = res.race_id
JOIN driver d ON d.driver_id = res.driver_id
JOIN constructor c ON c.constructor_id = res.constructor_id
JOIN result_status s ON s.status_id = res.status_id
WHERE res.result_id = 1;
