USE sensor_lab;

/* Exercise 01: Create tank_readings_work. A copy of tank_readings
Expected:
One row per reading
20 readings
*/
DROP TABLE IF EXISTS tank_readings_work;

CREATE TABLE tank_readings_work LIKE tank_readings; -- LIKE+INSERT to keep the primary key and AUTO_INCREMENT (CTAS drops them)
INSERT INTO tank_readings_work
    SELECT *
    FROM tank_readings
;

-- Record count for checking
/*
Expected:
One row (total_rows) = 20
*/
SELECT
    COUNT(*) AS total_rows
FROM tank_readings_work
;

-- Check table structure
/*
Expected:
One row per column
6 rows:
    reading_id
    tank_id
    reading_time
    level_pct
    ph
    temperature_c
*/
DESCRIBE tank_readings_work
;

-- Exercise 02: Update with safety net

-- Show if safe updates is turned on
SELECT @@sql_safe_updates -- returned 0
;

-- Testing how to filter the desired row (TQ-02 at 2026-11-19 12:00)
/*
Expected:
One row per reading (reading_id, tank_id, reading_time, temperature_c)
1 row
    11, TQ-02, 2026-11-19 12:00, NULL
*/
SELECT
    reading_id,
    tank_id,
    reading_time,
    temperature_c
FROM tank_readings_work
WHERE
    tank_id = 'TQ-02' AND
    reading_time = '2026-11-19 12:00'
;

-- Fill in the missing temperature for reading 11
START TRANSACTION; -- Make temporary changes (until COMMIT or ROLLBACK)
UPDATE tank_readings_work
    SET temperature_c = 24.80
    WHERE reading_id = 11
;

-- Select for checking the update
/*
Expected:
One row per reading (reading_id, tank_id, reading_time, temperature_c)
1 row
    11, TQ-02, 2026-11-19 12:00, 24.80
*/
SELECT
    reading_id,
    tank_id,
    reading_time,
    temperature_c
FROM tank_readings_work
WHERE
    reading_id = 11
;

/* ROLLBACK; -- Reverts everything since START TRANSACTION */ -- Rollback path, tested and disabled so the COMMIT path runs

-- Select for checking the ROLLBACK
/*
Expected:
One row per reading (reading_id, tank_id, reading_time, temperature_c)
1 row
    11, TQ-02, 2026-11-19 12:00, NULL
*/
/* SELECT
    reading_id,
    tank_id,
    reading_time,
    temperature_c
FROM tank_readings_work
WHERE
    reading_id = 11
; */
COMMIT; -- Commits everything since START TRANSACTION

-- Select for checking the COMMIT
/*
Expected:
One row per reading (reading_id, tank_id, reading_time, temperature_c)
1 row
    11, TQ-02, 2026-11-19 12:00, 24.80
*/
SELECT
    reading_id,
    tank_id,
    reading_time,
    temperature_c
FROM tank_readings_work
WHERE
    reading_id = 11
;

-- ROLLBACK only undoes changes made since START TRANSACTION.
-- After COMMIT, or outside a transaction (autocommit), there is nothing to undo:
-- ROLLBACK does nothing and raises no error.
ROLLBACK;

-- Select for checking the ROLLBACK
/*
Expected:
One row per reading (reading_id, tank_id, reading_time, temperature_c)
1 row
    11, TQ-02, 2026-11-19 12:00, 24.80
*/
SELECT
    reading_id,
    tank_id,
    reading_time,
    temperature_c
FROM tank_readings_work
WHERE
    reading_id = 11
;

-- Exercise 03: DELETE
/* TQ-03 pH sensor was out of calibration from 2026-11-18 16:00 until the end of the day. All readings from this period must be deleted from tank_readings_work
*/

-- Select for checking the desired reading_ids
/*
Expected:
One row per reading (reading_id, tank_id, reading_time, ph)
2 rows
    16, TQ-03, 2026-11-18 16:00, 6.90
    17, TQ-03, 2026-11-18 20:00, 5.85
*/
SELECT
    rdw.reading_id,
    rdw.tank_id,
    rdw.reading_time,
    rdw.ph
FROM tank_readings_work AS rdw
WHERE
    rdw.tank_id = 'TQ-03' AND
    rdw.reading_time >= '2026-11-18 16:00' AND
    rdw.reading_time < '2026-11-19'
;

-- Counting total rows
/*
Expected:
One total row (total_rows)
1 row = 20
*/
SELECT
    COUNT(*) AS total_rows
FROM tank_readings_work
;
-- Counting to be deleted rows
/*
Expected:
One total row (to_be_deleted)
1 row = 2
*/
SELECT
    COUNT(*) AS to_be_deleted
FROM tank_readings_work AS rdw
WHERE
    rdw.tank_id = 'TQ-03' AND
    rdw.reading_time >= '2026-11-18 16:00' AND
    rdw.reading_time < '2026-11-19'
;
-- Transaction start
START TRANSACTION;
DELETE
    FROM tank_readings_work
    WHERE
        reading_id IN (16,17) -- 2 rows affected
;

-- Select for checking if the rows were deleted
/*
Expected:
One row per reading (reading_id, tank_id, reading_time, ph)
0 rows
*/
SELECT
    rdw.reading_id,
    rdw.tank_id,
    rdw.reading_time,
    rdw.ph
FROM tank_readings_work AS rdw
WHERE
    rdw.tank_id = 'TQ-03' AND
    rdw.reading_time >= '2026-11-18 16:00' AND
    rdw.reading_time < '2026-11-19'
;

-- Counting total rows after delete
/*
Expected:
One total row (total_rows)
1 row = 18
*/
SELECT
    COUNT(*) AS total_rows
FROM tank_readings_work
;

ROLLBACK;

-- Select for checking if the rows were rolled back
/*
Expected:
One row per reading (reading_id, tank_id, reading_time, ph)
2 rows
    16, TQ-03, 2026-11-18 16:00, 6.90
    17, TQ-03, 2026-11-18 20:00, 5.85
*/
SELECT
    rdw.reading_id,
    rdw.tank_id,
    rdw.reading_time,
    rdw.ph
FROM tank_readings_work AS rdw
WHERE
    rdw.tank_id = 'TQ-03' AND
    rdw.reading_time >= '2026-11-18 16:00' AND
    rdw.reading_time < '2026-11-19'
;

-- Counting total rows after rollback
/*
Expected:
One total row (total_rows)
1 row = 20
*/
SELECT
    COUNT(*) AS total_rows
FROM tank_readings_work
;

-- Exercise 04: Testing safe updates
SET SQL_SAFE_UPDATES = 1;
SELECT @@sql_safe_updates; -- returned 1

START TRANSACTION; -- Make temporary changes (until COMMIT or ROLLBACK)
/*
-- WRONG BY DESIGN - UPDATE cannot run without a key column in the WHERE while safe updates is on.
UPDATE tank_readings_work -- ERROR 1175  "You are using safe update mode and you tried to update a table without a WHERE that uses a KEY column."
    SET temperature_c = 24.80
    WHERE
        tank_id = 'TQ-02' AND
        reading_time = '2026-11-19 12:00'
; */

UPDATE tank_readings_work
    SET temperature_c = 25.00
    WHERE
        reading_id = 11 -- 1 Affected Row
;

ROLLBACK;
SET SQL_SAFE_UPDATES = 0;
SELECT @@sql_safe_updates; -- returned 0