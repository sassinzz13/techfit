--
-- PostgreSQL database dump
--

\restrict VHb0WQ42Rnf5CR8InQXPh3guEzWjMc4VSNq0hEMV1Op2bhUtjV7sMhwOfdcVMiq

-- Dumped from database version 18.3
-- Dumped by pg_dump version 18.3

-- Started on 2026-03-01 17:53:09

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
-- TOC entry 231 (class 1259 OID 16660)
-- Name: badges; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.badges (
    badge_id integer NOT NULL,
    badge_name character varying(100),
    description text,
    required_xp integer
);


ALTER TABLE public.badges OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 16659)
-- Name: badges_badge_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.badges_badge_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.badges_badge_id_seq OWNER TO postgres;

--
-- TOC entry 5097 (class 0 OID 0)
-- Dependencies: 230
-- Name: badges_badge_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.badges_badge_id_seq OWNED BY public.badges.badge_id;


--
-- TOC entry 222 (class 1259 OID 16588)
-- Name: difficulty_levels; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.difficulty_levels (
    difficulty_id integer NOT NULL,
    level_name character varying(50) NOT NULL
);


ALTER TABLE public.difficulty_levels OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 16587)
-- Name: difficulty_levels_difficulty_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.difficulty_levels_difficulty_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.difficulty_levels_difficulty_id_seq OWNER TO postgres;

--
-- TOC entry 5098 (class 0 OID 0)
-- Dependencies: 221
-- Name: difficulty_levels_difficulty_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.difficulty_levels_difficulty_id_seq OWNED BY public.difficulty_levels.difficulty_id;


--
-- TOC entry 224 (class 1259 OID 16597)
-- Name: exercises; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.exercises (
    exercise_id integer NOT NULL,
    exercise_name character varying(100) NOT NULL,
    difficulty_id integer,
    xp_reward integer DEFAULT 10,
    coin_reward integer DEFAULT 5
);


ALTER TABLE public.exercises OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 16596)
-- Name: exercises_exercise_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.exercises_exercise_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.exercises_exercise_id_seq OWNER TO postgres;

--
-- TOC entry 5099 (class 0 OID 0)
-- Dependencies: 223
-- Name: exercises_exercise_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.exercises_exercise_id_seq OWNED BY public.exercises.exercise_id;


--
-- TOC entry 228 (class 1259 OID 16632)
-- Name: gps_activities; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.gps_activities (
    activity_id integer NOT NULL,
    user_id integer,
    activity_type character varying(50),
    distance_km numeric(5,2),
    duration_minutes integer,
    calories_burned numeric(6,2),
    xp_earned integer,
    coins_earned integer,
    recorded_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.gps_activities OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 16631)
-- Name: gps_activities_activity_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.gps_activities_activity_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.gps_activities_activity_id_seq OWNER TO postgres;

--
-- TOC entry 5100 (class 0 OID 0)
-- Dependencies: 227
-- Name: gps_activities_activity_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.gps_activities_activity_id_seq OWNED BY public.gps_activities.activity_id;


--
-- TOC entry 232 (class 1259 OID 16669)
-- Name: user_badges; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_badges (
    user_id integer NOT NULL,
    badge_id integer NOT NULL,
    earned_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.user_badges OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 16613)
-- Name: user_exercises; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_exercises (
    record_id integer NOT NULL,
    user_id integer,
    exercise_id integer,
    repetitions integer,
    calories_burned numeric(6,2),
    completed_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.user_exercises OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 16612)
-- Name: user_exercises_record_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.user_exercises_record_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.user_exercises_record_id_seq OWNER TO postgres;

--
-- TOC entry 5101 (class 0 OID 0)
-- Dependencies: 225
-- Name: user_exercises_record_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.user_exercises_record_id_seq OWNED BY public.user_exercises.record_id;


--
-- TOC entry 229 (class 1259 OID 16645)
-- Name: user_rewards; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_rewards (
    user_id integer NOT NULL,
    total_xp integer DEFAULT 0,
    total_coins integer DEFAULT 0,
    level integer DEFAULT 1
);


ALTER TABLE public.user_rewards OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 16570)
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    user_id integer NOT NULL,
    username character varying(50) NOT NULL,
    email character varying(100) NOT NULL,
    password_hash text NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.users OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 16569)
