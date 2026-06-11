-- Requête 8 : Analyse panier — produits souvent achetés ensemble
-- Démontre : self-JOIN, combinaisons de paires, support / fréquence

WITH product_pairs AS (
    SELECT
        oi1.product_id                                        AS product_a,
        oi2.product_id                                        AS product_b,
        COUNT(DISTINCT oi1.order_id)                          AS nb_paniers_communs
    FROM order_items oi1
    JOIN order_items oi2
        ON oi1.order_id = oi2.order_id
        AND oi1.product_id < oi2.product_id
    JOIN orders o ON oi1.order_id = o.order_id
    WHERE o.status = 'completed'
    GROUP BY oi1.product_id, oi2.product_id
    HAVING COUNT(DISTINCT oi1.order_id) >= 3
),
total_orders AS (
    SELECT COUNT(DISTINCT order_id) AS n FROM orders WHERE status = 'completed'
)
SELECT
    pa.product_name                                           AS produit_a,
    pb.product_name                                           AS produit_b,
    pa.category                                               AS categorie_a,
    pb.category                                               AS categorie_b,
    pp.nb_paniers_communs,
    ROUND(pp.nb_paniers_communs * 100.0 / t.n, 2)            AS support_pct
FROM product_pairs pp
JOIN products pa ON pp.product_a = pa.product_id
JOIN products pb ON pp.product_b = pb.product_id
CROSS JOIN total_orders t
ORDER BY pp.nb_paniers_communs DESC
LIMIT 15;
