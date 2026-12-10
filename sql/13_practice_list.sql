USE sensor_lab;

-- Exercise 01: List the readings with pH outside the 6.5–8.5 range
--       (below 6.5 or above 8.5). Lowest pH first.
--       Columns: tank_id, reading_time, ph
/*
Expected:
1 row per reading (tank_id, reading_time, ph)
4 rows
    TQ-03, 2026-11-18 20:00:00, 5.85
    TQ-01, 2026-11-18 16:00:00, 6.12
    TQ-03, 2026-11-19 12:00:00, 8.74
    TQ-02, 2026-11-18 12:00:00, 8.91
*/
SELECT
    tr.tank_id,
    tr.reading_time,
    tr.ph
FROM tank_readings AS tr
WHERE
    tr.ph < 6.5
    OR tr.ph > 8.5
ORDER BY
    tr.ph ASC
;

-- Exercise 02: For each tank, show the number of readings and the average pH
--       (2 decimals), but only for tanks with at least 7 readings.
--       Columns: tank_id, n_readings, avg_ph
/*
Expected:
1 row per tank (tank_id, n_readings, avg_ph)
2 rows
    TQ-02, 7, 8.03
    TQ-03, 7, 7.01
*/
SELECT
    tr.tank_id,
    COUNT(tr.tank_id) AS n_readings,
    ROUND(AVG(tr.ph), 2) AS avg_ph
FROM tank_readings AS tr
GROUP BY
    tr.tank_id
HAVING
    COUNT(tr.tank_id) >= 7
ORDER BY
    tr.tank_id
;

-- Exercise 03: List EVERY tank in tank_registry with its number of readings.
--       Tanks with no readings must show 0 (not NULL), and a NULL
--       tank_name must show '(no name)'.
--       Columns: tank_id, tank_name, n_readings
/*
Expected:
1 row per tank (tank_id, tank_name, n_readings)
4 rows
    TQ-01, Equalization, 6
    TQ-02, Neutralization, 7
    TQ-03, Coagulation, 7
    TQ-04, (no name), 0
*/
SELECT
    reg.tank_id,
    COALESCE(reg.tank_name, '(no name)') AS tank_name,
    COUNT(tr.reading_id) AS n_readings
FROM tank_registry AS reg
LEFT JOIN tank_readings AS tr
ON tr.tank_id = reg.tank_id
GROUP BY
    reg.tank_id
ORDER BY
    reg.tank_id
;

-- Exercise 04: For each day, show the total number of readings and how many
--       have a missing temperature. Use SUM(CASE ...) for the second one.
--       Columns: reading_date, n_readings, n_missing_temp
/*
Expected:
1 row per day (reading_date, n_readings, n_missing_temp)
2 rows
    2026-11-18, 10, 0
    2026-11-19, 10, 1
*/
SELECT
    DATE(tr.reading_time) AS reading_date,
    COUNT(*) AS n_readings,
    SUM(
        CASE
        WHEN tr.temperature_c IS NULL THEN 1
        ELSE 0
        END
    ) AS n_missing_temp
FROM tank_readings AS tr
GROUP BY
    DATE(tr.reading_time)
ORDER BY
    DATE(tr.reading_time) ASC
;

-- Exercise 05: Which tanks in tank_registry have NO reading on 2026-11-19?
--       Use NOT EXISTS and a half-open date range.
--       Columns: tank_id
/*
Expected:
1 row per tank (tank_id)
1 row
    TQ-04
*/
SELECT
    reg.tank_id
FROM tank_registry AS reg
WHERE NOT EXISTS (
    SELECT 1
    FROM tank_readings AS tr
    WHERE tr.tank_id = reg.tank_id
    AND tr.reading_time >= '2026-11-19'
    AND tr.reading_time < '2026-11-20'
    )
;

-- Exercise 06: List the tanks in tank_registry whose name ends with 'ation'.
--       Columns: tank_id, tank_name
/*
Expected:
1 row per tank (tank_id, tank_name)
3 rows
    TQ-01, Equalization
    TQ-02, Neutralization
    TQ-03, Coagulation
*/
SELECT
    tank_id,
    tank_name
FROM tank_registry
WHERE
    tank_name LIKE '%ation'
;

