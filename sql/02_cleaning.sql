-- F1 Database | BDM Final Project | Step 2: clean the staging tables
-- Run once after Step 1, in the f1 database. Every fix is an UPDATE or DELETE on the
-- staging tables, followed by a check query.

USE f1;

-- =====================================================================
-- 1. Checks before cleaning
-- =====================================================================

-- 1a. IDs that should be unique (all must be 0)
SELECT
  (SELECT COUNT(*) - COUNT(DISTINCT circuitId)     FROM stg_circuits)     AS dup_circuits,
  (SELECT COUNT(*) - COUNT(DISTINCT raceId)        FROM stg_races)        AS dup_races,
  (SELECT COUNT(*) - COUNT(DISTINCT driverId)      FROM stg_drivers)      AS dup_drivers,
  (SELECT COUNT(*) - COUNT(DISTINCT constructorId) FROM stg_constructors) AS dup_constructors,
  (SELECT COUNT(*) - COUNT(DISTINCT statusId)      FROM stg_status)       AS dup_status,
  (SELECT COUNT(*) - COUNT(DISTINCT resultId)      FROM stg_results)      AS dup_results,
  (SELECT COUNT(*) - COUNT(DISTINCT qualifyId)     FROM stg_qualifying)   AS dup_qualifying;

-- 1b. Duplicate laps: the same race, driver and lap more than once (expect 1979)
SELECT COUNT(*) - COUNT(DISTINCT raceId, driverId, lap) AS duplicate_laps
FROM stg_lap_times;

-- =====================================================================
-- 2. Missing values: the text \N becomes a real NULL
-- =====================================================================

UPDATE stg_races SET
  time        = NULLIF(time, '\\N'),
  fp1_date    = NULLIF(fp1_date, '\\N'),
  fp1_time    = NULLIF(fp1_time, '\\N'),
  fp2_date    = NULLIF(fp2_date, '\\N'),
  fp2_time    = NULLIF(fp2_time, '\\N'),
  fp3_date    = NULLIF(fp3_date, '\\N'),
  fp3_time    = NULLIF(fp3_time, '\\N'),
  quali_date  = NULLIF(quali_date, '\\N'),
  quali_time  = NULLIF(quali_time, '\\N'),
  sprint_date = NULLIF(sprint_date, '\\N'),
  sprint_time = NULLIF(sprint_time, '\\N');

UPDATE stg_drivers SET
  number = NULLIF(number, '\\N'),
  code   = NULLIF(code, '\\N');

UPDATE stg_results SET
  number          = NULLIF(number, '\\N'),
  grid            = NULLIF(grid, '\\N'),
  position        = NULLIF(position, '\\N'),
  time            = NULLIF(time, '\\N'),
  milliseconds    = NULLIF(milliseconds, '\\N'),
  fastestLap      = NULLIF(fastestLap, '\\N'),
  `rank`          = NULLIF(`rank`, '\\N'),
  fastestLapTime  = NULLIF(fastestLapTime, '\\N'),
  fastestLapSpeed = NULLIF(fastestLapSpeed, '\\N');

UPDATE stg_qualifying SET
  q1 = NULLIF(q1, '\\N'),
  q2 = NULLIF(q2, '\\N'),
  q3 = NULLIF(q3, '\\N');

UPDATE stg_pit_stops SET
  duration     = NULLIF(duration, '\\N'),
  milliseconds = NULLIF(milliseconds, '\\N');

-- other ways of saying "missing": an empty cell, or the text N/A
UPDATE stg_safety_cars     SET retreated = NULLIF(retreated, '');
UPDATE stg_fatal_accidents SET age = NULLIF(age, ''), event = NULLIF(event, 'N/A');

-- =====================================================================
-- 3. Text fixes
-- =====================================================================

-- 3a. Remove extra spaces (one nationality was 'Argentinian ' with a trailing space)
UPDATE stg_drivers      SET forename = TRIM(forename), surname = TRIM(surname), nationality = TRIM(nationality);
UPDATE stg_constructors SET name = TRIM(name), nationality = TRIM(nationality);

