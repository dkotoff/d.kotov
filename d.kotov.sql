--
-- PostgreSQL database dump
--

\restrict f8WwlobMNRnk8ZEmkpa3v3SrEHC7T3ped46FUpPRacSolPa6PhJdHCkclhDby2w

-- Dumped from database version 17.12 (Debian 17.12-0+deb13u1)
-- Dumped by pg_dump version 17.12 (Debian 17.12-0+deb13u1)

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

--
-- Name: public; Type: SCHEMA; Schema: -; Owner: postgres
--

-- *not* creating schema, since initdb creates it


ALTER SCHEMA public OWNER TO postgres;

--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: postgres
--

COMMENT ON SCHEMA public IS '';


--
-- Name: btree_gist; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;


--
-- Name: EXTENSION btree_gist; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION btree_gist IS 'support for indexing common datatypes in GiST';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: passenger; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.passenger (
    passenger_id bigint NOT NULL,
    full_name text NOT NULL,
    email text NOT NULL,
    phone text NOT NULL,
    birth_date date NOT NULL,
    fare_class text NOT NULL,
    registered_at date DEFAULT CURRENT_DATE NOT NULL,
    CONSTRAINT ck_passenger_birth CHECK (((birth_date >= '1930-01-01'::date) AND (birth_date <= (CURRENT_DATE - '6 years'::interval)))),
    CONSTRAINT ck_passenger_class CHECK ((fare_class = ANY (ARRAY['none'::text, 'social'::text, 'student'::text, 'standard'::text])))
);


ALTER TABLE public.passenger OWNER TO postgres;

--
-- Name: passenger_passenger_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.passenger ALTER COLUMN passenger_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.passenger_passenger_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: station; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.station (
    station_id bigint NOT NULL,
    code text NOT NULL,
    title text NOT NULL,
    region text NOT NULL,
    latitude numeric(9,6) NOT NULL,
    longitude numeric(9,6) NOT NULL,
    CONSTRAINT ck_station_lat CHECK (((latitude >= ('-90'::integer)::numeric) AND (latitude <= (90)::numeric))),
    CONSTRAINT ck_station_lon CHECK (((longitude >= ('-180'::integer)::numeric) AND (longitude <= (180)::numeric)))
);


ALTER TABLE public.station OWNER TO postgres;

--
-- Name: station_station_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.station ALTER COLUMN station_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.station_station_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: ticket; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ticket (
    trip_id bigint NOT NULL,
    passenger_id bigint NOT NULL,
    purchased_at timestamp with time zone DEFAULT now() NOT NULL,
    ticket_status text DEFAULT 'booked'::text NOT NULL,
    seat_number text,
    rating smallint,
    CONSTRAINT ck_ticket_rating CHECK (((rating IS NULL) OR ((rating >= 1) AND (rating <= 5)))),
    CONSTRAINT ck_ticket_status CHECK ((ticket_status = ANY (ARRAY['booked'::text, 'used'::text, 'no_show'::text, 'cancelled'::text])))
);


ALTER TABLE public.ticket OWNER TO postgres;

--
-- Name: train_route; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.train_route (
    route_id bigint NOT NULL,
    number text NOT NULL,
    title text NOT NULL,
    train_type text NOT NULL,
    base_fare numeric(12,2) NOT NULL,
    opened_at date DEFAULT CURRENT_DATE NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_train_route_fare CHECK (((base_fare >= (0)::numeric) AND (base_fare <= (100000)::numeric))),
    CONSTRAINT ck_train_route_opened CHECK ((opened_at >= '1900-01-01'::date)),
    CONSTRAINT ck_train_route_type CHECK ((train_type = ANY (ARRAY['passenger'::text, 'express'::text, 'freight'::text, 'suburban'::text])))
);


ALTER TABLE public.train_route OWNER TO postgres;

