{{ config(materialized='ephemeral') }}
WITH src_airport_comments AS (
    SELECT * FROM {{ source('airstats','comments') }}
)
SELECT
    id AS comment_id,
    airportIdent,
    "date" AS comment_timestamp,
    memberNickname,
    subject AS comment_subject,
    body AS comment_body
FROM src_airport_comments