-- 3b. One spelling per value
UPDATE stg_drivers  SET nationality = 'Argentine' WHERE nationality = 'Argentinian';   -- 1 row
UPDATE stg_circuits SET country = 'USA' WHERE country = 'United States';              -- 1 row

-- 3c. HTML code left in a team name: 'Lotus-Pratt &amp; Whitney'
UPDATE stg_constructors SET name = REPLACE(name, '&amp;', '&') WHERE name LIKE '%&amp;%';

-- =====================================================================
-- 4. Results: finishing position and position text must agree
--    (2 rows, race 71: classified +1 Lap / +2 Laps, positions 11 and 14 missing)
-- =====================================================================

UPDATE stg_results
SET position = positionText
WHERE position IS NULL AND positionText REGEXP '^[0-9]+$';

-- 2025-2026 results also give a finishing number to drivers who retired, were
-- disqualified or withdrew (145 rows). Earlier seasons never do, so remove it:
-- a driver with a letter code (R, D, E, W, F, N) has no finishing position.
UPDATE stg_results
SET position = NULL
WHERE positionText IN ('R', 'D', 'E', 'W', 'F', 'N') AND position IS NOT NULL;

-- =====================================================================
-- 5. Duplicate laps (1988 and 1989 Brazilian GPs were loaded twice)
--    Keep one row per race, driver and lap: the one with the lower time.
--    When both copies have the same time, keep the first copy in the file
--    (row_id was numbered in file order during the import).
-- =====================================================================

ALTER TABLE stg_lap_times ADD INDEX idx_stg_lap (raceId, driverId, lap);

DELETE a
FROM stg_lap_times a
JOIN stg_lap_times b
  ON  a.raceId = b.raceId
  AND a.driverId = b.driverId
  AND a.lap = b.lap
  AND ( CAST(a.milliseconds AS UNSIGNED) > CAST(b.milliseconds AS UNSIGNED)
     OR (a.milliseconds = b.milliseconds AND a.row_id > b.row_id) );

-- =====================================================================
-- 6. Times written as m:ss.sss become hh:mm:ss.sss (ready for TIME(3))
--    e.g. '1:27.452' -> '00:01:27.452'
-- =====================================================================

UPDATE stg_qualifying SET
  q1 = CONCAT('00:', LPAD(q1, 9, '0')),
  q2 = CONCAT('00:', LPAD(q2, 9, '0')),
  q3 = CONCAT('00:', LPAD(q3, 9, '0'));

UPDATE stg_results SET fastestLapTime = CONCAT('00:', LPAD(fastestLapTime, 9, '0'));

-- =====================================================================
-- 7. Safety car laps written with a decimal ('39.0' -> '39')
-- =====================================================================

UPDATE stg_safety_cars SET retreated = REPLACE(retreated, '.0', '') WHERE retreated LIKE '%.0';

