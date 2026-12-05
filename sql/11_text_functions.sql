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

-- Exercise 03: Extract the tank number from tank_id using SUBSTRING
/* Source: tank_registry
Columns: tank_id, tank_number (e.g. 'TQ-01' -> '01')
Order by tank_id

Expected:
1 row per tank (tank_id, tank_number)
4 rows
    TQ-01, 01
    TQ-02, 02
    TQ-03, 03
    TQ-04, 04 -- tank_id is the PK, so it can't be NULL (tank_name being NULL doesn't matter here)
tank_number is text (SUBSTRING returns a string), so the leading zero stays: '01', not 1
*/

SELECT
    reg.tank_id,
    SUBSTRING(reg.tank_id, 4) AS tank_number -- start position is hard-coded: breaks if the prefix length changes (fixed in Ex.03.b)
FROM tank_registry AS reg
ORDER BY
    reg.tank_id
;

-- Exercise 03.b: Extract the tank number from tank_id starting after the hyphen (works for any prefix and any number size)
/* Source: tank_registry_work
Columns: tank_id, tank_number
Order by tank_id

Setup: Create tank_registry_work, a training copy of tank_registry with extra test cases
(tank_registry stays untouched so the expected results in files 06, 08 and 09 don't change)
- Idempotent: DROP TABLE IF EXISTS, CREATE TABLE ... LIKE, INSERT INTO ... SELECT
- Extra rows (comment each one with why it exists):
    tank_id with a 3-digit number (e.g. 'TQ-100')     -> Ex.03.b
    tank_id with a different prefix (e.g. 'TANK-07')  -> Ex.03.b
    tank_id with spaces before and after ('  TQ-05 ') -> Ex.04 (TRIM)
    tank_name as an empty string '' (not NULL)        -> Ex.04 ('' vs NULL)
- Check with a SELECT (Expected: how many rows?)

Wanted:
1 row per tank (tank_id, tank_number, number_visible, number_length)
8 rows
    '  TQ-05 ', 05, [05], 2
    TANK-07, 07, [07], 2
    TQ-01, 01, [01], 2
    TQ-02, 02, [02], 2
    TQ-03, 03, [03], 2
    TQ-04, 04, [04], 2
    TQ-06, 06, [06], 2 -- Located before TQ-100, text compares character by character
    TQ-100, 100, [100], 3

Actual:
1 row per tank (tank_id, tank_number, number_visible, number_length)
8 rows
    '  TQ-05 ', 05, [05 ], 3 (with ' ' at the end. trailing space comes from tank_id, fixed in Ex.04)
    ...
 */

-- Setup start
DROP TABLE IF EXISTS tank_registry_work;
CREATE TABLE tank_registry_work LIKE tank_registry;
INSERT INTO tank_registry_work
    SELECT *
    FROM tank_registry
;
INSERT INTO tank_registry_work (tank_id, tank_name, capacity_m3) VALUES
    ('TQ-100', 'Flotation', 20),   -- 3-digit number (Ex03.b)
    ('TANK-07', 'Sludge Thickening', 8),   -- different prefix (Ex03.b)
    ('  TQ-05 ', 'Filtration', 18),   -- leading/trailing spaces (Ex04, TRIM)
    ('TQ-06', '', NULL)    -- empty string, not NULL (Ex04, '' vs NULL)
;
-- Expected: 8 rows
SELECT *
FROM tank_registry_work
;
-- Setup end

SELECT
    reg.tank_id,
    SUBSTRING(
        reg.tank_id,
        LOCATE('-', reg.tank_id) + 1
    ) AS tank_number,
    CONCAT(
        '[',
        SUBSTRING(
            reg.tank_id,
            LOCATE('-', reg.tank_id) + 1),
        ']'
    ) AS number_visible,
    CHAR_LENGTH(
        SUBSTRING(
            reg.tank_id,
            LOCATE('-', reg.tank_id) + 1)
    ) AS number_length
FROM tank_registry_work AS reg
ORDER BY
    reg.tank_id
;

-- Exercise 04: Clean tank_id with TRIM and fix the tank number from Ex.03.b
/*
Source: tank_registry_work
Columns: tank_id, id_length, clean_id, clean_length, tank_number
- id_length / clean_length: CHAR_LENGTH before and after TRIM
- tank_number: same logic as Ex.03.b, but using the cleaned id
Order by clean_id
*/
/* Expected:
1 row per tank (tank_id, id_length, clean_id, clean_length, tank_number, number_visible)
8 rows
    TANK-07, 7, TANK-07, 7, 07, [07]
    TQ-01, 5, TQ-01, 5, 01, [01]
    TQ-02, 5, TQ-02, 5, 02, [02]
    TQ-03, 5, TQ-03, 5, 03, [03]
    TQ-04, 5, TQ-04, 5, 04, [04]
    '  TQ-05 ', 8, TQ-05, 5, 05, [05]
    TQ-06, 5, TQ-06, 5, 06, [06]
    TQ-100, 6, TQ-100, 6, 100, [100]
clean_id uses trimmed text so '  TQ-05 ' turns into 'TQ-05' and changes place in the ordering. Spaces come before text in ordering
*/
-- TRIM(reg.tank_id) is repeated because an alias can't be reused in the same SELECT; a derived table or CTE would compute clean_id once
SELECT
    reg.tank_id,
    CHAR_LENGTH(reg.tank_id) AS id_length,
    TRIM(reg.tank_id) AS clean_id,
    CHAR_LENGTH(
        TRIM(reg.tank_id)
    ) AS clean_length,
    SUBSTRING(
        TRIM(reg.tank_id),
        LOCATE('-', TRIM(reg.tank_id)) + 1
    ) AS tank_number,
    CONCAT(
        '[',
        SUBSTRING(
            TRIM(reg.tank_id),
            LOCATE('-', TRIM(reg.tank_id)) + 1
        ),
        ']'
    ) AS number_visible
FROM tank_registry_work AS reg
ORDER BY
    clean_id
;

-- Exercise 04.b: Compare text with = before and after TRIM (literal vs literal)
/*
Expected:
1 row (raw_match, trimmed_match, trailing_only_match)
    raw_match: 0            -- With spaces before the text, the values are different
    trimmed_match: 1        -- TRIM removes leading and trailing spaces
    trailing_only_match: 1  -- connection collation is utf8mb4_unicode_ci (PAD SPACE): trailing spaces are ignored
*/
SELECT
    '  TQ-05 ' = 'TQ-05'        AS raw_match,
    TRIM('  TQ-05 ') = 'TQ-05'  AS trimmed_match,
    'TQ-05 ' = 'TQ-05'          AS trailing_only_match
;

-- Exercise 04.c: Same trailing-space comparison, but column vs literal
/*
Expected:
1 row per tank (tank_id)
0 rows
column collation is utf8mb4_0900_ai_ci (NO PAD): trailing spaces count
Takeaway: Always clean the data at the source. The same = gives different results depending on the collation. Clean data avoids query workarounds and invisible errors
*/
SELECT
    tank_id
FROM tank_registry_work
WHERE tank_id = 'TQ-01 '
;
