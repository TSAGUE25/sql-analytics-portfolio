-- Requête 2 : Lifetime Value (LTV) par client et segment
-- Démontre : agrégations multi-niveaux, JULIANDAY, CTE, classement

WITH customer_orders AS (
    SELECT
        o.customer_id,
        c.segment,
        c.city,
        COUNT(DISTINCT o.order_id)                               AS nb_commandes,
        ROUND(SUM(oi.quantity * oi.unit_price), 2)               AS ca_total,
        MIN(o.order_date)                                        AS premiere_commande,
        MAX(o.order_date)                                        AS derniere_commande,
        ROUND(
            (JULIANDAY(MAX(o.order_date)) - JULIANDAY(MIN(o.order_date))) / 30.0,
            1
        )                                                        AS duree_relation_mois
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.status = 'completed'
    GROUP BY o.customer_id, c.segment, c.city
),
ltv_calc AS (
    SELECT
        *,
        ROUND(ca_total / NULLIF(nb_commandes, 0), 2)             AS panier_moyen,
        ROUND(ca_total / NULLIF(duree_relation_mois, 0), 2)      AS ca_mensuel_moyen,
        NTILE(4) OVER (ORDER BY ca_total DESC)                   AS quartile_ltv
    FROM customer_orders
)
SELECT
    customer_id,
    segment,
    city,
    nb_commandes,
    ca_total,
    panier_moyen,
    duree_relation_mois,
    ca_mensuel_moyen,
    CASE quartile_ltv
        WHEN 1 THEN 'Gold'
        WHEN 2 THEN 'Silver'
        WHEN 3 THEN 'Bronze'
        ELSE 'Standard'
    END                                                          AS ltv_tier
FROM ltv_calc
ORDER BY ca_total DESC
LIMIT 20;
