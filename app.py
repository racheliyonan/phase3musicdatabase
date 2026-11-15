from flask import Flask
import psycopg2
from db_config import DB_CONFIG

app = Flask(__name__)

def get_conn():
    return psycopg2.connect(**DB_CONFIG)

@app.route("/")
def home():
    conn = get_conn()
    cur = conn.cursor()
    cur.execute("SELECT song_id, song_title FROM song ORDER BY song_id;")
    rows = cur.fetchall()
    cur.close()
    conn.close()
    return "<br>".join(f"{r[0]}: {r[1]}" for r in rows)

if __name__ == "__main__":
    app.run(debug=True)