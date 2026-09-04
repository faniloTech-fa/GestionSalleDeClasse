--
-- PostgreSQL database dump
--

\restrict b33CgW47H5ecMAd8YTdsUYVCaKROXErG5N27DTbkVHxRU1oYb72Ltiv81cCKWtQ

-- Dumped from database version 16.10
-- Dumped by pg_dump version 16.10

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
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
-- Name: occuper; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.occuper (
    codeprof character varying(20) NOT NULL,
    codesal character varying(20) NOT NULL,
    date date NOT NULL,
    heuredebut time without time zone NOT NULL,
    heurefin time without time zone NOT NULL,
    libere boolean DEFAULT false
);


ALTER TABLE public.occuper OWNER TO postgres;

--
-- Name: occuper_backup; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.occuper_backup (
    codeprof integer,
    codesal integer,
    date date
);


ALTER TABLE public.occuper_backup OWNER TO postgres;

--
-- Name: prof; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.prof (
    codeprof character varying(20) NOT NULL,
    nom character varying(50) NOT NULL,
    prenom character varying(50) NOT NULL,
    grade character varying(30) NOT NULL
);


ALTER TABLE public.prof OWNER TO postgres;

--
-- Name: prof_backup; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.prof_backup (
    codeprof integer,
    nom character varying(50),
    prenom character varying(50),
    grade character varying(30)
);


ALTER TABLE public.prof_backup OWNER TO postgres;

--
-- Name: salle; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.salle (
    codesal character varying(20) NOT NULL,
    designation character varying(100) NOT NULL
);


ALTER TABLE public.salle OWNER TO postgres;

--
-- Name: salle_backup; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.salle_backup (
    codesal integer,
    designation character varying(100)
);


ALTER TABLE public.salle_backup OWNER TO postgres;

--
-- Data for Name: occuper; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.occuper (codeprof, codesal, date, heuredebut, heurefin, libere) FROM stdin;
PROF-009	SALL-010	2026-08-12	13:00:00	17:00:00	f
PROF-006	SALL-002	2026-08-12	13:00:00	16:00:00	f
PROF-009	SALL-010	2026-08-28	14:24:00	16:25:00	t
\.


--
-- Data for Name: occuper_backup; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.occuper_backup (codeprof, codesal, date) FROM stdin;
\.


--
-- Data for Name: prof; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.prof (codeprof, nom, prenom, grade) FROM stdin;
PROF-006	Fitahiantsoaniaina	Herimanjato	Doctorante
PROF-009	ANDRIAMIALY	Hery Fanilo	Maitre de conférence
\.


--
-- Data for Name: prof_backup; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.prof_backup (codeprof, nom, prenom, grade) FROM stdin;
1	Fanilo	hery	45
\.


--
-- Data for Name: salle; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.salle (codesal, designation) FROM stdin;
SALL-002	Salle de Soutenance
SALL-003	Salle de réunion
SALL-010	Bibliotheque
\.


--
-- Data for Name: salle_backup; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.salle_backup (codesal, designation) FROM stdin;
\.


--
-- Name: occuper occuper_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.occuper
    ADD CONSTRAINT occuper_pkey PRIMARY KEY (codeprof, codesal, date, heuredebut, heurefin);


--
-- Name: prof prof_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.prof
    ADD CONSTRAINT prof_pkey PRIMARY KEY (codeprof);


--
-- Name: salle salle_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.salle
    ADD CONSTRAINT salle_pkey PRIMARY KEY (codesal);


--
-- Name: occuper occuper_codeprof_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.occuper
    ADD CONSTRAINT occuper_codeprof_fkey FOREIGN KEY (codeprof) REFERENCES public.prof(codeprof) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: occuper occuper_codesal_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.occuper
    ADD CONSTRAINT occuper_codesal_fkey FOREIGN KEY (codesal) REFERENCES public.salle(codesal) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict b33CgW47H5ecMAd8YTdsUYVCaKROXErG5N27DTbkVHxRU1oYb72Ltiv81cCKWtQ

