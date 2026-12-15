-- Q3. What is the fastest lap ever recorded at each circuit on the 2026 calendar, and who set it?
-- Database: f1 (MAMP MySQL 8)

USE f1;

WITH ranked_laps AS (
    SELECT r.circuit_id, l.driver_id, r.year, l.lap_ms,
           ROW_NUMBER() OVER (PARTITION BY r.circuit_id ORDER BY l.lap_ms) AS lap_rank
    FROM lap_time l
    JOIN race r ON r.race_id = l.race_id
)
SELECT c.circuit_name,
       CONCAT(d.forename, ' ', d.surname) AS driver_name,
       x.year,
       ROUND(x.lap_ms / 1000, 3) AS lap_seconds
FROM ranked_laps x
JOIN circuit c ON c.circuit_id = x.circuit_id
JOIN driver d  ON d.driver_id = x.driver_id
WHERE x.lap_rank = 1
  AND c.circuit_id IN (SELECT circuit_id FROM race WHERE year = 2026)
ORDER BY c.circuit_name;
