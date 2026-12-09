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
