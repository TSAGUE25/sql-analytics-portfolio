# Méthodologie — SQL Analytics Portfolio

## Approche

Chaque requête démontre un concept SQL avancé appliqué à un cas d'usage analytique réel. Les requêtes sont conçues pour être lisibles, commentées et directement réutilisables sur un vrai schéma e-commerce.

---

## Concepts SQL avancés démontrés

### Window Functions (Fenêtres analytiques)

```sql
-- Croissance MoM
LAG(ca_mensuel) OVER (ORDER BY annee_mois)

-- Moyenne mobile 3 mois
AVG(ca_mensuel) OVER (ORDER BY mois ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)

-- Cumul progressif
SUM(ca_mensuel) OVER (ORDER BY mois)

-- Classement par catégorie
RANK() OVER (PARTITION BY category ORDER BY ca_total DESC)
```

### CTEs (Common Table Expressions)

Les CTEs (`WITH ... AS`) améliorent la lisibilité et permettent de décomposer des requêtes complexes en étapes logiques nommées. Toutes les requêtes 2–10 en font usage.

### Analyse de cohorte

La cohorte est définie par le mois de la première commande. Le taux de rétention mesure la proportion de clients de la cohorte ayant commandé à nouveau N mois plus tard.

### Segmentation RFM

```
R (Recency)  = jours depuis la dernière commande    → NTILE(5) ASC
F (Frequency) = nombre de commandes                  → NTILE(5) DESC
M (Monetary)  = CA total                             → NTILE(5) DESC
```

Les segments (Champions, Loyal, At Risk, Lost...) sont assignés via `CASE WHEN` sur les scores R, F, M.

### Analyse panier (Market Basket)

Un self-JOIN sur `order_items` (même `order_id`, `product_id < product_id`) génère toutes les paires de produits achetés ensemble. Le support est la fréquence de co-occurrence relative au nombre total de commandes.
