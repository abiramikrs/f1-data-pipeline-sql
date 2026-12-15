-- Advanced: Constraints - test inserts rejected by rules already in 03_final_tables.sql
-- Database: f1 (MAMP MySQL 8)

USE f1;

-- Run each one separately; each fails, so nothing changes.

-- Test 1: CHECK (points >= 0)
INSERT INTO result (result_id, race_id, driver_id, constructor_id,
                    finish_position, position_order, points, laps, status_id)
VALUES (99999, 1, 1, 1, 5, 5, -5, 58, 1);

-- Test 2: FOREIGN KEY driver_id -> driver (driver 99999 does not exist)
INSERT INTO result (result_id, race_id, driver_id, constructor_id,
                    finish_position, position_order, points, laps, status_id)
VALUES (99999, 1, 99999, 1, 5, 5, 10, 58, 1);

-- Test 3: UNIQUE (year, round) on race (2008 already has a round 1)
INSERT INTO race (race_id, year, round, circuit_id, race_name, race_date, url)
VALUES (9999, 2008, 1, 1, 'Test Grand Prix', '2008-03-16', 'http://example.com');
