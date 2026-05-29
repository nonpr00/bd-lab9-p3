import csv
import psycopg2
from datetime import datetime

# aumentamos tamaño de campos para evitar errores de truncamiento
csv.field_size_limit(10**9)

def connect_db():
    conn = psycopg2.connect(
        dbname="all_news",
        user="postgres",
        password="postgres",
        host="localhost",
        port="5432",
    )
    return conn


def ingest_data():
    conn = connect_db()
    cursor = conn.cursor()

    articles_to_insert = []

    with open('large_news.csv', 'r', encoding='utf-8') as f:
        reader = csv.DictReader(f)

        for row in reader:

            # Convertir fecha
            parsed_date = None
            if row['date']:
                try:
                    parsed_date = datetime.strptime(
                        row['date'],
                        "%Y-%m-%d"
                    ).date()
                except:
                    parsed_date = None

            articles_to_insert.append((
                int(row['n']) if row['n'] else None,
                int(row['id']) if row['id'] else None,
                row['title'],
                row['publication'],
                row['author'],
                parsed_date,
                float(row['year']) if row['year'] else None,
                float(row['month']) if row['month'] else None,
                row['url'],
                row['content']
            ))

    insert_articles_query = """
        INSERT INTO articles (
            num,
            id,
            title,
            publication,
            author,
            date,
            year,
            month,
            url,
            content
        )
        VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
        ON CONFLICT (num) DO NOTHING;
    """

    cursor.executemany(insert_articles_query, articles_to_insert)

    conn.commit()
    cursor.close()
    conn.close()

    print("Ingesta exitosa")


ingest_data()