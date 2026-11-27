--
-- PostgreSQL database dump
--

\restrict UWYDj11pVkfEMbF0qORmnHWEndiaoeGZ3pCAjUiXA9AJFGCn6gEOAnU72SYFTs3

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-11-27 14:39:54

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 221 (class 1259 OID 24936)
-- Name: album; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.album (
    album_id integer NOT NULL,
    album_title character varying(25) NOT NULL,
    release_date date NOT NULL,
    artist_id integer NOT NULL,
    genre_id integer NOT NULL
);


--
-- TOC entry 224 (class 1259 OID 24961)
-- Name: appuser; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.appuser (
    user_id integer NOT NULL,
    user_name character varying(25) NOT NULL,
    email character varying(25) NOT NULL,
    user_password character varying(25) NOT NULL,
    subscription_type character varying(25) NOT NULL
);


--
-- TOC entry 223 (class 1259 OID 24954)
-- Name: artist; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.artist (
    artist_id integer NOT NULL,
    artist_name character varying(25) NOT NULL,
    bio text,
    user_id integer
);


--
-- TOC entry 220 (class 1259 OID 24931)
-- Name: genre; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.genre (
    genre_id integer NOT NULL,
    genre_name character varying(25) NOT NULL
);


--
-- TOC entry 228 (class 1259 OID 24990)
-- Name: listeninghistory; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.listeninghistory (
    history_id integer NOT NULL,
    user_id integer NOT NULL,
    song_id integer NOT NULL,
    played_on date NOT NULL
);


--
-- TOC entry 222 (class 1259 OID 24944)
-- Name: playlist; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.playlist (
    playlist_id integer NOT NULL,
    playlist_name character varying(25) NOT NULL,
    playlist_description text,
    visibility character varying(25) NOT NULL,
    creator_id integer NOT NULL,
    creation_date date NOT NULL
);


--
-- TOC entry 226 (class 1259 OID 24978)
-- Name: playlistcollaborator; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.playlistcollaborator (
    playlist_id integer NOT NULL,
    collaborator_id integer NOT NULL,
    user_role character varying(25) NOT NULL
);


--
-- TOC entry 225 (class 1259 OID 24973)
-- Name: playlistsong; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.playlistsong (
    playlist_id integer NOT NULL,
    song_id integer NOT NULL
);


--
-- TOC entry 219 (class 1259 OID 24921)
-- Name: song; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.song (
    song_id integer NOT NULL,
    song_title character varying(25) NOT NULL,
    release_date date NOT NULL,
    duration integer NOT NULL,
    artist_id integer NOT NULL,
    genre_id integer NOT NULL,
    album_id integer NOT NULL,
    track_number smallint
);


--
-- TOC entry 227 (class 1259 OID 24984)
-- Name: userfavorites; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.userfavorites (
    user_id integer NOT NULL,
    song_id integer NOT NULL,
    date_favorited date NOT NULL
);


--
-- TOC entry 5079 (class 0 OID 24936)
-- Dependencies: 221
-- Data for Name: album; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.album (album_id, album_title, release_date, artist_id, genre_id) FROM stdin;
1	Midnight Signals	2023-03-10	1	1
2	Sun Baked Roads	2021-08-20	2	2
3	City Lights Cipher	2024-01-26	3	3
4	Monsoon Sessions	2019-07-12	4	4
5	Digital Dawn	2022-05-06	5	5
6	First Light	2025-02-14	6	1
7	Feedback Loop	2020-10-02	7	2
8	After Hours Blue	2018-11-09	8	4
\.


--
-- TOC entry 5082 (class 0 OID 24961)
-- Dependencies: 224
-- Data for Name: appuser; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.appuser (user_id, user_name, email, user_password, subscription_type) FROM stdin;
1	nayana_d	nayana@example.com	hash_9f2a41c7	Premium
3	nia_v	nia@example.com	hash_c41d90ab	Premium
4	rachel_y	rachel@example.com	hash_72fe18c3	Free
5	luna_waves	luna@example.com	hash_a05b6e29	Premium
6	kairo_b	kairo@example.com	hash_58d3c2f4	Premium
7	sam_t	sam@example.com	hash_e1790b36	Free
8	maya_r	maya@example.com	hash_0c64a8d5	Premium
2	rucha_s	rucha@example.com	hash_3b8e77d1	Premium
\.


