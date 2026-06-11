import sqlite3
import pandas as pd
import numpy as np
import os
from pathlib import Path
import warnings
warnings.filterwarnings('ignore')


def generate_ecommerce_data(db_path='ecommerce.db', random_state=42):
    """Génère un schéma e-commerce complet dans SQLite."""
    rng = np.random.default_rng(random_state)
    conn = sqlite3.connect(db_path)
    cur = conn.cursor()

    cur.executescript("""
        DROP TABLE IF EXISTS returns;
        DROP TABLE IF EXISTS order_items;
        DROP TABLE IF EXISTS orders;
        DROP TABLE IF EXISTS products;
        DROP TABLE IF EXISTS customers;

        CREATE TABLE customers (
            customer_id   INTEGER PRIMARY KEY,
            first_name    TEXT,
            last_name     TEXT,
            email         TEXT UNIQUE,
            city          TEXT,
            country       TEXT,
            signup_date   DATE,
            segment       TEXT
        );

        CREATE TABLE products (
            product_id    INTEGER PRIMARY KEY,
            product_name  TEXT,
            category      TEXT,
            unit_price    REAL,
            cost_price    REAL
        );

        CREATE TABLE orders (
            order_id      INTEGER PRIMARY KEY,
            customer_id   INTEGER REFERENCES customers(customer_id),
            order_date    DATE,
            status        TEXT,
            shipping_city TEXT
        );

        CREATE TABLE order_items (
            item_id       INTEGER PRIMARY KEY,
            order_id      INTEGER REFERENCES orders(order_id),
            product_id    INTEGER REFERENCES products(product_id),
            quantity      INTEGER,
            unit_price    REAL
        );

        CREATE TABLE returns (
            return_id     INTEGER PRIMARY KEY,
            order_id      INTEGER REFERENCES orders(order_id),
            product_id    INTEGER REFERENCES products(product_id),
            return_date   DATE,
            reason        TEXT
        );
    """)

    n_customers = 2000
    first_names = ['Alice', 'Bob', 'Claire', 'David', 'Emma', 'François', 'Gina',
                   'Henri', 'Isabelle', 'Jean', 'Karim', 'Laura', 'Marc', 'Nina',
                   'Olivier', 'Pauline', 'Quentin', 'Rachel', 'Stéphane', 'Thalia']
    last_names = ['Martin', 'Bernard', 'Thomas', 'Petit', 'Robert', 'Richard',
                  'Durand', 'Moreau', 'Simon', 'Laurent', 'Lefebvre', 'Michel',
                  'Garcia', 'David', 'Bertrand', 'Roux', 'Vincent', 'Fournier']
    cities = ['Paris', 'Lyon', 'Marseille', 'Bordeaux', 'Nantes', 'Toulouse',
              'Lille', 'Strasbourg', 'Nice', 'Rennes']
    segments = ['Premium', 'Standard', 'Budget']

    signup_dates = pd.date_range('2021-01-01', '2023-06-30', periods=n_customers)
    customers = [(
        i + 1,
        rng.choice(first_names),
        rng.choice(last_names),
        f"user{i+1}@example.com",
        rng.choice(cities),
        'France',
        str(signup_dates[i].date()),
        rng.choice(segments, p=[0.2, 0.5, 0.3]),
    ) for i in range(n_customers)]
    cur.executemany("INSERT INTO customers VALUES (?,?,?,?,?,?,?,?)", customers)

    categories = {
        'Électronique': [('Smartphone', 699, 350), ('Laptop', 999, 550), ('Tablette', 449, 220),
                         ('Casque audio', 149, 60), ('Enceinte BT', 89, 35)],
        'Mode': [('T-shirt', 29, 8), ('Jean', 69, 22), ('Veste', 129, 45),
                 ('Robe', 79, 25), ('Chaussures', 89, 35)],
        'Maison': [('Lampe', 49, 18), ('Coussin', 25, 8), ('Plaid', 39, 14),
                   ('Vase', 35, 12), ('Tableau', 59, 20)],
        'Sport': [('Tapis yoga', 45, 15), ('Haltères', 79, 30), ('Vélo elliptique', 599, 280),
                  ('Running shoes', 109, 45), ('Sac sport', 55, 20)],
        'Beauté': [('Crème visage', 35, 10), ('Sérum', 49, 15), ('Parfum', 89, 30),
                   ('Mascara', 19, 5), ('Rouge à lèvres', 15, 4)],
    }
    products = []
    pid = 1
    for cat, items in categories.items():
        for name, price, cost in items:
            products.append((pid, name, cat, float(price), float(cost)))
            pid += 1
    cur.executemany("INSERT INTO products VALUES (?,?,?,?,?)", products)

    order_id = 1
    item_id = 1
    return_id = 1
    all_orders = []
    all_items = []
    all_returns = []
    statuses = ['completed', 'completed', 'completed', 'completed', 'cancelled', 'refunded']
    return_reasons = ['Défaut produit', 'Ne convient pas', 'Erreur commande', 'Meilleur prix trouvé']

    for cid, _, _, _, city, _, signup_str, segment in customers:
        n_orders = int(rng.integers(1, 8))
        signup = pd.Timestamp(signup_str)
        for _ in range(n_orders):
            days_after = int(rng.integers(1, 900))
            order_date = signup + pd.Timedelta(days=days_after)
            if order_date > pd.Timestamp('2024-03-31'):
                continue
            status = rng.choice(statuses, p=[0.7, 0.1, 0.05, 0.05, 0.07, 0.03])
            all_orders.append((order_id, cid, str(order_date.date()), status, city))

            n_items = int(rng.integers(1, 5))
            chosen_products = rng.choice(range(1, len(products) + 1), n_items, replace=False)
            for prod_id in chosen_products:
                qty = int(rng.integers(1, 4))
                price = products[prod_id - 1][3]
                all_items.append((item_id, order_id, int(prod_id), qty, price))
                item_id += 1
                if status in ('refunded',) and rng.uniform() < 0.4:
                    return_date = order_date + pd.Timedelta(days=int(rng.integers(3, 30)))
                    all_returns.append((
                        return_id, order_id, int(prod_id),
                        str(return_date.date()), rng.choice(return_reasons)
                    ))
                    return_id += 1
            order_id += 1

    cur.executemany("INSERT INTO orders VALUES (?,?,?,?,?)", all_orders)
    cur.executemany("INSERT INTO order_items VALUES (?,?,?,?,?)", all_items)
    if all_returns:
        cur.executemany("INSERT INTO returns VALUES (?,?,?,?,?)", all_returns)
    conn.commit()
    conn.close()
    print(f"Base générée : {len(customers)} clients | {len(all_orders)} commandes | "
          f"{len(all_items)} lignes | {len(all_returns)} retours")
    return db_path


