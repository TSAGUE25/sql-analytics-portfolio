# Guide utilisateur — SQL Analytics Portfolio

## Prérequis

```bash
pip install -r requirements.txt
```

## Lancer l'analyse complète

```bash
cd sql-analytics-portfolio
python notebooks/01_sql_analytics.py
```

La base SQLite est générée automatiquement dans `data_sample/ecommerce.db`.

## Exécuter une requête individuelle

```python
from src.sql_analytics import SQLAnalytics

analytics = SQLAnalytics(db_path='data_sample/ecommerce.db')

# Exécuter un fichier SQL
df = analytics.run_query_file('04_rfm_segmentation.sql')
print(df)

# Exécuter une requête inline
df = analytics.execute_query("""
    SELECT category, SUM(unit_price * quantity) AS ca
    FROM products p JOIN order_items oi ON p.product_id = oi.product_id
    GROUP BY category ORDER BY ca DESC
""", name='ca_par_categorie')
print(df)
```

## Lancer toutes les requêtes et exporter un rapport

```python
from src.sql_analytics import SQLAnalytics, generate_ecommerce_data

generate_ecommerce_data('data_sample/ecommerce.db')
analytics = SQLAnalytics('data_sample/ecommerce.db')
analytics.run_all()
analytics.export_markdown('reports/sql_report.md')
```

## Adapter à votre propre base de données

Modifier `SQLAnalytics.__init__` pour pointer vers votre base PostgreSQL / MySQL :

```python
import psycopg2
conn = psycopg2.connect("host=... dbname=... user=... password=...")
df = pd.read_sql_query(sql, conn)
```

Ou DuckDB pour l'analytique sur fichiers Parquet/CSV.