--
-- Name: train_route_route_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.train_route ALTER COLUMN route_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.train_route_route_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: train_trip; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.train_trip (
    trip_id bigint NOT NULL,
    route_id bigint NOT NULL,
    train_code text NOT NULL,
    period tstzrange NOT NULL,
    capacity_limit smallint NOT NULL,
    status text DEFAULT 'scheduled'::text NOT NULL,
    CONSTRAINT ck_train_trip_capacity CHECK (((capacity_limit >= 1) AND (capacity_limit <= 1000))),
    CONSTRAINT ck_train_trip_period CHECK (((NOT isempty(period)) AND lower_inc(period) AND (NOT upper_inc(period)))),
    CONSTRAINT ck_train_trip_status CHECK ((status = ANY (ARRAY['scheduled'::text, 'completed'::text, 'cancelled'::text])))
);


ALTER TABLE public.train_trip OWNER TO postgres;

--
-- Name: train_trip_trip_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.train_trip ALTER COLUMN trip_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.train_trip_trip_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: trip_stop; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.trip_stop (
    trip_id bigint NOT NULL,
    station_id bigint NOT NULL,
    stop_order smallint NOT NULL,
    arrival_at timestamp with time zone,
    departure_at timestamp with time zone,
    CONSTRAINT ck_trip_stop_order CHECK ((stop_order >= 1)),
    CONSTRAINT ck_trip_stop_times CHECK (((arrival_at IS NULL) OR (departure_at IS NULL) OR (arrival_at <= departure_at)))
);


ALTER TABLE public.trip_stop OWNER TO postgres;

--
-- Data for Name: passenger; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.passenger (passenger_id, full_name, email, phone, birth_date, fare_class, registered_at) FROM stdin;
1	Иванов Иван Иванович	ivanov@example.com	+79161234567	1985-03-12	standard	2022-01-10
2	Петрова Мария Сергеевна	petrova@example.com	+79161234568	1990-07-25	standard	2022-02-14
3	Сидоров Алексей Петрович	sidorov@example.com	+79161234569	1978-11-03	social	2021-12-01
4	Кузнецова Ольга Викторовна	kuznetsova@example.com	+79161234570	1995-04-18	student	2022-09-01
5	Смирнов Дмитрий Андреевич	smirnov@example.com	+79161234571	1982-06-30	standard	2023-03-15
6	Морозова Елена Юрьевна	morozova@example.com	+79161234572	1998-12-22	student	2023-09-01
7	Волков Сергей Николаевич	volkov@example.com	+79161234573	1975-02-14	social	2020-05-20
8	Зайцева Анна Олеговна	zaytseva@example.com	+79161234574	2001-08-09	student	2024-01-15
9	Соколов Павел Дмитриевич	sokolov@example.com	+79161234575	1988-10-05	standard	2022-11-10
10	Лебедева Ирина Максимовна	lebedeva@example.com	+79161234576	1992-03-28	standard	2023-06-01
11	Новиков Артём Игоревич	novikov@example.com	+79161234577	1980-09-17	standard	2021-04-10
12	Козлова Татьяна Валерьевна	kozlova@example.com	+79161234578	2003-05-11	student	2024-09-01
13	Фёдоров Михаил Александрович	fedorov@example.com	+79161234579	1970-12-01	social	2019-10-15
14	Никитина Светлана Павловна	nikitina@example.com	+79161234580	1997-07-07	student	2023-10-20
15	Орлов Владимир Сергеевич	orlov@example.com	+79161234581	1986-01-19	standard	2022-08-05
16	Андреева Юлия Романовна	andreeva@example.com	+79161234582	1994-04-04	standard	2023-02-12
17	Макаров Егор Владимирович	makarov@example.com	+79161234583	2002-11-11	student	2024-03-01
18	Белова Дарья Андреевна	belova@example.com	+79161234584	1999-09-09	student	2023-11-15
19	Григорьев Илья Олегович	grigoryev@example.com	+79161234585	1983-06-06	standard	2021-07-20
20	Романова Виктория Сергеевна	romanova@example.com	+79161234586	1991-02-20	standard	2024-05-10
\.


