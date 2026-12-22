{{ config(severity="warn") }}
-- Test - Prueba que las dimensiones de las pistas sean positivas cuando sean especificadas
-- La longitud y ancho deben de ser positivas mayor a 0 y no nulas
-- Esta prueba falla si no se retorna ninguna fila
-- This test fails if any rows are returned

SELECT
    runway_id,
    runway_length_ft,
    runway_width_ft
FROM {{ ref('silver_runways') }}
WHERE
    (runway_length_ft IS NOT NULL AND runway_length_ft <= 0)
    OR (runway_width_ft IS NOT NULL AND runway_width_ft <= 0)