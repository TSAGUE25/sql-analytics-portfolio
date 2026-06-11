-- Requête 7 : Détection des clients churners (inactifs depuis > 90 jours)
-- Démontre : JULIANDAY, sous-requête corrélée, CASE, taux de churn SQL

WITH last_activity AS (
    SELECT
        c.customer_id,
        c.segment,
        c.city,
        c.signup_date,
        MAX(o.order_date)                                     AS derniere_commande,
        COUNT(DISTINCT o.order_id)                            AS nb_commandes_total,
        ROUND(SUM(oi.quantity * oi.unit_price), 2)            AS ca_total
    FROM customers c
    LEFT JOIN orders o    ON c.customer_id = o.customer_id AND o.status = 'completed'
    LEFT JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY c.customer_id, c.segment, c.city, c.signup_date
),
churn_flagged AS (
    SELECT
        *,
        CAST(JULIANDAY('2024-04-01') - JULIANDAY(COALESCE(derniere_commande, signup_date))
             AS INTEGER)                                      AS jours_inactivite,
        CASE
            WHEN derniere_commande IS NULL                    THEN 'Jamais commandé'
            WHEN JULIANDAY('2024-04-01') - JULIANDAY(derniere_commande) > 180 THEN 'Churner'
            WHEN JULIANDAY('2024-04-01') - JULIANDAY(derniere_commande) > 90  THEN 'À risque'
            ELSE 'Actif'
        END                                                   AS statut_churn
    FROM last_activity
)
SELECT
    statut_churn,
    COUNT(*)                                                  AS nb_clients,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1)       AS pct_total,
    ROUND(AVG(ca_total), 0)                                   AS ca_moyen_eur,
    ROUND(AVG(nb_commandes_total), 1)                         AS commandes_moy,
    ROUND(AVG(jours_inactivite), 0)                           AS inactivite_moy_jours
FROM churn_flagged
GROUP BY statut_churn
ORDER BY nb_clients DESC;