--
-- Data for Name: station; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.station (station_id, code, title, region, latitude, longitude) FROM stdin;
1	MSK	Москва-Пассажирская	Москва	55.776000	37.657000
2	SPB	Санкт-Петербург-Главный	Санкт-Петербург	59.931000	30.360000
3	KZN	Казань-Пассажирская	Татарстан	55.789000	49.105000
4	EKB	Екатеринбург-Пассажирский	Свердловская область	56.858000	60.601000
5	NSK	Новосибирск-Главный	Новосибирская область	55.035000	82.895000
6	VLD	Владивосток	Приморский край	43.115000	131.885000
7	SMR	Самара-Пассажирская	Самарская область	53.195000	50.100000
8	NNG	Нижний Новгород-Московский	Нижегородская область	56.323000	44.000000
9	KRD	Краснодар-1	Краснодарский край	45.035000	38.975000
10	SOC	Сочи	Краснодарский край	43.599000	39.726000
\.


--
-- Data for Name: ticket; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.ticket (trip_id, passenger_id, purchased_at, ticket_status, seat_number, rating) FROM stdin;
1	1	2026-11-20 10:00:00+03	used	12A	5
1	2	2026-11-20 10:05:00+03	used	12B	4
1	3	2026-11-21 09:00:00+03	used	13A	5
5	4	2026-11-25 15:00:00+03	used	05A	4
5	5	2026-11-25 15:10:00+03	used	05B	3
7	1	2026-11-28 11:00:00+03	used	08A	5
7	6	2026-11-28 11:15:00+03	used	08B	4
7	7	2026-11-28 11:20:00+03	used	09A	\N
9	8	2026-11-29 08:00:00+03	used	03A	5
9	9	2026-11-29 08:05:00+03	used	03B	4
11	1	2026-11-30 12:00:00+03	used	10A	5
11	10	2026-11-30 12:10:00+03	used	10B	4
13	2	2026-11-15 09:00:00+03	used	20A	3
13	11	2026-11-15 09:05:00+03	used	20B	4
14	12	2026-12-01 10:00:00+03	used	01A	5
16	13	2026-12-02 11:00:00+03	used	07A	4
16	14	2026-12-02 11:05:00+03	used	07B	5
17	15	2026-12-03 08:00:00+03	used	02A	4
3	1	2026-12-05 10:00:00+03	booked	15A	\N
3	2	2026-12-05 10:05:00+03	booked	15B	\N
4	3	2026-12-06 11:00:00+03	booked	16A	\N
4	4	2026-12-06 11:10:00+03	booked	16B	\N
6	5	2026-12-07 09:00:00+03	booked	06A	\N
8	6	2026-12-08 12:00:00+03	booked	07A	\N
10	7	2026-12-09 14:00:00+03	booked	04A	\N
12	8	2026-12-10 15:00:00+03	booked	11A	\N
15	9	2026-12-11 16:00:00+03	booked	02A	\N
1	16	2026-11-22 09:00:00+03	no_show	14A	\N
5	17	2026-11-26 10:00:00+03	no_show	06A	\N
1	18	2026-11-23 11:00:00+03	cancelled	17A	\N
7	19	2026-11-29 12:00:00+03	cancelled	10A	\N
9	20	2026-11-30 13:00:00+03	cancelled	04A	\N
\.


--
-- Data for Name: train_route; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.train_route (route_id, number, title, train_type, base_fare, opened_at, is_active) FROM stdin;
1	001A	Москва — Санкт-Петербург	express	3500.00	2010-05-01	t
2	002A	Москва — Санкт-Петербург	passenger	2200.00	2010-05-01	t
3	054	Москва — Казань	passenger	2800.00	2012-09-15	t
4	012	Москва — Нижний Новгород	express	1900.00	2015-03-20	t
5	078	Москва — Екатеринбург	passenger	4500.00	2011-07-01	t
6	100	Москва — Владивосток	passenger	12000.00	2008-01-10	t
7	601	Москва — Самара	suburban	1100.00	2018-04-01	t
8	221	Санкт-Петербург — Сочи	passenger	5200.00	2016-06-01	t
9	299	Казань — Екатеринбург	suburban	900.00	2020-02-15	t
10	001F	Москва — Санкт-Петербург	freight	0.00	2010-05-01	f
\.


