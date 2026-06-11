-- Requête 10 : Dashboard exécutif — KPIs synthétiques multi-sources
-- Démontre : CTEs multiples, UNION ALL, métriques composite, rapport de synthèse

WITH kpi_revenue AS (
    SELECT
        'CA total (complété)'                                 AS kpi,
        CAST(ROUND(SUM(oi.quantity * oi.unit_price), 0) AS TEXT) AS valeur,
        '€'                                                   AS unite
    FROM orders o JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'completed'
),
kpi_orders AS (
    SELECT
        'Nombre de commandes (complétées)'                    AS kpi,
        CAST(COUNT(DISTINCT order_id) AS TEXT)                AS valeur,
        'commandes'                                           AS unite
    FROM orders WHERE status = 'completed'
),
kpi_customers AS (
    SELECT
        'Clients ayant commandé au moins 1x'                  AS kpi,
        CAST(COUNT(DISTINCT customer_id) AS TEXT)             AS valeur,
        'clients'                                             AS unite
    FROM orders WHERE status = 'completed'
),
kpi_basket AS (
    SELECT
        'Panier moyen'                                        AS kpi,
        CAST(ROUND(SUM(oi.quantity * oi.unit_price) / NULLIF(COUNT(DISTINCT o.order_id), 0), 2) AS TEXT) AS valeur,
        '€/commande'                                          AS unite
    FROM orders o JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'completed'
),
kpi_return_rate AS (
    SELECT
        'Taux de retour global'                               AS kpi,
        CAST(ROUND(
            (SELECT COUNT(*) FROM returns) * 100.0 /
            NULLIF((SELECT SUM(quantity) FROM order_items oi
                    JOIN orders o ON oi.order_id = o.order_id
                    WHERE o.status IN ('completed','refunded')), 0)
        , 2) AS TEXT)                                         AS valeur,
        '%'                                                   AS unite
),
kpi_top_category AS (
    SELECT
        'Catégorie n°1 (CA)'                                  AS kpi,
        p.category                                            AS valeur,
        '—'                                                   AS unite
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.status = 'completed'
    GROUP BY p.category
    ORDER BY SUM(oi.quantity * oi.unit_price) DESC
    LIMIT 1
),
kpi_churn_rate AS (
    SELECT
        'Taux de churn (inactifs > 180j)'                     AS kpi,
        CAST(ROUND(
            COUNT(CASE
                WHEN JULIANDAY('2024-04-01') - JULIANDAY(COALESCE(last_order, signup_date)) > 180
                THEN 1 END) * 100.0 / COUNT(*), 1
        ) AS TEXT)                                            AS valeur,
        '%'                                                   AS unite
    FROM (
        SELECT c.customer_id, c.signup_date,
               MAX(o.order_date) AS last_order
        FROM customers c
        LEFT JOIN orders o ON c.customer_id = o.customer_id AND o.status = 'completed'
        GROUP BY c.customer_id, c.signup_date
    )
)
SELECT * FROM kpi_revenue
UNION ALL SELECT * FROM kpi_orders
UNION ALL SELECT * FROM kpi_customers
UNION ALL SELECT * FROM kpi_basket
UNION ALL SELECT * FROM kpi_return_rate
UNION ALL SELECT * FROM kpi_top_category
UNION ALL SELECT * FROM kpi_churn_rate;
