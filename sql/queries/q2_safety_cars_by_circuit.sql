-- Q2. At which circuits is the safety car deployed most often per race?
-- Database: f1 (MAMP MySQL 8)

USE f1;

SELECT c.circuit_name, c.country,
       COUNT(DISTINCT r.race_id) AS races_held,
       COUNT(s.race_id) AS safety_cars,
       ROUND(COUNT(s.race_id) / COUNT(DISTINCT r.race_id), 2) AS safety_cars_per_race
FROM circuit c
JOIN race r ON r.circuit_id = c.circuit_id
LEFT JOIN safety_car s ON s.race_id = r.race_id
WHERE r.year >= 1993
GROUP BY c.circuit_id, c.circuit_name, c.country
HAVING races_held >= 10
ORDER BY safety_cars_per_race DESC
LIMIT 10;
