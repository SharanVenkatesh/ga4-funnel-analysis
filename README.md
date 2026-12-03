# Google Merchandise Store: Where Do Shoppers Drop Off?

A session-level purchase funnel analysis of Google's GA4 ecommerce sample data, built with **BigQuery, dbt and Tableau**.

**[View the interactive dashboard](https://public.tableau.com/views/GA4FunnelAnalysis/GA4FunnelDashboard)**

## Business question
Where in the purchase journey does the store lose the most shoppers, and which customer groups should we focus on to fix it?

## Key findings
| Step | Sessions | % of previous step |
|---|---|---|
| All sessions | 271,118 | — |
| Viewed a product | 55,502 | 20.5% |
| Added to cart | 14,567 | 26.2% |
| Began checkout | 5,668 | 38.9% |
| Purchased | 2,752 | 48.6% |

- **Two big leaks:** 80% of visits never open a product, and 74% of product viewers don't add to cart.
- **The leaks are site-wide.** Both rates are nearly identical across devices (desktop, mobile, tablet) and the top 10 countries, so the cause is something every visitor sees (navigation and product pages), not one group.
- **Channels differ.** Referral traffic converts best (1.26% of sessions complete the funnel); paid search converts worst (0.75%).

## Recommendation
1. **Fix discovery and product pages site-wide.** A/B test clearer navigation, shipping costs shown upfront, and richer product information.
2. **Review paid search targeting** before increasing ad spend.

## Data quality checks (what I found before building)
- **`add_to_cart` was not tracked from Nov 1–15, 2020, and was unstable until Nov 25.** Over the full date range, a strict funnel missed 41% of purchases. I traced the gap to missing cart events by date and limited the analysis to **Nov 26, 2020 – Jan 31, 2021**.
- **0.6% of purchasers have no `view_item` event:** a small tracking gap, documented and accepted.
- **Obfuscation placeholders** (`<Other>`, `(data deleted)`) appear in traffic source and are excluded from channel comparisons.
- `traffic_source.medium` is the user's **first-acquisition channel**, not the session's source.

## Pipeline
![dbt lineage](lineage.png)

`GA4 events (BigQuery public data)` → `stg_ga4__events` → `int_sessions` → `fct_funnel`, `fct_funnel_by_segment`

| Model | Grain | Purpose |
|---|---|---|
| `stg_ga4__events` | One row per event | Unpacks the nested session ID, cleans dates, adds device, channel and country |
| `int_sessions` | One row per session | Funnel step flags per visit |
| `fct_funnel` | One row | Closed session funnel |
| `fct_funnel_by_segment` | One row per segment | Funnel by device, traffic medium and country |

**Testing:** 4 models and 9 tests pass with `dbt build`: unique and not-null keys, plus custom tests confirming no duplicate segments and that every segment type adds up to the total session count. `fct_funnel` reconciles exactly with the original exploratory BigQuery analysis.

## Method notes
- **Unit:** session (`user_pseudo_id` + `ga_session_id`).
- **Closed funnel:** a session counts at a step only if it completed every earlier step in the same visit. This excludes some purchases by returning shoppers with saved carts, so 1.02% is the full-funnel completion rate, not total conversion.

## Limitations
- Holiday season only (includes Black Friday and Cyber Monday), so no seasonal or long-term trends.
- Data is obfuscated by Google for privacy; some values are placeholders.
- No price or page-design data, so the causes of drop-off are hypotheses to test, not proven.

## Tools
BigQuery (SQL) · dbt Cloud (models, tests, docs) · GitHub (version control, pull requests) · Tableau Public
