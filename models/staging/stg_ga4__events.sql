SELECT
    PARSE_DATE('%Y%m%d', event_date) AS event_date,
    event_timestamp,
    event_name,
    user_pseudo_id,
    (SELECT value.int_value
     FROM UNNEST(event_params)
     WHERE key = 'ga_session_id') AS ga_session_id,
    device.category AS device_category,
    traffic_source.medium AS traffic_medium,
    geo.country AS country
FROM {{ source('ga4', 'events') }}
WHERE _TABLE_SUFFIX >= '20201126'