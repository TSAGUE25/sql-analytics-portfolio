# Dictionnaire des données — SQL Analytics Portfolio

---

## Tables

| Table | Lignes | Description |
|-------|--------|-------------|
| `customers` | 2 000 | Clients inscrits |
| `products` | 25 | Catalogue produits |
| `orders` | ~6 000 | En-têtes de commandes |
| `order_items` | ~15 000 | Lignes de commandes |
| `returns` | ~300 | Retours produits |

---

## Métriques clés

| Métrique | Formule SQL |
|----------|------------|
| **CA mensuel** | `SUM(quantity * unit_price)` sur `completed` |
| **Panier moyen** | `CA total / COUNT(DISTINCT order_id)` |
| **LTV** | `SUM(CA) par customer_id` |
| **RFM Score** | `NTILE(5)` sur Recency, Frequency, Monetary |
| **Taux de rétention** | `nb_actifs_mois_N / nb_clients_cohort` |
| **Taux de retour** | `nb_retours / unites_vendues * 100` |
| **Taux de churn** | `clients inactifs > 180j / total_clients` |
| **Support (basket)** | `nb_paniers_communs / total_commandes` |

---

## Glossaire e-commerce

| Terme | Définition |
|-------|-----------|
| **LTV** | Lifetime Value — revenu total généré par un client |
| **RFM** | Recency, Frequency, Monetary — segmentation marketing |
| **Cohorte** | Groupe de clients acquis la même période |
| **Rétention** | % clients d'une cohorte ayant recommandé à mois N |
| **Market basket** | Analyse des produits achetés ensemble |
| **Churn e-commerce** | Client sans commande depuis > 90 ou 180 jours |
| **Support** | Fréquence d'occurrence d'un ensemble de produits |
| **MoM** | Month over Month — variation mensuelle |
| **YoY** | Year over Year — variation annuelle |
