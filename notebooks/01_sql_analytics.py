"""
SQL Analytics Portfolio — E-Commerce
Cas 4 — Portfolio Data Science | Emmanuel TSAGUE
"""

import sys
import os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))

from src.sql_analytics import SQLAnalytics, generate_ecommerce_data

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DB_PATH = os.path.join(BASE_DIR, 'data_sample', 'ecommerce.db')
REPORTS_DIR = os.path.join(BASE_DIR, 'reports')
os.makedirs(REPORTS_DIR, exist_ok=True)

# ======================================================================
# 0. GÉNÉRATION DE LA BASE DE DONNÉES
# ======================================================================

print("=" * 60)
print("0. GÉNÉRATION BASE SQLITE")
print("=" * 60)

if not os.path.exists(DB_PATH):
    generate_ecommerce_data(db_path=DB_PATH, random_state=42)
else:
    print(f"Base existante : {DB_PATH}")

analytics = SQLAnalytics(db_path=DB_PATH)
summary = analytics.database_summary()
print("\n--- Résumé de la base ---")
for k, v in summary.items():
    print(f"  {k:25s} : {v:,}" if isinstance(v, (int, float)) else f"  {k:25s} : {v}")

# ======================================================================
# 1–10. EXÉCUTION DES 10 REQUÊTES SQL
# ======================================================================

print("\n" + "=" * 60)
print("EXÉCUTION DES 10 REQUÊTES SQL AVANCÉES")
print("=" * 60)

results = analytics.run_all()

# ======================================================================
# EXPORT RAPPORT MARKDOWN
# ======================================================================

print("\n" + "=" * 60)
print("EXPORT RAPPORT")
print("=" * 60)

report_path = os.path.join(REPORTS_DIR, 'sql_report.md')
analytics.export_markdown(output_path=report_path)

print("\n=== ANALYSE SQL TERMINÉE ===")
print(f"10 requêtes exécutées | Rapport : {report_path}")