--
-- Data for Name: train_trip; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.train_trip (trip_id, route_id, train_code, period, capacity_limit, status) FROM stdin;
1	1	T-001	["2026-12-01 08:00:00+03","2026-12-01 14:00:00+03")	600	completed
2	1	T-002	["2026-12-02 08:00:00+03","2026-12-02 14:00:00+03")	600	completed
3	1	T-003	["2026-12-10 08:00:00+03","2026-12-10 14:00:00+03")	600	scheduled
4	1	T-004	["2026-12-11 08:00:00+03","2026-12-11 14:00:00+03")	600	scheduled
5	2	T-005	["2026-12-05 22:00:00+03","2026-12-06 08:00:00+03")	500	completed
6	2	T-006	["2026-12-11 22:00:00+03","2026-12-12 08:00:00+03")	500	scheduled
7	3	T-007	["2026-12-03 18:00:00+03","2026-12-04 06:00:00+03")	400	completed
8	3	T-008	["2026-12-12 18:00:00+03","2026-12-13 06:00:00+03")	400	scheduled
9	4	T-009	["2026-12-04 07:00:00+03","2026-12-04 12:00:00+03")	350	completed
10	4	T-010	["2026-12-12 07:00:00+03","2026-12-12 12:00:00+03")	350	scheduled
11	5	T-011	["2026-12-06 20:00:00+03","2026-12-08 08:00:00+03")	450	completed
12	5	T-012	["2026-12-13 20:00:00+03","2026-12-15 08:00:00+03")	450	scheduled
13	6	T-013	["2026-12-01 00:00:00+03","2026-12-08 00:00:00+03")	500	completed
14	7	T-014	["2026-12-07 09:00:00+03","2026-12-07 15:00:00+03")	200	completed
15	7	T-015	["2026-12-14 09:00:00+03","2026-12-14 15:00:00+03")	200	scheduled
16	8	T-016	["2026-12-08 14:00:00+03","2026-12-10 10:00:00+03")	400	completed
17	9	T-017	["2026-12-09 06:00:00+03","2026-12-09 14:00:00+03")	180	completed
18	1	T-018	["2026-12-15 08:00:00+03","2026-12-15 14:00:00+03")	600	cancelled
\.


--
-- Data for Name: trip_stop; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.trip_stop (trip_id, station_id, stop_order, arrival_at, departure_at) FROM stdin;
1	1	1	\N	2026-12-01 08:00:00+03
1	2	2	2026-12-01 14:00:00+03	\N
3	1	1	\N	2026-12-10 08:00:00+03
3	2	2	2026-12-10 14:00:00+03	\N
4	1	1	\N	2026-12-11 08:00:00+03
4	2	2	2026-12-11 14:00:00+03	\N
5	1	1	\N	2026-12-05 22:00:00+03
5	2	2	2026-12-06 08:00:00+03	\N
7	1	1	\N	2026-12-03 18:00:00+03
7	8	2	2026-12-03 22:00:00+03	2026-12-03 22:20:00+03
7	3	3	2026-12-04 06:00:00+03	\N
9	1	1	\N	2026-12-04 07:00:00+03
9	8	2	2026-12-04 12:00:00+03	\N
11	1	1	\N	2026-12-06 20:00:00+03
11	3	2	2026-12-07 08:00:00+03	2026-12-07 08:30:00+03
11	4	3	2026-12-08 08:00:00+03	\N
13	1	1	\N	2026-12-01 00:00:00+03
13	4	2	2026-12-02 12:00:00+03	2026-12-02 12:30:00+03
13	5	3	2026-12-04 06:00:00+03	2026-12-04 06:30:00+03
13	6	4	2026-12-08 00:00:00+03	\N
14	1	1	\N	2026-12-07 09:00:00+03
14	7	2	2026-12-07 15:00:00+03	\N
16	2	1	\N	2026-12-08 14:00:00+03
16	1	2	2026-12-08 20:00:00+03	2026-12-08 20:30:00+03
16	9	3	2026-12-09 18:00:00+03	2026-12-09 18:20:00+03
16	10	4	2026-12-10 10:00:00+03	\N
17	3	1	\N	2026-12-09 06:00:00+03
17	4	2	2026-12-09 14:00:00+03	\N
\.