-- Exercise 07: Using tank_registry_work, list every tank with a clean id
--       (no leading/trailing spaces) and a display name: NULL OR empty
--       tank_name must show '(no name)'. Use TRIM, NULLIF and COALESCE.
--       Columns: clean_id, display_name
/*
Expected:
1 row per tank (clean_id, display_name)
8 rows
    TANK-07, Sludge Thickening
    TQ-01, Equalization
    TQ-02, Neutralization
    TQ-03, Coagulation
    TQ-04, (no name)
    TQ-05, Filtration
    TQ-06, (no name)
    TQ-100, Flotation
Note: TQ-04 has NULL name, TQ-06 has empty name.
*/
SELECT
    TRIM(tank_id) AS clean_id,
    COALESCE(NULLIF(tank_name, ''), '(no name)') AS display_name
FROM tank_registry_work
ORDER BY
    clean_id
;

-- Exercise 08 (optional): For each tank, show the first and the last reading
--       time on 2026-11-19. Use a half-open date range.
--       Columns: tank_id, first_reading, last_reading
/*
Expected:
1 row per tank (tank_id, first_reading, last_reading)
3 rows
    TQ-01, 2026-11-19 08:00:00, 2026-11-19 16:00:00
    TQ-02, 2026-11-19 08:00:00, 2026-11-19 20:00:00
    TQ-03, 2026-11-19 08:00:00, 2026-11-19 16:00:00
*/
SELECT
    tank_id,
    MIN(reading_time) AS first_reading,
    MAX(reading_time) AS last_reading
FROM tank_readings
WHERE
    reading_time >= '2026-11-19'
    AND reading_time < '2026-11-20'
GROUP BY
    tank_id
ORDER BY
    tank_id
;

-- Exercise 09: Create tank_registry_trim as a copy of tank_registry_work
--       (idempotent) and add one tank: 'TQ-07', name with only 3 spaces ('   '),
--       capacity 5. Then write two versions of the display name query:
--       Order by clean_id.
--       Columns: clean_id, display_name

DROP TABLE IF EXISTS tank_registry_trim;
CREATE TABLE tank_registry_trim LIKE tank_registry_work;
INSERT INTO tank_registry_trim
    SELECT *
    FROM tank_registry_work
;
INSERT INTO tank_registry_trim (tank_id, tank_name, capacity_m3) VALUES
    ('TQ-07', '   ', 5)
;

--       09.a: COALESCE(NULLIF(tank_name, ''), '(no name)')
/*
Expected:
1 row per tank (clean_id, display_name)
9 rows
    TANK-07, Sludge Thickening
    TQ-01, Equalization
    TQ-02, Neutralization
    TQ-03, Coagulation
    TQ-04, (no name)
    TQ-05, Filtration
    TQ-06, (no name)
    TQ-07, '   '
    TQ-100, Flotation
Note: NULLIF(tank_name, '') can't turn TQ-07's name into NULL: '   ' <> '' (NO PAD)
*/
SELECT
    TRIM(tank_id) AS clean_id,
    COALESCE(NULLIF(tank_name, ''), '(no name)') AS display_name
FROM tank_registry_trim
ORDER BY
    clean_id
;

--       09.b: same, but with TRIM inside the NULLIF
/*
Expected:
1 row per tank (clean_id, display_name)
9 rows
    TANK-07, Sludge Thickening
    TQ-01, Equalization
    TQ-02, Neutralization
    TQ-03, Coagulation
    TQ-04, (no name)
    TQ-05, Filtration
    TQ-06, (no name)
    TQ-07, (no name)
    TQ-100, Flotation
Note: TRIM(tank_name) changes '   ' to '' and makes the NULLIF work
*/
SELECT
    TRIM(tank_id) AS clean_id,
    COALESCE(NULLIF(TRIM(tank_name), ''), '(no name)') AS display_name
FROM tank_registry_trim
ORDER BY
    clean_id
;

-- Exercise 10: For every tank in tank_registry, build a label 'id - name'
--       in two ways: with CONCAT and with CONCAT_WS.
--       Columns: tank_id, label_concat, label_concat_ws
/*
Expected:
1 row per tank (tank_id, label_concat, label_concat_ws)
4 rows
    TQ-01, TQ-01 - Equalization, TQ-01 - Equalization
    TQ-02, TQ-02 - Neutralization, TQ-02 - Neutralization
    TQ-03, TQ-03 - Coagulation, TQ-03 - Coagulation
    TQ-04, NULL, TQ-04
*/
SELECT
    reg.tank_id,
    CONCAT(reg.tank_id, ' - ', reg.tank_name) AS label_concat,
    CONCAT_WS(' - ', reg.tank_id, reg.tank_name) AS label_concat_ws
