WITH events AS (
    SELECT * FROM {{ ref('stg_ga4__events') }}
)

SELECT
    user_pseudo_id,
    ga_session_id,
    CONCAT(user_pseudo_id, '-', CAST(ga_session_id AS STRING)) AS session_key,
    MIN(event_date) AS session_date,
    ANY_VALUE(device_category) AS device_category,
    ANY_VALUE(traffic_medium) AS traffic_medium,
    ANY_VALUE(country) AS country,
    MAX(IF(event_name = 'view_item', 1, 0)) AS viewed_item,
    MAX(IF(event_name = 'add_to_cart', 1, 0)) AS added_to_cart,
    MAX(IF(event_name = 'begin_checkout', 1, 0)) AS began_checkout,
    MAX(IF(event_name = 'purchase', 1, 0)) AS purchased
FROM events
GROUP BY user_pseudo_id, ga_session_id