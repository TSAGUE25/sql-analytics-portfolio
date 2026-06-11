-- Requête 9 : Analyse des retours par catégorie et motif
-- Démontre : LEFT JOIN, taux de retour, agrégations conditionnelles

WITH sales_by_product AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        SUM(oi.quantity)                                      AS unites_vendues,
        COUNT(DISTINCT oi.order_id)                           AS commandes_avec_produit
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.status IN ('completed', 'refunded')
    GROUP BY p.product_id, p.product_name, p.category
),
returns_by_product AS (
    SELECT
        r.product_id,
        COUNT(*)                                              AS nb_retours,
        COUNT(CASE WHEN r.reason = 'Défaut produit'   THEN 1 END) AS defaut,
        COUNT(CASE WHEN r.reason = 'Ne convient pas'  THEN 1 END) AS inadapte,
        COUNT(CASE WHEN r.reason = 'Erreur commande'  THEN 1 END) AS erreur_cmd,
        COUNT(CASE WHEN r.reason LIKE '%prix%'        THEN 1 END) AS prix
    FROM returns r
    GROUP BY r.product_id
)
SELECT
    sp.category,
    sp.product_name,
    sp.unites_vendues,
    COALESCE(rp.nb_retours, 0)                                AS nb_retours,
    ROUND(COALESCE(rp.nb_retours, 0) * 100.0 / NULLIF(sp.unites_vendues, 0), 1)
                                                              AS taux_retour_pct,
    COALESCE(rp.defaut, 0)                                    AS retours_defaut,
    COALESCE(rp.inadapte, 0)                                  AS retours_inadapte
FROM sales_by_product sp
LEFT JOIN returns_by_product rp ON sp.product_id = rp.product_id
ORDER BY taux_retour_pct DESC, nb_retours DESC;
