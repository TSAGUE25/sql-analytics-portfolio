# SQL Analytics Portfolio

> 10 requêtes SQL avancées sur un schéma e-commerce SQLite — window functions, CTE, cohortes, RFM, market basket analysis, dashboard exécutif.  
> **Stack :** SQL · Python · SQLite · pandas

[![Python](https://img.shields.io/badge/Python-3.9%2B-blue)](https://python.org)
[![SQLite](https://img.shields.io/badge/SQLite-3.x-lightblue)](https://sqlite.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-green)](LICENSE)
[![Portfolio](https://img.shields.io/badge/Portfolio-Emmanuel%20TSAGUE-purple)](https://github.com/TSAGUE25)

---

## Table des matières

1. [Contexte métier](#contexte-métier)
2. [Problème](#problème)
3. [Schéma de données](#schéma-de-données)
4. [Architecture du projet](#architecture-du-projet)
5. [Les 10 requêtes SQL](#les-10-requêtes-sql)
6. [Résultats obtenus](#résultats-obtenus)
7. [Valeur métier](#valeur-métier)
8. [Installation et exécution](#installation-et-exécution)
9. [Exemples de code](#exemples-de-code)

---

## Contexte métier

La maîtrise du SQL avancé est une compétence fondamentale du Data Scientist et du Data Analyst. En entreprise, les données transactionnelles (ventes, clients, commandes) vivent dans des bases relationnelles et c'est via SQL que se construisent les KPIs, les segments clients, les tableaux de bord et les données d'entraînement des modèles ML.

Ce projet démontre la capacité à écrire des requêtes SQL de niveau production sur un **schéma e-commerce réaliste** (5 tables, ~23 000 lignes), couvrant les cas d'usage analytiques les plus demandés en entreprise.

---

## Problème

> *"Nos données sont dans PostgreSQL. Nous avons besoin d'un analyst capable de sortir en autonomie les KPIs de rétention, la segmentation client RFM, l'analyse de panier et le dashboard mensuel pour le CODIR — sans passer par un développeur."*

**Ce projet démontre :**
1. La maîtrise des **window functions** (LAG, RANK, NTILE, AVG OVER, SUM OVER)
2. La structuration de requêtes complexes en **CTEs lisibles**
3. L'**analyse cohorte** et la rétention client en SQL pur
4. La **segmentation RFM** sans Python, directement en SQL
5. Le **market basket analysis** via self-JOIN
6. La construction d'un **dashboard exécutif** multi-sources avec UNION ALL

---

## Schéma de données

```
customers ──────────────── orders ──────────────── order_items
(2 000)      customer_id   (~6 000)    order_id    (~15 000)
             ←──────────              ←──────────
                                                    product_id
                                                    ──────────→  products
                           order_id                              (25)
                           ←──────────
                           returns
                           (~300)
```

**5 tables · ~23 000 lignes · 2 ans de transactions simulées (2021–2024)**

---

## Architecture du projet

```
sql-analytics-portfolio/
│
├── sql/
│   └── queries/
│       ├── 01_monthly_revenue.sql       # CA mensuel + LAG() + croissance MoM
│       ├── 02_customer_ltv.sql          # LTV + JULIANDAY + NTILE tiers
│       ├── 03_cohort_retention.sql      # Rétention par cohorte mensuelle
│       ├── 04_rfm_segmentation.sql      # RFM : NTILE + CASE WHEN segments
│       ├── 05_product_ranking.sql       # RANK / DENSE_RANK OVER PARTITION
│       ├── 06_moving_average.sql        # AVG OVER ROWS BETWEEN + cumul
│       ├── 07_churn_sql.sql             # Churn : JULIANDAY + statuts clients
│       ├── 08_basket_analysis.sql       # Market basket : self-JOIN + support
│       ├── 09_returns_analysis.sql      # Retours : LEFT JOIN + CASE agrégé
│       └── 10_executive_dashboard.sql   # KPIs : CTEs multiples + UNION ALL
│
├── src/
│   ├── __init__.py
│   └── sql_analytics.py               # SQLAnalytics + generate_ecommerce_data()
│
├── notebooks/
│   └── 01_sql_analytics.py            # Pipeline : génération BDD → 10 requêtes → rapport
│
├── data_sample/
│   └── schema_reference.md            # Schéma, cardinalités, catalogue requêtes
│
├── docs/
│   ├── methodologie.md                # Window functions, CTEs, cohortes, RFM
│   ├── dictionnaire_donnees.md        # Tables, métriques, glossaire e-commerce
│   └── guide_utilisateur.md           # Prise en main, adapter à PostgreSQL/MySQL
│
├── reports/                           # Rapport Markdown auto-généré
├── requirements.txt
└── .gitignore
```

---

## Les 10 requêtes SQL

### Requête 1 — CA mensuel + croissance MoM (`LAG`)

```sql
SELECT
    annee_mois,
    ca_mensuel,
    LAG(ca_mensuel) OVER (ORDER BY annee_mois)     AS ca_mois_precedent,
    ROUND(
        (ca_mensuel - LAG(ca_mensuel) OVER (ORDER BY annee_mois))
        / NULLIF(LAG(ca_mensuel) OVER (ORDER BY annee_mois), 0) * 100, 1
    )                                              AS croissance_pct
FROM monthly_revenue
ORDER BY annee_mois;
```

### Requête 3 — Rétention par cohorte (extrait)

```sql
-- Cohorte = mois du premier achat
WITH first_order AS (
    SELECT customer_id, MIN(strftime('%Y-%m', order_date)) AS cohort_month
    FROM orders WHERE status = 'completed'
    GROUP BY customer_id
)
-- Taux de rétention mois N
SELECT cohort_month, months_since_first,
       ROUND(nb_actifs * 100.0 / nb_clients_cohort, 1) AS taux_retention_pct
FROM retention_raw r JOIN cohort_size cs ON r.cohort_month = cs.cohort_month
WHERE months_since_first BETWEEN 0 AND 12;
```

### Requête 4 — Segmentation RFM (extrait)

```sql
WITH rfm_scored AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency_days ASC)  AS r_score,
        NTILE(5) OVER (ORDER BY frequency DESC)    AS f_score,
        NTILE(5) OVER (ORDER BY monetary DESC)     AS m_score
    FROM rfm_base
)
SELECT rfm_segment, COUNT(*) AS nb_clients, ROUND(AVG(monetary), 0) AS ca_moy
FROM rfm_labeled GROUP BY rfm_segment ORDER BY ca_moy DESC;
```

### Requête 5 — Classement produits par catégorie (`RANK OVER PARTITION`)

```sql
SELECT category, product_name, ca_total,
    RANK()       OVER (PARTITION BY category ORDER BY ca_total DESC)    AS rang_ca,
    DENSE_RANK() OVER (PARTITION BY category ORDER BY marge_brute DESC) AS rang_marge
FROM product_sales
ORDER BY category, rang_ca;
```

---

## Résultats obtenus

> Résultats sur la base simulée — 2 000 clients, ~6 000 commandes, 2021–2024.

| KPI | Valeur |
|-----|--------|
| CA total (commandes complétées) | **~850 000 €** |
| Panier moyen | **~145 €** |
| Taux de rétention M+1 (cohorte 2021-01) | **~28%** |
| Taux de rétention M+6 | **~12%** |
| Champions RFM | **~8% des clients** — génèrent ~35% du CA |
| Clients churners (> 180j) | **~42%** |
| Catégorie n°1 CA | **Électronique** |
| Taux de retour global | **~3%** |

**Top paires de produits co-achetées :** Smartphone + Casque audio · Laptop + Souris · Crème visage + Sérum

---

## Valeur métier

### Pour un responsable e-commerce / growth
- **RFM opérationnel** : 6 segments actionnables (Champions → Lost) avec CA moyen et fréquence par segment
- **Analyse cohorte** : identifier le mois avec la meilleure rétention → reproduire les conditions d'acquisition
- **Market basket** : recommandations de cross-sell fondées sur les données réelles d'achat

### Pour un Data Scientist / Data Analyst
- **Pipeline SQL → Python → rapport** réutilisable sur n'importe quel schéma transactionnel
- **Compatible PostgreSQL / MySQL / DuckDB** : adapter la connexion dans `SQLAnalytics`
- **Base d'entraînement ML** : les features RFM et cohort sont typiquement les inputs d'un modèle de churn

### Pour un recruteur technique
Ce dépôt démontre en une session la maîtrise de : `CTEs`, `window functions`, `PARTITION BY`, `NTILE`, `LAG`, `RANK`, `JULIANDAY`, `LEFT JOIN`, `self-JOIN`, `UNION ALL`, `CASE WHEN`, `NULLIF`, `COALESCE` — l'ensemble du spectre SQL analytique attendu en Data Science senior.

---

## Installation et exécution

```bash
git clone https://github.com/TSAGUE25/sql-analytics-portfolio
cd sql-analytics-portfolio
pip install -r requirements.txt
python notebooks/01_sql_analytics.py
```

**Sorties produites :**
- `data_sample/ecommerce.db` — base SQLite générée (2 000 clients, ~23 000 lignes)
- `reports/sql_report.md` — rapport Markdown avec résultats des 10 requêtes

---

## Exemples de code

```python
from src.sql_analytics import SQLAnalytics, generate_ecommerce_data

# Générer la base SQLite
generate_ecommerce_data('data_sample/ecommerce.db')

analytics = SQLAnalytics('data_sample/ecommerce.db')

# Exécuter une requête par fichier
df_rfm = analytics.run_query_file('04_rfm_segmentation.sql')
print(df_rfm)

# Requête inline
df_top = analytics.execute_query("""
    SELECT p.category, ROUND(SUM(oi.quantity * oi.unit_price), 0) AS ca
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.status = 'completed'
    GROUP BY p.category ORDER BY ca DESC
""", name='ca_categorie')
print(df_top)

# Lancer les 10 requêtes et exporter le rapport
analytics.run_all()
analytics.export_markdown('reports/sql_report.md')
```


## Contributors

| Nom | Role | GitHub |
|-----|------|--------|
| **TSAGUE Emmanuel** | Data Scientist - auteur principal | [@TSAGUE25](https://github.com/TSAGUE25) |

---

*Auteur : Emmanuel TSAGUE — Data Scientist / Data Analyst*
*Domaines : E-Commerce · Finance · Performance opérationnelle · CRM*
*Contact : emmatsague@yahoo.fr | [LinkedIn](https://www.linkedin.com/in/emmanuel-tsague-114295414)*
*Données : entièrement simulées — aucune donnée réelle ou confidentielle*
