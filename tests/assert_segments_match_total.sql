WITH segment_totals AS (
    SELECT segment_type, SUM(sessions) AS total
    FROM {{ ref('fct_funnel_by_segment') }}
    GROUP BY segment_type
)

SELECT s.segment_type, s.total, f.sessions
FROM segment_totals s
CROSS JOIN {{ ref('fct_funnel') }} f
WHERE s.total != f.sessions