{{
    config(
    materialized='incremental',
    on_schema_change='fail'
    )
}}
WITH silver_airport_comments AS (
    SELECT * FROM {{ ref('src_airport_comments') }}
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
{% if is_incremental() %}
    AND comment_id > (SELECT MAX(t.comment_id) FROM {{ this }} AS t)
{% endif %}
