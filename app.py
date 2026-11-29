from flask import Flask, render_template, request, redirect, session
import psycopg2
import psycopg2.extras
from db_config import DB_CONFIG

app = Flask(__name__)
app.secret_key = "thisisthesecretkey"


def get_db():
    return psycopg2.connect(**DB_CONFIG)


@app.route("/", methods=["GET", "POST"])
def login():
    if request.method == "GET":
        return render_template("login.html", error=None)

    # Get the user's username and password
    username = request.form.get("username", "")
    password = request.form.get("password", "")

    # Give error if not presented
    if not username or not password:
        return render_template(
            "login.html", error="Please fill in every field."
        )

    db = get_db()
    cur = db.cursor(cursor_factory=psycopg2.extras.RealDictCursor)

    # Figure out if there is a user with that info
    values = []
    query = """
        SELECT user_id
        FROM appuser
        WHERE user_name = %s AND user_password = %s
    """
    values.append(username)
    values.append(password)

    cur.execute(query, values)

    user = cur.fetchone()
    cur.close()
    db.close()

    # If it fails, display error msg
    if user is None:
        return render_template(
            "login.html", error="Username or password is incorrect"
        )

    session["user_id"] = user["user_id"]
    return redirect("/search")


@app.route("/create_account", methods=["GET", "POST"])
def create_account():
    if request.method == "GET":
        return render_template("create_account.html", error=None)

    # Get name, password, and email
    name = request.form.get("username", "")
    password = request.form.get("password", "")
    email = request.form.get("email", "")

    # Display error if not every field filled out
    if not name or not password or not email:
        return render_template(
            "create_account.html", error="Please fill in every field."
        )

    db = get_db()
    cur = db.cursor(cursor_factory=psycopg2.extras.RealDictCursor)

    # Figure out if a user with that email already exists
    query = """
        SELECT EXISTS (
            SELECT 1
            FROM appuser
            WHERE email = %s
        ) AS FOUND
    """

    cur.execute(query, (email,),)

    # If so, display error message
    if cur.fetchone()["found"]:
        return render_template(
            "create_account.html", error="Account using that email already exists"
        )
    else:
        values = []
        # Otherwise, insert the new user
        query = """
            INSERT INTO appuser (user_id, user_name, user_password, email, subscription_type)
            VALUES (
                (SELECT COALESCE(MAX(user_id), 0) + 1 FROM appuser), %s, %s, %s, 'Free'
            )
        """
        values.append(name)
        values.append(password)
        values.append(email)

        cur.execute(query, values)

        db.commit()
        cur.close()
        db.close()

    return redirect("/")


@app.route("/search")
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
               song.release_date, song.duration, song.song_id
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
    keyword = request.args.get("keyword", "")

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

    #songs matching the searchnot already in playlist
    results = []
    if keyword:
        cur.execute("""
            SELECT song.song_id, song.song_title, artist.artist_name
            FROM song
            JOIN artist ON song.artist_id = artist.artist_id
            WHERE (song.song_title ILIKE %s OR artist.artist_name ILIKE %s)
              AND song.song_id NOT IN
                  (SELECT song_id FROM playlistsong WHERE playlist_id = %s)
            ORDER BY song.song_title
        """, ("%" + keyword + "%", "%" + keyword + "%", playlist_id))
        results = cur.fetchall()

    cur.close()
    db.close()
    return render_template("playlist.html", playlist=playlist, songs=songs, results=results, keyword=keyword)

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

@app.route("/playlists/<int:playlist_id>/update", methods=["POST"])
def update_playlist(playlist_id):
    name = request.form["name"]
    visibility = request.form["visibility"]

    db = get_db()
    cur = db.cursor()
    cur.execute("""
        UPDATE playlist
        SET playlist_name = %s, visibility = %s
        WHERE playlist_id = %s
    """, (name, visibility, playlist_id))
    db.commit()
    cur.close()
    db.close()
    return redirect(f"/playlists/{playlist_id}")


@app.route("/playlists/<int:playlist_id>/remove/<int:song_id>", methods=["POST"])
def remove_song(playlist_id, song_id):
    db = get_db()
    cur = db.cursor()
    cur.execute("DELETE FROM playlistsong WHERE playlist_id = %s AND song_id = %s",
                (playlist_id, song_id))
    db.commit()
    cur.close()
    db.close()
    return redirect(f"/playlists/{playlist_id}")


@app.route("/playlists/<int:playlist_id>/delete", methods=["POST"])
def delete_playlist(playlist_id):
    db = get_db()
    cur = db.cursor()
    #delete the rows that point at this playlist then the playlist itself
    cur.execute("DELETE FROM playlistsong WHERE playlist_id = %s", (playlist_id,))
    cur.execute("DELETE FROM playlistcollaborator WHERE playlist_id = %s", (playlist_id,))
    cur.execute("DELETE FROM playlist WHERE playlist_id = %s", (playlist_id,))
    db.commit()
    cur.close()
    db.close()
    return redirect("/playlists")


@app.route("/listening_history")
def listening_history():
    db = get_db()
    cur = db.cursor(cursor_factory=psycopg2.extras.RealDictCursor)

    # Get the id of current user, makes sure that ListeningHistory is specific to them
    user_id = session.get("user_id")

    # Get the listening history of user
    query = """
        SELECT lh.played_on, s.song_id, s.song_title, a.artist_name, lh.history_id
        FROM ListeningHistory lh
        JOIN song s ON s.song_id = lh.song_id
        JOIN artist a ON s.artist_id = a.artist_id
        WHERE lh.user_id = %s
        ORDER BY lh.played_on DESC, lh.history_id DESC
    """
    values = [user_id]

    cur.execute(query, values)
    listening_data = cur.fetchall()

    cur.close()
    db.close()

    return render_template("listening_history.html", songs=listening_data)


