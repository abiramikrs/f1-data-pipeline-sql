-- Q4. How many races had drivers started before their fatal accident?
-- Database: f1 (MAMP MySQL 8)

USE f1;

SELECT CONCAT(d.forename, ' ', d.surname) AS driver_name,
       f.accident_date, f.session,
       (SELECT COUNT(*)
        FROM result res
        JOIN race r ON r.race_id = res.race_id
        WHERE res.driver_id = f.driver_id
          AND r.race_date < f.accident_date) AS races_started_before
FROM fatal_accident f
JOIN driver d ON d.driver_id = f.driver_id
ORDER BY races_started_before DESC
LIMIT 10;
