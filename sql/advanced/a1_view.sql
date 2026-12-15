-- Advanced: View - saves the best qualifying time once so queries can reuse it
-- Database: f1 (MAMP MySQL 8)

USE f1;

CREATE OR REPLACE VIEW best_quali_time AS
SELECT race_id, driver_id, quali_position,
       COALESCE(q3, q2, q1) AS best_time
FROM qualifying;

-- Query 1 rewritten to read from the view (same 10 rows as q1_closest_qualifying.sql)
WITH pole_place AS (
    SELECT race_id, driver_id, best_time FROM best_quali_time WHERE quali_position = 1
),
second_place AS (
    SELECT race_id, driver_id, best_time FROM best_quali_time WHERE quali_position = 2
)
SELECT r.year, r.race_name,
       CONCAT(d1.forename, ' ', d1.surname) AS pole_driver,
       CONCAT(d2.forename, ' ', d2.surname) AS second_driver,
       p.best_time AS pole_time,
       s.best_time AS second_time,
       TIMEDIFF(s.best_time, p.best_time) AS gap
FROM pole_place p
JOIN second_place s ON s.race_id = p.race_id
JOIN race r   ON r.race_id = p.race_id
JOIN driver d1 ON d1.driver_id = p.driver_id
JOIN driver d2 ON d2.driver_id = s.driver_id
WHERE p.best_time IS NOT NULL
  AND s.best_time IS NOT NULL
  AND s.best_time >= p.best_time
ORDER BY gap, r.year
LIMIT 10;