@app.route("/songs/<int:song_id>/play", methods=["POST"])
def track_play(song_id):
    # Get the id of current user, makes sure that ListeningHistory is specific to them
    user_id = session.get("user_id")

    if user_id is None:
        return redirect("/") # to login
    
    db = get_db()
    cur = db.cursor()

    # Add to listening history so we know that that song was played
    query = """
        INSERT INTO ListeningHistory (history_id, user_id, song_id, played_on)
        VALUES ((SELECT COALESCE(MAX(history_id), 0) + 1 FROM ListeningHistory),
        %s, %s, CURRENT_TIMESTAMP)
    """
    values = [user_id, song_id]
    cur.execute(query, values)
    db.commit()
    cur.close()
    db.close()

    # Return either back to playlist
    if request.form.get("source") == "playlist":
        playlist_id = request.form.get("playlist_id")
        return redirect(f"/playlists/{playlist_id}")

    # Or return back to search, depending on where request is from
    return redirect("/search")


@app.route("/analytics")
def analytics():
    user_id = session.get("user_id")

    if user_id is None:
        return redirect("/")

    db = get_db()
    cur = db.cursor(cursor_factory=psycopg2.extras.RealDictCursor)

    # Get total plays and unique songs
    cur.execute("""
        SELECT COUNT(*) AS total_plays,
               COUNT(DISTINCT song_id) AS unique_songs
        FROM listeninghistory
        WHERE user_id = %s
    """, (user_id,))
    stats = cur.fetchone()

    # Get top 5 genres
    cur.execute("""
        SELECT g.genre_name, COUNT(*) AS play_count
        FROM listeninghistory lh
        JOIN song s ON lh.song_id = s.song_id
        JOIN genre g ON s.genre_id = g.genre_id
        WHERE lh.user_id = %s
        GROUP BY g.genre_id, g.genre_name
        ORDER BY play_count DESC, g.genre_name
        LIMIT 5
    """, (user_id,))
    top_genres = cur.fetchall()

    # Get top 5 artists
    cur.execute("""
        SELECT a.artist_name, COUNT(*) AS play_count
        FROM listeninghistory lh
        JOIN song s ON lh.song_id = s.song_id
        JOIN artist a ON s.artist_id = a.artist_id
        WHERE lh.user_id = %s
        GROUP BY a.artist_id, a.artist_name
        ORDER BY play_count DESC, a.artist_name
        LIMIT 5
    """, (user_id,))
    top_artists = cur.fetchall()

    # Get top 5 songs
    cur.execute("""
        SELECT s.song_title, a.artist_name,
               COUNT(*) AS play_count
        FROM listeninghistory lh
        JOIN song s ON lh.song_id = s.song_id
        JOIN artist a ON s.artist_id = a.artist_id
        WHERE lh.user_id = %s
        GROUP BY s.song_id, s.song_title, a.artist_name
        ORDER BY play_count DESC, s.song_title, s.song_id
        LIMIT 5
    """, (user_id,))
    top_songs = cur.fetchall()

    cur.close()
    db.close()

    return render_template(
        "analytics.html",
        stats=stats,
        top_genres=top_genres,
        top_artists=top_artists,
        top_songs=top_songs
    )


@app.route("/favorites")
def favorites():
    user_id = session.get("user_id")

    if user_id is None:
        return redirect("/")

    db = get_db()
    cur = db.cursor(cursor_factory=psycopg2.extras.RealDictCursor)

    # Get all songs liked by the current user
    cur.execute("""
        SELECT s.song_id, s.song_title, a.artist_name,
               g.genre_name, uf.date_favorited
        FROM userfavorites uf
        JOIN song s ON uf.song_id = s.song_id
        JOIN artist a ON s.artist_id = a.artist_id
        JOIN genre g ON s.genre_id = g.genre_id
        WHERE uf.user_id = %s
        ORDER BY uf.date_favorited DESC, s.song_title
    """, (user_id,))

    songs = cur.fetchall()

    cur.close()
    db.close()

    return render_template("favorites.html", songs=songs)


@app.route("/songs/<int:song_id>/like", methods=["POST"])
def like_song(song_id):
    user_id = session.get("user_id")

    if user_id is None:
        return redirect("/")

    db = get_db()
    cur = db.cursor()

    # Add song to user's favorites
    cur.execute("""
        INSERT INTO userfavorites
            (user_id, song_id, date_favorited)
        VALUES (%s, %s, CURRENT_DATE)
        ON CONFLICT (user_id, song_id) DO NOTHING
    """, (user_id, song_id))

    db.commit()
    cur.close()
    db.close()

    return redirect("/search")


@app.route("/songs/<int:song_id>/unlike", methods=["POST"])
def unlike_song(song_id):
    user_id = session.get("user_id")

    if user_id is None:
        return redirect("/")

    db = get_db()
    cur = db.cursor()

    # Remove song from user's favorites
    cur.execute("""
        DELETE FROM userfavorites
        WHERE user_id = %s AND song_id = %s
    """, (user_id, song_id))

    db.commit()
    cur.close()
    db.close()

    if request.form.get("source") == "favorites":
        return redirect("/favorites")

    return redirect("/search")

if __name__ == "__main__":
    app.run(debug=True)
