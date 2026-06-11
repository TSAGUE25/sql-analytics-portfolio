-- Requête 3 : Analyse de rétention par cohorte (mois d'acquisition)
-- Démontre : CTE imbriquées, JULIANDAY, window functions, analyse cohorte

WITH first_order AS (
    SELECT
        customer_id,
        MIN(strftime('%Y-%m', order_date)) AS cohort_month
    FROM orders
    WHERE status = 'completed'
    GROUP BY customer_id
),
customer_activity AS (
    SELECT
        o.customer_id,
        f.cohort_month,
        strftime('%Y-%m', o.order_date)    AS activity_month,
        CAST(
            (strftime('%Y', o.order_date) - strftime('%Y', f.cohort_month || '-01')) * 12
            + strftime('%m', o.order_date) - strftime('%m', f.cohort_month || '-01')
            AS INTEGER
        )                                  AS months_since_first
    FROM orders o
    JOIN first_order f ON o.customer_id = f.customer_id
    WHERE o.status = 'completed'
),
cohort_size AS (
    SELECT cohort_month, COUNT(DISTINCT customer_id) AS nb_clients_cohort
    FROM first_order
    GROUP BY cohort_month
),
retention_raw AS (
    SELECT
        ca.cohort_month,
        ca.months_since_first,
        COUNT(DISTINCT ca.customer_id)     AS nb_actifs
    FROM customer_activity ca
    GROUP BY ca.cohort_month, ca.months_since_first
)
SELECT
    r.cohort_month,
    cs.nb_clients_cohort,
    r.months_since_first                   AS mois_depuis_acquisition,
    r.nb_actifs,
    ROUND(r.nb_actifs * 100.0 / cs.nb_clients_cohort, 1) AS taux_retention_pct
FROM retention_raw r
JOIN cohort_size cs ON r.cohort_month = cs.cohort_month
WHERE r.months_since_first BETWEEN 0 AND 12
ORDER BY r.cohort_month, r.months_since_first;
