USE sensor_lab;

-- Exercise 01: Readings per day
/*
Use DATE() on reading_time to count how many readings each day has.
Columns: reading_date, readings.
Expected block above the query: granularity (with columns), number of rows, values, checksum.
Expected:
One row per date (reading_date, readings)
2 rows
    2026-11-18, 10
    2026-11-19, 10
CHECKSUM: 20
*/
SELECT
    DATE(tr.reading_time) AS reading_date,
    COUNT(*) AS readings
FROM tank_readings AS tr
GROUP BY
    DATE(tr.reading_time)
;

-- Exercise 01.b: Readings per tank per day
/*
Same idea, now one row per tank and day. Columns: tank_id, reading_date, readings.
Add a checksum line to the Expected.
Expected:
1 row per tank, per date (tank_id, reading_date, readings)
6 rows
    TQ-01, 2026-11-18, 3
    TQ-01, 2026-11-19, 3
    TQ-02, 2026-11-18, 3
    TQ-02, 2026-11-19, 4
    TQ-03, 2026-11-18, 4
    TQ-03, 2026-11-19, 3
CHECKSUM: 20
*/
SELECT
    tr.tank_id,
    DATE(tr.reading_time) AS reading_date,
    COUNT(*) AS readings
FROM tank_readings AS tr
GROUP BY
    tr.tank_id,
    DATE(tr.reading_time)
;

-- Ex02: Readings per hour of the day
/*
Use HOUR() (or EXTRACT(HOUR FROM ...)) to count readings by hour, all tanks and days together.
Columns: reading_hour, readings. Order by hour.
Expected:
1 row per hour (reading_hour, readings)
4 rows
    8, 6
    12, 6
    16, 6
    20, 2
CHECKSUM: 20
*/

SELECT
    EXTRACT(HOUR FROM tr.reading_time) AS reading_hour,
    COUNT(*) AS readings
FROM tank_readings AS tr
GROUP BY
    EXTRACT(HOUR FROM tr.reading_time)
ORDER BY
    EXTRACT(HOUR FROM tr.reading_time)
;

-- Ex03: Splitting the maintenance date
/*
From tank_maintenance: tank_id, maint_date, and YEAR/MONTH/DAY as three columns.
In the Expected, say what TYPE the month column is (look at January).
Expected:
1 row per record (tank_id, maint_date, year, month, day)
3 rows
    TQ-01, 2026-01-10, 2026, 1, 10
    TQ-01, 2026-03-10, 2026, 3, 10
    TQ-02, 2026-02-10, 2026, 2, 10
    Returns month as a number, not text
*/
SELECT
    tank_id,
    maint_date,
    YEAR(maint_date) AS mt_year,
    MONTH(maint_date) AS mt_month, -- Returns month number, not text
    DAY(maint_date) AS mt_day
FROM tank_maintenance AS mt
;

-- Ex04: Formatting for a report
/*
DATE_FORMAT(reading_time, ...) to show readings from TQ-02 on 2026-11-19 as 'dd/mm/yyyy hh:mm'.
Version A uses %H for the hour, version B uses %h. Expected for BOTH before running.
Expected:
1 row per reading (tank_id, reading_time, date_ver_a, date_ver_b, date_ver_b_correct)
4 rows
    TQ-02, 2026-11-19 08:00:00, 19/11/2026 08:00, 19/11/2026 08:00, 19/11/2026 08:00 AM
    TQ-02, 2026-11-19 12:00:00, 19/11/2026 12:00, 19/11/2026 12:00, 19/11/2026 12:00 PM
    TQ-02, 2026-11-19 16:00:00, 19/11/2026 16:00, 19/11/2026 04:00, 19/11/2026 04:00 PM
    TQ-02, 2026-11-19 20:00:00, 19/11/2026 20:00, 19/11/2026 08:00, 19/11/2026 08:00 PM

Version B needs AM/PM to show the correct time since it's using 12h format
*/
SELECT
    tr.tank_id,
    tr.reading_time,
    DATE_FORMAT(tr.reading_time, '%d/%m/%Y %H:%i') AS date_ver_a,
    DATE_FORMAT(tr.reading_time, '%d/%m/%Y %h:%i') AS date_ver_b,
    DATE_FORMAT(tr.reading_time, '%d/%m/%Y %h:%i %p') AS date_ver_b_correct
FROM tank_readings AS tr
WHERE
    tr.tank_id = 'TQ-02'
    AND DATE(tr.reading_time) = '2026-11-19'
;