-- Name: users_user_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.users_user_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_user_id_seq OWNER TO postgres;

--
-- TOC entry 5102 (class 0 OID 0)
-- Dependencies: 219
-- Name: users_user_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_user_id_seq OWNED BY public.users.user_id;


--
-- TOC entry 4902 (class 2604 OID 16663)
-- Name: badges badge_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.badges ALTER COLUMN badge_id SET DEFAULT nextval('public.badges_badge_id_seq'::regclass);


--
-- TOC entry 4891 (class 2604 OID 16591)
-- Name: difficulty_levels difficulty_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.difficulty_levels ALTER COLUMN difficulty_id SET DEFAULT nextval('public.difficulty_levels_difficulty_id_seq'::regclass);


--
-- TOC entry 4892 (class 2604 OID 16600)
-- Name: exercises exercise_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.exercises ALTER COLUMN exercise_id SET DEFAULT nextval('public.exercises_exercise_id_seq'::regclass);


--
-- TOC entry 4897 (class 2604 OID 16635)
-- Name: gps_activities activity_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.gps_activities ALTER COLUMN activity_id SET DEFAULT nextval('public.gps_activities_activity_id_seq'::regclass);


--
-- TOC entry 4895 (class 2604 OID 16616)
-- Name: user_exercises record_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_exercises ALTER COLUMN record_id SET DEFAULT nextval('public.user_exercises_record_id_seq'::regclass);


--
-- TOC entry 4889 (class 2604 OID 16573)
-- Name: users user_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN user_id SET DEFAULT nextval('public.users_user_id_seq'::regclass);


--
-- TOC entry 5090 (class 0 OID 16660)
-- Dependencies: 231
-- Data for Name: badges; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.badges (badge_id, badge_name, description, required_xp) FROM stdin;
1	Starter	Earn 100 XP	100
2	Active Player	Earn 500 XP	500
3	Fitness Master	Earn 1000 XP	1000
\.


--
-- TOC entry 5081 (class 0 OID 16588)
-- Dependencies: 222
-- Data for Name: difficulty_levels; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.difficulty_levels (difficulty_id, level_name) FROM stdin;
1	Beginner
2	Intermediate
3	Advanced
\.


--
-- TOC entry 5083 (class 0 OID 16597)
-- Dependencies: 224
-- Data for Name: exercises; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.exercises (exercise_id, exercise_name, difficulty_id, xp_reward, coin_reward) FROM stdin;
1	Jumping Jacks	1	10	5
2	Push Ups	2	20	10
3	Squats	1	15	7
4	Burpees	3	30	15
\.


--
-- TOC entry 5087 (class 0 OID 16632)
-- Dependencies: 228
-- Data for Name: gps_activities; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.gps_activities (activity_id, user_id, activity_type, distance_km, duration_minutes, calories_burned, xp_earned, coins_earned, recorded_at) FROM stdin;
\.


--
-- TOC entry 5091 (class 0 OID 16669)
-- Dependencies: 232
-- Data for Name: user_badges; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.user_badges (user_id, badge_id, earned_at) FROM stdin;
\.


--
-- TOC entry 5085 (class 0 OID 16613)
-- Dependencies: 226
-- Data for Name: user_exercises; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.user_exercises (record_id, user_id, exercise_id, repetitions, calories_burned, completed_at) FROM stdin;
1	1	1	20	50.00	2026-03-01 17:45:35.668995
\.


--
-- TOC entry 5088 (class 0 OID 16645)
-- Dependencies: 229
-- Data for Name: user_rewards; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.user_rewards (user_id, total_xp, total_coins, level) FROM stdin;
\.


--
-- TOC entry 5079 (class 0 OID 16570)
-- Dependencies: 220
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (user_id, username, email, password_hash, created_at) FROM stdin;
1	testuser	test@email.com	hashedpassword	2026-03-01 17:43:22.200236
\.


--
-- TOC entry 5103 (class 0 OID 0)
-- Dependencies: 230
-- Name: badges_badge_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.badges_badge_id_seq', 3, true);


--
-- TOC entry 5104 (class 0 OID 0)
-- Dependencies: 221
-- Name: difficulty_levels_difficulty_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.difficulty_levels_difficulty_id_seq', 3, true);


