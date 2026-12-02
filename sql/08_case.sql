USE sensor_lab;

-- Query 01: Classify each ph reading and show ph_status column in tank_readings.
/* <= 6.5 - Acidic
    >6.5 and <= 8.5 - Ok
    >8.5 - Alkaline
    Realistic range 0-14
Expected results: 
One row per reading (tank_id, reading_id, ph, ph_status) - #acids, #ok, #alkalines
20 rows:
    TQ-01 - 1, 5, 0
    TQ-02 - 0, 6, 1
    TQ-03 - 1, 5, 1
*/
SELECT
    rd.tank_id,
    rd.reading_id,
    rd.ph,
    CASE
        WHEN rd.ph IS NULL THEN 'No reading' -- Kept as a safeguard
        WHEN rd.ph = 0 THEN 'Acidic - Double check' -- 0.00 can be sensor error
        WHEN rd.ph > 0 AND rd.ph <= 6.5 THEN 'Acidic'
        WHEN rd.ph > 6.5 AND rd.ph <= 8.5 THEN 'Ok'
        WHEN rd.ph > 8.5 AND rd.ph <= 14 THEN 'Alkaline'
        ELSE 'Invalid'
    END AS ph_status
FROM tank_readings AS rd
;

-- Query 01.b: Count ph_status from Q01.
/* 
Expected results: 
One row per tank + status (tank_id, ph_status, total_readings)
7 rows: (ph_status won't show if the tank doesn't have at least one reading in that status)
    TQ-01, Acidic, 1
    TQ-01, Ok, 5
    TQ-02, Alkaline, 1
    TQ-02, Ok, 6
    TQ-03, Acidic, 1
    TQ-03, Alkaline, 1
    TQ-03, Ok, 5
    */
SELECT
    rd.tank_id,
    CASE
        WHEN rd.ph IS NULL THEN 'No reading' -- Kept as a safeguard
        WHEN rd.ph = 0 THEN 'Acidic - Double check' -- 0.00 can be sensor error
        WHEN rd.ph > 0 AND rd.ph <= 6.5 THEN 'Acidic'
        WHEN rd.ph > 6.5 AND rd.ph <= 8.5 THEN 'Ok'
        WHEN rd.ph > 8.5 AND rd.ph <= 14 THEN 'Alkaline'
        ELSE 'Invalid'
    END AS ph_status,
    COUNT(*) AS total_readings
FROM tank_readings AS rd
GROUP BY
    rd.tank_id,
    ph_status
ORDER BY
    rd.tank_id,
    ph_status
;

-- Query 02: Count ph status for each tank from tank_readings
/* <= 6.5 - Acidic
    >6.5 and <= 8.5 - Ok
    >8.5 - Alkaline
    Realistic range 0-14
Expected results:
One row per tank (tank_id, acidic_count, ok_count, alkaline_count, no_reading_count, check_count, invalid_count, total_readings)
The six status columns must add up to total_readings (checksum).
3 rows:
    TQ-01 - 1, 5, 0, 0, 0, 0, 6
    TQ-02 - 0, 6, 1, 0, 0, 0, 7
    TQ-03 - 1, 5, 1, 0, 0, 0, 7
*/

SELECT
    rd.tank_id,
    SUM(CASE
        WHEN rd.ph > 0 AND rd.ph <= 6.5 THEN 1
        ELSE 0
        END) AS acidic_count,
    SUM(CASE
        WHEN rd.ph > 6.5 AND rd.ph <= 8.5 THEN 1
        ELSE 0
        END) AS ok_count,
    SUM(CASE
        WHEN rd.ph > 8.5 AND rd.ph <= 14 THEN 1
        ELSE 0
        END) AS alkaline_count,
    SUM(CASE
        WHEN rd.ph IS NULL THEN 1 -- Kept as a safeguard
        ELSE 0
        END) AS no_reading_count,
    SUM(CASE
        WHEN rd.ph = 0 THEN 1 -- 0.00 can be sensor error
        ELSE 0
        END) AS check_count,
    SUM(CASE
        WHEN rd.ph < 0 OR rd.ph > 14 THEN 1
        ELSE 0
        END) AS invalid_count,
    COUNT(*) AS total_readings
FROM tank_readings AS rd
GROUP BY
    rd.tank_id
