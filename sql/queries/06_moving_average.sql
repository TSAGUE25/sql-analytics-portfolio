-- Requête 6 : Moyenne mobile 3 mois du CA (lissage tendance)
-- Démontre : AVG() OVER (ORDER BY ... ROWS BETWEEN), tendances

WITH monthly AS (
    SELECT
        strftime('%Y-%m', o.order_date)                       AS mois,
        ROUND(SUM(oi.quantity * oi.unit_price), 2)            AS ca_mensuel,
        COUNT(DISTINCT o.order_id)                            AS nb_commandes
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'completed'
    GROUP BY mois
)
SELECT
    mois,
    ca_mensuel,
    nb_commandes,
    ROUND(
        AVG(ca_mensuel) OVER (
            ORDER BY mois
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ), 2
    )                                                         AS ma3_ca,
    ROUND(
        AVG(nb_commandes) OVER (
            ORDER BY mois
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ), 1
    )                                                         AS ma3_commandes,
    SUM(ca_mensuel) OVER (ORDER BY mois)                      AS ca_cumule,
    ROUND(
        ca_mensuel - LAG(ca_mensuel, 1) OVER (ORDER BY mois), 2
    )                                                         AS variation_mom
FROM monthly
ORDER BY mois;
