-- Advanced: Trigger - a result needs a finishing position or a letter code, never both
-- Database: f1 (MAMP MySQL 8)

USE f1;

DELIMITER $$
CREATE TRIGGER check_result_position
BEFORE INSERT ON result
FOR EACH ROW
BEGIN
    IF NEW.finish_position IS NULL AND NEW.position_code IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'A result needs a finishing position or a letter code (R, D, E, W, F, N)';
    END IF;
    IF NEW.finish_position IS NOT NULL AND NEW.position_code IS NOT NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'A result cannot have both a finishing position and a letter code';
    END IF;
END$$
DELIMITER ;

-- Test 1: no position and no letter code (rejected)
INSERT INTO result (result_id, race_id, driver_id, constructor_id,
                    position_order, points, laps, status_id)
VALUES (99999, 1, 1, 1, 25, 0, 0, 1);

-- Test 2: both a position and a letter code (rejected)
INSERT INTO result (result_id, race_id, driver_id, constructor_id,
                    finish_position, position_code, position_order, points, laps, status_id)
VALUES (99999, 1, 1, 1, 5, 'R', 25, 0, 0, 1);