-- =====================================================================
-- 8. Fatal accident dates: m/d/yy -> yyyy-mm-dd
--    The accidents run from 1952 to 2014, so 52-99 means 19xx and 00-14 means 20xx.
--    (MySQL's own %y rule would read 52-69 as 2052-2069.)
-- =====================================================================

UPDATE stg_fatal_accidents
SET date_of_accident = CONCAT(
      IF(CAST(SUBSTRING_INDEX(date_of_accident, '/', -1) AS UNSIGNED) >= 50, '19', '20'),
      SUBSTRING_INDEX(date_of_accident, '/', -1), '-',
      LPAD(SUBSTRING_INDEX(date_of_accident, '/', 1), 2, '0'), '-',
      LPAD(SUBSTRING_INDEX(SUBSTRING_INDEX(date_of_accident, '/', 2), '/', -1), 2, '0'));

-- =====================================================================
-- 9. Checks after cleaning
-- =====================================================================

-- 9a. No \N text left anywhere (all must be 0)
SELECT
  (SELECT COUNT(*) FROM stg_races   WHERE time = '\\N' OR fp1_date = '\\N' OR sprint_time = '\\N') AS races_N,
  (SELECT COUNT(*) FROM stg_drivers WHERE number = '\\N' OR code = '\\N') AS drivers_N,
  (SELECT COUNT(*) FROM stg_results WHERE position = '\\N' OR milliseconds = '\\N' OR fastestLapTime = '\\N') AS results_N,
  (SELECT COUNT(*) FROM stg_qualifying WHERE q1 = '\\N' OR q2 = '\\N' OR q3 = '\\N') AS qualifying_N,
  (SELECT COUNT(*) FROM stg_pit_stops WHERE milliseconds = '\\N') AS pit_stops_N;

-- 9b. Duplicate laps gone: expect 890642 rows and 0 duplicates
SELECT COUNT(*) AS lap_rows,
       COUNT(*) - COUNT(DISTINCT raceId, driverId, lap) AS duplicate_laps
FROM stg_lap_times;

-- 9b2. No two drivers share a position on the same lap (expect 0)
SELECT COUNT(*) AS shared_positions
FROM (SELECT raceId, lap, position FROM stg_lap_times
      GROUP BY raceId, lap, position HAVING COUNT(*) > 1) x;

-- 9c. In the two races that were loaded twice, each driver's lap count now matches
--     the laps in results (expect 0)
SELECT COUNT(*) AS lap_count_mismatches
FROM (SELECT raceId, driverId, COUNT(*) AS laps_recorded
      FROM stg_lap_times
      WHERE raceId IN ('356', '372')            -- 1989 and 1988 Brazilian GPs
      GROUP BY raceId, driverId) l
JOIN stg_results r ON r.raceId = l.raceId AND r.driverId = l.driverId
WHERE CAST(r.laps AS UNSIGNED) <> l.laps_recorded;

-- 9d. Text fixes (expect 0, 0, 0 and 'Lotus-Pratt & Whitney')
SELECT
  (SELECT COUNT(*) FROM stg_drivers  WHERE nationality = 'Argentinian') AS argentinian,
  (SELECT COUNT(*) FROM stg_circuits WHERE country = 'United States')   AS united_states,
  (SELECT COUNT(*) FROM stg_constructors WHERE name LIKE '%&amp;%')     AS html_codes,
  (SELECT name FROM stg_constructors WHERE name LIKE 'Lotus-Pratt%')    AS fixed_name;

-- 9d2. Every result has either a finishing position or a letter code, never both
--      (expect 0 and 0)
SELECT
  (SELECT COUNT(*) FROM stg_results WHERE position IS NOT NULL AND positionText IN ('R','D','E','W','F','N')) AS both_number_and_code,
  (SELECT COUNT(*) FROM stg_results WHERE position IS NULL AND positionText REGEXP '^[0-9]+$') AS number_missing;

-- 9e. Times and dates now convert cleanly (all must be 0)
SELECT
  (SELECT COUNT(*) FROM stg_qualifying WHERE q1 IS NOT NULL AND CAST(q1 AS TIME(3)) IS NULL) AS bad_q1,
  (SELECT COUNT(*) FROM stg_results WHERE fastestLapTime IS NOT NULL AND CAST(fastestLapTime AS TIME(3)) IS NULL) AS bad_fastest_lap,
  (SELECT COUNT(*) FROM stg_fatal_accidents WHERE STR_TO_DATE(date_of_accident, '%Y-%m-%d') IS NULL) AS bad_dates;

-- 9f. Spot check: the earliest and latest fatal accidents (1952 and 2014)
SELECT driver, date_of_accident FROM stg_fatal_accidents
ORDER BY date_of_accident LIMIT 1;
SELECT driver, date_of_accident FROM stg_fatal_accidents
ORDER BY date_of_accident DESC LIMIT 1;
