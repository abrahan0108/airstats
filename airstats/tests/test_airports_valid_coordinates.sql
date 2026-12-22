-- Test - prueba las coordenadas de todos los aereopuertos 
-- que se encuentren en rangos geográficos válidos
-- Latitude debe estar entre -90 y 90
-- Longitude debe estar entre -180 y 180
-- Esta prueba falla si no se devuelve ninguna fila

SELECT
    airport_ident,
    airport_name,
    airport_lat,
    airport_long
FROM {{ ref('silver_airports') }}
WHERE
    (airport_lat IS NOT NULL AND (airport_lat < -90 OR airport_lat > 90))
    OR (airport_long IS NOT NULL AND (airport_long < -180 OR airport_long > 180))