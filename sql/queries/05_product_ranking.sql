-- Requête 5 : Classement des produits par catégorie (RANK, DENSE_RANK)
-- Démontre : PARTITION BY, RANK(), ROW_NUMBER(), marge brute

WITH product_sales AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        p.unit_price,
        p.cost_price,
        COUNT(DISTINCT oi.order_id)                              AS nb_commandes,
        SUM(oi.quantity)                                         AS unites_vendues,
        ROUND(SUM(oi.quantity * oi.unit_price), 2)               AS ca_total,
        ROUND(SUM(oi.quantity * (oi.unit_price - p.cost_price)), 2) AS marge_brute
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.status = 'completed'
    GROUP BY p.product_id, p.product_name, p.category, p.unit_price, p.cost_price
),
ranked AS (
    SELECT
        *,
        ROUND(marge_brute / NULLIF(ca_total, 0) * 100, 1)       AS taux_marge_pct,
        RANK()       OVER (PARTITION BY category ORDER BY ca_total DESC)       AS rang_ca,
        DENSE_RANK() OVER (PARTITION BY category ORDER BY marge_brute DESC)    AS rang_marge,
        ROW_NUMBER() OVER (PARTITION BY category ORDER BY unites_vendues DESC) AS rang_volume
    FROM product_sales
)
SELECT
    category,
    product_name,
    ca_total,
    marge_brute,
    taux_marge_pct,
    unites_vendues,
    rang_ca,
    rang_marge
FROM ranked
ORDER BY category, rang_ca;
