from flask import Flask, render_template, request, redirect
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

    return render_template("search.html", songs=songs, genres=genres, keyword=keyword, genre_id=genre_id, year=year)



@app.route("/playlists")
def playlists():
    db = get_db()
    cur = db.cursor(cursor_factory=psycopg2.extras.RealDictCursor)
    cur.execute("""
        SELECT playlist.playlist_id, playlist.playlist_name, playlist.visibility, app_user.user_name
        FROM playlist
        JOIN appuser app_user ON playlist.creator_id = app_user.user_id
        ORDER BY playlist.playlist_id
    """)
    all_playlists = cur.fetchall()

    cur.execute("SELECT user_id, user_name FROM appuser ORDER BY user_name")
    users = cur.fetchall()
    cur.close()
    db.close()
    return render_template("playlists.html", playlists=all_playlists, users=users)


@app.route("/playlists/create", methods=["POST"])
def create_playlist():
    name = request.form["name"]
    description = request.form["description"]
    visibility = request.form["visibility"]
    creator_id = request.form["creator_id"]

    db = get_db()
    cur = db.cursor()
    cur.execute("""
        INSERT INTO playlist (playlist_id, playlist_name, playlist_description, visibility, creator_id, creation_date)
        VALUES ((SELECT COALESCE(MAX(playlist_id), 0) + 1 FROM playlist),
                %s, %s, %s, %s, CURRENT_DATE)
    """, (name, description, visibility, creator_id))
    db.commit()
    cur.close()
    db.close()
    return redirect("/playlists")


@app.route("/playlists/<int:playlist_id>")
def view_playlist(playlist_id):
    db = get_db()
    cur = db.cursor(cursor_factory=psycopg2.extras.RealDictCursor)

    cur.execute("SELECT * FROM playlist WHERE playlist_id = %s", (playlist_id,))
    playlist = cur.fetchone()

    cur.execute("""
        SELECT song.song_id, song.song_title, artist.artist_name
        FROM playlistsong
        JOIN song ON playlistsong.song_id = song.song_id
        JOIN artist ON song.artist_id = artist.artist_id
        WHERE playlistsong.playlist_id = %s
        ORDER BY song.song_title
    """, (playlist_id,))
    songs = cur.fetchall()

    #not already in playlist
    cur.execute("""
        SELECT song_id, song_title FROM song
        WHERE song_id NOT IN (SELECT song_id FROM playlistsong WHERE playlist_id = %s)
        ORDER BY song_title
    """, (playlist_id,))
    available = cur.fetchall()

    cur.close()
    db.close()
    return render_template("playlist.html", playlist=playlist, songs=songs, available=available)


@app.route("/playlists/<int:playlist_id>/add", methods=["POST"])
def add_song(playlist_id):
    song_id = request.form["song_id"]
    db = get_db()
    cur = db.cursor()
    cur.execute("INSERT INTO playlistsong (playlist_id, song_id) VALUES (%s, %s)", (playlist_id, song_id))
    db.commit()
    cur.close()
    db.close()
    return redirect(f"/playlists/{playlist_id}")




if __name__ == "__main__":
    app.run(debug=True)