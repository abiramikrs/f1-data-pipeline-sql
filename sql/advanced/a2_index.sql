-- Advanced: Index - the 10 fastest laps ever, before and after an index on lap_ms
-- Database: f1 (MAMP MySQL 8)

USE f1;

-- Run once before the demo so the first timing is without the index
-- DROP INDEX idx_lap_ms ON lap_time;

-- 1. Without the index: note the time, then EXPLAIN (key = NULL, Using filesort)
SELECT CONCAT(d.forename, ' ', d.surname) AS driver_name,
       r.year, r.race_name, f.lap,
       ROUND(f.lap_ms / 1000, 3) AS lap_seconds
FROM (SELECT race_id, driver_id, lap, lap_ms
      FROM lap_time
      ORDER BY lap_ms
      LIMIT 10) f
JOIN race r   ON r.race_id = f.race_id
JOIN driver d ON d.driver_id = f.driver_id
ORDER BY f.lap_ms;

EXPLAIN
SELECT race_id, driver_id, lap, lap_ms
FROM lap_time
ORDER BY lap_ms
LIMIT 10;

-- 2. Add the index
CREATE INDEX idx_lap_ms ON lap_time (lap_ms);

-- 3. Run both statements from step 1 again (key = idx_lap_ms, Using index)
