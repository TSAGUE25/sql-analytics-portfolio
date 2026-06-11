-- Requête 1 : Chiffre d'affaires mensuel avec croissance YoY
-- Démontre : DATE functions, GROUP BY, LAG() window function, ROUND

WITH monthly_revenue AS (
    SELECT
        strftime('%Y', o.order_date)                          AS annee,
        strftime('%m', o.order_date)                          AS mois,
        strftime('%Y-%m', o.order_date)                       AS annee_mois,
        ROUND(SUM(oi.quantity * oi.unit_price), 2)            AS ca_mensuel,
        COUNT(DISTINCT o.order_id)                            AS nb_commandes,
        COUNT(DISTINCT o.customer_id)                         AS nb_clients_actifs
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'completed'
    GROUP BY annee, mois
)
SELECT
    annee_mois,
    ca_mensuel,
    nb_commandes,
    nb_clients_actifs,
    ROUND(ca_mensuel / nb_commandes, 2)                       AS panier_moyen,
    LAG(ca_mensuel) OVER (ORDER BY annee_mois)                AS ca_mois_precedent,
    ROUND(
        (ca_mensuel - LAG(ca_mensuel) OVER (ORDER BY annee_mois))
        / NULLIF(LAG(ca_mensuel) OVER (ORDER BY annee_mois), 0) * 100,
        1
    )                                                         AS croissance_pct
FROM monthly_revenue
ORDER BY annee_mois;
