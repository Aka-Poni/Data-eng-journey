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