FROM tank_registry AS reg
ORDER BY
    reg.tank_id
;

-- Exercise 11: For every tank in tank_registry, show its number of readings
--       and its number of maintenance records, without multiplying rows.
--       Tanks with nothing must show 0.
--       Columns: tank_id, n_readings, n_maintenances
/*
Expected:
1 row per tank (tank_id, n_readings, n_maintenances)
4 rows
    TQ-01, 6, 2
    TQ-02, 7, 1
    TQ-03, 7, 0
    TQ-04, 0, 0
*/
SELECT
    reg.tank_id,
    COALESCE(rd.n_readings, 0) AS n_readings,
    COALESCE(mt.n_maintenances, 0) AS n_maintenances
FROM tank_registry AS reg
LEFT JOIN (
    SELECT
        tank_id,
        COUNT(reading_id) AS n_readings
    FROM tank_readings
    GROUP BY
        tank_id
) AS rd ON rd.tank_id = reg.tank_id
LEFT JOIN (
    SELECT
        tank_id,
        COUNT(maintenance_id) AS n_maintenances
    FROM tank_maintenance
    GROUP BY
        tank_id
) AS mt ON mt.tank_id = reg.tank_id
ORDER BY
    reg.tank_id
;

-- Exercise 12: Which tanks have an average pH ABOVE the overall average pH
--       (all readings)? Use HAVING with a subquery. Average with 2 decimals.
--       Columns: tank_id, avg_ph
/*
Expected:
1 row per tank (tank_id, avg_ph)
1 row
    TQ-02, 8.03
Note: total AVG = 7.376
*/
SELECT
    tank_id,
    ROUND(AVG(ph), 2) AS avg_ph
FROM tank_readings
GROUP BY
    tank_id
HAVING AVG(ph) > (
    SELECT AVG(ph)
    FROM tank_readings
)
;

-- Exercise 13: Classify EVERY tank in tank_registry by its average pH:
--       below 7.0 -> 'acidic_trend'; 7.0 up to 7.5 (inclusive) -> 'neutral';
--       above 7.5 -> 'alkaline_trend'; no readings -> 'no_data'.
--       Columns: tank_id, avg_ph, ph_trend
/*
Expected:
1 row per tank (tank_id, avg_ph, ph_trend)
4 rows
    TQ-01, 7.05, neutral
    TQ-02, 8.03, alkaline_trend
    TQ-03, 7.01, neutral
    TQ-04, NULL, no_data
*/
SELECT
    reg.tank_id,
    ROUND(AVG(tr.ph), 2) AS avg_ph,
    CASE
        WHEN AVG(tr.ph) IS NULL THEN 'no_data'
        WHEN AVG(tr.ph) < 0 OR AVG(tr.ph) > 14.0 THEN 'invalid'
        WHEN AVG(tr.ph) < 7.0 THEN 'acidic_trend'
        WHEN AVG(tr.ph) <= 7.5 THEN 'neutral'
        ELSE 'alkaline_trend'
    END AS ph_trend
FROM tank_registry AS reg
LEFT JOIN
    tank_readings AS tr
    ON tr.tank_id = reg.tank_id
GROUP BY
    reg.tank_id
ORDER BY
    reg.tank_id
;

-- Exercise 13.b: Same result as Exercise 13, rewritten:
--       compute the average pH per tank ONCE in a derived table
--       (LEFT JOIN to tank_registry), and use a stepped CASE
--       (each WHEN only checks the upper limit).
--       Columns: tank_id, avg_ph, ph_trend
/*
Expected:
1 row per tank (tank_id, avg_ph, ph_trend)
4 rows
    TQ-01, 7.05, neutral
    TQ-02, 8.03, alkaline_trend
    TQ-03, 7.01, neutral
    TQ-04, NULL, no_data
*/
SELECT
    reg.tank_id,
    ROUND(ta.avg_ph, 2) AS avg_ph,
    CASE
        WHEN ta.avg_ph IS NULL THEN 'no_data'
        WHEN ta.avg_ph < 0 OR ta.avg_ph > 14.0 THEN 'invalid'
        WHEN ta.avg_ph < 7.0 THEN 'acidic_trend'
        WHEN ta.avg_ph <= 7.5 THEN 'neutral'
        ELSE 'alkaline_trend'
    END AS ph_trend
