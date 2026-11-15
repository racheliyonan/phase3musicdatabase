from flask import Flask, render_template, request
import psycopg2
import psycopg2.extras
from db_config import DB_CONFIG

app = Flask(__name__)


def get_db():
    return psycopg2.connect(**DB_CONFIG)


@app.route("/")
def search():
    keyword = request.args.get("keyword", "")
    genre_id = request.args.get("genre_id", "")
    year = request.args.get("year", "")

    db = get_db()
    cur = db.cursor(cursor_factory=psycopg2.extras.RealDictCursor)

    # genres for the dropdown
    cur.execute("SELECT * FROM genre ORDER BY genre_name")
    genres = cur.fetchall()

    # start with all songs, then narrow it down based on what was typed
    query = """
        SELECT song.song_title, artist.artist_name, genre.genre_name,
               song.release_date, song.duration
        FROM song
        JOIN artist ON song.artist_id = artist.artist_id
        JOIN genre ON song.genre_id = genre.genre_id
        WHERE 1=1
    """
    values = []

    if keyword:
        query += " AND (song.song_title ILIKE %s OR artist.artist_name ILIKE %s)"
        values.append("%" + keyword + "%")
        values.append("%" + keyword + "%")

    if genre_id:
        query += " AND song.genre_id = %s"
        values.append(genre_id)

    if year:
        query += " AND EXTRACT(YEAR FROM song.release_date) = %s"
        values.append(year)

    query += " ORDER BY song.song_title"
    cur.execute(query, values)
    songs = cur.fetchall()

    cur.close()
    db.close()

    return render_template("search.html", songs=songs, genres=genres,
                           keyword=keyword, genre_id=genre_id, year=year)


if __name__ == "__main__":
    app.run(debug=True)