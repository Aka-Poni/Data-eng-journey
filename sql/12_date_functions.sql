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

-- Exercise 02: Readings per hour of the day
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

-- Exercise 03: Splitting the maintenance date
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

-- Exercise 04: Formatting for a report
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

-- Exercise 05: Filtering one day with a half-open range
/*
Same rows as Ex04 (TQ-02 on 2026-11-19), but filter without wrapping reading_time in a function.
Columns: tank_id, reading_time. Order by reading_time.
Add one line explaining why this version is sargable and the DATE() one is not.
Expected:
1 row per reading (tank_id, reading_time)
4 rows
    TQ-02, 2026-11-19 08:00:00
    TQ-02, 2026-11-19 12:00:00
    TQ-02, 2026-11-19 16:00:00
    TQ-02, 2026-11-19 20:00:00
Sargable conditions let the index skip rows we don't need; DATE() hides the column, so every row is read.
*/
SELECT
    tr.tank_id,
    tr.reading_time
FROM tank_readings AS tr
WHERE
    tr.tank_id = 'TQ-02'
    AND tr.reading_time >= '2026-11-19'
    AND tr.reading_time < '2026-11-20'
ORDER BY
    tr.reading_time
;

-- Exercise 06: Days between maintenances
/*
From tank_maintenance, use DATEDIFF() to get the days between the first and the last
maintenance of each tank.
Columns: tank_id, first_maint, last_maint, days_between.
In the Expected, explain the result for a tank with only one maintenance.
Expected:
1 row per tank (tank_id, first_maint, last_maint, days_between)
2 rows
    TQ-01, 2026-01-10, 2026-03-10, 59
    TQ-02, 2026-02-10, 2026-02-10, 0 - DATEDIFF uses first and last dates. They are the same so it returns 0
*/
SELECT
    mt.tank_id,
    MIN(mt.maint_date) AS first_maint,
    MAX(mt.maint_date) AS last_maint,
    DATEDIFF(MAX(mt.maint_date), MIN(mt.maint_date)) AS days_between
FROM tank_maintenance AS mt
GROUP BY
    mt.tank_id
;

-- Exercise 07: Days since the last maintenance
/*
All tanks from tank_registry, including those never maintained.
Columns: tank_id, last_maint, today, days_since.
Use CURRENT_DATE. days_since changes every day, so say in the Expected which date you ran it.
Run date: 2026-12-08
Expected:
1 row per tank (tank_id, last_maint, today, days_since)
4 rows
    TQ-01, 2026-03-10, 2026-12-08, 273
    TQ-02, 2026-02-10, 2026-12-08, 301
    TQ-03, NULL, 2026-12-08, NULL
    TQ-04, NULL, 2026-12-08, NULL
*/
SELECT
    reg.tank_id,
    MAX(mt.maint_date) AS last_maint,
    CURRENT_DATE AS today,
    DATEDIFF(CURRENT_DATE, MAX(mt.maint_date)) AS days_since
FROM tank_registry AS reg
LEFT JOIN tank_maintenance AS mt
ON mt.tank_id = reg.tank_id
GROUP BY
    reg.tank_id
;

-- Exercise 08: Next maintenance due
/*
Next due date = last maintenance + 90 days (DATE_ADD with INTERVAL).
Columns: tank_id, last_maint, next_due, status.
status: 'overdue', 'ok' or 'no_record'.
Expected:
1 row per tank (tank_id, last_maint, next_due, status)
4 rows
    TQ-01, 2026-03-10, 2026-06-08, overdue
    TQ-02, 2026-02-10, 2026-05-11, overdue
    TQ-03, NULL, NULL, no_record
    TQ-04, NULL, NULL, no_record
no row hits 'ok' with the current data
*/
SELECT
    reg.tank_id,
    MAX(mt.maint_date) AS last_maint,
    DATE_ADD(MAX(mt.maint_date), INTERVAL 90 DAY) AS next_due,
    CASE
        WHEN MAX(mt.maint_date) IS NULL THEN 'no_record'
        WHEN DATE_ADD(MAX(mt.maint_date), INTERVAL 90 DAY) < CURRENT_DATE THEN 'overdue' -- more than 90 days, overdue
        WHEN DATE_ADD(MAX(mt.maint_date), INTERVAL 90 DAY) >= CURRENT_DATE THEN 'ok' -- due today still counts as ok
        ELSE 'invalid'
    END AS status
FROM tank_registry AS reg
LEFT JOIN tank_maintenance AS mt
ON mt.tank_id = reg.tank_id
GROUP BY
    reg.tank_id
;