ORDER BY
    rd.tank_id
;

-- Query 02.b: Count ph status for each tank from tank_readings (Changing SUM to COUNT). The six status columns must add up to total_readings (checksum).
/* <= 6.5 - Acidic
    >6.5 and <= 8.5 - Ok
    >8.5 - Alkaline
    Realistic range 0-14
Expected results:
One row per tank (tank_id, acidic_count, ok_count, alkaline_count, no_reading_count, check_count, invalid_count, total_readings)

3 rows: (Exactly the same as Q02)
    TQ-01 - 1, 5, 0, 0, 0, 0, 6
    TQ-02 - 0, 6, 1, 0, 0, 0, 7
    TQ-03 - 1, 5, 1, 0, 0, 0, 7
*/

SELECT
    rd.tank_id,
    COUNT(CASE
        WHEN rd.ph > 0 AND rd.ph <= 6.5 THEN 1
        ELSE NULL -- NULL is skipped by COUNT, so non-matching rows are not counted
        END) AS acidic_count,
    COUNT(CASE
        WHEN rd.ph > 6.5 AND rd.ph <= 8.5 THEN 1
        ELSE NULL
        END) AS ok_count,
    COUNT(CASE
        WHEN rd.ph > 8.5 AND rd.ph <= 14 THEN 1
        ELSE NULL
        END) AS alkaline_count,
    COUNT(CASE
        WHEN rd.ph IS NULL THEN 1 -- Kept as a safeguard
        ELSE NULL
        END) AS no_reading_count,
    COUNT(CASE
        WHEN rd.ph = 0 THEN 1 -- 0.00 can be sensor error
        ELSE NULL
        END) AS check_count,
    COUNT(CASE
        WHEN rd.ph < 0 OR rd.ph > 14 THEN 1
        ELSE NULL
        END) AS invalid_count,
    COUNT(*) AS total_readings
FROM tank_readings AS rd
GROUP BY
    rd.tank_id
ORDER BY
    rd.tank_id
;

-- Query 02.c: Count ph status for all tanks in tank_registry. The six status columns must add up to total_readings (checksum).
/* <= 6.5 - Acidic
    >6.5 and <= 8.5 - Ok
    >8.5 - Alkaline
    Realistic range 0-14
Expected results:
One row per tank (tank_id, acidic_count, ok_count, alkaline_count, no_reading_count, check_count, invalid_count, total_readings)

4 rows: Same as Q02 for TQ-01..03; TQ-04 has no readings, so it only appears via LEFT JOIN and all counts are 0.
    TQ-01 - 1, 5, 0, 0, 0, 0, 6
    TQ-02 - 0, 6, 1, 0, 0, 0, 7
    TQ-03 - 1, 5, 1, 0, 0, 0, 7
    TQ-04 - 0, 0, 0, 0, 0, 0, 0 
*/

SELECT
    reg.tank_id,
    COUNT(CASE
        WHEN rd.ph > 0 AND rd.ph <= 6.5 THEN 1
        ELSE NULL -- NULL is skipped by COUNT, so non-matching rows are not counted
        END) AS acidic_count,
    COUNT(CASE
        WHEN rd.ph > 6.5 AND rd.ph <= 8.5 THEN 1
        ELSE NULL
        END) AS ok_count,
    COUNT(CASE
        WHEN rd.ph > 8.5 AND rd.ph <= 14 THEN 1
        ELSE NULL
        END) AS alkaline_count,
    COUNT(CASE
        WHEN rd.reading_id IS NOT NULL
        AND rd.ph IS NULL
        THEN 1 -- Kept as a safeguard 
        ELSE NULL
        END) AS no_reading_count, -- Readings that exist but have no ph value
    COUNT(CASE
        WHEN rd.ph = 0 THEN 1 -- 0.00 can be sensor error
        ELSE NULL
        END) AS check_count,
    COUNT(CASE
        WHEN rd.ph < 0 OR rd.ph > 14 THEN 1
        ELSE NULL
        END) AS invalid_count,
    COUNT(rd.reading_id) AS total_readings
FROM tank_registry AS reg
LEFT JOIN tank_readings AS rd
    ON rd.tank_id = reg.tank_id
GROUP BY
    reg.tank_id
ORDER BY
    reg.tank_id
;