FROM tank_registry AS reg
LEFT JOIN (
    SELECT
        tank_id,
        AVG(ph) AS avg_ph
    FROM tank_readings
    GROUP BY
        tank_id
) AS ta ON ta.tank_id = reg.tank_id
ORDER BY
    reg.tank_id
;

-- Exercise 14: The TQ-03 pH sensor was miscalibrated on 2026-11-18:
--       add 0.10 to every TQ-03 pH reading of that day.
--       Work ONLY on tank_readings_work (recreate it as a copy, idempotent).
--       Steps: rehearsal (SELECT/COUNT with the same WHERE) ->
--       START TRANSACTION -> UPDATE -> check -> ROLLBACK.
--       Use a half-open date range.
DROP TABLE IF EXISTS tank_readings_work;
CREATE TABLE tank_readings_work LIKE tank_readings;
INSERT INTO tank_readings_work
    SELECT *
    FROM tank_readings
;
-- How many rows will be updated?
/*
Expected:
1 row (readings_to_change)
    4
*/
SELECT
    COUNT(*) AS readings_to_change
FROM tank_readings_work
WHERE
    tank_id = 'TQ-03'
    AND reading_time >= '2026-11-18'
    AND reading_time < '2026-11-19'
;

START TRANSACTION;
/*
Expected:
4 rows affected
*/
UPDATE tank_readings_work
    SET ph = ph + 0.10
    WHERE
        tank_id = 'TQ-03'
        AND reading_time >= '2026-11-18'
        AND reading_time < '2026-11-19'
;
-- Check affected rows
/*
Expected:
1 row per reading (reading_id, tank_id, ph)
4 rows
    14, TQ-03, 6.90
    15, TQ-03, 6.75
    16, TQ-03, 7.00
    17, TQ-03, 5.95
*/
SELECT
    reading_id,
    tank_id,
    ph
FROM tank_readings_work
WHERE
    tank_id = 'TQ-03'
    AND reading_time >= '2026-11-18'
    AND reading_time < '2026-11-19'
;

ROLLBACK;
/*
Expected after rollback:
1 row per reading (reading_id, tank_id, ph)
4 rows
    14, TQ-03, 6.80
    15, TQ-03, 6.65
    16, TQ-03, 6.90
    17, TQ-03, 5.85
*/
SELECT
    reading_id,
    tank_id,
    ph
FROM tank_readings_work
WHERE
    tank_id = 'TQ-03'
    AND reading_time >= '2026-11-18'
    AND reading_time < '2026-11-19'
;

-- Exercise 15 (optional): Test the 'ok' branch of Exercise 08 (file 12).
--       Create tank_maintenance_work as a copy (idempotent), add a TQ-03
--       maintenance on 2026-12-01 and rerun the next due date / status logic.
--       Columns: same as Ex08 of file 12
/*
Expected:
1 row per tank (tank_id, last_maint, next_due, status)
4 rows
    TQ-01, 2026-03-10, 2026-06-08, overdue
    TQ-02, 2026-02-10, 2026-05-11, overdue
    TQ-03, 2026-12-01, 2027-03-01, ok
    TQ-04, NULL, NULL, no_record
Note:
Run date: 2026-12-10
*/

DROP TABLE IF EXISTS tank_maintenance_work;
CREATE TABLE tank_maintenance_work LIKE tank_maintenance;
INSERT INTO tank_maintenance_work
    SELECT *
    FROM tank_maintenance
;
INSERT INTO tank_maintenance_work (tank_id, maint_date) VALUES
    ('TQ-03', '2026-12-01')
;
SELECT
    reg.tank_id,
    MAX(mt.maint_date) AS last_maint,
    DATE_ADD(MAX(mt.maint_date), INTERVAL 90 DAY) AS next_due,
    CASE
        WHEN MAX(mt.maint_date) IS NULL THEN 'no_record'
        WHEN DATE_ADD(MAX(mt.maint_date), INTERVAL 90 DAY) < CURRENT_DATE THEN 'overdue' -- more than 90 days, overdue
        ELSE 'ok' -- due today still counts as ok
    END AS status
FROM tank_registry AS reg
LEFT JOIN tank_maintenance_work AS mt
ON mt.tank_id = reg.tank_id
GROUP BY
    reg.tank_id
ORDER BY
    reg.tank_id
;