class SQLAnalytics:
    """Exécution et documentation des requêtes SQL avancées sur un schéma e-commerce."""

    QUERIES_DIR = Path(__file__).parent.parent / 'sql' / 'queries'

    def __init__(self, db_path='ecommerce.db'):
        self.db_path = db_path
        self._results = {}

    def _connect(self):
        return sqlite3.connect(self.db_path)

    def execute_query(self, sql: str, name: str = '') -> pd.DataFrame:
        with self._connect() as conn:
            df = pd.read_sql_query(sql, conn)
        if name:
            self._results[name] = df
        return df

    def run_query_file(self, filename: str) -> pd.DataFrame:
        path = self.QUERIES_DIR / filename
        sql = path.read_text(encoding='utf-8')
        name = filename.replace('.sql', '')
        df = self.execute_query(sql, name=name)
        return df

    def run_all(self) -> dict:
        sql_files = sorted(self.QUERIES_DIR.glob('*.sql'))
        for path in sql_files:
            print(f"\n{'='*55}")
            print(f"Requête : {path.name}")
            print('='*55)
            sql = path.read_text(encoding='utf-8')
            df = self.execute_query(sql, name=path.stem)
            print(df.to_string(index=False, max_rows=10))
            self._results[path.stem] = df
        return self._results

    def export_markdown(self, output_path: str = 'reports/sql_report.md') -> str:
        os.makedirs(os.path.dirname(output_path), exist_ok=True)
        lines = [
            "# Rapport SQL Analytics — E-Commerce",
            "",
            "> *Données simulées — aucune donnée réelle.*",
            "",
            "---",
            "",
        ]
        for name, df in self._results.items():
            title = name.replace('_', ' ').title()
            lines += [
                f"## {title}",
                "",
                df.to_markdown(index=False),
                "",
                "---",
                "",
            ]
        lines.append("*Auteur : Emmanuel TSAGUE — Data Scientist / Data Analyst*")
        with open(output_path, 'w', encoding='utf-8') as f:
            f.write('\n'.join(lines))
        print(f"Rapport exporté : {output_path}")
        return output_path

    def database_summary(self) -> dict:
        with self._connect() as conn:
            return {
                'nb_clients': pd.read_sql_query("SELECT COUNT(*) AS n FROM customers", conn).iloc[0, 0],
                'nb_commandes': pd.read_sql_query("SELECT COUNT(*) AS n FROM orders", conn).iloc[0, 0],
                'nb_produits': pd.read_sql_query("SELECT COUNT(*) AS n FROM products", conn).iloc[0, 0],
                'ca_total': pd.read_sql_query(
                    "SELECT ROUND(SUM(oi.quantity * oi.unit_price),2) AS ca "
                    "FROM order_items oi JOIN orders o ON oi.order_id=o.order_id "
                    "WHERE o.status='completed'", conn).iloc[0, 0],
                'nb_retours': pd.read_sql_query("SELECT COUNT(*) AS n FROM returns", conn).iloc[0, 0],
            }
