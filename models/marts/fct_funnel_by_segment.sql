WITH sessions AS (
    SELECT * FROM {{ ref('int_sessions') }}
),

unpivoted AS (
    SELECT 'device' AS segment_type, device_category AS segment_value,
           viewed_item, added_to_cart, began_checkout, purchased
    FROM sessions
    UNION ALL
    SELECT 'traffic_medium', traffic_medium,
           viewed_item, added_to_cart, began_checkout, purchased
    FROM sessions
    UNION ALL
    SELECT 'country', country,
           viewed_item, added_to_cart, began_checkout, purchased
    FROM sessions
),

counts AS (
    SELECT
        segment_type,
        segment_value,
        COUNT(*) AS sessions,
        COUNTIF(viewed_item = 1) AS step1_viewed,
        COUNTIF(viewed_item = 1 AND added_to_cart = 1) AS step2_cart,
        COUNTIF(viewed_item = 1 AND added_to_cart = 1 AND began_checkout = 1) AS step3_checkout,
        COUNTIF(viewed_item = 1 AND added_to_cart = 1 AND began_checkout = 1 AND purchased = 1) AS step4_purchase
    FROM unpivoted
    GROUP BY segment_type, segment_value
)

SELECT
    *,
    ROUND(SAFE_DIVIDE(step2_cart, step1_viewed) * 100, 1) AS view_to_cart_pct,
    ROUND(SAFE_DIVIDE(step4_purchase, sessions) * 100, 2) AS overall_conversion_pct
FROM counts