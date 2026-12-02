SELECT segment_type, segment_value, COUNT(*) AS n
FROM {{ ref('fct_funnel_by_segment') }}
GROUP BY segment_type, segment_value
HAVING COUNT(*) > 1
