WITH sessions AS (
    SELECT * FROM {{ ref('int_sessions') }}
)

SELECT
    COUNT(*) AS sessions,
    COUNTIF(viewed_item = 1) AS step1_viewed,
    COUNTIF(viewed_item = 1 AND added_to_cart = 1) AS step2_cart,
    COUNTIF(viewed_item = 1 AND added_to_cart = 1 AND began_checkout = 1) AS step3_checkout,
    COUNTIF(viewed_item = 1 AND added_to_cart = 1 AND began_checkout = 1 AND purchased = 1) AS step4_purchase
FROM sessions