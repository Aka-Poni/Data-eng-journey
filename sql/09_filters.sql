USE sensor_lab;

-- Query 01: Show tanks from tank_registry whose names end with 'ization'
/*
Expected:
One row per tank (tank_id, tank_name)
2 rows:
    TQ-01, Equalization
    TQ-02, Neutralization
*/
SELECT
    reg.tank_id,
    reg.tank_name
FROM tank_registry AS reg
WHERE reg.tank_name LIKE '%ization'
;

-- Query 02: Show maintenances from tank_maintenance that have 'sensor' anywhere
/*
Expected:
One row per maintenance record (tank_id, maint_description)
1 row:
    TQ-01, Level sensor replacement
*/
SELECT
    mt.tank_id,
    mt.maint_description
FROM tank_maintenance AS mt
WHERE mt.maint_description LIKE '%sensor%'
;

-- Query 03: readings for TQ-01 and TQ-03 with ph <= 6.5 using IN
/*
Expected:
One row per reading (tank_id, ph)
2 rows:
    TQ-01, 6.12
    TQ-03, 5.85
USING OR: WHERE (rd.tank_id = 'TQ-01' OR rd.tank_id= 'TQ-03') AND rd.ph <= 6.5
*/
SELECT
    rd.tank_id,
    rd.ph
FROM tank_readings AS rd
WHERE rd.tank_id IN ('TQ-01', 'TQ-03')
AND rd.ph <= 6.5
;

-- Query 04: Show tanks from tank_registry that are not 'Equalization' or 'Coagulation'
/*
Expected:
One row per tank (tank_id, tank_name)
1 row:
    TQ-02, Neutralization
TQ-04 doesn't show. Comparing with NULL discards the row. TQ-04 has NULL in tank_name.
*/
SELECT
    reg.tank_id,
    reg.tank_name
FROM tank_registry AS reg
WHERE reg.tank_name NOT IN ('Equalization', 'Coagulation')
;

-- Query 04.b: Show tanks from tank_registry that are not 'Equalization' or 'Coagulation' or NULL
/*
Wanted:
One row per tank (tank_id, tank_name)
2 rows:
    TQ-02, Neutralization
    TQ-04, NULL
Actual:
0 rows. NOT IN expands to <> 'Equalization' AND <> 'Coagulation' AND <> NULL. The last comparison is always UNKNOWN, so the AND is never TRUE, and WHERE only keeps rows that are TRUE. NOT EXISTS is safer with subqueries.
*/
SELECT
    reg.tank_id,
    reg.tank_name
FROM tank_registry AS reg
WHERE reg.tank_name NOT IN ('Equalization', 'Coagulation', NULL)
;