--
-- Name: passenger_passenger_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.passenger_passenger_id_seq', 20, true);


--
-- Name: station_station_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.station_station_id_seq', 10, true);


--
-- Name: train_route_route_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.train_route_route_id_seq', 10, true);


--
-- Name: train_trip_trip_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.train_trip_trip_id_seq', 18, true);


--
-- Name: train_trip ex_train_trip_train_overlap; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.train_trip
    ADD CONSTRAINT ex_train_trip_train_overlap EXCLUDE USING gist (train_code WITH =, period WITH &&) WHERE ((status <> 'cancelled'::text));


--
-- Name: passenger passenger_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.passenger
    ADD CONSTRAINT passenger_pkey PRIMARY KEY (passenger_id);


--
-- Name: ticket pk_ticket; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ticket
    ADD CONSTRAINT pk_ticket PRIMARY KEY (trip_id, passenger_id);


--
-- Name: trip_stop pk_trip_stop; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.trip_stop
    ADD CONSTRAINT pk_trip_stop PRIMARY KEY (trip_id, station_id);


--
-- Name: station station_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.station
    ADD CONSTRAINT station_pkey PRIMARY KEY (station_id);


--
-- Name: train_route train_route_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.train_route
    ADD CONSTRAINT train_route_pkey PRIMARY KEY (route_id);


--
-- Name: train_trip train_trip_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.train_trip
    ADD CONSTRAINT train_trip_pkey PRIMARY KEY (trip_id);


--
-- Name: passenger uq_passenger_email; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.passenger
    ADD CONSTRAINT uq_passenger_email UNIQUE (email);


--
-- Name: passenger uq_passenger_phone; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.passenger
    ADD CONSTRAINT uq_passenger_phone UNIQUE (phone);


--
-- Name: station uq_station_code; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.station
    ADD CONSTRAINT uq_station_code UNIQUE (code);


--
-- Name: train_route uq_train_route_number_type; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.train_route
    ADD CONSTRAINT uq_train_route_number_type UNIQUE (number, train_type);


--
-- Name: trip_stop uq_trip_stop_order; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.trip_stop
    ADD CONSTRAINT uq_trip_stop_order UNIQUE (trip_id, stop_order);


--
-- Name: ix_ticket_passenger_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_ticket_passenger_id ON public.ticket USING btree (passenger_id);


--
-- Name: ix_ticket_status_rating; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_ticket_status_rating ON public.ticket USING btree (ticket_status, rating) WHERE (ticket_status = 'used'::text);


--
-- Name: ix_train_trip_route_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_train_trip_route_id ON public.train_trip USING btree (route_id);


--
-- Name: ix_trip_stop_station_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_trip_stop_station_id ON public.trip_stop USING btree (station_id);


--
-- Name: ticket fk_ticket_passenger; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ticket
    ADD CONSTRAINT fk_ticket_passenger FOREIGN KEY (passenger_id) REFERENCES public.passenger(passenger_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: ticket fk_ticket_trip; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ticket
    ADD CONSTRAINT fk_ticket_trip FOREIGN KEY (trip_id) REFERENCES public.train_trip(trip_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: train_trip fk_train_trip_route; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.train_trip
    ADD CONSTRAINT fk_train_trip_route FOREIGN KEY (route_id) REFERENCES public.train_route(route_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: trip_stop fk_trip_stop_station; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.trip_stop
    ADD CONSTRAINT fk_trip_stop_station FOREIGN KEY (station_id) REFERENCES public.station(station_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: trip_stop fk_trip_stop_trip; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.trip_stop
    ADD CONSTRAINT fk_trip_stop_trip FOREIGN KEY (trip_id) REFERENCES public.train_trip(trip_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: postgres
--

REVOKE USAGE ON SCHEMA public FROM PUBLIC;


--
-- PostgreSQL database dump complete
--

\unrestrict f8WwlobMNRnk8ZEmkpa3v3SrEHC7T3ped46FUpPRacSolPa6PhJdHCkclhDby2w

