USE AIRSTATS;

CREATE SCHEMA RAW;
-- CREATE SCHEMA STG;
-- CREATE SCHEMA CONS;

USE AIRSTATS.RAW;
/*
 * CARGA data cruda en broze
 */
-- Crear tabla infiriendo tipos automáticamente
CREATE TABLE raw.airports AS
SELECT * FROM read_csv_auto('/home/f8abrahan/projects/airstats/data/airports.csv', header = true);

-- O insertar en una tabla ya existente
COPY raw.flights FROM '/ruta/a/archivo.csv' (AUTO_DETECT true, HEADER true);


/*
    EDA AIRPORTS
 */
-- Check the airports table
SELECT * FROM RAW.airports;

-- Count airports by type
SELECT type, COUNT(*) as count
FROM raw.airports
GROUP BY type
ORDER BY count DESC;

-- Check the runways table
SELECT * FROM raw.runways LIMIT 10;

-- Check the comments table
SELECT * FROM raw.airport_comments LIMIT 10;

SELECT COUNT(*) AS N_REGISTROS FROM RAW.airport_comments; -- 16,477
SELECT COUNT(*) AS N_REGISTROS FROM RAW.airports; -- 86,585
SELECT COUNT(*) AS N_REGISTROS FROM RAW.runways; -- 49,955

DESC RAW.airport_comments; -- 16,477
DESC RAW.airports; -- 86,585
DESC RAW.runways; -- 49,955

-- src_airports
WITH src_airports AS(
    SELECT * FROM RAW.airports
)
SELECT
    ident AS airport_ident,
    type AS airport_type,
    name AS airport_name,
    latitude_deg AS airport_lat,
    longitude_deg AS airport_long,
    continent,
    iso_country,
    iso_region
FROM src_airports;

-- src_airport_comments
WITH src_airport_comments AS (
    SELECT * FROM RAW.airport_comments
)
SELECT
    id AS comment_id,
    airportIdent,
    "date" AS comment_timestamp,
    memberNickname,
    subject AS comment_subject,
    body AS comment_body
FROM src_airport_comments;

-- src_runways
WITH src_runways AS (
    SELECT * FROM RAW.runways
)
SELECT
    id AS runway_id,
    length_ft AS runway_length_ft,
    width_ft AS runway_width_ft,
    surface AS runway_surface,
    lighted AS runway_lighted,
    closed AS runway_closed
FROM src_runways;

DESC  main.src_runways;

-- silver_runways
WITH silver_runways  AS (
    SELECT * FROM main.src_runways
)
SELECT
    runway_id,
    runway_length_ft,
    runway_width_ft,
    CASE
        WHEN runway_surface IS NULL OR TRIM(runway_surface) = '' THEN '__UNKNOWN__'
        ELSE runway_surface
    END
    AS runway_surface,
    runway_lighted,
    runway_closed
FROM silver_runways;

SELECT DISTINCT runway_surface
FROM main.src_runways
ORDER BY 1;

-- silver_airport_comments
WITH silver_airport_comments AS (
    SELECT * FROM main.src_airport_comments
)
SELECT
    comment_id,
    airportIdent,
    comment_timestamp,
    CASE
        WHEN memberNickname IS NULL THEN '__UNKNOWN__'
        ELSE memberNickname
    END AS memberNickname,
    comment_subject,
    comment_body,
    now() AT TIME ZONE 'America/Mexico_City' AS loaded_at
FROM silver_airport_comments
WHERE (comment_body IS NOT NULL OR TRIM(comment_body) <> '')
AND comment_id > (SELECT MAX(comment_id) FROM silver_airport_comments)
--ORDER BY comment_id
;

DESC main.src_airport_comments;

SELECT now() AT TIME ZONE 'America/Mexico_City' AS hora_cdmx;


SELECT * FROM silver_airport_comments
order by 1;


-- Ejercicio 8
SELECT * FROM airstats.RAW.airport_comments limit 10;
DESC airstats.RAW.airport_comments;

SELECT MAX(ID) FROM airstats.RAW.airport_comments; -- 613,675
-- Inserta un nuevo registro
INSERT INTO airstats.RAW.airport_comments
    (id,threadRef,airportRef,airportIdent,date,memberNickname,subject,body)
VALUES(613675+1, 88888,30405,'ZKWS',NOW(),'f8abrahan','crazy','cuerpo de prueba');

SELECT * FROM airstats.RAW.airport_comments WHERE id = 613676;

-- comprobacion de airstats.main.silver_airport_comments
SELECT * FROM airstats.main.src_airport_comments WHERE comment_id = 613676;

select * from airstats.main.silver_airport_comments WHERE comment_id = 613676;

WITH  __dbt__cte__src_airport_comments as (

WITH src_airport_comments AS (
    SELECT * FROM "airstats"."RAW"."airport_comments"
)
SELECT
    id AS comment_id,
    airportIdent,
    "date" AS comment_timestamp,
    memberNickname,
    subject AS comment_subject,
    body AS comment_body
FROM src_airport_comments
), silver_airport_comments AS (
    SELECT * FROM __dbt__cte__src_airport_comments
)
SELECT
    comment_id,
    airportIdent,
    comment_timestamp,
    CASE
        WHEN memberNickname IS NULL THEN '__UNKNOWN__'
        ELSE memberNickname
    END AS memberNickname,
    comment_subject,
    comment_body,
    now() AT TIME ZONE 'America/Mexico_City' AS loaded_at
FROM silver_airport_comments
WHERE (comment_body IS NOT NULL OR TRIM(comment_body) <> '')

    AND comment_id > (SELECT MAX(t.comment_id) FROM "airstats"."main"."silver_airport_comments" AS t)

SELECT * FROM airstats.main.scd_silver_airports
WHERE airport_ident = 'US-3302';

UPDATE RAW.airports
SET type = 'closed'
WHERE ident = 'US-3302';

SELECT
    *
FROM RAW.airports
WHERE ident = 'US-3302'
;

SELECT * FROM "airstats"."main"."scd_silver_airports"
WHERE airport_ident = 'US-3302';

-- Agrega el snapshot de scd_silver_runways
SELECT * FROM main.silver_runways;

SELECT * FROM main.scd_silver_runways;

SELECT
    runway_id,
    -- airport_ident,
    runway_length_ft,
    runway_width_ft
FROM main.silver_runways
WHERE
    (runway_length_ft IS NOT NULL AND runway_length_ft <= 0)
    OR (runway_width_ft IS NOT NULL AND runway_width_ft <= 0)