--
-- TOC entry 5081 (class 0 OID 24954)
-- Dependencies: 223
-- Data for Name: artist; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.artist (artist_id, artist_name, bio, user_id) FROM stdin;
1	Luna Waves	Dream-pop singer and producer from Tempe, AZ.	5
2	The Desert Owls	Four-piece desert rock band known for long guitar jams.	\N
3	Kairo Beats	Hip-hop artist blending jazz samples with modern trap.	6
4	Blue Mesa Quartet	Jazz ensemble inspired by monsoon season in the Southwest.	\N
5	Neon Circuit	Electronic duo making synth-heavy dance music.	\N
6	Maya Reyes	Indie-pop songwriter focused on personal storytelling.	8
7	Static Bloom	Alternative rock group with a shoegaze influence.	\N
8	Velvet Hours	Late-night lounge jazz trio.	\N
\.


--
-- TOC entry 5078 (class 0 OID 24931)
-- Dependencies: 220
-- Data for Name: genre; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.genre (genre_id, genre_name) FROM stdin;
1	Pop
2	Rock
3	Hip-Hop
4	Jazz
5	Electronic
6	Unclassified
\.


--
-- TOC entry 5086 (class 0 OID 24990)
-- Dependencies: 228
-- Data for Name: listeninghistory; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.listeninghistory (history_id, user_id, song_id, played_on) FROM stdin;
1	1	7	2026-09-07
2	1	5	2026-09-13
3	1	17	2026-09-01
4	1	7	2026-09-23
5	1	15	2026-09-17
6	2	23	2026-09-29
7	2	17	2026-10-11
8	2	13	2026-10-16
9	2	19	2026-10-08
10	2	12	2026-09-13
11	3	2	2026-10-12
12	3	9	2026-09-15
13	3	19	2026-09-29
14	3	24	2026-09-02
15	3	13	2026-09-01
16	4	5	2026-09-14
17	4	6	2026-10-22
18	4	24	2026-09-14
19	4	22	2026-09-21
20	4	6	2026-09-04
21	5	15	2026-10-17
22	5	5	2026-10-02
23	5	1	2026-10-21
24	5	5	2026-09-19
25	5	5	2026-09-11
26	6	8	2026-10-17
27	6	14	2026-10-11
28	6	13	2026-10-09
29	6	14	2026-10-31
30	6	19	2026-10-03
31	7	4	2026-09-15
32	7	5	2026-10-05
33	7	4	2026-09-27
34	7	5	2026-10-15
35	7	19	2026-09-02
36	8	17	2026-10-09
37	8	1	2026-10-09
38	8	1	2026-10-25
39	8	2	2026-09-01
40	8	3	2026-10-30
\.


--
-- TOC entry 5080 (class 0 OID 24944)
-- Dependencies: 222
-- Data for Name: playlist; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.playlist (playlist_id, playlist_name, playlist_description, visibility, creator_id, creation_date) FROM stdin;
1	Road Trip Mix	Songs for long drives across Arizona.	Public	1	2026-08-15
2	Study Focus	Low-distraction tracks for studying.	Private	2	2026-08-22
3	Workout Energy	High-tempo songs for the gym.	Public	3	2026-09-03
4	Chill Evenings	Wind-down music for the night.	Private	4	2026-09-10
5	Desert Vibes	Southwest-inspired favorites.	Public	5	2026-09-18
6	My New List		Public	4	2026-11-15
\.


--
-- TOC entry 5084 (class 0 OID 24978)
-- Dependencies: 226
-- Data for Name: playlistcollaborator; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.playlistcollaborator (playlist_id, collaborator_id, user_role) FROM stdin;
1	2	Editor
1	3	Editor
2	4	Viewer
3	1	Editor
5	6	Editor
\.


--
-- TOC entry 5083 (class 0 OID 24973)
-- Dependencies: 225
-- Data for Name: playlistsong; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.playlistsong (playlist_id, song_id) FROM stdin;
1	1
1	5
1	6
1	18
1	20
2	10
2	11
2	13
2	22
3	7
3	8
3	14
3	19
3	21
4	12
4	23
4	24
4	3
5	5
5	6
5	11
5	4
\.


