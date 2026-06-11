# Schéma de référence — SQL Analytics Portfolio

> Données entièrement simulées à des fins pédagogiques.

---

## Schéma relationnel

```
customers (2 000 clients)
    customer_id (PK) ──────────────────────────────┐
    first_name, last_name, email                   │
    city, country                                  │
    signup_date                                    │
    segment (Premium / Standard / Budget)          │
                                                   │
products (25 produits)                             │
    product_id (PK) ──────────────┐               │
    product_name, category        │               │
    unit_price, cost_price        │               │
                                  │               │
orders (~6 000 commandes)         │               │
    order_id (PK)                 │               │
    customer_id (FK) ─────────────┼───────────────┘
    order_date                    │
    status (completed/cancelled/refunded)
    shipping_city                 │
         │                        │
         ▼                        │
order_items (~15 000 lignes)       │
    item_id (PK)                  │
    order_id (FK)                 │
    product_id (FK) ──────────────┘
    quantity, unit_price
         │
         ▼ (subset refunded)
returns (~300 lignes)
    return_id (PK)
    order_id (FK), product_id (FK)
    return_date, reason
```

---

## Catalogue des requêtes SQL

| # | Fichier | Concept SQL démontré |
|---|---------|---------------------|
| 1 | `01_monthly_revenue.sql` | GROUP BY, LAG(), croissance MoM |
| 2 | `02_customer_ltv.sql` | JULIANDAY, NTILE, LTV tiers |
| 3 | `03_cohort_retention.sql` | Cohortes, CTE imbriquées, rétention |
| 4 | `04_rfm_segmentation.sql` | NTILE, CASE WHEN, RFM marketing |
| 5 | `05_product_ranking.sql` | RANK, DENSE_RANK, PARTITION BY |
| 6 | `06_moving_average.sql` | AVG OVER ROWS BETWEEN, cumul |
| 7 | `07_churn_sql.sql` | JULIANDAY, statut client, taux churn |
| 8 | `08_basket_analysis.sql` | Self-JOIN, support, market basket |
| 9 | `09_returns_analysis.sql` | LEFT JOIN, agrégations conditionnelles |
| 10 | `10_executive_dashboard.sql` | CTEs multiples, UNION ALL, KPIs |

---

## Données générées

- **2 000 clients** — signup entre 2021-01 et 2023-06
- **~6 000 commandes** — 1 à 7 commandes par client
- **~15 000 lignes order_items** — 1 à 4 produits par commande
- **~300 retours** — sur commandes refunded (~5% taux de retour)
- **25 produits** dans 5 catégories (Électronique, Mode, Maison, Sport, Beauté)
