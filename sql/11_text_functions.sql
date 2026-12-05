USE sensor_lab;

-- Exercise 01: Show tank_id and tank_name (uppercase and lowercase) and the total number of characters. Order by tank_id. Use tank_registry
/*
Expected:
1 row per tank (tank_id, tank_name, upper_name, lower_name, char_count)
4 rows
    TQ-01, Equalization, EQUALIZATION, equalization, 12
    TQ-02, Neutralization, NEUTRALIZATION, neutralization, 14
    TQ-03, Coagulation, COAGULATION, coagulation, 11
    TQ-04, NULL, NULL, NULL, NULL - CHAR_LENGTH() receives NULL, so it returns NULL
*/

SELECT
    tank_id,
    tank_name,
    UPPER(tank_name) AS upper_name,
    LOWER(tank_name) AS lower_name,
    CHAR_LENGTH(tank_name) AS char_count
FROM tank_registry
ORDER BY
    tank_id
;

-- Exercise 02: Create a tank_label (TQ-01 - Equalization), one row per tank, ordered by tank_id
/*
Wanted:
1 row per tank (tank_id, tank_label)
4 rows
    TQ-01 - Equalization
    TQ-02 - Neutralization
    TQ-03 - Coagulation
    TQ-04 - (nothing to add to the label since tank_name is NULL)

    Actual:
    ...
    TQ-04: NULL (CONCAT returns NULL if any argument is NULL)
*/
SELECT
    tank_id,
    CONCAT(tank_id, ' - ', tank_name) AS tank_label
FROM tank_registry
ORDER BY
    tank_id
;

-- Exercise 02.b: Create a tank_label (TQ-01 - Equalization), one row per tank, ordered by tank_id. TQ-04 needs to show as 'TQ-04 - (no name)' (using CASE)
/*
Expected:
1 row per tank (tank_id, tank_label)
4 rows
    TQ-01 - Equalization
    TQ-02 - Neutralization
    TQ-03 - Coagulation
    TQ-04 - (no name)
*/
SELECT
    tank_id,
    CASE
        WHEN tank_name IS NULL THEN CONCAT(tank_id, ' - (no name)') -- CONCAT returns NULL if any argument is NULL, so the NULL case is handled before concatenating
        ELSE CONCAT(tank_id, ' - ', tank_name)
    END AS tank_label
FROM tank_registry
ORDER BY
    tank_id
;
-- Exercise 02.c: Create a tank_label (TQ-01 - Equalization), one row per tank, ordered by tank_id. TQ-04 needs to show as 'TQ-04 - (no name)' (using COALESCE - Same result as 02.b, but the label format is written only once)
/*
Expected:
1 row per tank (tank_id, tank_label)
4 rows
    TQ-01 - Equalization
    TQ-02 - Neutralization
    TQ-03 - Coagulation
    TQ-04 - (no name)
*/
SELECT
    tank_id,
    CONCAT(tank_id, ' - ', COALESCE(tank_name, '(no name)')) AS tank_label
FROM tank_registry
ORDER BY
    tank_id
;