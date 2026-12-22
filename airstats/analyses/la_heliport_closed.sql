-- Valida el cambio que se realizó en la capa silver
SELECT * FROM {{ ref('scd_silver_airports') }}
WHERE airport_ident = 'US-3302'