--
-- TOC entry 5077 (class 0 OID 24921)
-- Dependencies: 219
-- Data for Name: song; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.song (song_id, song_title, release_date, duration, artist_id, genre_id, album_id, track_number) FROM stdin;
1	Neon Heartbeat	2023-03-10	215	1	1	1	1
2	Midnight Signals	2023-03-10	198	1	1	1	2
3	Glass Skyline	2023-03-10	242	1	1	1	3
4	Dust and Thunder	2021-08-20	261	2	2	2	1
5	Canyon Highway	2021-08-20	233	2	2	2	2
6	Saguaro Sunset	2021-08-20	287	2	2	2	3
7	City Lights Cipher	2024-01-26	189	3	3	3	1
8	Concrete Bloom	2024-01-26	204	3	3	3	2
9	Late Night Flow	2024-01-26	176	3	3	3	3
10	Monsoon Prelude	2019-07-12	312	4	4	4	1
11	Desert Rain	2019-07-12	345	4	4	4	2
12	Copper Hour	2019-07-12	298	4	4	4	3
13	Digital Dawn	2022-05-06	256	5	5	5	1
14	Pulse Width	2022-05-06	271	5	5	5	2
15	Binary Sunrise	2022-05-06	238	5	5	5	3
16	First Light	2025-02-14	207	6	1	6	1
17	Paper Planes Home	2025-02-14	221	6	1	6	2
18	Golden Hour Drive	2025-02-14	195	6	1	6	3
19	Feedback Loop	2020-10-02	249	7	2	7	1
20	Static Bloom	2020-10-02	228	7	2	7	2
21	Amp Fire	2020-10-02	214	7	2	7	3
22	After Hours Blue	2018-11-09	331	8	4	8	1
23	Smoke and Silk	2018-11-09	304	8	4	8	2
24	Velvet Rain	2018-11-09	279	8	4	8	3
25	Moonlit Drive	2023-03-10	226	1	1	1	4
\.


--
-- TOC entry 5085 (class 0 OID 24984)
-- Dependencies: 227
-- Data for Name: userfavorites; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.userfavorites (user_id, song_id, date_favorited) FROM stdin;
1	1	2026-08-16
1	5	2026-08-20
1	17	2026-09-02
2	11	2026-08-25
2	13	2026-09-01
3	7	2026-09-05
3	14	2026-09-12
3	19	2026-09-20
4	23	2026-09-11
4	6	2026-09-15
5	4	2026-09-19
5	5	2026-09-21
6	8	2026-10-01
7	19	2026-10-05
8	16	2026-10-09
\.


--
-- TOC entry 4896 (class 2606 OID 25002)
-- Name: album album_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.album
    ADD CONSTRAINT album_pkey PRIMARY KEY (album_id);


--
-- TOC entry 4902 (class 2606 OID 24972)
-- Name: appuser appuser_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appuser
    ADD CONSTRAINT appuser_email_key UNIQUE (email);


--
-- TOC entry 4904 (class 2606 OID 25008)
-- Name: appuser appuser_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appuser
    ADD CONSTRAINT appuser_pkey PRIMARY KEY (user_id);


--
-- TOC entry 4906 (class 2606 OID 24970)
-- Name: appuser appuser_user_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appuser
    ADD CONSTRAINT appuser_user_name_key UNIQUE (user_name);


--
-- TOC entry 4900 (class 2606 OID 25006)
-- Name: artist artist_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.artist
    ADD CONSTRAINT artist_pkey PRIMARY KEY (artist_id);


--
-- TOC entry 4894 (class 2606 OID 25000)
-- Name: genre genre_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.genre
    ADD CONSTRAINT genre_pkey PRIMARY KEY (genre_id);


--
-- TOC entry 4914 (class 2606 OID 25016)
-- Name: listeninghistory listeninghistory_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.listeninghistory
    ADD CONSTRAINT listeninghistory_pkey PRIMARY KEY (history_id);


--
-- TOC entry 4898 (class 2606 OID 25004)
-- Name: playlist playlist_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.playlist
    ADD CONSTRAINT playlist_pkey PRIMARY KEY (playlist_id);


--
-- TOC entry 4910 (class 2606 OID 25012)
-- Name: playlistcollaborator playlistcollaborator_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.playlistcollaborator
    ADD CONSTRAINT playlistcollaborator_pkey PRIMARY KEY (playlist_id, collaborator_id);


--
-- TOC entry 4908 (class 2606 OID 25010)
-- Name: playlistsong playlistsong_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.playlistsong
    ADD CONSTRAINT playlistsong_pkey PRIMARY KEY (playlist_id, song_id);


