-- Requête 4 : Segmentation RFM (Recency, Frequency, Monetary)
-- Démontre : JULIANDAY, NTILE, CASE WHEN, segmentation marketing

WITH rfm_base AS (
    SELECT
        o.customer_id,
        CAST(JULIANDAY('2024-04-01') - JULIANDAY(MAX(o.order_date)) AS INTEGER)
                                                                  AS recency_days,
        COUNT(DISTINCT o.order_id)                                AS frequency,
        ROUND(SUM(oi.quantity * oi.unit_price), 2)                AS monetary
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'completed'
    GROUP BY o.customer_id
),
rfm_scored AS (
    SELECT
        *,
        NTILE(5) OVER (ORDER BY recency_days ASC)   AS r_score,
        NTILE(5) OVER (ORDER BY frequency DESC)     AS f_score,
        NTILE(5) OVER (ORDER BY monetary DESC)      AS m_score
    FROM rfm_base
),
rfm_labeled AS (
    SELECT
        *,
        (r_score + f_score + m_score)               AS rfm_total,
        CASE
            WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
            WHEN r_score >= 3 AND f_score >= 3                  THEN 'Loyal'
            WHEN r_score >= 4 AND f_score <= 2                  THEN 'New Customers'
            WHEN r_score <= 2 AND f_score >= 3                  THEN 'At Risk'
            WHEN r_score <= 2 AND f_score <= 2                  THEN 'Lost'
            ELSE 'Potential Loyalists'
        END                                         AS rfm_segment
    FROM rfm_scored
)
SELECT
    rfm_segment,
    COUNT(*)                                        AS nb_clients,
    ROUND(AVG(recency_days), 0)                     AS recency_moy_jours,
    ROUND(AVG(frequency), 1)                        AS frequence_moy,
    ROUND(AVG(monetary), 0)                         AS ca_moy_eur,
    ROUND(SUM(monetary), 0)                         AS ca_total_eur
FROM rfm_labeled
GROUP BY rfm_segment
ORDER BY ca_total_eur DESC;