--
-- TOC entry 5105 (class 0 OID 0)
-- Dependencies: 223
-- Name: exercises_exercise_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.exercises_exercise_id_seq', 4, true);


--
-- TOC entry 5106 (class 0 OID 0)
-- Dependencies: 227
-- Name: gps_activities_activity_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.gps_activities_activity_id_seq', 1, false);


--
-- TOC entry 5107 (class 0 OID 0)
-- Dependencies: 225
-- Name: user_exercises_record_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.user_exercises_record_id_seq', 1, true);


--
-- TOC entry 5108 (class 0 OID 0)
-- Dependencies: 219
-- Name: users_user_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_user_id_seq', 1, true);


--
-- TOC entry 4921 (class 2606 OID 16668)
-- Name: badges badges_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.badges
    ADD CONSTRAINT badges_pkey PRIMARY KEY (badge_id);


--
-- TOC entry 4911 (class 2606 OID 16595)
-- Name: difficulty_levels difficulty_levels_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.difficulty_levels
    ADD CONSTRAINT difficulty_levels_pkey PRIMARY KEY (difficulty_id);


--
-- TOC entry 4913 (class 2606 OID 16606)
-- Name: exercises exercises_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.exercises
    ADD CONSTRAINT exercises_pkey PRIMARY KEY (exercise_id);


--
-- TOC entry 4917 (class 2606 OID 16639)
-- Name: gps_activities gps_activities_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.gps_activities
    ADD CONSTRAINT gps_activities_pkey PRIMARY KEY (activity_id);


--
-- TOC entry 4923 (class 2606 OID 16676)
-- Name: user_badges user_badges_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_badges
    ADD CONSTRAINT user_badges_pkey PRIMARY KEY (user_id, badge_id);


--
-- TOC entry 4915 (class 2606 OID 16620)
-- Name: user_exercises user_exercises_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_exercises
    ADD CONSTRAINT user_exercises_pkey PRIMARY KEY (record_id);


--
-- TOC entry 4919 (class 2606 OID 16653)
-- Name: user_rewards user_rewards_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_rewards
    ADD CONSTRAINT user_rewards_pkey PRIMARY KEY (user_id);


--
-- TOC entry 4905 (class 2606 OID 16586)
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- TOC entry 4907 (class 2606 OID 16582)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- TOC entry 4909 (class 2606 OID 16584)
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- TOC entry 4924 (class 2606 OID 16607)
-- Name: exercises exercises_difficulty_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.exercises
    ADD CONSTRAINT exercises_difficulty_id_fkey FOREIGN KEY (difficulty_id) REFERENCES public.difficulty_levels(difficulty_id);


--
-- TOC entry 4927 (class 2606 OID 16640)
-- Name: gps_activities gps_activities_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.gps_activities
    ADD CONSTRAINT gps_activities_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- TOC entry 4929 (class 2606 OID 16682)
-- Name: user_badges user_badges_badge_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_badges
    ADD CONSTRAINT user_badges_badge_id_fkey FOREIGN KEY (badge_id) REFERENCES public.badges(badge_id);


--
-- TOC entry 4930 (class 2606 OID 16677)
-- Name: user_badges user_badges_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_badges
    ADD CONSTRAINT user_badges_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- TOC entry 4925 (class 2606 OID 16626)
-- Name: user_exercises user_exercises_exercise_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_exercises
    ADD CONSTRAINT user_exercises_exercise_id_fkey FOREIGN KEY (exercise_id) REFERENCES public.exercises(exercise_id);


--
-- TOC entry 4926 (class 2606 OID 16621)
-- Name: user_exercises user_exercises_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_exercises
    ADD CONSTRAINT user_exercises_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- TOC entry 4928 (class 2606 OID 16654)
-- Name: user_rewards user_rewards_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_rewards
    ADD CONSTRAINT user_rewards_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id);


-- Completed on 2026-03-01 17:53:09

--
-- PostgreSQL database dump complete
--

\unrestrict VHb0WQ42Rnf5CR8InQXPh3guEzWjMc4VSNq0hEMV1Op2bhUtjV7sMhwOfdcVMiq