--
-- TOC entry 4892 (class 2606 OID 24998)
-- Name: song song_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.song
    ADD CONSTRAINT song_pkey PRIMARY KEY (song_id);


--
-- TOC entry 4912 (class 2606 OID 25014)
-- Name: userfavorites userfavorites_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.userfavorites
    ADD CONSTRAINT userfavorites_pkey PRIMARY KEY (user_id, song_id);


--
-- TOC entry 4918 (class 2606 OID 25032)
-- Name: album album_artist_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.album
    ADD CONSTRAINT album_artist_id_fkey FOREIGN KEY (artist_id) REFERENCES public.artist(artist_id);


--
-- TOC entry 4919 (class 2606 OID 25037)
-- Name: album album_genre_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.album
    ADD CONSTRAINT album_genre_id_fkey FOREIGN KEY (genre_id) REFERENCES public.genre(genre_id);


--
-- TOC entry 4921 (class 2606 OID 25047)
-- Name: artist artist_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.artist
    ADD CONSTRAINT artist_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.appuser(user_id);


--
-- TOC entry 4928 (class 2606 OID 25087)
-- Name: listeninghistory listeninghistory_song_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.listeninghistory
    ADD CONSTRAINT listeninghistory_song_id_fkey FOREIGN KEY (song_id) REFERENCES public.song(song_id);


--
-- TOC entry 4929 (class 2606 OID 25082)
-- Name: listeninghistory listeninghistory_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.listeninghistory
    ADD CONSTRAINT listeninghistory_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.appuser(user_id);


--
-- TOC entry 4920 (class 2606 OID 25042)
-- Name: playlist playlist_creator_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.playlist
    ADD CONSTRAINT playlist_creator_id_fkey FOREIGN KEY (creator_id) REFERENCES public.appuser(user_id);


--
-- TOC entry 4924 (class 2606 OID 25067)
-- Name: playlistcollaborator playlistcollaborator_collaborator_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.playlistcollaborator
    ADD CONSTRAINT playlistcollaborator_collaborator_id_fkey FOREIGN KEY (collaborator_id) REFERENCES public.appuser(user_id);


--
-- TOC entry 4925 (class 2606 OID 25062)
-- Name: playlistcollaborator playlistcollaborator_playlist_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.playlistcollaborator
    ADD CONSTRAINT playlistcollaborator_playlist_id_fkey FOREIGN KEY (playlist_id) REFERENCES public.playlist(playlist_id);


--
-- TOC entry 4922 (class 2606 OID 25052)
-- Name: playlistsong playlistsong_playlist_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.playlistsong
    ADD CONSTRAINT playlistsong_playlist_id_fkey FOREIGN KEY (playlist_id) REFERENCES public.playlist(playlist_id);


--
-- TOC entry 4923 (class 2606 OID 25057)
-- Name: playlistsong playlistsong_song_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.playlistsong
    ADD CONSTRAINT playlistsong_song_id_fkey FOREIGN KEY (song_id) REFERENCES public.song(song_id);


--
-- TOC entry 4915 (class 2606 OID 25027)
-- Name: song song_album_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.song
    ADD CONSTRAINT song_album_id_fkey FOREIGN KEY (album_id) REFERENCES public.album(album_id);


--
-- TOC entry 4916 (class 2606 OID 25017)
-- Name: song song_artist_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.song
    ADD CONSTRAINT song_artist_id_fkey FOREIGN KEY (artist_id) REFERENCES public.artist(artist_id);


--
-- TOC entry 4917 (class 2606 OID 25022)
-- Name: song song_genre_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.song
    ADD CONSTRAINT song_genre_id_fkey FOREIGN KEY (genre_id) REFERENCES public.genre(genre_id);


--
-- TOC entry 4926 (class 2606 OID 25077)
-- Name: userfavorites userfavorites_song_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.userfavorites
    ADD CONSTRAINT userfavorites_song_id_fkey FOREIGN KEY (song_id) REFERENCES public.song(song_id);


--
-- TOC entry 4927 (class 2606 OID 25072)
-- Name: userfavorites userfavorites_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.userfavorites
    ADD CONSTRAINT userfavorites_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.appuser(user_id);


-- Completed on 2026-11-27 14:39:55

--
-- PostgreSQL database dump complete
--

\unrestrict UWYDj11pVkfEMbF0qORmnHWEndiaoeGZ3pCAjUiXA9AJFGCn6gEOAnU72SYFTs3

