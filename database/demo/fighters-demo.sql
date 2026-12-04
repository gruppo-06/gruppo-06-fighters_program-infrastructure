--
-- PostgreSQL database dump
--

\restrict yDOEZo8WPNdXk0pZJhU2mJeOjNWsADx57b2l1BSSeplLEkPgrNECc4pAkpvTOeJ

-- Dumped from database version 17.12 (Debian 17.12-1.pgdg13+1)
-- Dumped by pg_dump version 17.12 (Debian 17.12-1.pgdg13+1)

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
-- Name: app_user; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.app_user (
    id bigint NOT NULL,
    nickname character varying(20) NOT NULL,
    email character varying(255) NOT NULL,
    password_hash character varying(100) NOT NULL,
    role character varying(10) DEFAULT 'PLAYER'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT app_user_role_check CHECK (((role)::text = ANY ((ARRAY['PLAYER'::character varying, 'ADMIN'::character varying])::text[])))
);


--
-- Name: app_user_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.app_user_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: app_user_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.app_user_id_seq OWNED BY public.app_user.id;


--
-- Name: card; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.card (
    id bigint NOT NULL,
    code character varying(10) NOT NULL,
    name character varying(100) NOT NULL,
    country character varying(100),
    faction_id smallint NOT NULL,
    class_id smallint NOT NULL,
    rarity_id smallint NOT NULL,
    atk integer NOT NULL,
    def integer NOT NULL,
    vel integer NOT NULL,
    crt integer NOT NULL,
    flavor_text text,
    image_file character varying(255),
    active boolean DEFAULT true NOT NULL,
    admin_managed boolean DEFAULT false NOT NULL,
    CONSTRAINT card_atk_check CHECK (((atk >= 0) AND (atk <= 1000))),
    CONSTRAINT card_crt_check CHECK (((crt >= 0) AND (crt <= 1000))),
    CONSTRAINT card_def_check CHECK (((def >= 0) AND (def <= 1000))),
    CONSTRAINT card_vel_check CHECK (((vel >= 0) AND (vel <= 1000)))
);


--
-- Name: card_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.card_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: card_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.card_id_seq OWNED BY public.card.id;


--
-- Name: credit_transaction; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.credit_transaction (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    amount integer NOT NULL,
    type character varying(20) NOT NULL,
    reference character varying(255),
    idempotency_key character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT credit_transaction_amount_check CHECK ((amount <> 0)),
    CONSTRAINT credit_transaction_type_check CHECK (((type)::text = ANY ((ARRAY['WELCOME'::character varying, 'DAILY'::character varying, 'MATCH_WIN'::character varying, 'PACK_PURCHASE'::character varying, 'ADMIN_GRANT'::character varying, 'SKIN_PURCHASE'::character varying, 'TROPHY'::character varying, 'DAILY_CHALLENGE'::character varying, 'BATTLE_PASS'::character varying])::text[])))
);


--
-- Name: credit_transaction_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.credit_transaction_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: credit_transaction_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.credit_transaction_id_seq OWNED BY public.credit_transaction.id;


--
-- Name: daily_claim; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.daily_claim (
    user_id bigint NOT NULL,
    last_claim_date date NOT NULL,
    streak integer NOT NULL,
    CONSTRAINT daily_claim_streak_check CHECK ((streak >= 1))
);


--
-- Name: deck; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.deck (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    name character varying(50) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: deck_card; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.deck_card (
    deck_id bigint NOT NULL,
    card_id bigint NOT NULL,
    copies integer NOT NULL,
    CONSTRAINT deck_card_copies_check CHECK ((copies >= 1))
);


--
-- Name: deck_card_subcard; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.deck_card_subcard (
    deck_id bigint NOT NULL,
    card_id bigint NOT NULL,
    subcard_id smallint NOT NULL
);


--
-- Name: deck_effect; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.deck_effect (
    deck_id bigint NOT NULL,
    effect_card_id smallint NOT NULL
);


--
-- Name: deck_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.deck_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: deck_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.deck_id_seq OWNED BY public.deck.id;


--
-- Name: effect_card; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.effect_card (
    id smallint NOT NULL,
    code character varying(10) NOT NULL,
    name character varying(60) NOT NULL,
    description character varying(500) NOT NULL,
    effect_type character varying(30) NOT NULL,
    image_file character varying(100) NOT NULL
);


--
-- Name: effect_card_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.effect_card_id_seq
    AS smallint
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: effect_card_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.effect_card_id_seq OWNED BY public.effect_card.id;


--
-- Name: faction; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.faction (
    id smallint NOT NULL,
    name character varying(50) NOT NULL
);


--
-- Name: fighter_class; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.fighter_class (
    id smallint NOT NULL,
    name character varying(50) NOT NULL
);


--
-- Name: flyway_schema_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.flyway_schema_history (
    installed_rank integer NOT NULL,
    version character varying(50),
    description character varying(200) NOT NULL,
    type character varying(20) NOT NULL,
    script character varying(1000) NOT NULL,
    checksum integer,
    installed_by character varying(100) NOT NULL,
    installed_on timestamp without time zone DEFAULT now() NOT NULL,
    execution_time integer NOT NULL,
    success boolean NOT NULL
);


--
-- Name: friendship; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.friendship (
    id bigint NOT NULL,
    requester_id bigint NOT NULL,
    addressee_id bigint NOT NULL,
    status character varying(10) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    accepted_at timestamp with time zone,
    CONSTRAINT friendship_check CHECK ((requester_id <> addressee_id)),
    CONSTRAINT friendship_status_check CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'ACCEPTED'::character varying])::text[])))
);


--
-- Name: friendship_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.friendship_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: friendship_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.friendship_id_seq OWNED BY public.friendship.id;


--
-- Name: match; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.match (
    id bigint NOT NULL,
    challenger_id bigint NOT NULL,
    opponent_id bigint NOT NULL,
    challenger_deck_id bigint,
    opponent_deck_id bigint,
    status character varying(10) DEFAULT 'PENDING'::character varying NOT NULL,
    winner_id bigint,
    seed bigint,
    log jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    finished_at timestamp with time zone,
    challenger_deck_snapshot jsonb,
    opponent_deck_snapshot jsonb,
    mode character varying(10) DEFAULT 'BASE'::character varying NOT NULL,
    challenger_effect_snapshot jsonb,
    opponent_effect_snapshot jsonb,
    CONSTRAINT match_check CHECK ((challenger_id <> opponent_id)),
    CONSTRAINT match_check1 CHECK (((winner_id IS NULL) OR ((winner_id = challenger_id) OR (winner_id = opponent_id)))),
    CONSTRAINT match_check2 CHECK ((((status)::text <> 'FINISHED'::text) OR (finished_at IS NOT NULL))),
    CONSTRAINT match_mode_check CHECK (((mode)::text = ANY ((ARRAY['BASE'::character varying, 'ADVANCED'::character varying])::text[]))),
    CONSTRAINT match_status_check CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'FINISHED'::character varying, 'DECLINED'::character varying, 'CANCELLED'::character varying])::text[])))
);


--
-- Name: match_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.match_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: match_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.match_id_seq OWNED BY public.match.id;


--
-- Name: pack; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pack (
    id bigint NOT NULL,
    name character varying(50) NOT NULL,
    description character varying(255),
    price integer NOT NULL,
    active boolean DEFAULT true NOT NULL,
    CONSTRAINT pack_price_check CHECK ((price >= 0))
);


--
-- Name: pack_content; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pack_content (
    pack_id bigint NOT NULL,
    rarity_id smallint NOT NULL,
    card_count integer NOT NULL,
    CONSTRAINT pack_content_card_count_check CHECK ((card_count >= 1))
);


--
-- Name: pack_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pack_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pack_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pack_id_seq OWNED BY public.pack.id;


--
-- Name: pack_opening; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pack_opening (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    pack_id bigint NOT NULL,
    cards jsonb NOT NULL,
    idempotency_key character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: pack_opening_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pack_opening_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pack_opening_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pack_opening_id_seq OWNED BY public.pack_opening.id;


--
-- Name: rarity; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rarity (
    id smallint NOT NULL,
    name character varying(50) NOT NULL,
    rank smallint NOT NULL
);


--
-- Name: subcard; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.subcard (
    id smallint NOT NULL,
    code character varying(10) NOT NULL,
    name character varying(60) NOT NULL,
    description character varying(255),
    atk_percent smallint DEFAULT 0 NOT NULL,
    def_percent smallint DEFAULT 0 NOT NULL,
    vel_percent smallint DEFAULT 0 NOT NULL,
    crt_percent smallint DEFAULT 0 NOT NULL,
    CONSTRAINT subcard_atk_percent_check CHECK (((atk_percent >= '-50'::integer) AND (atk_percent <= 50))),
    CONSTRAINT subcard_crt_percent_check CHECK (((crt_percent >= '-50'::integer) AND (crt_percent <= 50))),
    CONSTRAINT subcard_def_percent_check CHECK (((def_percent >= '-50'::integer) AND (def_percent <= 50))),
    CONSTRAINT subcard_vel_percent_check CHECK (((vel_percent >= '-50'::integer) AND (vel_percent <= 50)))
);


--
-- Name: subcard_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.subcard_id_seq
    AS smallint
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: subcard_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.subcard_id_seq OWNED BY public.subcard.id;


--
-- Name: trade; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.trade (
    id bigint NOT NULL,
    sender_id bigint NOT NULL,
    recipient_id bigint NOT NULL,
    status character varying(10) DEFAULT 'PENDING'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    resolved_at timestamp with time zone,
    CONSTRAINT trade_check CHECK ((sender_id <> recipient_id)),
    CONSTRAINT trade_status_check CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'ACCEPTED'::character varying, 'DECLINED'::character varying, 'CANCELLED'::character varying])::text[])))
);


--
-- Name: trade_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.trade_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: trade_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.trade_id_seq OWNED BY public.trade.id;


--
-- Name: trade_item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.trade_item (
    trade_id bigint NOT NULL,
    card_id bigint NOT NULL,
    quantity integer NOT NULL,
    side character varying(10) NOT NULL,
    CONSTRAINT trade_item_quantity_check CHECK ((quantity >= 1)),
    CONSTRAINT trade_item_side_check CHECK (((side)::text = ANY ((ARRAY['OFFERED'::character varying, 'REQUESTED'::character varying])::text[])))
);


--
-- Name: user_card; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_card (
    user_id bigint NOT NULL,
    card_id bigint NOT NULL,
    quantity integer NOT NULL,
    CONSTRAINT user_card_quantity_check CHECK ((quantity >= 1))
);


--
-- Name: user_effect_card; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_effect_card (
    user_id bigint NOT NULL,
    effect_card_id smallint NOT NULL
);


--
-- Name: app_user id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_user ALTER COLUMN id SET DEFAULT nextval('public.app_user_id_seq'::regclass);


--
-- Name: card id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.card ALTER COLUMN id SET DEFAULT nextval('public.card_id_seq'::regclass);


--
-- Name: credit_transaction id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.credit_transaction ALTER COLUMN id SET DEFAULT nextval('public.credit_transaction_id_seq'::regclass);


--
-- Name: deck id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deck ALTER COLUMN id SET DEFAULT nextval('public.deck_id_seq'::regclass);


--
-- Name: effect_card id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.effect_card ALTER COLUMN id SET DEFAULT nextval('public.effect_card_id_seq'::regclass);


--
-- Name: friendship id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friendship ALTER COLUMN id SET DEFAULT nextval('public.friendship_id_seq'::regclass);


--
-- Name: match id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.match ALTER COLUMN id SET DEFAULT nextval('public.match_id_seq'::regclass);


--
-- Name: pack id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pack ALTER COLUMN id SET DEFAULT nextval('public.pack_id_seq'::regclass);


--
-- Name: pack_opening id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pack_opening ALTER COLUMN id SET DEFAULT nextval('public.pack_opening_id_seq'::regclass);


--
-- Name: subcard id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subcard ALTER COLUMN id SET DEFAULT nextval('public.subcard_id_seq'::regclass);


--
-- Name: trade id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trade ALTER COLUMN id SET DEFAULT nextval('public.trade_id_seq'::regclass);


--
-- Data for Name: app_user; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.app_user (id, nickname, email, password_hash, role, created_at) FROM stdin;
1	sara	sara@fighters.demo	$2a$10$ynP1SDQiQISDOqMGWgvVq.j3H2jVJElCa5mBclJsHBexLYiKCxUWC	PLAYER	2026-12-04 16:27:50.276224+00
2	marco	marco@fighters.demo	$2a$10$94JkJkxZX/EHzf3fH8T4..dGEcYBloFHLeT4W7DqcNwIkJcT9qI3a	PLAYER	2026-12-04 16:27:50.951826+00
3	giulia	giulia@fighters.demo	$2a$10$b3Y9tnEYlclDZcH7ZBYrXeHQlTn6GZYXjR7.J36fsILLMhjDIn.2S	PLAYER	2026-12-04 16:27:51.305675+00
4	luca	luca@fighters.demo	$2a$10$QhFlIa3EFziYByZ/L582d.jHEoRGohgcjbwUxfyRTNBKmC6e/A6Fu	PLAYER	2026-12-04 16:27:51.645226+00
\.


--
-- Data for Name: card; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.card (id, code, name, country, faction_id, class_id, rarity_id, atk, def, vel, crt, flavor_text, image_file, active, admin_managed) FROM stdin;
1	AF01	Musa Bello	Nigeria	3	1	3	270	670	500	250	Musa è cresciuto in una famiglia di combattenti tradizionali, partecipando fin da giovane a competizioni locali.	AF01.webp	t	f
2	AF02	Tiana Rabe	Madagascar	3	1	2	263	638	500	250	Grazie alla sua agilità è diventata rapidamente una combattente molto popolare.	AF02.webp	t	f
3	AF03	Kito Manuel	Angola	3	1	1	250	620	510	245	Kito ha accettato perché desidera conoscere altre forme di combattimento e migliorare ulteriormente la propria tecnica.	AF03.webp	t	f
4	AF04	Ines Mansour	Tunisia	3	1	1	250	620	490	255	Ines è una campionessa professionista che ha dedicato tutta la propria vita alla competizione sportiva.	AF04.webp	t	f
5	AF05	Yassin Amrani	Marocco	3	2	3	270	432	750	250	Yassin è cresciuto nei quartieri storici di Fès, dove ha iniziato a lavorare come ladro e contrabbandiere.	AF05.webp	t	f
6	AF06	Aya Koné	Costa d'Avorio	3	2	2	263	412	750	250	Aya era una specialista nella sicurezza informatica di una grande corporazione con sede ad Abidjan.	AF06.webp	t	f
7	AF07	Nadir Belkacem	Algeria	3	2	1	250	400	765	245	Nadir è un ex operatore di sicurezza specializzato nella protezione di installazioni energetiche nel Sahara.	AF07.webp	t	f
8	AF08	Salma Nasser	Egitto	3	3	3	225	670	500	960	Salma è una fisica specializzata nello sviluppo di nuove tecnologie militari.	AF08.webp	t	f
9	AF09	Paulo Mussa	Mozambico	3	3	2	218	638	500	960	Paulo lavorava come tecnico specializzato nella manutenzione di grandi infrastrutture portuali.	AF09.webp	t	f
10	AF10	Jacob Maseko	Sudafrica	3	4	2	333	645	300	250	Jacob è stato successivamente invitato al torneo come rappresentante dei nuovi sistemi di potenziamento meccanico.	AF10.webp	t	f
11	AF11	Ama Mensah	Ghana	3	4	4	362	687	300	250	Ama è una donna dalla corporatura eccezionalmente robusta, dotata di una forza naturale molto superiore alla media.	AF11.webp	t	f
12	AF12	Nia Kamau	Kenya	3	4	1	320	620	306	245	Nia è cresciuta in una famiglia di atleti, sviluppando fin da giovane una statura eccezionale e una forza superiore alla media.	AF12.webp	t	f
13	AF13	Malia Kanku	Repubblica Democratica del Congo	3	4	1	320	620	294	255	Malia lavorava come operatrice logistica in una grande struttura industriale.	AF13.webp	t	f
14	AF14	Malick Diop	Senegal	3	4	1	317	626	300	250	Malick è nato in una famiglia di lottatori, mostrando fin dall'infanzia una crescita fisica fuori dal comune.	AF14.webp	t	f
15	AF15	Neema Mushi	Tanzania	3	5	1	250	840	300	250	Neema lavorava come ranger in una grande riserva naturale della Tanzania.	AF15.webp	t	f
16	AF16	Dawit Bekele	Etiopia	3	5	1	252	832	300	250	Dopo aver abbandonato le competizioni, ha iniziato a insegnare ai giovani della propria regione.	AF16.webp	t	f
17	EU01	Marta Kowalska	Polonia	2	1	3	273	663	510	245	Nonostante le offerte ricevute, ha sempre rifiutato qualsiasi potenziamento, convinta che la vera abilità derivi dall'allenamento.	EU01.webp	t	f
18	EU02	Arman Farhadi	Iran	2	1	2	263	638	490	255	Arman ha accettato per dimostrare che il valore di un combattente non può essere misurato soltanto attraverso le sue capacità fisiche.	EU02.webp	t	f
19	EU03	Nino Beridze	Georgia	2	2	3	270	432	780	240	Nino proviene da una famiglia che tramanda da generazioni le arti marziali georgiane.	EU03.webp	t	f
20	EU04	Samir Haddad	Giordania	2	2	2	260	416	720	260	Samir lavorava come guida e responsabile della sicurezza per convogli commerciali che attraversavano le zone desertiche del Medio Oriente.	EU04.webp	t	f
21	EU05	Lev Morozov	Russia	2	3	4	235	687	510	941	Lev è un operatore militare conosciuto per la sua capacità di completare incarichi estremamente pericolosi senza mostrare alcuna emozione.	EU05.webp	t	f
22	EU06	Anahit Sarkisyan	Armenia	2	3	3	227	663	490	979	Anahit è un'ex operatrice di una squadra specializzata nel recupero di persone scomparse nelle regioni montuose dell'Armenia.	EU06.webp	t	f
23	EU07	Bekzod Karimov	Uzbekistan	2	3	2	216	645	520	922	Bekzod è cresciuto in una piccola comunità dell'Uzbekistan, sviluppando fin da giovane una straordinaria capacità di concentrazione.	EU07.webp	t	f
24	EU08	Leyla Mammadova	Azerbaigian	2	3	1	208	620	480	998	Leyla è un'ex ingegnera elettronica che lavorava per una corporazione impegnata nello sviluppo di tecnologie energetiche nel Mar Caspio.	EU08.webp	t	f
25	EU09	Iryna Koval	Ucraina	2	3	1	206	626	510	941	Iryna è un'ex operatrice militare specializzata nella gestione di sistemi senza pilota.	EU09.webp	t	f
26	EU10	Vera Sokolova	Russia	2	4	2	336	638	294	255	Vera lavorava come operatrice di macchinari industriali in una grande struttura estrattiva.	EU10.webp	t	f
27	EU11	Nurlan Saparov	Kazakistan	2	4	1	320	620	312	240	Nurlan proviene da una famiglia di lottatori e ha dedicato la propria vita alla pratica del Qazaq Kuresi.	EU11.webp	t	f
28	EU12	Baran Aksoy	Turchia	2	4	1	320	620	288	260	Baran è un celebre lottatore turco, conosciuto per la sua straordinaria forza e per la capacità di sfuggire anche alle prese più difficili.	EU12.webp	t	f
29	EU13	Aram Vardanyan	Armenia	2	5	1	255	823	300	250	Aram è un ex soccorritore specializzato nelle operazioni in montagna.	EU13.webp	t	f
30	EU14	Oksana Hrytsenko	Ucraina	2	5	1	252	832	306	245	Oksana accetta, sperando che i risultati delle sperimentazioni possano migliorare la sicurezza delle future squadre di soccorso.	EU14.webp	t	f
31	EU15	Aizada Bekova	Kirghizistan	2	5	1	252	832	294	255	Aizada è un'ex campionessa di Alysh, cresciuta nelle regioni montuose del Kirghizistan.	EU15.webp	t	f
32	EU16	Radu Ionescu	Romania	2	5	1	250	840	312	240	Radu lavorava come responsabile della sicurezza di alcune infrastrutture sotterranee nei Carpazi.	EU16.webp	t	f
33	EA01	Daichi Arata	Giappone	1	1	3	267	676	500	250	Discendente di una famiglia di maestri di karate, Daichi considera il combattimento una forma di perfezionamento spirituale.	EA01.webp	t	f
34	EA02	Nico Valenti	Italia	1	1	2	265	632	500	250	Nato in un quartiere popolare di Torino, Nico è un giovane kickboxer che sogna di diventare famoso.	EA02.webp	t	f
35	EA03	Ren Saito	Giappone	1	2	4	280	448	735	255	Ren appartiene a un'antica famiglia di samurai che ha continuato a tramandare le proprie tradizioni anche nell'era delle megacorporazioni.	EA03.webp	t	f
36	EA04	Adrian Sterling	Regno Unito	1	2	3	267	436	750	250	Un tempo agente di un servizio d'intelligence britannico, Adrian è diventato una spia privata per le più importanti corporazioni del mondo.	EA04.webp	t	f
37	EA05	Luc Moreau	Francia	1	2	2	265	408	750	250	Luc è un ex agente operativo di una corporazione specializzata in armamenti sperimentali.	EA05.webp	t	f
38	EA06	Seo Yuna	Corea del Sud	1	2	1	252	396	765	245	Yuna è cresciuta in una famiglia che custodisce antiche tecniche marziali coreane.	EA06.webp	t	f
39	EA07	Tiago Vale	Portogallo	1	2	1	252	396	735	255	Tiago è cresciuto nei quartieri portuali di Lisbona, sopravvivendo attraverso contrabbando e lavori per organizzazioni criminali.	EA07.webp	t	f
40	EA08	Mason Cole	Stati Uniti	1	3	3	225	670	510	941	Mason è un ex militare che, dopo una missione disastrosa, ha deciso di lavorare per una compagnia di sicurezza privata.	EA08.webp	t	f
41	EA09	Lena Vogel	Germania	1	3	2	216	645	490	979	Lena è un'ingegnera specializzata nello sviluppo di armi avanzate.	EA09.webp	t	f
42	EA10	Erik Nyström	Svezia	1	3	1	206	626	500	960	Erik era un operatore specializzato nella sorveglianza di installazioni militari nell'Europa settentrionale.	EA10.webp	t	f
43	EA11	Tara Quinn	Australia	1	3	1	212	608	500	960	Tara è un'ex operatrice delle forze speciali, esperta di missioni nei territori desertici australiani.	EA11.webp	t	f
44	EA12	Noah Bouchard	Canada	1	4	2	339	632	300	250	Noah lavorava come minatore nel Québec.	EA12.webp	t	f
45	EA13	Darius King	Stati Uniti	1	4	1	323	614	306	245	Darius era una superstar del wrestling, celebre per la propria forza e per le spettacolari mosse eseguite sul ring.	EA13.webp	t	f
46	EA14	Aino Korhonen	Finlandia	1	5	1	250	840	306	245	Aino è una veterana delle operazioni di soccorso nelle regioni artiche.	EA14.webp	t	f
47	EA15	Maia Rangi	Nuova Zelanda	1	5	1	250	840	294	255	Maia lavorava nelle squadre di risposta alle catastrofi naturali, specializzandosi nel recupero di persone intrappolate in edifici crollati.	EA15.webp	t	f
48	EA16	Evelyn Brooks	Canada	1	5	1	248	848	300	250	Evelyn è un'ex guardia del corpo corporativa, specializzata nella protezione di dirigenti e ricercatori.	EA16.webp	t	f
49	IP01	Amar Nair	India	5	1	3	270	670	520	240	Amar partecipa al torneo per comprendere fino a che punto il suo nuovo corpo possa spingersi, senza perdere la propria serenità interiore.	IP01.webp	t	f
50	IP02	Lin Yue	Cina	5	1	2	260	645	480	260	Quando una corporazione ha annunciato un torneo aperto anche agli artisti marziali tradizionali, Lin ha deciso di partecipare personalmente.	IP02.webp	t	f
51	IP03	Mai Tran	Vietnam	5	1	1	248	626	510	245	Determinata a dimostrare il contrario, Mai ha deciso di partecipare al torneo internazionale.	IP03.webp	t	f
52	IP04	Rafael Cruz	Filippine	5	2	3	267	436	765	245	Partecipa al torneo perché gli è stata promessa la cancellazione del debito in caso di vittoria.	IP04.webp	t	f
53	IP05	Nur Aisyah	Malesia	5	2	2	257	420	735	255	Nur è stata addestrata fin dall'infanzia da una famiglia che tramanda antiche tecniche di Silat.	IP05.webp	t	f
54	IP06	Chen Mei	Taiwan	5	3	3	222	676	490	979	Chen sa di essere seguita, ma non conosce ancora l'identità della propria inseguitrice.	IP06.webp	t	f
55	IP07	Farid Khan	Pakistan	5	3	2	212	658	500	960	Farid è un ex operatore militare specializzato nelle missioni ad alta quota nelle regioni del Karakorum.	IP07.webp	t	f
56	IP08	Batsaikhan Dorj	Mongolia	5	4	2	329	651	306	245	Dopo aver vinto numerose competizioni, è stato avvicinato da una corporazione interessata alla sua forza naturale.	IP08.webp	t	f
57	IP09	Kiet Suriya	Thailandia	5	4	1	317	626	294	255	La sua altezza e la sua forza sono naturali, ma un grave infortunio lo ha costretto a interrompere temporaneamente la carriera.	IP09.webp	t	f
58	IP10	Sari Wibowo	Indonesia	5	4	1	314	632	300	250	Sari lavorava come operatrice specializzata in una gigantesca miniera geotermica.	IP10.webp	t	f
59	IP11	Mere Tawake	Figi	5	4	1	326	608	306	245	Dopo un devastante ciclone che ha distrutto parte della sua comunità, ha iniziato a organizzare operazioni di recupero e ricostruzione.	IP11.webp	t	f
60	IP12	Tenzin Gurung	Nepal	5	5	1	250	840	288	260	Tenzin è una guida alpina esperta, cresciuta nelle regioni himalayane del Nepal.	IP12.webp	t	f
61	IP13	Farzana Rahman	Bangladesh	5	5	1	248	848	306	245	Farzana è un'ingegnera specializzata nello sviluppo di strutture e dispositivi per la protezione dalle inondazioni.	IP13.webp	t	f
62	IP14	Nadeesha Perera	Sri Lanka	5	5	1	248	848	294	255	Nadeesha è un'ex istruttrice di arti marziali che ha dedicato gran parte della propria vita all'insegnamento.	IP14.webp	t	f
63	IP15	Khamla Vong	Laos	5	5	4	274	960	300	250	Khamla è un ricercatore specializzato nello sviluppo di materiali biologici capaci di adattarsi alle condizioni ambientali.	IP15.webp	t	f
64	IP16	Dara Sok	Cambogia	5	5	1	255	823	306	245	Dara è cresciuto in una famiglia di istruttori di arti marziali tradizionali.	IP16.webp	t	f
65	PA01	Lucas Ferreira	Brasile	4	1	3	267	676	490	255	Lucas è cresciuto a Salvador, in Brasile, dove ha iniziato a praticare la Capoeira fin da bambino.	PA01.webp	t	f
66	PA02	Camila Reyes	Cuba	4	1	2	255	658	500	250	Camila è una giovane pugile cubana cresciuta in una famiglia di atleti.	PA02.webp	t	f
67	PA03	Diego Solís	Messico	4	1	1	255	608	510	245	Il suo stile spettacolare e il suo atteggiamento teatrale gli hanno permesso di conquistare un enorme seguito di appassionati.	PA03.webp	t	f
68	PA04	Tomás Valencia	Colombia	4	1	1	255	608	490	255	Tomás è un maestro di arti marziali originario della regione del Cauca.	PA04.webp	t	f
69	PA05	Valentina Rojas	Argentina	4	1	4	283	687	520	240	Valentina ha accettato, recuperando completamente le proprie capacità fisiche.	PA05.webp	t	f
70	PA06	Jean Baptiste	Haiti	4	2	3	265	441	750	250	Jean sfrutta soprattutto la precisione tecnica e il controllo della distanza, evitando movimenti inutili.	PA06.webp	t	f
71	PA07	Elena Cárdenas	Ecuador	4	2	2	265	408	765	245	Elena lavorava come guida alpina e specialista nel recupero di persone disperse sulle Ande.	PA07.webp	t	f
72	PA08	Ixchel Morales	Guatemala	4	2	1	255	392	735	255	Partecipa al torneo con l'obiettivo di individuare i responsabili del programma e recuperare ulteriori prove.	PA08.webp	t	f
73	PA09	Bruno Acosta	Uruguay	4	2	1	252	396	780	240	Bruno è un ex impiegato finanziario che lavorava per una potente corporazione internazionale.	PA09.webp	t	f
74	PA10	Gabriel Ortega	Panama	4	3	3	229	656	510	941	Gabriel lavorava come tecnico specializzato nella manutenzione delle grandi infrastrutture del Canale di Panama.	PA10.webp	t	f
75	PA11	Daniela Fuentes	Cile	4	3	2	221	632	490	979	Daniela è un'ingegnera mineraria che ha trascorso gran parte della propria carriera nelle gigantesche miniere del deserto di Atacama.	PA11.webp	t	f
76	PA12	Sofia Vargas	Costa Rica	4	3	1	210	614	520	922	Sofia è una ricercatrice specializzata nello sviluppo di materiali biologici destinati alla protezione degli ecosistemi tropicali.	PA12.webp	t	f
77	PA13	Beatriz Costa	Brasile	4	4	2	339	632	294	255	Beatriz è un'ex campionessa di Jiu-Jitsu brasiliano conosciuta per la propria corporatura eccezionalmente robusta.	PA13.webp	t	f
78	PA14	Héctor Castillo	Repubblica Dominicana	4	4	1	323	614	312	240	Héctor è un ex giocatore professionista di baseball, celebre per la straordinaria potenza dei suoi colpi.	PA14.webp	t	f
79	PA15	Lucía Quispe	Perù	4	5	1	255	823	294	255	Lucía ha accettato per ottenere i finanziamenti necessari a migliorare i sistemi di sicurezza delle comunità montane.	PA15.webp	t	f
80	PA16	Marcus Reid	Giamaica	4	5	1	252	832	312	240	Marcus è un ex tecnico del suono che ha lavorato per anni nella manutenzione di grandi impianti audio e sistemi di comunicazione.	PA16.webp	t	f
\.


--
-- Data for Name: credit_transaction; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.credit_transaction (id, user_id, amount, type, reference, idempotency_key, created_at) FROM stdin;
1	1	500	WELCOME	Welcome bonus	welcome:1	2026-12-04 16:27:50.561483+00
2	2	500	WELCOME	Welcome bonus	welcome:2	2026-12-04 16:27:51.128534+00
3	3	500	WELCOME	Welcome bonus	welcome:3	2026-12-04 16:27:51.474064+00
4	4	500	WELCOME	Welcome bonus	welcome:4	2026-12-04 16:27:51.802988+00
5	2	50	MATCH_WIN	Match 1 won	match-win:1	2026-12-04 16:27:52.191849+00
6	1	50	MATCH_WIN	Match 2 won	match-win:2	2026-12-04 16:27:52.320839+00
7	3	50	MATCH_WIN	Match 3 won	match-win:3	2026-12-04 16:27:52.418941+00
\.


--
-- Data for Name: daily_claim; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.daily_claim (user_id, last_claim_date, streak) FROM stdin;
\.


--
-- Data for Name: deck; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.deck (id, user_id, name, created_at) FROM stdin;
1	1	Furia del Sud	2026-12-04 16:27:50.895972+00
2	2	Muro d'Acciaio	2026-12-04 16:27:51.277245+00
3	3	Vento dell'Ovest	2026-12-04 16:27:51.619793+00
4	4	Lama d'Oriente	2026-12-04 16:27:51.942714+00
\.


--
-- Data for Name: deck_card; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.deck_card (deck_id, card_id, copies) FROM stdin;
1	2	1
1	6	1
1	3	1
1	4	1
1	7	1
1	12	1
1	13	1
1	14	1
1	15	1
1	16	1
2	18	1
2	20	1
2	24	1
2	25	1
2	27	1
2	28	1
2	29	1
2	30	1
2	31	1
2	32	1
3	66	1
3	71	1
3	67	1
3	68	1
3	72	1
3	73	1
3	76	1
3	78	1
3	79	1
3	80	1
4	34	1
4	37	1
4	38	1
4	39	1
4	42	1
4	43	1
4	45	1
4	46	1
4	47	1
4	48	1
\.


--
-- Data for Name: deck_card_subcard; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.deck_card_subcard (deck_id, card_id, subcard_id) FROM stdin;
1	2	1
1	2	7
1	6	5
1	6	6
1	3	1
1	3	7
1	3	11
1	4	1
1	4	7
1	4	11
1	7	5
1	7	6
1	7	11
1	12	4
1	12	5
1	12	11
1	13	4
1	13	5
1	13	11
1	14	4
1	14	5
1	14	11
1	15	1
1	15	2
1	15	7
1	16	1
1	16	2
1	16	7
2	18	6
2	18	9
2	20	4
2	20	3
2	24	8
2	24	4
2	24	12
2	25	8
2	25	4
2	25	12
2	27	8
2	27	1
2	27	12
2	28	8
2	28	1
2	28	12
2	29	2
2	29	6
2	29	9
2	30	2
2	30	6
2	30	9
2	31	2
2	31	6
2	31	9
2	32	2
2	32	6
2	32	9
3	66	1
3	66	7
3	71	5
3	71	6
3	67	1
3	67	7
3	67	11
3	68	1
3	68	7
3	68	11
3	72	5
3	72	6
3	72	11
3	73	5
3	73	6
3	73	11
3	76	3
3	76	9
3	76	11
3	78	4
3	78	5
3	78	11
3	79	1
3	79	2
3	79	7
3	80	1
3	80	2
3	80	7
4	34	6
4	34	9
4	37	4
4	37	3
4	38	4
4	38	3
4	38	10
4	39	4
4	39	3
4	39	10
4	42	8
4	42	4
4	42	12
4	43	8
4	43	4
4	43	12
4	45	8
4	45	1
4	45	12
4	46	2
4	46	6
4	46	9
4	47	2
4	47	6
4	47	9
4	48	2
4	48	6
4	48	9
\.


--
-- Data for Name: deck_effect; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.deck_effect (deck_id, effect_card_id) FROM stdin;
1	2
1	8
2	5
2	12
3	8
3	11
4	3
4	9
\.


--
-- Data for Name: effect_card; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.effect_card (id, code, name, description, effect_type, image_file) FROM stdin;
1	EF01	3 Hit Combo	Il primo attacco della carta diventa una raffica di 3 colpi al 70% dell'attacco: ogni colpo può essere schivato o critico.	HIT_COMBO_3	EF01.webp
2	EF02	6 Hit Combo	Il primo attacco della carta diventa una raffica di 6 colpi al 37% dell'attacco: ogni colpo può essere schivato o critico.	HIT_COMBO_6	EF02.webp
3	EF03	10 Hit Combo	Il primo attacco della carta diventa una raffica di 10 colpi al 24% dell'attacco: ogni colpo può essere schivato o critico.	HIT_COMBO_10	EF03.webp
4	EF04	Time Up	La carta in gioco con la difesa più bassa viene sconfitta subito e il suo giocatore perde punti vita pari all'attacco della carta avversaria.	TIME_UP	EF04.webp
5	EF05	Arcade Challenge	Ogni volta che la carta sconfigge un avversario recupera il 40% della propria difesa. Resta attivo finché la carta non viene sconfitta.	ARCADE_CHALLENGE	EF05.webp
6	EF06	Final Move	La carta attacca direttamente i punti vita del giocatore avversario, infliggendo il 50% del danno previsto.	FINAL_MOVE	EF06.webp
7	EF07	Frame Trap	La carta subisce soltanto il 50% del danno inflitto dall'avversario.	FRAME_TRAP	EF07.webp
8	EF08	Perfect Input	Il prossimo attacco della carta è un colpo critico sicuro e non può essere schivato.	PERFECT_INPUT	EF08.webp
9	EF09	Random Character	La carta in gioco viene sostituita con una carta casuale ancora nel mazzo.	RANDOM_CHARACTER	EF09.webp
10	EF10	Match Up	I giocatori si scambiano le carte ancora da pescare.	MATCH_UP	EF10.webp
11	EF11	Rematch	Quando la carta viene sconfitta torna in campo con il 50% della difesa, senza far perdere punti vita al giocatore. Una volta sola.	REMATCH	EF11.webp
12	EF12	Combo Breaker	Annulla gli effetti attivi sulla carta avversaria in gioco.	COMBO_BREAKER	EF12.webp
13	EF13	Punish	Quando la carta subisce un attacco restituisce all'attaccante il 30% del danno ricevuto.	PUNISH	EF13.webp
14	EF14	Super Meter	Ogni round in cui la carta resta in gioco il suo attacco aumenta del 15%, fino al 75%. Si azzera quando la carta esce.	SUPER_METER	EF14.webp
15	EF15	Continue?	Quando la carta viene sconfitta, con il 25% di probabilità torna nel mazzo invece di uscire. Una volta sola.	CONTINUE	EF15.webp
\.


--
-- Data for Name: faction; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.faction (id, name) FROM stdin;
1	Euroatlantica
2	Eurasiatica
3	Africana
4	Panamericana
5	Indo-Pacifica
\.


--
-- Data for Name: fighter_class; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.fighter_class (id, name) FROM stdin;
1	Combattenti
2	Assassini
3	Specialisti
4	Colossi
5	Sentinelle
\.


--
-- Data for Name: flyway_schema_history; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) FROM stdin;
1	1	reference tables	SQL	V1__reference_tables.sql	-402451243	fighters	2026-12-04 17:27:42.819781	11	t
2	2	user and card	SQL	V2__user_and_card.sql	-553349937	fighters	2026-12-04 17:27:42.855563	9	t
3	3	collection and deck	SQL	V3__collection_and_deck.sql	1130988415	fighters	2026-12-04 17:27:42.880382	8	t
4	4	match and trade	SQL	V4__match_and_trade.sql	463446205	fighters	2026-12-04 17:27:42.900558	12	t
5	5	keep matches when a deck is deleted	SQL	V5__keep_matches_when_a_deck_is_deleted.sql	1037999658	fighters	2026-12-04 17:27:42.924354	7	t
6	6	card admin flags	SQL	V6__card_admin_flags.sql	1861161005	fighters	2026-12-04 17:27:42.943485	2	t
7	7	credit ledger	SQL	V7__credit_ledger.sql	-1398654405	fighters	2026-12-04 17:27:42.954991	5	t
8	8	packs	SQL	V8__packs.sql	-1740277726	fighters	2026-12-04 17:27:42.970895	7	t
9	9	seed packs	SQL	V9__seed_packs.sql	2057208892	fighters	2026-12-04 17:27:42.988443	4	t
10	10	daily claim	SQL	V10__daily_claim.sql	1790255431	fighters	2026-12-04 17:27:43.002799	4	t
11	11	match mode	SQL	V11__match_mode.sql	383813427	fighters	2026-12-04 17:27:43.015983	2	t
12	12	subcards	SQL	V12__subcards.sql	1028561044	fighters	2026-12-04 17:27:43.027253	3	t
13	13	deck card subcards	SQL	V13__deck_card_subcards.sql	1394801295	fighters	2026-12-04 17:27:43.040758	3	t
14	14	friendship	SQL	V14__friendship.sql	153439784	fighters	2026-12-04 17:27:43.054084	4	t
15	15	effect cards	SQL	V15__effect_cards.sql	-1580614548	fighters	2026-12-04 17:27:43.067583	8	t
16	16	reset players	SQL	V16__reset_players.sql	-1426144582	fighters	2026-12-04 17:27:43.087	15	t
\.


--
-- Data for Name: friendship; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.friendship (id, requester_id, addressee_id, status, created_at, accepted_at) FROM stdin;
1	1	2	PENDING	2026-12-04 16:27:52.462065+00	\N
\.


--
-- Data for Name: match; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.match (id, challenger_id, opponent_id, challenger_deck_id, opponent_deck_id, status, winner_id, seed, log, created_at, finished_at, challenger_deck_snapshot, opponent_deck_snapshot, mode, challenger_effect_snapshot, opponent_effect_snapshot) FROM stdin;
1	1	2	1	2	FINISHED	2	4451644564107105687	{"mode": "BASE", "seed": 4451644564107105687, "turns": [{"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Aram Vardanyan ha il vantaggio di fazione: l'ATK sale da 255 a 268.\\nDawit Bekele infligge 252 danni a Aram Vardanyan. Aram Vardanyan scende a 571 DEF.\\nAram Vardanyan infligge 268 danni a Dawit Bekele. Dawit Bekele scende a 564 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF16", "cardName": "Dawit Bekele", "criticalHit": false, "damageDealt": 252, "struckFirst": false, "deckPosition": 0, "defenseAfter": 564, "activeEffects": [], "defenseBefore": 832, "printedAttack": 252, "effectiveAttack": 252, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU13", "cardName": "Aram Vardanyan", "criticalHit": false, "damageDealt": 268, "struckFirst": false, "deckPosition": 0, "defenseAfter": 571, "activeEffects": [], "defenseBefore": 823, "printedAttack": 255, "effectiveAttack": 268, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 1, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 1500, "healthTwoAfter": 1500, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Aram Vardanyan ha il vantaggio di fazione: l'ATK sale da 255 a 268.\\nDawit Bekele infligge 252 danni a Aram Vardanyan. Aram Vardanyan scende a 319 DEF.\\nAram Vardanyan infligge 268 danni a Dawit Bekele. Dawit Bekele scende a 296 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF16", "cardName": "Dawit Bekele", "criticalHit": false, "damageDealt": 252, "struckFirst": false, "deckPosition": 0, "defenseAfter": 296, "activeEffects": [], "defenseBefore": 564, "printedAttack": 252, "effectiveAttack": 252, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU13", "cardName": "Aram Vardanyan", "criticalHit": false, "damageDealt": 268, "struckFirst": false, "deckPosition": 0, "defenseAfter": 319, "activeEffects": [], "defenseBefore": 571, "printedAttack": 255, "effectiveAttack": 268, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 1, "roundNumber": 2, "healthDamage": 0, "healthOneAfter": 1500, "healthTwoAfter": 1500, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Aram Vardanyan ha il vantaggio di fazione: l'ATK sale da 255 a 268.\\nDawit Bekele infligge 252 danni a Aram Vardanyan. Aram Vardanyan scende a 67 DEF.\\nAram Vardanyan infligge 268 danni a Dawit Bekele. Dawit Bekele scende a 28 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF16", "cardName": "Dawit Bekele", "criticalHit": false, "damageDealt": 252, "struckFirst": false, "deckPosition": 0, "defenseAfter": 28, "activeEffects": [], "defenseBefore": 296, "printedAttack": 252, "effectiveAttack": 252, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU13", "cardName": "Aram Vardanyan", "criticalHit": false, "damageDealt": 268, "struckFirst": false, "deckPosition": 0, "defenseAfter": 67, "activeEffects": [], "defenseBefore": 319, "printedAttack": 255, "effectiveAttack": 268, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 1, "roundNumber": 3, "healthDamage": 0, "healthOneAfter": 1500, "healthTwoAfter": 1500, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "DOUBLE_KNOCKOUT", "narration": "Aram Vardanyan ha il vantaggio di fazione: l'ATK sale da 255 a 268.\\nDawit Bekele infligge 67 danni a Aram Vardanyan. Aram Vardanyan scende a 0 DEF.\\nAram Vardanyan infligge 28 danni a Dawit Bekele. Dawit Bekele scende a 0 DEF.\\nDoppio KO: nessun danno ai punti vita.\\nIl giocatore 1 schiera Nadir Belkacem.\\nIl giocatore 2 schiera Iryna Koval.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF16", "cardName": "Dawit Bekele", "criticalHit": false, "damageDealt": 67, "struckFirst": false, "deckPosition": 0, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 28, "printedAttack": 252, "effectiveAttack": 252, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU13", "cardName": "Aram Vardanyan", "criticalHit": false, "damageDealt": 28, "struckFirst": false, "deckPosition": 0, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 67, "printedAttack": 255, "effectiveAttack": 268, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 1, "roundNumber": 4, "healthDamage": 0, "healthOneAfter": 1500, "healthTwoAfter": 1500, "replacementOne": {"code": "AF07", "name": "Nadir Belkacem", "deckPosition": 1}, "replacementTwo": {"code": "EU09", "name": "Iryna Koval", "deckPosition": 1}}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Iryna Koval ha il vantaggio di fazione: l'ATK sale da 206 a 216.\\nNadir Belkacem infligge 250 danni a Iryna Koval. Iryna Koval scende a 376 DEF.\\nIryna Koval infligge 216 danni a Nadir Belkacem. Nadir Belkacem scende a 184 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF07", "cardName": "Nadir Belkacem", "criticalHit": false, "damageDealt": 250, "struckFirst": false, "deckPosition": 1, "defenseAfter": 184, "activeEffects": [], "defenseBefore": 400, "printedAttack": 250, "effectiveAttack": 250, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU09", "cardName": "Iryna Koval", "criticalHit": false, "damageDealt": 216, "struckFirst": false, "deckPosition": 1, "defenseAfter": 376, "activeEffects": [], "defenseBefore": 626, "printedAttack": 206, "effectiveAttack": 216, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 2, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 1500, "healthTwoAfter": 1500, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Iryna Koval ha il vantaggio di fazione: l'ATK sale da 206 a 216.\\nNadir Belkacem infligge 250 danni a Iryna Koval. Iryna Koval scende a 126 DEF.\\nIryna Koval infligge 184 danni a Nadir Belkacem. Nadir Belkacem scende a 0 DEF.\\nNadir Belkacem è KO.\\nIl giocatore 1 perde 32 punti vita e scende a 1468.\\nIl giocatore 1 schiera Nia Kamau.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF07", "cardName": "Nadir Belkacem", "criticalHit": false, "damageDealt": 250, "struckFirst": false, "deckPosition": 1, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 184, "printedAttack": 250, "effectiveAttack": 250, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU09", "cardName": "Iryna Koval", "criticalHit": false, "damageDealt": 184, "struckFirst": false, "deckPosition": 1, "defenseAfter": 126, "activeEffects": [], "defenseBefore": 376, "printedAttack": 206, "effectiveAttack": 216, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 2, "roundNumber": 2, "healthDamage": 32, "healthOneAfter": 1468, "healthTwoAfter": 1500, "replacementOne": {"code": "AF12", "name": "Nia Kamau", "deckPosition": 2}, "replacementTwo": null}, {"effects": [], "outcome": "SECOND_KNOCKED_OUT", "narration": "Iryna Koval ha il vantaggio di fazione: l'ATK sale da 206 a 216.\\nNia Kamau infligge 126 danni a Iryna Koval. Iryna Koval scende a 0 DEF.\\nIryna Koval infligge 216 danni a Nia Kamau. Nia Kamau scende a 404 DEF.\\nIryna Koval è KO.\\nIl giocatore 2 perde 194 punti vita e scende a 1306.\\nIl giocatore 2 schiera Radu Ionescu.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF12", "cardName": "Nia Kamau", "criticalHit": false, "damageDealt": 126, "struckFirst": false, "deckPosition": 2, "defenseAfter": 404, "activeEffects": [], "defenseBefore": 620, "printedAttack": 320, "effectiveAttack": 320, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU09", "cardName": "Iryna Koval", "criticalHit": false, "damageDealt": 216, "struckFirst": false, "deckPosition": 1, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 126, "printedAttack": 206, "effectiveAttack": 216, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 3, "roundNumber": 1, "healthDamage": 194, "healthOneAfter": 1468, "healthTwoAfter": 1306, "replacementOne": null, "replacementTwo": {"code": "EU16", "name": "Radu Ionescu", "deckPosition": 2}}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Radu Ionescu ha il vantaggio di fazione: l'ATK sale da 250 a 263.\\nNia Kamau infligge 320 danni a Radu Ionescu. Radu Ionescu scende a 520 DEF.\\nRadu Ionescu infligge 263 danni a Nia Kamau. Nia Kamau scende a 141 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF12", "cardName": "Nia Kamau", "criticalHit": false, "damageDealt": 320, "struckFirst": false, "deckPosition": 2, "defenseAfter": 141, "activeEffects": [], "defenseBefore": 404, "printedAttack": 320, "effectiveAttack": 320, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU16", "cardName": "Radu Ionescu", "criticalHit": false, "damageDealt": 263, "struckFirst": false, "deckPosition": 2, "defenseAfter": 520, "activeEffects": [], "defenseBefore": 840, "printedAttack": 250, "effectiveAttack": 263, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 4, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 1468, "healthTwoAfter": 1306, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Radu Ionescu ha il vantaggio di fazione: l'ATK sale da 250 a 263.\\nNia Kamau infligge 320 danni a Radu Ionescu. Radu Ionescu scende a 200 DEF.\\nRadu Ionescu infligge 141 danni a Nia Kamau. Nia Kamau scende a 0 DEF.\\nNia Kamau è KO.\\nIl giocatore 1 perde 122 punti vita e scende a 1346.\\nIl giocatore 1 schiera Ines Mansour.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF12", "cardName": "Nia Kamau", "criticalHit": false, "damageDealt": 320, "struckFirst": false, "deckPosition": 2, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 141, "printedAttack": 320, "effectiveAttack": 320, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU16", "cardName": "Radu Ionescu", "criticalHit": false, "damageDealt": 141, "struckFirst": false, "deckPosition": 2, "defenseAfter": 200, "activeEffects": [], "defenseBefore": 520, "printedAttack": 250, "effectiveAttack": 263, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 4, "roundNumber": 2, "healthDamage": 122, "healthOneAfter": 1346, "healthTwoAfter": 1306, "replacementOne": {"code": "AF04", "name": "Ines Mansour", "deckPosition": 3}, "replacementTwo": null}, {"effects": [], "outcome": "SECOND_KNOCKED_OUT", "narration": "Radu Ionescu ha il vantaggio di fazione: l'ATK sale da 250 a 263.\\nInes Mansour infligge 200 danni a Radu Ionescu. Radu Ionescu scende a 0 DEF.\\nRadu Ionescu infligge 263 danni a Ines Mansour. Ines Mansour scende a 357 DEF.\\nRadu Ionescu è KO.\\nIl giocatore 2 perde 50 punti vita e scende a 1256.\\nIl giocatore 2 schiera Nurlan Saparov.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF04", "cardName": "Ines Mansour", "criticalHit": false, "damageDealt": 200, "struckFirst": false, "deckPosition": 3, "defenseAfter": 357, "activeEffects": [], "defenseBefore": 620, "printedAttack": 250, "effectiveAttack": 250, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU16", "cardName": "Radu Ionescu", "criticalHit": false, "damageDealt": 263, "struckFirst": false, "deckPosition": 2, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 200, "printedAttack": 250, "effectiveAttack": 263, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 5, "roundNumber": 1, "healthDamage": 50, "healthOneAfter": 1346, "healthTwoAfter": 1256, "replacementOne": null, "replacementTwo": {"code": "EU11", "name": "Nurlan Saparov", "deckPosition": 3}}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Nurlan Saparov ha il vantaggio di fazione: l'ATK sale da 320 a 336.\\nInes Mansour infligge 250 danni a Nurlan Saparov. Nurlan Saparov scende a 370 DEF.\\nNurlan Saparov infligge 336 danni a Ines Mansour. Ines Mansour scende a 21 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF04", "cardName": "Ines Mansour", "criticalHit": false, "damageDealt": 250, "struckFirst": false, "deckPosition": 3, "defenseAfter": 21, "activeEffects": [], "defenseBefore": 357, "printedAttack": 250, "effectiveAttack": 250, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU11", "cardName": "Nurlan Saparov", "criticalHit": false, "damageDealt": 336, "struckFirst": false, "deckPosition": 3, "defenseAfter": 370, "activeEffects": [], "defenseBefore": 620, "printedAttack": 320, "effectiveAttack": 336, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 6, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 1346, "healthTwoAfter": 1256, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Nurlan Saparov ha il vantaggio di fazione: l'ATK sale da 320 a 336.\\nInes Mansour infligge 250 danni a Nurlan Saparov. Nurlan Saparov scende a 120 DEF.\\nNurlan Saparov infligge 21 danni a Ines Mansour. Ines Mansour scende a 0 DEF.\\nInes Mansour è KO.\\nIl giocatore 1 perde 315 punti vita e scende a 1031.\\nIl giocatore 1 schiera Malia Kanku.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF04", "cardName": "Ines Mansour", "criticalHit": false, "damageDealt": 250, "struckFirst": false, "deckPosition": 3, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 21, "printedAttack": 250, "effectiveAttack": 250, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU11", "cardName": "Nurlan Saparov", "criticalHit": false, "damageDealt": 21, "struckFirst": false, "deckPosition": 3, "defenseAfter": 120, "activeEffects": [], "defenseBefore": 370, "printedAttack": 320, "effectiveAttack": 336, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 6, "roundNumber": 2, "healthDamage": 315, "healthOneAfter": 1031, "healthTwoAfter": 1256, "replacementOne": {"code": "AF13", "name": "Malia Kanku", "deckPosition": 4}, "replacementTwo": null}, {"effects": [], "outcome": "SECOND_KNOCKED_OUT", "narration": "Nurlan Saparov ha il vantaggio di fazione: l'ATK sale da 320 a 336.\\nMalia Kanku infligge 120 danni a Nurlan Saparov. Nurlan Saparov scende a 0 DEF.\\nNurlan Saparov infligge 336 danni a Malia Kanku. Malia Kanku scende a 284 DEF.\\nNurlan Saparov è KO.\\nIl giocatore 2 perde 200 punti vita e scende a 1056.\\nIl giocatore 2 schiera Baran Aksoy.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF13", "cardName": "Malia Kanku", "criticalHit": false, "damageDealt": 120, "struckFirst": false, "deckPosition": 4, "defenseAfter": 284, "activeEffects": [], "defenseBefore": 620, "printedAttack": 320, "effectiveAttack": 320, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU11", "cardName": "Nurlan Saparov", "criticalHit": false, "damageDealt": 336, "struckFirst": false, "deckPosition": 3, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 120, "printedAttack": 320, "effectiveAttack": 336, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 7, "roundNumber": 1, "healthDamage": 200, "healthOneAfter": 1031, "healthTwoAfter": 1056, "replacementOne": null, "replacementTwo": {"code": "EU12", "name": "Baran Aksoy", "deckPosition": 4}}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Baran Aksoy ha il vantaggio di fazione: l'ATK sale da 320 a 336.\\nMalia Kanku infligge 320 danni a Baran Aksoy. Baran Aksoy scende a 300 DEF.\\nBaran Aksoy infligge 284 danni a Malia Kanku. Malia Kanku scende a 0 DEF.\\nMalia Kanku è KO.\\nIl giocatore 1 perde 52 punti vita e scende a 979.\\nIl giocatore 1 schiera Malick Diop.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF13", "cardName": "Malia Kanku", "criticalHit": false, "damageDealt": 320, "struckFirst": false, "deckPosition": 4, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 284, "printedAttack": 320, "effectiveAttack": 320, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU12", "cardName": "Baran Aksoy", "criticalHit": false, "damageDealt": 284, "struckFirst": false, "deckPosition": 4, "defenseAfter": 300, "activeEffects": [], "defenseBefore": 620, "printedAttack": 320, "effectiveAttack": 336, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 8, "roundNumber": 1, "healthDamage": 52, "healthOneAfter": 979, "healthTwoAfter": 1056, "replacementOne": {"code": "AF14", "name": "Malick Diop", "deckPosition": 5}, "replacementTwo": null}, {"effects": [], "outcome": "SECOND_KNOCKED_OUT", "narration": "Baran Aksoy ha il vantaggio di fazione: l'ATK sale da 320 a 336.\\nMalick Diop infligge 300 danni a Baran Aksoy. Baran Aksoy scende a 0 DEF.\\nBaran Aksoy infligge 336 danni a Malick Diop. Malick Diop scende a 290 DEF.\\nBaran Aksoy è KO.\\nIl giocatore 2 perde 17 punti vita e scende a 1039.\\nIl giocatore 2 schiera Samir Haddad.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF14", "cardName": "Malick Diop", "criticalHit": false, "damageDealt": 300, "struckFirst": false, "deckPosition": 5, "defenseAfter": 290, "activeEffects": [], "defenseBefore": 626, "printedAttack": 317, "effectiveAttack": 317, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU12", "cardName": "Baran Aksoy", "criticalHit": false, "damageDealt": 336, "struckFirst": false, "deckPosition": 4, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 300, "printedAttack": 320, "effectiveAttack": 336, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 9, "roundNumber": 1, "healthDamage": 17, "healthOneAfter": 979, "healthTwoAfter": 1039, "replacementOne": null, "replacementTwo": {"code": "EU04", "name": "Samir Haddad", "deckPosition": 5}}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Samir Haddad ha il vantaggio di fazione: l'ATK sale da 260 a 273.\\nMalick Diop infligge 317 danni a Samir Haddad. Samir Haddad scende a 99 DEF.\\nSamir Haddad infligge 273 danni a Malick Diop. Malick Diop scende a 17 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF14", "cardName": "Malick Diop", "criticalHit": false, "damageDealt": 317, "struckFirst": false, "deckPosition": 5, "defenseAfter": 17, "activeEffects": [], "defenseBefore": 290, "printedAttack": 317, "effectiveAttack": 317, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU04", "cardName": "Samir Haddad", "criticalHit": false, "damageDealt": 273, "struckFirst": false, "deckPosition": 5, "defenseAfter": 99, "activeEffects": [], "defenseBefore": 416, "printedAttack": 260, "effectiveAttack": 273, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 10, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 979, "healthTwoAfter": 1039, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "DOUBLE_KNOCKOUT", "narration": "Samir Haddad ha il vantaggio di fazione: l'ATK sale da 260 a 273.\\nMalick Diop infligge 99 danni a Samir Haddad. Samir Haddad scende a 0 DEF.\\nSamir Haddad infligge 17 danni a Malick Diop. Malick Diop scende a 0 DEF.\\nDoppio KO: nessun danno ai punti vita.\\nIl giocatore 1 schiera Kito Manuel.\\nIl giocatore 2 schiera Arman Farhadi.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF14", "cardName": "Malick Diop", "criticalHit": false, "damageDealt": 99, "struckFirst": false, "deckPosition": 5, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 17, "printedAttack": 317, "effectiveAttack": 317, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU04", "cardName": "Samir Haddad", "criticalHit": false, "damageDealt": 17, "struckFirst": false, "deckPosition": 5, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 99, "printedAttack": 260, "effectiveAttack": 273, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 10, "roundNumber": 2, "healthDamage": 0, "healthOneAfter": 979, "healthTwoAfter": 1039, "replacementOne": {"code": "AF03", "name": "Kito Manuel", "deckPosition": 6}, "replacementTwo": {"code": "EU02", "name": "Arman Farhadi", "deckPosition": 6}}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Arman Farhadi ha il vantaggio di fazione: l'ATK sale da 263 a 276.\\nKito Manuel infligge 250 danni a Arman Farhadi. Arman Farhadi scende a 388 DEF.\\nArman Farhadi infligge 276 danni a Kito Manuel. Kito Manuel scende a 344 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF03", "cardName": "Kito Manuel", "criticalHit": false, "damageDealt": 250, "struckFirst": false, "deckPosition": 6, "defenseAfter": 344, "activeEffects": [], "defenseBefore": 620, "printedAttack": 250, "effectiveAttack": 250, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU02", "cardName": "Arman Farhadi", "criticalHit": false, "damageDealt": 276, "struckFirst": false, "deckPosition": 6, "defenseAfter": 388, "activeEffects": [], "defenseBefore": 638, "printedAttack": 263, "effectiveAttack": 276, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 11, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 979, "healthTwoAfter": 1039, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Arman Farhadi ha il vantaggio di fazione: l'ATK sale da 263 a 276.\\nKito Manuel infligge 250 danni a Arman Farhadi. Arman Farhadi scende a 138 DEF.\\nArman Farhadi infligge 276 danni a Kito Manuel. Kito Manuel scende a 68 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF03", "cardName": "Kito Manuel", "criticalHit": false, "damageDealt": 250, "struckFirst": false, "deckPosition": 6, "defenseAfter": 68, "activeEffects": [], "defenseBefore": 344, "printedAttack": 250, "effectiveAttack": 250, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU02", "cardName": "Arman Farhadi", "criticalHit": false, "damageDealt": 276, "struckFirst": false, "deckPosition": 6, "defenseAfter": 138, "activeEffects": [], "defenseBefore": 388, "printedAttack": 263, "effectiveAttack": 276, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 11, "roundNumber": 2, "healthDamage": 0, "healthOneAfter": 979, "healthTwoAfter": 1039, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "DOUBLE_KNOCKOUT", "narration": "Arman Farhadi ha il vantaggio di fazione: l'ATK sale da 263 a 276.\\nKito Manuel infligge 138 danni a Arman Farhadi. Arman Farhadi scende a 0 DEF.\\nArman Farhadi infligge 68 danni a Kito Manuel. Kito Manuel scende a 0 DEF.\\nDoppio KO: nessun danno ai punti vita.\\nIl giocatore 1 schiera Neema Mushi.\\nIl giocatore 2 schiera Oksana Hrytsenko.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF03", "cardName": "Kito Manuel", "criticalHit": false, "damageDealt": 138, "struckFirst": false, "deckPosition": 6, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 68, "printedAttack": 250, "effectiveAttack": 250, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU02", "cardName": "Arman Farhadi", "criticalHit": false, "damageDealt": 68, "struckFirst": false, "deckPosition": 6, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 138, "printedAttack": 263, "effectiveAttack": 276, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 11, "roundNumber": 3, "healthDamage": 0, "healthOneAfter": 979, "healthTwoAfter": 1039, "replacementOne": {"code": "AF15", "name": "Neema Mushi", "deckPosition": 7}, "replacementTwo": {"code": "EU14", "name": "Oksana Hrytsenko", "deckPosition": 7}}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Oksana Hrytsenko ha il vantaggio di fazione: l'ATK sale da 252 a 265.\\nNeema Mushi infligge 250 danni a Oksana Hrytsenko. Oksana Hrytsenko scende a 582 DEF.\\nOksana Hrytsenko infligge 265 danni a Neema Mushi. Neema Mushi scende a 575 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF15", "cardName": "Neema Mushi", "criticalHit": false, "damageDealt": 250, "struckFirst": false, "deckPosition": 7, "defenseAfter": 575, "activeEffects": [], "defenseBefore": 840, "printedAttack": 250, "effectiveAttack": 250, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU14", "cardName": "Oksana Hrytsenko", "criticalHit": false, "damageDealt": 265, "struckFirst": false, "deckPosition": 7, "defenseAfter": 582, "activeEffects": [], "defenseBefore": 832, "printedAttack": 252, "effectiveAttack": 265, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 12, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 979, "healthTwoAfter": 1039, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Oksana Hrytsenko ha il vantaggio di fazione: l'ATK sale da 252 a 265.\\nNeema Mushi infligge 250 danni a Oksana Hrytsenko. Oksana Hrytsenko scende a 332 DEF.\\nOksana Hrytsenko infligge 265 danni a Neema Mushi. Neema Mushi scende a 310 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF15", "cardName": "Neema Mushi", "criticalHit": false, "damageDealt": 250, "struckFirst": false, "deckPosition": 7, "defenseAfter": 310, "activeEffects": [], "defenseBefore": 575, "printedAttack": 250, "effectiveAttack": 250, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU14", "cardName": "Oksana Hrytsenko", "criticalHit": false, "damageDealt": 265, "struckFirst": false, "deckPosition": 7, "defenseAfter": 332, "activeEffects": [], "defenseBefore": 582, "printedAttack": 252, "effectiveAttack": 265, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 12, "roundNumber": 2, "healthDamage": 0, "healthOneAfter": 979, "healthTwoAfter": 1039, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Oksana Hrytsenko ha il vantaggio di fazione: l'ATK sale da 252 a 265.\\nNeema Mushi infligge 250 danni a Oksana Hrytsenko. Oksana Hrytsenko scende a 82 DEF.\\nOksana Hrytsenko infligge 265 danni a Neema Mushi. Neema Mushi scende a 45 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF15", "cardName": "Neema Mushi", "criticalHit": false, "damageDealt": 250, "struckFirst": false, "deckPosition": 7, "defenseAfter": 45, "activeEffects": [], "defenseBefore": 310, "printedAttack": 250, "effectiveAttack": 250, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU14", "cardName": "Oksana Hrytsenko", "criticalHit": false, "damageDealt": 265, "struckFirst": false, "deckPosition": 7, "defenseAfter": 82, "activeEffects": [], "defenseBefore": 332, "printedAttack": 252, "effectiveAttack": 265, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 12, "roundNumber": 3, "healthDamage": 0, "healthOneAfter": 979, "healthTwoAfter": 1039, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "DOUBLE_KNOCKOUT", "narration": "Oksana Hrytsenko ha il vantaggio di fazione: l'ATK sale da 252 a 265.\\nNeema Mushi infligge 82 danni a Oksana Hrytsenko. Oksana Hrytsenko scende a 0 DEF.\\nOksana Hrytsenko infligge 45 danni a Neema Mushi. Neema Mushi scende a 0 DEF.\\nDoppio KO: nessun danno ai punti vita.\\nIl giocatore 1 schiera Aya Koné.\\nIl giocatore 2 schiera Aizada Bekova.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF15", "cardName": "Neema Mushi", "criticalHit": false, "damageDealt": 82, "struckFirst": false, "deckPosition": 7, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 45, "printedAttack": 250, "effectiveAttack": 250, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU14", "cardName": "Oksana Hrytsenko", "criticalHit": false, "damageDealt": 45, "struckFirst": false, "deckPosition": 7, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 82, "printedAttack": 252, "effectiveAttack": 265, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 12, "roundNumber": 4, "healthDamage": 0, "healthOneAfter": 979, "healthTwoAfter": 1039, "replacementOne": {"code": "AF06", "name": "Aya Koné", "deckPosition": 8}, "replacementTwo": {"code": "EU15", "name": "Aizada Bekova", "deckPosition": 8}}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Aizada Bekova ha il vantaggio di fazione: l'ATK sale da 252 a 265.\\nAya Koné infligge 263 danni a Aizada Bekova. Aizada Bekova scende a 569 DEF.\\nAizada Bekova infligge 265 danni a Aya Koné. Aya Koné scende a 147 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF06", "cardName": "Aya Koné", "criticalHit": false, "damageDealt": 263, "struckFirst": false, "deckPosition": 8, "defenseAfter": 147, "activeEffects": [], "defenseBefore": 412, "printedAttack": 263, "effectiveAttack": 263, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU15", "cardName": "Aizada Bekova", "criticalHit": false, "damageDealt": 265, "struckFirst": false, "deckPosition": 8, "defenseAfter": 569, "activeEffects": [], "defenseBefore": 832, "printedAttack": 252, "effectiveAttack": 265, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 13, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 979, "healthTwoAfter": 1039, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Aizada Bekova ha il vantaggio di fazione: l'ATK sale da 252 a 265.\\nAya Koné infligge 263 danni a Aizada Bekova. Aizada Bekova scende a 306 DEF.\\nAizada Bekova infligge 147 danni a Aya Koné. Aya Koné scende a 0 DEF.\\nAya Koné è KO.\\nIl giocatore 1 perde 118 punti vita e scende a 861.\\nIl giocatore 1 schiera Tiana Rabe.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF06", "cardName": "Aya Koné", "criticalHit": false, "damageDealt": 263, "struckFirst": false, "deckPosition": 8, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 147, "printedAttack": 263, "effectiveAttack": 263, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU15", "cardName": "Aizada Bekova", "criticalHit": false, "damageDealt": 147, "struckFirst": false, "deckPosition": 8, "defenseAfter": 306, "activeEffects": [], "defenseBefore": 569, "printedAttack": 252, "effectiveAttack": 265, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 13, "roundNumber": 2, "healthDamage": 118, "healthOneAfter": 861, "healthTwoAfter": 1039, "replacementOne": {"code": "AF02", "name": "Tiana Rabe", "deckPosition": 9}, "replacementTwo": null}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Aizada Bekova ha il vantaggio di fazione: l'ATK sale da 252 a 265.\\nTiana Rabe infligge 263 danni a Aizada Bekova. Aizada Bekova scende a 43 DEF.\\nAizada Bekova infligge 265 danni a Tiana Rabe. Tiana Rabe scende a 373 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF02", "cardName": "Tiana Rabe", "criticalHit": false, "damageDealt": 263, "struckFirst": false, "deckPosition": 9, "defenseAfter": 373, "activeEffects": [], "defenseBefore": 638, "printedAttack": 263, "effectiveAttack": 263, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU15", "cardName": "Aizada Bekova", "criticalHit": false, "damageDealt": 265, "struckFirst": false, "deckPosition": 8, "defenseAfter": 43, "activeEffects": [], "defenseBefore": 306, "printedAttack": 252, "effectiveAttack": 265, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 14, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 861, "healthTwoAfter": 1039, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "SECOND_KNOCKED_OUT", "narration": "Aizada Bekova ha il vantaggio di fazione: l'ATK sale da 252 a 265.\\nTiana Rabe infligge 43 danni a Aizada Bekova. Aizada Bekova scende a 0 DEF.\\nAizada Bekova infligge 265 danni a Tiana Rabe. Tiana Rabe scende a 108 DEF.\\nAizada Bekova è KO.\\nIl giocatore 2 perde 220 punti vita e scende a 819.\\nIl giocatore 2 schiera Leyla Mammadova.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF02", "cardName": "Tiana Rabe", "criticalHit": false, "damageDealt": 43, "struckFirst": false, "deckPosition": 9, "defenseAfter": 108, "activeEffects": [], "defenseBefore": 373, "printedAttack": 263, "effectiveAttack": 263, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU15", "cardName": "Aizada Bekova", "criticalHit": false, "damageDealt": 265, "struckFirst": false, "deckPosition": 8, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 43, "printedAttack": 252, "effectiveAttack": 265, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 14, "roundNumber": 2, "healthDamage": 220, "healthOneAfter": 861, "healthTwoAfter": 819, "replacementOne": null, "replacementTwo": {"code": "EU08", "name": "Leyla Mammadova", "deckPosition": 9}}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Leyla Mammadova ha il vantaggio di fazione: l'ATK sale da 208 a 218.\\nTiana Rabe infligge 263 danni a Leyla Mammadova. Leyla Mammadova scende a 357 DEF.\\nLeyla Mammadova infligge 108 danni a Tiana Rabe. Tiana Rabe scende a 0 DEF.\\nTiana Rabe è KO.\\nIl giocatore 1 perde 110 punti vita e scende a 751.", "fighterOne": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF02", "cardName": "Tiana Rabe", "criticalHit": false, "damageDealt": 263, "struckFirst": false, "deckPosition": 9, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 108, "printedAttack": 263, "effectiveAttack": 263, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU08", "cardName": "Leyla Mammadova", "criticalHit": false, "damageDealt": 108, "struckFirst": false, "deckPosition": 9, "defenseAfter": 357, "activeEffects": [], "defenseBefore": 620, "printedAttack": 208, "effectiveAttack": 218, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "turnNumber": 15, "roundNumber": 1, "healthDamage": 110, "healthOneAfter": 751, "healthTwoAfter": 819, "replacementOne": null, "replacementTwo": null}], "summary": {"cards": [{"player": "ONE", "cardCode": "AF16", "knockouts": 1, "damageDealt": 823, "damageTaken": 832, "deckPosition": 0, "roundsPlayed": 4, "enteredOnTurn": 1}, {"player": "ONE", "cardCode": "AF07", "knockouts": 0, "damageDealt": 500, "damageTaken": 400, "deckPosition": 1, "roundsPlayed": 2, "enteredOnTurn": 2}, {"player": "ONE", "cardCode": "AF12", "knockouts": 1, "damageDealt": 766, "damageTaken": 620, "deckPosition": 2, "roundsPlayed": 3, "enteredOnTurn": 3}, {"player": "ONE", "cardCode": "AF04", "knockouts": 1, "damageDealt": 700, "damageTaken": 620, "deckPosition": 3, "roundsPlayed": 3, "enteredOnTurn": 5}, {"player": "ONE", "cardCode": "AF13", "knockouts": 1, "damageDealt": 440, "damageTaken": 620, "deckPosition": 4, "roundsPlayed": 2, "enteredOnTurn": 7}, {"player": "ONE", "cardCode": "AF14", "knockouts": 2, "damageDealt": 716, "damageTaken": 626, "deckPosition": 5, "roundsPlayed": 3, "enteredOnTurn": 9}, {"player": "ONE", "cardCode": "AF03", "knockouts": 1, "damageDealt": 638, "damageTaken": 620, "deckPosition": 6, "roundsPlayed": 3, "enteredOnTurn": 11}, {"player": "ONE", "cardCode": "AF15", "knockouts": 1, "damageDealt": 832, "damageTaken": 840, "deckPosition": 7, "roundsPlayed": 4, "enteredOnTurn": 12}, {"player": "ONE", "cardCode": "AF06", "knockouts": 0, "damageDealt": 526, "damageTaken": 412, "deckPosition": 8, "roundsPlayed": 2, "enteredOnTurn": 13}, {"player": "ONE", "cardCode": "AF02", "knockouts": 1, "damageDealt": 569, "damageTaken": 638, "deckPosition": 9, "roundsPlayed": 3, "enteredOnTurn": 14}, {"player": "TWO", "cardCode": "EU13", "knockouts": 1, "damageDealt": 832, "damageTaken": 823, "deckPosition": 0, "roundsPlayed": 4, "enteredOnTurn": 1}, {"player": "TWO", "cardCode": "EU09", "knockouts": 1, "damageDealt": 616, "damageTaken": 626, "deckPosition": 1, "roundsPlayed": 3, "enteredOnTurn": 2}, {"player": "TWO", "cardCode": "EU16", "knockouts": 1, "damageDealt": 667, "damageTaken": 840, "deckPosition": 2, "roundsPlayed": 3, "enteredOnTurn": 4}, {"player": "TWO", "cardCode": "EU11", "knockouts": 1, "damageDealt": 693, "damageTaken": 620, "deckPosition": 3, "roundsPlayed": 3, "enteredOnTurn": 6}, {"player": "TWO", "cardCode": "EU12", "knockouts": 1, "damageDealt": 620, "damageTaken": 620, "deckPosition": 4, "roundsPlayed": 2, "enteredOnTurn": 8}, {"player": "TWO", "cardCode": "EU04", "knockouts": 1, "damageDealt": 290, "damageTaken": 416, "deckPosition": 5, "roundsPlayed": 2, "enteredOnTurn": 10}, {"player": "TWO", "cardCode": "EU02", "knockouts": 1, "damageDealt": 620, "damageTaken": 638, "deckPosition": 6, "roundsPlayed": 3, "enteredOnTurn": 11}, {"player": "TWO", "cardCode": "EU14", "knockouts": 1, "damageDealt": 840, "damageTaken": 832, "deckPosition": 7, "roundsPlayed": 4, "enteredOnTurn": 12}, {"player": "TWO", "cardCode": "EU15", "knockouts": 1, "damageDealt": 942, "damageTaken": 832, "deckPosition": 8, "roundsPlayed": 4, "enteredOnTurn": 13}, {"player": "TWO", "cardCode": "EU08", "knockouts": 1, "damageDealt": 108, "damageTaken": 263, "deckPosition": 9, "roundsPlayed": 1, "enteredOnTurn": 15}], "outcome": "PLAYER_TWO_WINS", "endReason": "DECK_EXHAUSTED", "totalTurns": 15}, "deckOneOrder": ["AF16", "AF07", "AF12", "AF04", "AF13", "AF14", "AF03", "AF15", "AF06", "AF02"], "deckTwoOrder": ["EU13", "EU09", "EU16", "EU11", "EU12", "EU04", "EU02", "EU14", "EU15", "EU08"], "rulesVersion": 1, "startingHealth": 1500}	2026-12-04 16:27:51.986835+00	2026-12-04 16:27:52.14535+00	[{"atk": 263, "crt": 250, "def": 638, "vel": 500, "code": "AF02", "name": "Tiana Rabe", "rarity": "Rara", "faction": "Africana", "subcards": ["SC01", "SC07"]}, {"atk": 263, "crt": 250, "def": 412, "vel": 750, "code": "AF06", "name": "Aya Koné", "rarity": "Rara", "faction": "Africana", "subcards": ["SC05", "SC06"]}, {"atk": 250, "crt": 245, "def": 620, "vel": 510, "code": "AF03", "name": "Kito Manuel", "rarity": "Comune", "faction": "Africana", "subcards": ["SC01", "SC07", "SC11"]}, {"atk": 250, "crt": 255, "def": 620, "vel": 490, "code": "AF04", "name": "Ines Mansour", "rarity": "Comune", "faction": "Africana", "subcards": ["SC01", "SC07", "SC11"]}, {"atk": 250, "crt": 245, "def": 400, "vel": 765, "code": "AF07", "name": "Nadir Belkacem", "rarity": "Comune", "faction": "Africana", "subcards": ["SC05", "SC06", "SC11"]}, {"atk": 320, "crt": 245, "def": 620, "vel": 306, "code": "AF12", "name": "Nia Kamau", "rarity": "Comune", "faction": "Africana", "subcards": ["SC04", "SC05", "SC11"]}, {"atk": 320, "crt": 255, "def": 620, "vel": 294, "code": "AF13", "name": "Malia Kanku", "rarity": "Comune", "faction": "Africana", "subcards": ["SC04", "SC05", "SC11"]}, {"atk": 317, "crt": 250, "def": 626, "vel": 300, "code": "AF14", "name": "Malick Diop", "rarity": "Comune", "faction": "Africana", "subcards": ["SC04", "SC05", "SC11"]}, {"atk": 250, "crt": 250, "def": 840, "vel": 300, "code": "AF15", "name": "Neema Mushi", "rarity": "Comune", "faction": "Africana", "subcards": ["SC01", "SC02", "SC07"]}, {"atk": 252, "crt": 250, "def": 832, "vel": 300, "code": "AF16", "name": "Dawit Bekele", "rarity": "Comune", "faction": "Africana", "subcards": ["SC01", "SC02", "SC07"]}]	[{"atk": 263, "crt": 255, "def": 638, "vel": 490, "code": "EU02", "name": "Arman Farhadi", "rarity": "Rara", "faction": "Eurasiatica", "subcards": ["SC06", "SC09"]}, {"atk": 260, "crt": 260, "def": 416, "vel": 720, "code": "EU04", "name": "Samir Haddad", "rarity": "Rara", "faction": "Eurasiatica", "subcards": ["SC03", "SC04"]}, {"atk": 208, "crt": 998, "def": 620, "vel": 480, "code": "EU08", "name": "Leyla Mammadova", "rarity": "Comune", "faction": "Eurasiatica", "subcards": ["SC04", "SC08", "SC12"]}, {"atk": 206, "crt": 941, "def": 626, "vel": 510, "code": "EU09", "name": "Iryna Koval", "rarity": "Comune", "faction": "Eurasiatica", "subcards": ["SC04", "SC08", "SC12"]}, {"atk": 320, "crt": 240, "def": 620, "vel": 312, "code": "EU11", "name": "Nurlan Saparov", "rarity": "Comune", "faction": "Eurasiatica", "subcards": ["SC01", "SC08", "SC12"]}, {"atk": 320, "crt": 260, "def": 620, "vel": 288, "code": "EU12", "name": "Baran Aksoy", "rarity": "Comune", "faction": "Eurasiatica", "subcards": ["SC01", "SC08", "SC12"]}, {"atk": 255, "crt": 250, "def": 823, "vel": 300, "code": "EU13", "name": "Aram Vardanyan", "rarity": "Comune", "faction": "Eurasiatica", "subcards": ["SC02", "SC06", "SC09"]}, {"atk": 252, "crt": 245, "def": 832, "vel": 306, "code": "EU14", "name": "Oksana Hrytsenko", "rarity": "Comune", "faction": "Eurasiatica", "subcards": ["SC02", "SC06", "SC09"]}, {"atk": 252, "crt": 255, "def": 832, "vel": 294, "code": "EU15", "name": "Aizada Bekova", "rarity": "Comune", "faction": "Eurasiatica", "subcards": ["SC02", "SC06", "SC09"]}, {"atk": 250, "crt": 240, "def": 840, "vel": 312, "code": "EU16", "name": "Radu Ionescu", "rarity": "Comune", "faction": "Eurasiatica", "subcards": ["SC02", "SC06", "SC09"]}]	BASE	[{"code": "EF02", "name": "6 Hit Combo", "type": "HIT_COMBO_6"}, {"code": "EF08", "name": "Perfect Input", "type": "PERFECT_INPUT"}]	[{"code": "EF05", "name": "Arcade Challenge", "type": "ARCADE_CHALLENGE"}, {"code": "EF12", "name": "Combo Breaker", "type": "COMBO_BREAKER"}]
2	2	1	2	1	FINISHED	1	-252683839067717971	{"mode": "ADVANCED", "seed": -252683839067717971, "turns": [{"effects": [{"kind": "PLAYED", "amount": 0, "player": "TWO", "cardName": "Neema Mushi", "effectCode": "EF02", "effectName": "6 Hit Combo", "beforeStrikes": true}], "outcome": "NO_KNOCKOUT", "narration": "Il giocatore 2 gioca 6 Hit Combo su Neema Mushi.\\nNurlan Saparov ha il vantaggio di fazione: l'ATK sale da 403 a 423.\\nNeema Mushi colpisce per primo.\\nNeema Mushi scatena una combo da 6 colpi!\\nNeema Mushi infligge 531 danni a Nurlan Saparov. Nurlan Saparov scende a 70 DEF.\\nNurlan Saparov infligge 439 danni a Neema Mushi. Neema Mushi scende a 468 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU11", "cardName": "Nurlan Saparov", "criticalHit": false, "damageDealt": 439, "struckFirst": false, "deckPosition": 0, "defenseAfter": 70, "activeEffects": [], "defenseBefore": 601, "printedAttack": 403, "effectiveAttack": 423, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 6, "dodged": false, "faction": "AFRICAN", "cardCode": "AF15", "cardName": "Neema Mushi", "criticalHit": false, "damageDealt": 531, "struckFirst": true, "deckPosition": 1, "defenseAfter": 468, "activeEffects": ["EF02"], "defenseBefore": 907, "printedAttack": 293, "effectiveAttack": 293, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 1, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 1500, "healthTwoAfter": 1500, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Nurlan Saparov ha il vantaggio di fazione: l'ATK sale da 403 a 423.\\nNeema Mushi colpisce per primo.\\nNeema Mushi infligge 70 danni a Nurlan Saparov. Nurlan Saparov scende a 0 DEF.\\nNurlan Saparov è KO.\\nIl giocatore 1 perde 221 punti vita e scende a 1279.\\nIl giocatore 1 schiera Leyla Mammadova.", "fighterOne": {"hits": 0, "dodged": false, "faction": "EURASIAN", "cardCode": "EU11", "cardName": "Nurlan Saparov", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 0, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 70, "printedAttack": 403, "effectiveAttack": 423, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF15", "cardName": "Neema Mushi", "criticalHit": false, "damageDealt": 70, "struckFirst": true, "deckPosition": 1, "defenseAfter": 468, "activeEffects": [], "defenseBefore": 468, "printedAttack": 293, "effectiveAttack": 293, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 1, "roundNumber": 2, "healthDamage": 221, "healthOneAfter": 1279, "healthTwoAfter": 1500, "replacementOne": {"code": "EU08", "name": "Leyla Mammadova", "deckPosition": 1}, "replacementTwo": null}, {"effects": [], "outcome": "SECOND_KNOCKED_OUT", "narration": "Leyla Mammadova ha il vantaggio di fazione: l'ATK sale da 225 a 236.\\nNeema Mushi colpisce per primo.\\nNeema Mushi infligge 298 danni a Leyla Mammadova. Leyla Mammadova scende a 303 DEF.\\nColpo critico di Leyla Mammadova!\\nLeyla Mammadova infligge 468 danni a Neema Mushi. Neema Mushi scende a 0 DEF.\\nNeema Mushi è KO.\\nIl giocatore 2 perde 66 punti vita e scende a 1434.\\nIl giocatore 2 schiera Aya Koné.", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU08", "cardName": "Leyla Mammadova", "criticalHit": true, "damageDealt": 468, "struckFirst": false, "deckPosition": 1, "defenseAfter": 303, "activeEffects": [], "defenseBefore": 601, "printedAttack": 225, "effectiveAttack": 236, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF15", "cardName": "Neema Mushi", "criticalHit": false, "damageDealt": 298, "struckFirst": true, "deckPosition": 1, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 468, "printedAttack": 293, "effectiveAttack": 293, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 2, "roundNumber": 1, "healthDamage": 66, "healthOneAfter": 1279, "healthTwoAfter": 1434, "replacementOne": null, "replacementTwo": {"code": "AF06", "name": "Aya Koné", "deckPosition": 2}}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Leyla Mammadova ha il vantaggio di fazione: l'ATK sale da 225 a 236.\\nAya Koné colpisce per primo.\\nColpo critico di Aya Koné!\\nAya Koné infligge 303 danni a Leyla Mammadova. Leyla Mammadova scende a 0 DEF.\\nLeyla Mammadova è KO.\\nIl giocatore 1 perde 155 punti vita e scende a 1124.\\nIl giocatore 1 schiera Oksana Hrytsenko.", "fighterOne": {"hits": 0, "dodged": false, "faction": "EURASIAN", "cardCode": "EU08", "cardName": "Leyla Mammadova", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 1, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 303, "printedAttack": 225, "effectiveAttack": 236, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF06", "cardName": "Aya Koné", "criticalHit": true, "damageDealt": 303, "struckFirst": true, "deckPosition": 2, "defenseAfter": 416, "activeEffects": [], "defenseBefore": 416, "printedAttack": 255, "effectiveAttack": 255, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 3, "roundNumber": 1, "healthDamage": 155, "healthOneAfter": 1124, "healthTwoAfter": 1434, "replacementOne": {"code": "EU14", "name": "Oksana Hrytsenko", "deckPosition": 2}, "replacementTwo": null}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Oksana Hrytsenko ha il vantaggio di fazione: l'ATK sale da 232 a 244.\\nAya Koné colpisce per primo.\\nAya Koné infligge 226 danni a Oksana Hrytsenko. Oksana Hrytsenko scende a 774 DEF.\\nOksana Hrytsenko infligge 249 danni a Aya Koné. Aya Koné scende a 167 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU14", "cardName": "Oksana Hrytsenko", "criticalHit": false, "damageDealt": 249, "struckFirst": false, "deckPosition": 2, "defenseAfter": 774, "activeEffects": [], "defenseBefore": 1000, "printedAttack": 232, "effectiveAttack": 244, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF06", "cardName": "Aya Koné", "criticalHit": false, "damageDealt": 226, "struckFirst": true, "deckPosition": 2, "defenseAfter": 167, "activeEffects": [], "defenseBefore": 416, "printedAttack": 255, "effectiveAttack": 255, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 4, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 1124, "healthTwoAfter": 1434, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Oksana Hrytsenko ha il vantaggio di fazione: l'ATK sale da 232 a 244.\\nAya Koné colpisce per primo.\\nAya Koné infligge 289 danni a Oksana Hrytsenko. Oksana Hrytsenko scende a 485 DEF.\\nAya Koné schiva il colpo di Oksana Hrytsenko!", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU14", "cardName": "Oksana Hrytsenko", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 2, "defenseAfter": 485, "activeEffects": [], "defenseBefore": 774, "printedAttack": 232, "effectiveAttack": 244, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": true, "faction": "AFRICAN", "cardCode": "AF06", "cardName": "Aya Koné", "criticalHit": false, "damageDealt": 289, "struckFirst": true, "deckPosition": 2, "defenseAfter": 167, "activeEffects": [], "defenseBefore": 167, "printedAttack": 255, "effectiveAttack": 255, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 4, "roundNumber": 2, "healthDamage": 0, "healthOneAfter": 1124, "healthTwoAfter": 1434, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Oksana Hrytsenko ha il vantaggio di fazione: l'ATK sale da 232 a 244.\\nAya Koné colpisce per primo.\\nAya Koné infligge 221 danni a Oksana Hrytsenko. Oksana Hrytsenko scende a 264 DEF.\\nAya Koné schiva il colpo di Oksana Hrytsenko!", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU14", "cardName": "Oksana Hrytsenko", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 2, "defenseAfter": 264, "activeEffects": [], "defenseBefore": 485, "printedAttack": 232, "effectiveAttack": 244, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": true, "faction": "AFRICAN", "cardCode": "AF06", "cardName": "Aya Koné", "criticalHit": false, "damageDealt": 221, "struckFirst": true, "deckPosition": 2, "defenseAfter": 167, "activeEffects": [], "defenseBefore": 167, "printedAttack": 255, "effectiveAttack": 255, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 4, "roundNumber": 3, "healthDamage": 0, "healthOneAfter": 1124, "healthTwoAfter": 1434, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Oksana Hrytsenko ha il vantaggio di fazione: l'ATK sale da 232 a 244.\\nAya Koné colpisce per primo.\\nColpo critico di Aya Koné!\\nAya Koné infligge 264 danni a Oksana Hrytsenko. Oksana Hrytsenko scende a 0 DEF.\\nOksana Hrytsenko è KO.\\nIl giocatore 1 perde 244 punti vita e scende a 880.\\nIl giocatore 1 schiera Aram Vardanyan.", "fighterOne": {"hits": 0, "dodged": false, "faction": "EURASIAN", "cardCode": "EU14", "cardName": "Oksana Hrytsenko", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 2, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 264, "printedAttack": 232, "effectiveAttack": 244, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF06", "cardName": "Aya Koné", "criticalHit": true, "damageDealt": 264, "struckFirst": true, "deckPosition": 2, "defenseAfter": 167, "activeEffects": [], "defenseBefore": 167, "printedAttack": 255, "effectiveAttack": 255, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 4, "roundNumber": 4, "healthDamage": 244, "healthOneAfter": 880, "healthTwoAfter": 1434, "replacementOne": {"code": "EU13", "name": "Aram Vardanyan", "deckPosition": 3}, "replacementTwo": null}, {"effects": [], "outcome": "SECOND_KNOCKED_OUT", "narration": "Aram Vardanyan ha il vantaggio di fazione: l'ATK sale da 235 a 247.\\nAya Koné colpisce per primo.\\nAya Koné infligge 293 danni a Aram Vardanyan. Aram Vardanyan scende a 707 DEF.\\nAram Vardanyan infligge 167 danni a Aya Koné. Aya Koné scende a 0 DEF.\\nAya Koné è KO.\\nIl giocatore 2 perde 101 punti vita e scende a 1333.\\nIl giocatore 2 schiera Nadir Belkacem.", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU13", "cardName": "Aram Vardanyan", "criticalHit": false, "damageDealt": 167, "struckFirst": false, "deckPosition": 3, "defenseAfter": 707, "activeEffects": [], "defenseBefore": 1000, "printedAttack": 235, "effectiveAttack": 247, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF06", "cardName": "Aya Koné", "criticalHit": false, "damageDealt": 293, "struckFirst": true, "deckPosition": 2, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 167, "printedAttack": 255, "effectiveAttack": 255, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 5, "roundNumber": 1, "healthDamage": 101, "healthOneAfter": 880, "healthTwoAfter": 1333, "replacementOne": null, "replacementTwo": {"code": "AF07", "name": "Nadir Belkacem", "deckPosition": 3}}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Aram Vardanyan ha il vantaggio di fazione: l'ATK sale da 235 a 247.\\nAram Vardanyan colpisce per primo.\\nNadir Belkacem schiva il colpo di Aram Vardanyan!\\nColpo critico di Nadir Belkacem!\\nNadir Belkacem infligge 468 danni a Aram Vardanyan. Aram Vardanyan scende a 239 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU13", "cardName": "Aram Vardanyan", "criticalHit": false, "damageDealt": 0, "struckFirst": true, "deckPosition": 3, "defenseAfter": 239, "activeEffects": [], "defenseBefore": 707, "printedAttack": 235, "effectiveAttack": 247, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": true, "faction": "AFRICAN", "cardCode": "AF07", "cardName": "Nadir Belkacem", "criticalHit": true, "damageDealt": 468, "struckFirst": false, "deckPosition": 3, "defenseAfter": 424, "activeEffects": [], "defenseBefore": 424, "printedAttack": 250, "effectiveAttack": 250, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 6, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 880, "healthTwoAfter": 1333, "replacementOne": null, "replacementTwo": null}, {"effects": [{"kind": "PLAYED", "amount": 0, "player": "ONE", "cardName": "Radu Ionescu", "effectCode": "EF12", "effectName": "Combo Breaker", "beforeStrikes": false}], "outcome": "FIRST_KNOCKED_OUT", "narration": "Aram Vardanyan ha il vantaggio di fazione: l'ATK sale da 235 a 247.\\nAram Vardanyan colpisce per primo.\\nAram Vardanyan infligge 248 danni a Nadir Belkacem. Nadir Belkacem scende a 176 DEF.\\nNadir Belkacem infligge 239 danni a Aram Vardanyan. Aram Vardanyan scende a 0 DEF.\\nAram Vardanyan è KO.\\nIl giocatore 1 perde 34 punti vita e scende a 846.\\nIl giocatore 1 schiera Radu Ionescu.\\nIl giocatore 1 gioca Combo Breaker su Radu Ionescu.", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU13", "cardName": "Aram Vardanyan", "criticalHit": false, "damageDealt": 248, "struckFirst": true, "deckPosition": 3, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 239, "printedAttack": 235, "effectiveAttack": 247, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF07", "cardName": "Nadir Belkacem", "criticalHit": false, "damageDealt": 239, "struckFirst": false, "deckPosition": 3, "defenseAfter": 176, "activeEffects": [], "defenseBefore": 424, "printedAttack": 250, "effectiveAttack": 250, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 6, "roundNumber": 2, "healthDamage": 34, "healthOneAfter": 846, "healthTwoAfter": 1333, "replacementOne": {"code": "EU16", "name": "Radu Ionescu", "deckPosition": 5}, "replacementTwo": null}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Radu Ionescu ha il vantaggio di fazione: l'ATK sale da 230 a 242.\\nNadir Belkacem colpisce per primo.\\nColpo critico di Nadir Belkacem!\\nNadir Belkacem infligge 448 danni a Radu Ionescu. Radu Ionescu scende a 552 DEF.\\nNadir Belkacem schiva il colpo di Radu Ionescu!", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU16", "cardName": "Radu Ionescu", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 5, "defenseAfter": 552, "activeEffects": [], "defenseBefore": 1000, "printedAttack": 230, "effectiveAttack": 242, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": true, "faction": "AFRICAN", "cardCode": "AF07", "cardName": "Nadir Belkacem", "criticalHit": true, "damageDealt": 448, "struckFirst": true, "deckPosition": 3, "defenseAfter": 176, "activeEffects": [], "defenseBefore": 176, "printedAttack": 250, "effectiveAttack": 250, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 7, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 846, "healthTwoAfter": 1333, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "SECOND_KNOCKED_OUT", "narration": "Radu Ionescu ha il vantaggio di fazione: l'ATK sale da 230 a 242.\\nNadir Belkacem colpisce per primo.\\nColpo critico di Nadir Belkacem!\\nNadir Belkacem infligge 502 danni a Radu Ionescu. Radu Ionescu scende a 50 DEF.\\nRadu Ionescu infligge 176 danni a Nadir Belkacem. Nadir Belkacem scende a 0 DEF.\\nNadir Belkacem è KO.\\nIl giocatore 2 perde 41 punti vita e scende a 1292.\\nIl giocatore 2 schiera Kito Manuel.", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU16", "cardName": "Radu Ionescu", "criticalHit": false, "damageDealt": 176, "struckFirst": false, "deckPosition": 5, "defenseAfter": 50, "activeEffects": [], "defenseBefore": 552, "printedAttack": 230, "effectiveAttack": 242, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF07", "cardName": "Nadir Belkacem", "criticalHit": true, "damageDealt": 502, "struckFirst": true, "deckPosition": 3, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 176, "printedAttack": 250, "effectiveAttack": 250, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 7, "roundNumber": 2, "healthDamage": 41, "healthOneAfter": 846, "healthTwoAfter": 1292, "replacementOne": null, "replacementTwo": {"code": "AF03", "name": "Kito Manuel", "deckPosition": 4}}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Radu Ionescu ha il vantaggio di fazione: l'ATK sale da 230 a 242.\\nRadu Ionescu colpisce per primo.\\nKito Manuel schiva il colpo di Radu Ionescu!\\nKito Manuel infligge 50 danni a Radu Ionescu. Radu Ionescu scende a 0 DEF.\\nRadu Ionescu è KO.\\nIl giocatore 1 perde 262 punti vita e scende a 584.\\nIl giocatore 1 schiera Arman Farhadi.", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU16", "cardName": "Radu Ionescu", "criticalHit": false, "damageDealt": 0, "struckFirst": true, "deckPosition": 5, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 50, "printedAttack": 230, "effectiveAttack": 242, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": true, "faction": "AFRICAN", "cardCode": "AF03", "cardName": "Kito Manuel", "criticalHit": false, "damageDealt": 50, "struckFirst": false, "deckPosition": 4, "defenseAfter": 651, "activeEffects": [], "defenseBefore": 651, "printedAttack": 300, "effectiveAttack": 300, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 8, "roundNumber": 1, "healthDamage": 262, "healthOneAfter": 584, "healthTwoAfter": 1292, "replacementOne": {"code": "EU02", "name": "Arman Farhadi", "deckPosition": 6}, "replacementTwo": null}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Arman Farhadi ha il vantaggio di fazione: l'ATK sale da 242 a 254.\\nArman Farhadi colpisce per primo.\\nArman Farhadi infligge 232 danni a Kito Manuel. Kito Manuel scende a 419 DEF.\\nArman Farhadi schiva il colpo di Kito Manuel!", "fighterOne": {"hits": 1, "dodged": true, "faction": "EURASIAN", "cardCode": "EU02", "cardName": "Arman Farhadi", "criticalHit": false, "damageDealt": 232, "struckFirst": true, "deckPosition": 6, "defenseAfter": 753, "activeEffects": [], "defenseBefore": 753, "printedAttack": 242, "effectiveAttack": 254, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF03", "cardName": "Kito Manuel", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 4, "defenseAfter": 419, "activeEffects": [], "defenseBefore": 651, "printedAttack": 300, "effectiveAttack": 300, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 9, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 584, "healthTwoAfter": 1292, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Arman Farhadi ha il vantaggio di fazione: l'ATK sale da 242 a 254.\\nArman Farhadi colpisce per primo.\\nArman Farhadi infligge 279 danni a Kito Manuel. Kito Manuel scende a 140 DEF.\\nKito Manuel infligge 325 danni a Arman Farhadi. Arman Farhadi scende a 428 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU02", "cardName": "Arman Farhadi", "criticalHit": false, "damageDealt": 279, "struckFirst": true, "deckPosition": 6, "defenseAfter": 428, "activeEffects": [], "defenseBefore": 753, "printedAttack": 242, "effectiveAttack": 254, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF03", "cardName": "Kito Manuel", "criticalHit": false, "damageDealt": 325, "struckFirst": false, "deckPosition": 4, "defenseAfter": 140, "activeEffects": [], "defenseBefore": 419, "printedAttack": 300, "effectiveAttack": 300, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 9, "roundNumber": 2, "healthDamage": 0, "healthOneAfter": 584, "healthTwoAfter": 1292, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "SECOND_KNOCKED_OUT", "narration": "Arman Farhadi ha il vantaggio di fazione: l'ATK sale da 242 a 254.\\nArman Farhadi colpisce per primo.\\nColpo critico di Arman Farhadi!\\nArman Farhadi infligge 140 danni a Kito Manuel. Kito Manuel scende a 0 DEF.\\nKito Manuel è KO.\\nIl giocatore 2 perde 420 punti vita e scende a 872.\\nIl giocatore 2 schiera Tiana Rabe.", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU02", "cardName": "Arman Farhadi", "criticalHit": true, "damageDealt": 140, "struckFirst": true, "deckPosition": 6, "defenseAfter": 428, "activeEffects": [], "defenseBefore": 428, "printedAttack": 242, "effectiveAttack": 254, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 0, "dodged": false, "faction": "AFRICAN", "cardCode": "AF03", "cardName": "Kito Manuel", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 4, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 140, "printedAttack": 300, "effectiveAttack": 300, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 9, "roundNumber": 3, "healthDamage": 420, "healthOneAfter": 584, "healthTwoAfter": 872, "replacementOne": null, "replacementTwo": {"code": "AF02", "name": "Tiana Rabe", "deckPosition": 5}}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Arman Farhadi ha il vantaggio di fazione: l'ATK sale da 242 a 254.\\nTiana Rabe colpisce per primo.\\nColpo critico di Tiana Rabe!\\nTiana Rabe infligge 428 danni a Arman Farhadi. Arman Farhadi scende a 0 DEF.\\nArman Farhadi è KO.\\nIl giocatore 1 perde 210 punti vita e scende a 374.\\nIl giocatore 1 schiera Baran Aksoy.", "fighterOne": {"hits": 0, "dodged": false, "faction": "EURASIAN", "cardCode": "EU02", "cardName": "Arman Farhadi", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 6, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 428, "printedAttack": 242, "effectiveAttack": 254, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF02", "cardName": "Tiana Rabe", "criticalHit": true, "damageDealt": 428, "struckFirst": true, "deckPosition": 5, "defenseAfter": 638, "activeEffects": [], "defenseBefore": 638, "printedAttack": 308, "effectiveAttack": 308, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 10, "roundNumber": 1, "healthDamage": 210, "healthOneAfter": 374, "healthTwoAfter": 872, "replacementOne": {"code": "EU12", "name": "Baran Aksoy", "deckPosition": 7}, "replacementTwo": null}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Baran Aksoy ha il vantaggio di fazione: l'ATK sale da 403 a 423.\\nBaran Aksoy colpisce per primo.\\nBaran Aksoy infligge 397 danni a Tiana Rabe. Tiana Rabe scende a 241 DEF.\\nTiana Rabe infligge 310 danni a Baran Aksoy. Baran Aksoy scende a 291 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU12", "cardName": "Baran Aksoy", "criticalHit": false, "damageDealt": 397, "struckFirst": true, "deckPosition": 7, "defenseAfter": 291, "activeEffects": [], "defenseBefore": 601, "printedAttack": 403, "effectiveAttack": 423, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF02", "cardName": "Tiana Rabe", "criticalHit": false, "damageDealt": 310, "struckFirst": false, "deckPosition": 5, "defenseAfter": 241, "activeEffects": [], "defenseBefore": 638, "printedAttack": 308, "effectiveAttack": 308, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 11, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 374, "healthTwoAfter": 872, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "SECOND_KNOCKED_OUT", "narration": "Baran Aksoy ha il vantaggio di fazione: l'ATK sale da 403 a 423.\\nBaran Aksoy colpisce per primo.\\nBaran Aksoy infligge 241 danni a Tiana Rabe. Tiana Rabe scende a 0 DEF.\\nTiana Rabe è KO.\\nIl giocatore 2 perde 129 punti vita e scende a 743.\\nIl giocatore 2 schiera Malick Diop.", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU12", "cardName": "Baran Aksoy", "criticalHit": false, "damageDealt": 241, "struckFirst": true, "deckPosition": 7, "defenseAfter": 291, "activeEffects": [], "defenseBefore": 291, "printedAttack": 403, "effectiveAttack": 423, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 0, "dodged": false, "faction": "AFRICAN", "cardCode": "AF02", "cardName": "Tiana Rabe", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 5, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 241, "printedAttack": 308, "effectiveAttack": 308, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 11, "roundNumber": 2, "healthDamage": 129, "healthOneAfter": 374, "healthTwoAfter": 743, "replacementOne": null, "replacementTwo": {"code": "AF14", "name": "Malick Diop", "deckPosition": 6}}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Baran Aksoy ha il vantaggio di fazione: l'ATK sale da 403 a 423.\\nBaran Aksoy colpisce per primo.\\nBaran Aksoy infligge 424 danni a Malick Diop. Malick Diop scende a 171 DEF.\\nMalick Diop infligge 291 danni a Baran Aksoy. Baran Aksoy scende a 0 DEF.\\nBaran Aksoy è KO.\\nIl giocatore 1 perde 52 punti vita e scende a 322.\\nIl giocatore 1 schiera Iryna Koval.", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU12", "cardName": "Baran Aksoy", "criticalHit": false, "damageDealt": 424, "struckFirst": true, "deckPosition": 7, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 291, "printedAttack": 403, "effectiveAttack": 423, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF14", "cardName": "Malick Diop", "criticalHit": false, "damageDealt": 291, "struckFirst": false, "deckPosition": 6, "defenseAfter": 171, "activeEffects": [], "defenseBefore": 595, "printedAttack": 323, "effectiveAttack": 323, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 12, "roundNumber": 1, "healthDamage": 52, "healthOneAfter": 322, "healthTwoAfter": 743, "replacementOne": {"code": "EU09", "name": "Iryna Koval", "deckPosition": 8}, "replacementTwo": null}, {"effects": [], "outcome": "SECOND_KNOCKED_OUT", "narration": "Iryna Koval ha il vantaggio di fazione: l'ATK sale da 222 a 233.\\nMalick Diop colpisce per primo.\\nIryna Koval schiva il colpo di Malick Diop!\\nColpo critico di Iryna Koval!\\nIryna Koval infligge 171 danni a Malick Diop. Malick Diop scende a 0 DEF.\\nMalick Diop è KO.\\nIl giocatore 2 perde 271 punti vita e scende a 472.\\nIl giocatore 2 schiera Dawit Bekele.", "fighterOne": {"hits": 1, "dodged": true, "faction": "EURASIAN", "cardCode": "EU09", "cardName": "Iryna Koval", "criticalHit": true, "damageDealt": 171, "struckFirst": false, "deckPosition": 8, "defenseAfter": 607, "activeEffects": [], "defenseBefore": 607, "printedAttack": 222, "effectiveAttack": 233, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF14", "cardName": "Malick Diop", "criticalHit": false, "damageDealt": 0, "struckFirst": true, "deckPosition": 6, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 171, "printedAttack": 323, "effectiveAttack": 323, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 13, "roundNumber": 1, "healthDamage": 271, "healthOneAfter": 322, "healthTwoAfter": 472, "replacementOne": null, "replacementTwo": {"code": "AF16", "name": "Dawit Bekele", "deckPosition": 7}}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Iryna Koval ha il vantaggio di fazione: l'ATK sale da 222 a 233.\\nDawit Bekele colpisce per primo.\\nDawit Bekele infligge 305 danni a Iryna Koval. Iryna Koval scende a 302 DEF.\\nIryna Koval infligge 251 danni a Dawit Bekele. Dawit Bekele scende a 648 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU09", "cardName": "Iryna Koval", "criticalHit": false, "damageDealt": 251, "struckFirst": false, "deckPosition": 8, "defenseAfter": 302, "activeEffects": [], "defenseBefore": 607, "printedAttack": 222, "effectiveAttack": 233, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF16", "cardName": "Dawit Bekele", "criticalHit": false, "damageDealt": 305, "struckFirst": true, "deckPosition": 7, "defenseAfter": 648, "activeEffects": [], "defenseBefore": 899, "printedAttack": 295, "effectiveAttack": 295, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 14, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 322, "healthTwoAfter": 472, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Iryna Koval ha il vantaggio di fazione: l'ATK sale da 222 a 233.\\nDawit Bekele colpisce per primo.\\nDawit Bekele infligge 266 danni a Iryna Koval. Iryna Koval scende a 36 DEF.\\nColpo critico di Iryna Koval!\\nIryna Koval infligge 444 danni a Dawit Bekele. Dawit Bekele scende a 204 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU09", "cardName": "Iryna Koval", "criticalHit": true, "damageDealt": 444, "struckFirst": false, "deckPosition": 8, "defenseAfter": 36, "activeEffects": [], "defenseBefore": 302, "printedAttack": 222, "effectiveAttack": 233, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF16", "cardName": "Dawit Bekele", "criticalHit": false, "damageDealt": 266, "struckFirst": true, "deckPosition": 7, "defenseAfter": 204, "activeEffects": [], "defenseBefore": 648, "printedAttack": 295, "effectiveAttack": 295, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 14, "roundNumber": 2, "healthDamage": 0, "healthOneAfter": 322, "healthTwoAfter": 472, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Iryna Koval ha il vantaggio di fazione: l'ATK sale da 222 a 233.\\nDawit Bekele colpisce per primo.\\nDawit Bekele infligge 36 danni a Iryna Koval. Iryna Koval scende a 0 DEF.\\nIryna Koval è KO.\\nIl giocatore 1 perde 258 punti vita e scende a 64.\\nIl giocatore 1 schiera Samir Haddad.", "fighterOne": {"hits": 0, "dodged": false, "faction": "EURASIAN", "cardCode": "EU09", "cardName": "Iryna Koval", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 8, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 36, "printedAttack": 222, "effectiveAttack": 233, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF16", "cardName": "Dawit Bekele", "criticalHit": false, "damageDealt": 36, "struckFirst": true, "deckPosition": 7, "defenseAfter": 204, "activeEffects": [], "defenseBefore": 204, "printedAttack": 295, "effectiveAttack": 295, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 14, "roundNumber": 3, "healthDamage": 258, "healthOneAfter": 64, "healthTwoAfter": 472, "replacementOne": {"code": "EU04", "name": "Samir Haddad", "deckPosition": 9}, "replacementTwo": null}, {"effects": [], "outcome": "SECOND_KNOCKED_OUT", "narration": "Samir Haddad ha il vantaggio di fazione: l'ATK sale da 244 a 256.\\nDawit Bekele colpisce per primo.\\nDawit Bekele infligge 317 danni a Samir Haddad. Samir Haddad scende a 66 DEF.\\nSamir Haddad infligge 204 danni a Dawit Bekele. Dawit Bekele scende a 0 DEF.\\nDawit Bekele è KO.\\nIl giocatore 2 perde 80 punti vita e scende a 392.\\nIl giocatore 2 schiera Ines Mansour.", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU04", "cardName": "Samir Haddad", "criticalHit": false, "damageDealt": 204, "struckFirst": false, "deckPosition": 9, "defenseAfter": 66, "activeEffects": [], "defenseBefore": 383, "printedAttack": 244, "effectiveAttack": 256, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF16", "cardName": "Dawit Bekele", "criticalHit": false, "damageDealt": 317, "struckFirst": true, "deckPosition": 7, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 204, "printedAttack": 295, "effectiveAttack": 295, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 15, "roundNumber": 1, "healthDamage": 80, "healthOneAfter": 64, "healthTwoAfter": 392, "replacementOne": null, "replacementTwo": {"code": "AF04", "name": "Ines Mansour", "deckPosition": 8}}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Samir Haddad ha il vantaggio di fazione: l'ATK sale da 244 a 256.\\nSamir Haddad colpisce per primo.\\nSamir Haddad infligge 278 danni a Ines Mansour. Ines Mansour scende a 373 DEF.\\nColpo critico di Ines Mansour!\\nInes Mansour infligge 66 danni a Samir Haddad. Samir Haddad scende a 0 DEF.\\nSamir Haddad è KO.\\nIl giocatore 1 perde 64 punti vita e scende a 0.", "fighterOne": {"hits": 1, "dodged": false, "faction": "EURASIAN", "cardCode": "EU04", "cardName": "Samir Haddad", "criticalHit": false, "damageDealt": 278, "struckFirst": true, "deckPosition": 9, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 66, "printedAttack": 244, "effectiveAttack": 256, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": true}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "AFRICAN", "cardCode": "AF04", "cardName": "Ines Mansour", "criticalHit": true, "damageDealt": 66, "struckFirst": false, "deckPosition": 8, "defenseAfter": 373, "activeEffects": [], "defenseBefore": 651, "printedAttack": 300, "effectiveAttack": 300, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 16, "roundNumber": 1, "healthDamage": 64, "healthOneAfter": 0, "healthTwoAfter": 392, "replacementOne": null, "replacementTwo": null}], "summary": {"cards": [{"player": "ONE", "cardCode": "EU11", "knockouts": 0, "damageDealt": 439, "damageTaken": 601, "deckPosition": 0, "roundsPlayed": 2, "enteredOnTurn": 1}, {"player": "ONE", "cardCode": "EU08", "knockouts": 1, "damageDealt": 468, "damageTaken": 601, "deckPosition": 1, "roundsPlayed": 2, "enteredOnTurn": 2}, {"player": "ONE", "cardCode": "EU14", "knockouts": 0, "damageDealt": 249, "damageTaken": 1000, "deckPosition": 2, "roundsPlayed": 4, "enteredOnTurn": 4}, {"player": "ONE", "cardCode": "EU13", "knockouts": 1, "damageDealt": 415, "damageTaken": 1000, "deckPosition": 3, "roundsPlayed": 3, "enteredOnTurn": 5}, {"player": "ONE", "cardCode": "EU16", "knockouts": 1, "damageDealt": 176, "damageTaken": 1000, "deckPosition": 5, "roundsPlayed": 3, "enteredOnTurn": 7}, {"player": "ONE", "cardCode": "EU02", "knockouts": 1, "damageDealt": 651, "damageTaken": 753, "deckPosition": 6, "roundsPlayed": 4, "enteredOnTurn": 9}, {"player": "ONE", "cardCode": "EU12", "knockouts": 1, "damageDealt": 1062, "damageTaken": 601, "deckPosition": 7, "roundsPlayed": 3, "enteredOnTurn": 11}, {"player": "ONE", "cardCode": "EU09", "knockouts": 1, "damageDealt": 866, "damageTaken": 607, "deckPosition": 8, "roundsPlayed": 4, "enteredOnTurn": 13}, {"player": "ONE", "cardCode": "EU04", "knockouts": 1, "damageDealt": 482, "damageTaken": 383, "deckPosition": 9, "roundsPlayed": 2, "enteredOnTurn": 15}, {"player": "TWO", "cardCode": "AF15", "knockouts": 1, "damageDealt": 899, "damageTaken": 907, "deckPosition": 1, "roundsPlayed": 3, "enteredOnTurn": 1}, {"player": "TWO", "cardCode": "AF06", "knockouts": 2, "damageDealt": 1596, "damageTaken": 416, "deckPosition": 2, "roundsPlayed": 6, "enteredOnTurn": 3}, {"player": "TWO", "cardCode": "AF07", "knockouts": 1, "damageDealt": 1657, "damageTaken": 424, "deckPosition": 3, "roundsPlayed": 4, "enteredOnTurn": 6}, {"player": "TWO", "cardCode": "AF03", "knockouts": 1, "damageDealt": 375, "damageTaken": 651, "deckPosition": 4, "roundsPlayed": 4, "enteredOnTurn": 8}, {"player": "TWO", "cardCode": "AF02", "knockouts": 1, "damageDealt": 738, "damageTaken": 638, "deckPosition": 5, "roundsPlayed": 3, "enteredOnTurn": 10}, {"player": "TWO", "cardCode": "AF14", "knockouts": 1, "damageDealt": 291, "damageTaken": 595, "deckPosition": 6, "roundsPlayed": 2, "enteredOnTurn": 12}, {"player": "TWO", "cardCode": "AF16", "knockouts": 1, "damageDealt": 924, "damageTaken": 899, "deckPosition": 7, "roundsPlayed": 4, "enteredOnTurn": 14}, {"player": "TWO", "cardCode": "AF04", "knockouts": 1, "damageDealt": 66, "damageTaken": 278, "deckPosition": 8, "roundsPlayed": 1, "enteredOnTurn": 16}], "outcome": "PLAYER_TWO_WINS", "endReason": "HEALTH_DEPLETED", "totalTurns": 16}, "deckOneOrder": ["EU11", "EU08", "EU14", "EU13", "EF12", "EU16", "EU02", "EU12", "EU09", "EU04", "EU15", "EF05"], "deckTwoOrder": ["EF02", "AF15", "AF06", "AF07", "AF03", "AF02", "AF14", "AF16", "AF04", "EF08", "AF13", "AF12"], "rulesVersion": 1, "startingHealth": 1500}	2026-12-04 16:27:52.211703+00	2026-12-04 16:27:52.294567+00	[{"atk": 263, "crt": 255, "def": 638, "vel": 490, "code": "EU02", "name": "Arman Farhadi", "rarity": "Rara", "faction": "Eurasiatica", "subcards": ["SC06", "SC09"]}, {"atk": 260, "crt": 260, "def": 416, "vel": 720, "code": "EU04", "name": "Samir Haddad", "rarity": "Rara", "faction": "Eurasiatica", "subcards": ["SC03", "SC04"]}, {"atk": 208, "crt": 998, "def": 620, "vel": 480, "code": "EU08", "name": "Leyla Mammadova", "rarity": "Comune", "faction": "Eurasiatica", "subcards": ["SC04", "SC08", "SC12"]}, {"atk": 206, "crt": 941, "def": 626, "vel": 510, "code": "EU09", "name": "Iryna Koval", "rarity": "Comune", "faction": "Eurasiatica", "subcards": ["SC04", "SC08", "SC12"]}, {"atk": 320, "crt": 240, "def": 620, "vel": 312, "code": "EU11", "name": "Nurlan Saparov", "rarity": "Comune", "faction": "Eurasiatica", "subcards": ["SC01", "SC08", "SC12"]}, {"atk": 320, "crt": 260, "def": 620, "vel": 288, "code": "EU12", "name": "Baran Aksoy", "rarity": "Comune", "faction": "Eurasiatica", "subcards": ["SC01", "SC08", "SC12"]}, {"atk": 255, "crt": 250, "def": 823, "vel": 300, "code": "EU13", "name": "Aram Vardanyan", "rarity": "Comune", "faction": "Eurasiatica", "subcards": ["SC02", "SC06", "SC09"]}, {"atk": 252, "crt": 245, "def": 832, "vel": 306, "code": "EU14", "name": "Oksana Hrytsenko", "rarity": "Comune", "faction": "Eurasiatica", "subcards": ["SC02", "SC06", "SC09"]}, {"atk": 252, "crt": 255, "def": 832, "vel": 294, "code": "EU15", "name": "Aizada Bekova", "rarity": "Comune", "faction": "Eurasiatica", "subcards": ["SC02", "SC06", "SC09"]}, {"atk": 250, "crt": 240, "def": 840, "vel": 312, "code": "EU16", "name": "Radu Ionescu", "rarity": "Comune", "faction": "Eurasiatica", "subcards": ["SC02", "SC06", "SC09"]}]	[{"atk": 263, "crt": 250, "def": 638, "vel": 500, "code": "AF02", "name": "Tiana Rabe", "rarity": "Rara", "faction": "Africana", "subcards": ["SC01", "SC07"]}, {"atk": 263, "crt": 250, "def": 412, "vel": 750, "code": "AF06", "name": "Aya Koné", "rarity": "Rara", "faction": "Africana", "subcards": ["SC05", "SC06"]}, {"atk": 250, "crt": 245, "def": 620, "vel": 510, "code": "AF03", "name": "Kito Manuel", "rarity": "Comune", "faction": "Africana", "subcards": ["SC01", "SC07", "SC11"]}, {"atk": 250, "crt": 255, "def": 620, "vel": 490, "code": "AF04", "name": "Ines Mansour", "rarity": "Comune", "faction": "Africana", "subcards": ["SC01", "SC07", "SC11"]}, {"atk": 250, "crt": 245, "def": 400, "vel": 765, "code": "AF07", "name": "Nadir Belkacem", "rarity": "Comune", "faction": "Africana", "subcards": ["SC05", "SC06", "SC11"]}, {"atk": 320, "crt": 245, "def": 620, "vel": 306, "code": "AF12", "name": "Nia Kamau", "rarity": "Comune", "faction": "Africana", "subcards": ["SC04", "SC05", "SC11"]}, {"atk": 320, "crt": 255, "def": 620, "vel": 294, "code": "AF13", "name": "Malia Kanku", "rarity": "Comune", "faction": "Africana", "subcards": ["SC04", "SC05", "SC11"]}, {"atk": 317, "crt": 250, "def": 626, "vel": 300, "code": "AF14", "name": "Malick Diop", "rarity": "Comune", "faction": "Africana", "subcards": ["SC04", "SC05", "SC11"]}, {"atk": 250, "crt": 250, "def": 840, "vel": 300, "code": "AF15", "name": "Neema Mushi", "rarity": "Comune", "faction": "Africana", "subcards": ["SC01", "SC02", "SC07"]}, {"atk": 252, "crt": 250, "def": 832, "vel": 300, "code": "AF16", "name": "Dawit Bekele", "rarity": "Comune", "faction": "Africana", "subcards": ["SC01", "SC02", "SC07"]}]	ADVANCED	[{"code": "EF05", "name": "Arcade Challenge", "type": "ARCADE_CHALLENGE"}, {"code": "EF12", "name": "Combo Breaker", "type": "COMBO_BREAKER"}]	[{"code": "EF02", "name": "6 Hit Combo", "type": "HIT_COMBO_6"}, {"code": "EF08", "name": "Perfect Input", "type": "PERFECT_INPUT"}]
3	3	4	3	4	FINISHED	3	4603981584850253389	{"mode": "ADVANCED", "seed": 4603981584850253389, "turns": [{"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Maia Rangi colpisce per primo.\\nMaia Rangi infligge 262 danni a Diego Solís. Diego Solís scende a 376 DEF.\\nColpo critico di Diego Solís!\\nDiego Solís infligge 546 danni a Maia Rangi. Maia Rangi scende a 454 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA03", "cardName": "Diego Solís", "criticalHit": true, "damageDealt": 546, "struckFirst": false, "deckPosition": 0, "defenseAfter": 376, "activeEffects": [], "defenseBefore": 638, "printedAttack": 306, "effectiveAttack": 306, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA15", "cardName": "Maia Rangi", "criticalHit": false, "damageDealt": 262, "struckFirst": true, "deckPosition": 0, "defenseAfter": 454, "activeEffects": [], "defenseBefore": 1000, "printedAttack": 230, "effectiveAttack": 230, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 1, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 1500, "healthTwoAfter": 1500, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Maia Rangi colpisce per primo.\\nMaia Rangi infligge 239 danni a Diego Solís. Diego Solís scende a 137 DEF.\\nDiego Solís infligge 296 danni a Maia Rangi. Maia Rangi scende a 158 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA03", "cardName": "Diego Solís", "criticalHit": false, "damageDealt": 296, "struckFirst": false, "deckPosition": 0, "defenseAfter": 137, "activeEffects": [], "defenseBefore": 376, "printedAttack": 306, "effectiveAttack": 306, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA15", "cardName": "Maia Rangi", "criticalHit": false, "damageDealt": 239, "struckFirst": true, "deckPosition": 0, "defenseAfter": 158, "activeEffects": [], "defenseBefore": 454, "printedAttack": 230, "effectiveAttack": 230, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 1, "roundNumber": 2, "healthDamage": 0, "healthOneAfter": 1500, "healthTwoAfter": 1500, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Maia Rangi colpisce per primo.\\nMaia Rangi infligge 137 danni a Diego Solís. Diego Solís scende a 0 DEF.\\nDiego Solís è KO.\\nIl giocatore 1 perde 111 punti vita e scende a 1389.\\nIl giocatore 1 schiera Camila Reyes.", "fighterOne": {"hits": 0, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA03", "cardName": "Diego Solís", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 0, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 137, "printedAttack": 306, "effectiveAttack": 306, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA15", "cardName": "Maia Rangi", "criticalHit": false, "damageDealt": 137, "struckFirst": true, "deckPosition": 0, "defenseAfter": 158, "activeEffects": [], "defenseBefore": 158, "printedAttack": 230, "effectiveAttack": 230, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 1, "roundNumber": 3, "healthDamage": 111, "healthOneAfter": 1389, "healthTwoAfter": 1500, "replacementOne": {"code": "PA02", "name": "Camila Reyes", "deckPosition": 1}, "replacementTwo": null}, {"effects": [], "outcome": "SECOND_KNOCKED_OUT", "narration": "Camila Reyes colpisce per primo.\\nColpo critico di Camila Reyes!\\nCamila Reyes infligge 158 danni a Maia Rangi. Maia Rangi scende a 0 DEF.\\nMaia Rangi è KO.\\nIl giocatore 2 perde 408 punti vita e scende a 1092.\\nIl giocatore 2 schiera Erik Nyström.", "fighterOne": {"hits": 1, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA02", "cardName": "Camila Reyes", "criticalHit": true, "damageDealt": 158, "struckFirst": true, "deckPosition": 1, "defenseAfter": 658, "activeEffects": [], "defenseBefore": 658, "printedAttack": 298, "effectiveAttack": 298, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 0, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA15", "cardName": "Maia Rangi", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 0, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 158, "printedAttack": 230, "effectiveAttack": 230, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 2, "roundNumber": 1, "healthDamage": 408, "healthOneAfter": 1389, "healthTwoAfter": 1092, "replacementOne": null, "replacementTwo": {"code": "EA10", "name": "Erik Nyström", "deckPosition": 1}}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Erik Nyström colpisce per primo.\\nErik Nyström infligge 225 danni a Camila Reyes. Camila Reyes scende a 433 DEF.\\nErik Nyström schiva il colpo di Camila Reyes!", "fighterOne": {"hits": 1, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA02", "cardName": "Camila Reyes", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 1, "defenseAfter": 433, "activeEffects": [], "defenseBefore": 658, "printedAttack": 298, "effectiveAttack": 298, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": true, "faction": "EURO_ATLANTIC", "cardCode": "EA10", "cardName": "Erik Nyström", "criticalHit": false, "damageDealt": 225, "struckFirst": true, "deckPosition": 1, "defenseAfter": 607, "activeEffects": [], "defenseBefore": 607, "printedAttack": 222, "effectiveAttack": 222, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 3, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 1389, "healthTwoAfter": 1092, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Erik Nyström colpisce per primo.\\nErik Nyström infligge 198 danni a Camila Reyes. Camila Reyes scende a 235 DEF.\\nCamila Reyes infligge 285 danni a Erik Nyström. Erik Nyström scende a 322 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA02", "cardName": "Camila Reyes", "criticalHit": false, "damageDealt": 285, "struckFirst": false, "deckPosition": 1, "defenseAfter": 235, "activeEffects": [], "defenseBefore": 433, "printedAttack": 298, "effectiveAttack": 298, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA10", "cardName": "Erik Nyström", "criticalHit": false, "damageDealt": 198, "struckFirst": true, "deckPosition": 1, "defenseAfter": 322, "activeEffects": [], "defenseBefore": 607, "printedAttack": 222, "effectiveAttack": 222, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 3, "roundNumber": 2, "healthDamage": 0, "healthOneAfter": 1389, "healthTwoAfter": 1092, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Erik Nyström colpisce per primo.\\nErik Nyström infligge 235 danni a Camila Reyes. Camila Reyes scende a 0 DEF.\\nCamila Reyes è KO.\\nIl giocatore 1 perde 17 punti vita e scende a 1372.\\nIl giocatore 1 schiera Sofia Vargas.", "fighterOne": {"hits": 0, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA02", "cardName": "Camila Reyes", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 1, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 235, "printedAttack": 298, "effectiveAttack": 298, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA10", "cardName": "Erik Nyström", "criticalHit": false, "damageDealt": 235, "struckFirst": true, "deckPosition": 1, "defenseAfter": 322, "activeEffects": [], "defenseBefore": 322, "printedAttack": 222, "effectiveAttack": 222, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 3, "roundNumber": 3, "healthDamage": 17, "healthOneAfter": 1372, "healthTwoAfter": 1092, "replacementOne": {"code": "PA12", "name": "Sofia Vargas", "deckPosition": 2}, "replacementTwo": null}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Sofia Vargas colpisce per primo.\\nSofia Vargas infligge 221 danni a Erik Nyström. Erik Nyström scende a 101 DEF.\\nColpo critico di Erik Nyström!\\nErik Nyström infligge 470 danni a Sofia Vargas. Sofia Vargas scende a 169 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA12", "cardName": "Sofia Vargas", "criticalHit": false, "damageDealt": 221, "struckFirst": true, "deckPosition": 2, "defenseAfter": 169, "activeEffects": [], "defenseBefore": 639, "printedAttack": 216, "effectiveAttack": 216, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA10", "cardName": "Erik Nyström", "criticalHit": true, "damageDealt": 470, "struckFirst": false, "deckPosition": 1, "defenseAfter": 101, "activeEffects": [], "defenseBefore": 322, "printedAttack": 222, "effectiveAttack": 222, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 4, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 1372, "healthTwoAfter": 1092, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "SECOND_KNOCKED_OUT", "narration": "Sofia Vargas colpisce per primo.\\nColpo critico di Sofia Vargas!\\nSofia Vargas infligge 101 danni a Erik Nyström. Erik Nyström scende a 0 DEF.\\nErik Nyström è KO.\\nIl giocatore 2 perde 327 punti vita e scende a 765.\\nIl giocatore 2 schiera Tara Quinn.", "fighterOne": {"hits": 1, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA12", "cardName": "Sofia Vargas", "criticalHit": true, "damageDealt": 101, "struckFirst": true, "deckPosition": 2, "defenseAfter": 169, "activeEffects": [], "defenseBefore": 169, "printedAttack": 216, "effectiveAttack": 216, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 0, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA10", "cardName": "Erik Nyström", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 1, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 101, "printedAttack": 222, "effectiveAttack": 222, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 4, "roundNumber": 2, "healthDamage": 327, "healthOneAfter": 1372, "healthTwoAfter": 765, "replacementOne": null, "replacementTwo": {"code": "EA11", "name": "Tara Quinn", "deckPosition": 2}}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Sofia Vargas colpisce per primo.\\nColpo critico di Sofia Vargas!\\nSofia Vargas infligge 420 danni a Tara Quinn. Tara Quinn scende a 170 DEF.\\nTara Quinn infligge 169 danni a Sofia Vargas. Sofia Vargas scende a 0 DEF.\\nSofia Vargas è KO.\\nIl giocatore 1 perde 87 punti vita e scende a 1285.\\nIl giocatore 1 schiera Marcus Reid.", "fighterOne": {"hits": 1, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA12", "cardName": "Sofia Vargas", "criticalHit": true, "damageDealt": 420, "struckFirst": true, "deckPosition": 2, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 169, "printedAttack": 216, "effectiveAttack": 216, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA11", "cardName": "Tara Quinn", "criticalHit": false, "damageDealt": 169, "struckFirst": false, "deckPosition": 2, "defenseAfter": 170, "activeEffects": [], "defenseBefore": 590, "printedAttack": 229, "effectiveAttack": 229, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 5, "roundNumber": 1, "healthDamage": 87, "healthOneAfter": 1285, "healthTwoAfter": 765, "replacementOne": {"code": "PA16", "name": "Marcus Reid", "deckPosition": 3}, "replacementTwo": null}, {"effects": [], "outcome": "SECOND_KNOCKED_OUT", "narration": "Tara Quinn colpisce per primo.\\nTara Quinn infligge 232 danni a Marcus Reid. Marcus Reid scende a 667 DEF.\\nMarcus Reid infligge 170 danni a Tara Quinn. Tara Quinn scende a 0 DEF.\\nTara Quinn è KO.\\nIl giocatore 2 perde 145 punti vita e scende a 620.\\nIl giocatore 2 schiera Aino Korhonen.", "fighterOne": {"hits": 1, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA16", "cardName": "Marcus Reid", "criticalHit": false, "damageDealt": 170, "struckFirst": false, "deckPosition": 3, "defenseAfter": 667, "activeEffects": [], "defenseBefore": 899, "printedAttack": 295, "effectiveAttack": 295, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA11", "cardName": "Tara Quinn", "criticalHit": false, "damageDealt": 232, "struckFirst": true, "deckPosition": 2, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 170, "printedAttack": 229, "effectiveAttack": 229, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 6, "roundNumber": 1, "healthDamage": 145, "healthOneAfter": 1285, "healthTwoAfter": 620, "replacementOne": null, "replacementTwo": {"code": "EA14", "name": "Aino Korhonen", "deckPosition": 3}}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Marcus Reid colpisce per primo.\\nMarcus Reid infligge 268 danni a Aino Korhonen. Aino Korhonen scende a 732 DEF.\\nAino Korhonen infligge 206 danni a Marcus Reid. Marcus Reid scende a 461 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA16", "cardName": "Marcus Reid", "criticalHit": false, "damageDealt": 268, "struckFirst": true, "deckPosition": 3, "defenseAfter": 461, "activeEffects": [], "defenseBefore": 667, "printedAttack": 295, "effectiveAttack": 295, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA14", "cardName": "Aino Korhonen", "criticalHit": false, "damageDealt": 206, "struckFirst": false, "deckPosition": 3, "defenseAfter": 732, "activeEffects": [], "defenseBefore": 1000, "printedAttack": 230, "effectiveAttack": 230, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 7, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 1285, "healthTwoAfter": 620, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Marcus Reid colpisce per primo.\\nColpo critico di Marcus Reid!\\nMarcus Reid infligge 594 danni a Aino Korhonen. Aino Korhonen scende a 138 DEF.\\nAino Korhonen infligge 252 danni a Marcus Reid. Marcus Reid scende a 209 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA16", "cardName": "Marcus Reid", "criticalHit": true, "damageDealt": 594, "struckFirst": true, "deckPosition": 3, "defenseAfter": 209, "activeEffects": [], "defenseBefore": 461, "printedAttack": 295, "effectiveAttack": 295, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA14", "cardName": "Aino Korhonen", "criticalHit": false, "damageDealt": 252, "struckFirst": false, "deckPosition": 3, "defenseAfter": 138, "activeEffects": [], "defenseBefore": 732, "printedAttack": 230, "effectiveAttack": 230, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 7, "roundNumber": 2, "healthDamage": 0, "healthOneAfter": 1285, "healthTwoAfter": 620, "replacementOne": null, "replacementTwo": null}, {"effects": [], "outcome": "SECOND_KNOCKED_OUT", "narration": "Marcus Reid colpisce per primo.\\nMarcus Reid infligge 138 danni a Aino Korhonen. Aino Korhonen scende a 0 DEF.\\nAino Korhonen è KO.\\nIl giocatore 2 perde 192 punti vita e scende a 428.\\nIl giocatore 2 schiera Luc Moreau.", "fighterOne": {"hits": 1, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA16", "cardName": "Marcus Reid", "criticalHit": false, "damageDealt": 138, "struckFirst": true, "deckPosition": 3, "defenseAfter": 209, "activeEffects": [], "defenseBefore": 209, "printedAttack": 295, "effectiveAttack": 295, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 0, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA14", "cardName": "Aino Korhonen", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 3, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 138, "printedAttack": 230, "effectiveAttack": 230, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 7, "roundNumber": 3, "healthDamage": 192, "healthOneAfter": 1285, "healthTwoAfter": 428, "replacementOne": null, "replacementTwo": {"code": "EA05", "name": "Luc Moreau", "deckPosition": 4}}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Marcus Reid colpisce per primo.\\nMarcus Reid infligge 326 danni a Luc Moreau. Luc Moreau scende a 49 DEF.\\nLuc Moreau infligge 209 danni a Marcus Reid. Marcus Reid scende a 0 DEF.\\nMarcus Reid è KO.\\nIl giocatore 1 perde 40 punti vita e scende a 1245.\\nIl giocatore 1 schiera Héctor Castillo.", "fighterOne": {"hits": 1, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA16", "cardName": "Marcus Reid", "criticalHit": false, "damageDealt": 326, "struckFirst": true, "deckPosition": 3, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 209, "printedAttack": 295, "effectiveAttack": 295, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA05", "cardName": "Luc Moreau", "criticalHit": false, "damageDealt": 209, "struckFirst": false, "deckPosition": 4, "defenseAfter": 49, "activeEffects": [], "defenseBefore": 375, "printedAttack": 249, "effectiveAttack": 249, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 8, "roundNumber": 1, "healthDamage": 40, "healthOneAfter": 1245, "healthTwoAfter": 428, "replacementOne": {"code": "PA14", "name": "Héctor Castillo", "deckPosition": 4}, "replacementTwo": null}, {"effects": [], "outcome": "SECOND_KNOCKED_OUT", "narration": "Héctor Castillo colpisce per primo.\\nHéctor Castillo infligge 49 danni a Luc Moreau. Luc Moreau scende a 0 DEF.\\nLuc Moreau è KO.\\nIl giocatore 2 perde 301 punti vita e scende a 127.\\nIl giocatore 2 schiera Darius King.", "fighterOne": {"hits": 1, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA14", "cardName": "Héctor Castillo", "criticalHit": false, "damageDealt": 49, "struckFirst": true, "deckPosition": 4, "defenseAfter": 583, "activeEffects": [], "defenseBefore": 583, "printedAttack": 329, "effectiveAttack": 329, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 0, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA05", "cardName": "Luc Moreau", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 4, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 49, "printedAttack": 249, "effectiveAttack": 249, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 9, "roundNumber": 1, "healthDamage": 301, "healthOneAfter": 1245, "healthTwoAfter": 127, "replacementOne": null, "replacementTwo": {"code": "EA13", "name": "Darius King", "deckPosition": 5}}, {"effects": [], "outcome": "NO_KNOCKOUT", "narration": "Darius King colpisce per primo.\\nDarius King infligge 435 danni a Héctor Castillo. Héctor Castillo scende a 148 DEF.\\nHéctor Castillo infligge 373 danni a Darius King. Darius King scende a 223 DEF.", "fighterOne": {"hits": 1, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA14", "cardName": "Héctor Castillo", "criticalHit": false, "damageDealt": 373, "struckFirst": false, "deckPosition": 4, "defenseAfter": 148, "activeEffects": [], "defenseBefore": 583, "printedAttack": 329, "effectiveAttack": 329, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA13", "cardName": "Darius King", "criticalHit": false, "damageDealt": 435, "struckFirst": true, "deckPosition": 5, "defenseAfter": 223, "activeEffects": [], "defenseBefore": 596, "printedAttack": 407, "effectiveAttack": 407, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 10, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 1245, "healthTwoAfter": 127, "replacementOne": null, "replacementTwo": null}, {"effects": [{"kind": "PLAYED", "amount": 0, "player": "ONE", "cardName": "Bruno Acosta", "effectCode": "EF08", "effectName": "Perfect Input", "beforeStrikes": false}, {"kind": "PLAYED", "amount": 0, "player": "ONE", "cardName": "Bruno Acosta", "effectCode": "EF11", "effectName": "Rematch", "beforeStrikes": false}], "outcome": "FIRST_KNOCKED_OUT", "narration": "Darius King colpisce per primo.\\nDarius King infligge 148 danni a Héctor Castillo. Héctor Castillo scende a 0 DEF.\\nHéctor Castillo è KO.\\nIl giocatore 1 perde 216 punti vita e scende a 1029.\\nIl giocatore 1 schiera Bruno Acosta.\\nIl giocatore 1 gioca Perfect Input su Bruno Acosta.\\nIl giocatore 1 gioca Rematch su Bruno Acosta.", "fighterOne": {"hits": 0, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA14", "cardName": "Héctor Castillo", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 4, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 148, "printedAttack": 329, "effectiveAttack": 329, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA13", "cardName": "Darius King", "criticalHit": false, "damageDealt": 148, "struckFirst": true, "deckPosition": 5, "defenseAfter": 223, "activeEffects": [], "defenseBefore": 223, "printedAttack": 407, "effectiveAttack": 407, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 10, "roundNumber": 2, "healthDamage": 216, "healthOneAfter": 1029, "healthTwoAfter": 127, "replacementOne": {"code": "PA09", "name": "Bruno Acosta", "deckPosition": 7}, "replacementTwo": null}, {"effects": [{"kind": "REMATCH", "amount": 210, "player": "ONE", "cardName": "Bruno Acosta", "effectCode": "EF11", "effectName": "Rematch", "beforeStrikes": false}], "outcome": "FIRST_KNOCKED_OUT", "narration": "Darius King colpisce per primo.\\nDarius King infligge 420 danni a Bruno Acosta. Bruno Acosta scende a 0 DEF.\\nBruno Acosta è KO.\\nIl giocatore 1 schiera Bruno Acosta.\\nRematch! Bruno Acosta torna in campo con 210 DEF.", "fighterOne": {"hits": 0, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA09", "cardName": "Bruno Acosta", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 7, "defenseAfter": 0, "activeEffects": ["EF08", "EF11"], "defenseBefore": 420, "printedAttack": 252, "effectiveAttack": 252, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA13", "cardName": "Darius King", "criticalHit": false, "damageDealt": 420, "struckFirst": true, "deckPosition": 5, "defenseAfter": 223, "activeEffects": [], "defenseBefore": 223, "printedAttack": 407, "effectiveAttack": 407, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 11, "roundNumber": 1, "healthDamage": 0, "healthOneAfter": 1029, "healthTwoAfter": 127, "replacementOne": {"code": "PA09", "name": "Bruno Acosta", "deckPosition": 7}, "replacementTwo": null}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Darius King colpisce per primo.\\nDarius King infligge 210 danni a Bruno Acosta. Bruno Acosta scende a 0 DEF.\\nBruno Acosta è KO.\\nIl giocatore 1 perde 205 punti vita e scende a 824.\\nIl giocatore 1 schiera Elena Cárdenas.", "fighterOne": {"hits": 0, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA09", "cardName": "Bruno Acosta", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 7, "defenseAfter": 0, "activeEffects": ["EF08"], "defenseBefore": 210, "printedAttack": 252, "effectiveAttack": 252, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA13", "cardName": "Darius King", "criticalHit": false, "damageDealt": 210, "struckFirst": true, "deckPosition": 5, "defenseAfter": 223, "activeEffects": [], "defenseBefore": 223, "printedAttack": 407, "effectiveAttack": 407, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 12, "roundNumber": 1, "healthDamage": 205, "healthOneAfter": 824, "healthTwoAfter": 127, "replacementOne": {"code": "PA07", "name": "Elena Cárdenas", "deckPosition": 8}, "replacementTwo": null}, {"effects": [], "outcome": "FIRST_KNOCKED_OUT", "narration": "Darius King colpisce per primo.\\nColpo critico di Darius King!\\nDarius King infligge 412 danni a Elena Cárdenas. Elena Cárdenas scende a 0 DEF.\\nElena Cárdenas è KO.\\nIl giocatore 1 perde 412 punti vita e scende a 412.\\nIl giocatore 1 schiera Ixchel Morales.", "fighterOne": {"hits": 0, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA07", "cardName": "Elena Cárdenas", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 8, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 412, "printedAttack": 257, "effectiveAttack": 257, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 1, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA13", "cardName": "Darius King", "criticalHit": true, "damageDealt": 412, "struckFirst": true, "deckPosition": 5, "defenseAfter": 223, "activeEffects": [], "defenseBefore": 223, "printedAttack": 407, "effectiveAttack": 407, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 13, "roundNumber": 1, "healthDamage": 412, "healthOneAfter": 412, "healthTwoAfter": 127, "replacementOne": {"code": "PA08", "name": "Ixchel Morales", "deckPosition": 9}, "replacementTwo": null}, {"effects": [], "outcome": "SECOND_KNOCKED_OUT", "narration": "Ixchel Morales colpisce per primo.\\nIxchel Morales infligge 223 danni a Darius King. Darius King scende a 0 DEF.\\nDarius King è KO.\\nIl giocatore 2 perde 27 punti vita e scende a 100.\\nIl giocatore 2 schiera Tiago Vale.", "fighterOne": {"hits": 1, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA08", "cardName": "Ixchel Morales", "criticalHit": false, "damageDealt": 223, "struckFirst": true, "deckPosition": 9, "defenseAfter": 416, "activeEffects": [], "defenseBefore": 416, "printedAttack": 255, "effectiveAttack": 255, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 0, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA13", "cardName": "Darius King", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 5, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 223, "printedAttack": 407, "effectiveAttack": 407, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 14, "roundNumber": 1, "healthDamage": 27, "healthOneAfter": 412, "healthTwoAfter": 100, "replacementOne": null, "replacementTwo": {"code": "EA07", "name": "Tiago Vale", "deckPosition": 6}}, {"effects": [], "outcome": "SECOND_KNOCKED_OUT", "narration": "Ixchel Morales colpisce per primo.\\nColpo critico di Ixchel Morales!\\nIxchel Morales infligge 376 danni a Tiago Vale. Tiago Vale scende a 0 DEF.\\nTiago Vale è KO.\\nIl giocatore 2 perde 100 punti vita e scende a 0.", "fighterOne": {"hits": 1, "dodged": false, "faction": "PAN_AMERICAN", "cardCode": "PA08", "cardName": "Ixchel Morales", "criticalHit": true, "damageDealt": 376, "struckFirst": true, "deckPosition": 9, "defenseAfter": 416, "activeEffects": [], "defenseBefore": 416, "printedAttack": 255, "effectiveAttack": 255, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "fighterTwo": {"hits": 0, "dodged": false, "faction": "EURO_ATLANTIC", "cardCode": "EA07", "cardName": "Tiago Vale", "criticalHit": false, "damageDealt": 0, "struckFirst": false, "deckPosition": 6, "defenseAfter": 0, "activeEffects": [], "defenseBefore": 376, "printedAttack": 237, "effectiveAttack": 237, "reflectedDamage": 0, "directHealthDamage": 0, "hasFactionAdvantage": false}, "turnNumber": 15, "roundNumber": 1, "healthDamage": 100, "healthOneAfter": 412, "healthTwoAfter": 0, "replacementOne": null, "replacementTwo": null}], "summary": {"cards": [{"player": "ONE", "cardCode": "PA03", "knockouts": 0, "damageDealt": 842, "damageTaken": 638, "deckPosition": 0, "roundsPlayed": 3, "enteredOnTurn": 1}, {"player": "ONE", "cardCode": "PA02", "knockouts": 1, "damageDealt": 443, "damageTaken": 658, "deckPosition": 1, "roundsPlayed": 4, "enteredOnTurn": 2}, {"player": "ONE", "cardCode": "PA12", "knockouts": 1, "damageDealt": 742, "damageTaken": 639, "deckPosition": 2, "roundsPlayed": 3, "enteredOnTurn": 4}, {"player": "ONE", "cardCode": "PA16", "knockouts": 2, "damageDealt": 1496, "damageTaken": 899, "deckPosition": 3, "roundsPlayed": 5, "enteredOnTurn": 6}, {"player": "ONE", "cardCode": "PA14", "knockouts": 1, "damageDealt": 422, "damageTaken": 583, "deckPosition": 4, "roundsPlayed": 3, "enteredOnTurn": 9}, {"player": "ONE", "cardCode": "PA09", "knockouts": 0, "damageDealt": 0, "damageTaken": 630, "deckPosition": 7, "roundsPlayed": 2, "enteredOnTurn": 11}, {"player": "ONE", "cardCode": "PA07", "knockouts": 0, "damageDealt": 0, "damageTaken": 412, "deckPosition": 8, "roundsPlayed": 1, "enteredOnTurn": 13}, {"player": "ONE", "cardCode": "PA08", "knockouts": 2, "damageDealt": 599, "damageTaken": 0, "deckPosition": 9, "roundsPlayed": 2, "enteredOnTurn": 14}, {"player": "TWO", "cardCode": "EA15", "knockouts": 1, "damageDealt": 638, "damageTaken": 1000, "deckPosition": 0, "roundsPlayed": 4, "enteredOnTurn": 1}, {"player": "TWO", "cardCode": "EA10", "knockouts": 1, "damageDealt": 1128, "damageTaken": 607, "deckPosition": 1, "roundsPlayed": 5, "enteredOnTurn": 3}, {"player": "TWO", "cardCode": "EA11", "knockouts": 1, "damageDealt": 401, "damageTaken": 590, "deckPosition": 2, "roundsPlayed": 2, "enteredOnTurn": 5}, {"player": "TWO", "cardCode": "EA14", "knockouts": 0, "damageDealt": 458, "damageTaken": 1000, "deckPosition": 3, "roundsPlayed": 3, "enteredOnTurn": 7}, {"player": "TWO", "cardCode": "EA05", "knockouts": 1, "damageDealt": 209, "damageTaken": 375, "deckPosition": 4, "roundsPlayed": 2, "enteredOnTurn": 8}, {"player": "TWO", "cardCode": "EA13", "knockouts": 4, "damageDealt": 1625, "damageTaken": 596, "deckPosition": 5, "roundsPlayed": 6, "enteredOnTurn": 10}, {"player": "TWO", "cardCode": "EA07", "knockouts": 0, "damageDealt": 0, "damageTaken": 376, "deckPosition": 6, "roundsPlayed": 1, "enteredOnTurn": 15}], "outcome": "PLAYER_ONE_WINS", "endReason": "HEALTH_DEPLETED", "totalTurns": 15}, "deckOneOrder": ["PA03", "PA02", "PA12", "PA16", "PA14", "EF08", "EF11", "PA09", "PA07", "PA08", "PA15", "PA04"], "deckTwoOrder": ["EA15", "EA10", "EA11", "EA14", "EA05", "EA13", "EA07", "EA16", "EF03", "EA02", "EF09", "EA06"], "rulesVersion": 1, "startingHealth": 1500}	2026-12-04 16:27:52.332955+00	2026-12-04 16:27:52.404432+00	[{"atk": 255, "crt": 250, "def": 658, "vel": 500, "code": "PA02", "name": "Camila Reyes", "rarity": "Rara", "faction": "Panamericana", "subcards": ["SC01", "SC07"]}, {"atk": 265, "crt": 245, "def": 408, "vel": 765, "code": "PA07", "name": "Elena Cárdenas", "rarity": "Rara", "faction": "Panamericana", "subcards": ["SC05", "SC06"]}, {"atk": 255, "crt": 245, "def": 608, "vel": 510, "code": "PA03", "name": "Diego Solís", "rarity": "Comune", "faction": "Panamericana", "subcards": ["SC01", "SC07", "SC11"]}, {"atk": 255, "crt": 255, "def": 608, "vel": 490, "code": "PA04", "name": "Tomás Valencia", "rarity": "Comune", "faction": "Panamericana", "subcards": ["SC01", "SC07", "SC11"]}, {"atk": 255, "crt": 255, "def": 392, "vel": 735, "code": "PA08", "name": "Ixchel Morales", "rarity": "Comune", "faction": "Panamericana", "subcards": ["SC05", "SC06", "SC11"]}, {"atk": 252, "crt": 240, "def": 396, "vel": 780, "code": "PA09", "name": "Bruno Acosta", "rarity": "Comune", "faction": "Panamericana", "subcards": ["SC05", "SC06", "SC11"]}, {"atk": 210, "crt": 922, "def": 614, "vel": 520, "code": "PA12", "name": "Sofia Vargas", "rarity": "Comune", "faction": "Panamericana", "subcards": ["SC03", "SC09", "SC11"]}, {"atk": 323, "crt": 240, "def": 614, "vel": 312, "code": "PA14", "name": "Héctor Castillo", "rarity": "Comune", "faction": "Panamericana", "subcards": ["SC04", "SC05", "SC11"]}, {"atk": 255, "crt": 255, "def": 823, "vel": 294, "code": "PA15", "name": "Lucía Quispe", "rarity": "Comune", "faction": "Panamericana", "subcards": ["SC01", "SC02", "SC07"]}, {"atk": 252, "crt": 240, "def": 832, "vel": 312, "code": "PA16", "name": "Marcus Reid", "rarity": "Comune", "faction": "Panamericana", "subcards": ["SC01", "SC02", "SC07"]}]	[{"atk": 265, "crt": 250, "def": 632, "vel": 500, "code": "EA02", "name": "Nico Valenti", "rarity": "Rara", "faction": "Euroatlantica", "subcards": ["SC06", "SC09"]}, {"atk": 265, "crt": 250, "def": 408, "vel": 750, "code": "EA05", "name": "Luc Moreau", "rarity": "Rara", "faction": "Euroatlantica", "subcards": ["SC03", "SC04"]}, {"atk": 252, "crt": 245, "def": 396, "vel": 765, "code": "EA06", "name": "Seo Yuna", "rarity": "Comune", "faction": "Euroatlantica", "subcards": ["SC03", "SC04", "SC10"]}, {"atk": 252, "crt": 255, "def": 396, "vel": 735, "code": "EA07", "name": "Tiago Vale", "rarity": "Comune", "faction": "Euroatlantica", "subcards": ["SC03", "SC04", "SC10"]}, {"atk": 206, "crt": 960, "def": 626, "vel": 500, "code": "EA10", "name": "Erik Nyström", "rarity": "Comune", "faction": "Euroatlantica", "subcards": ["SC04", "SC08", "SC12"]}, {"atk": 212, "crt": 960, "def": 608, "vel": 500, "code": "EA11", "name": "Tara Quinn", "rarity": "Comune", "faction": "Euroatlantica", "subcards": ["SC04", "SC08", "SC12"]}, {"atk": 323, "crt": 245, "def": 614, "vel": 306, "code": "EA13", "name": "Darius King", "rarity": "Comune", "faction": "Euroatlantica", "subcards": ["SC01", "SC08", "SC12"]}, {"atk": 250, "crt": 245, "def": 840, "vel": 306, "code": "EA14", "name": "Aino Korhonen", "rarity": "Comune", "faction": "Euroatlantica", "subcards": ["SC02", "SC06", "SC09"]}, {"atk": 250, "crt": 255, "def": 840, "vel": 294, "code": "EA15", "name": "Maia Rangi", "rarity": "Comune", "faction": "Euroatlantica", "subcards": ["SC02", "SC06", "SC09"]}, {"atk": 248, "crt": 250, "def": 848, "vel": 300, "code": "EA16", "name": "Evelyn Brooks", "rarity": "Comune", "faction": "Euroatlantica", "subcards": ["SC02", "SC06", "SC09"]}]	ADVANCED	[{"code": "EF08", "name": "Perfect Input", "type": "PERFECT_INPUT"}, {"code": "EF11", "name": "Rematch", "type": "REMATCH"}]	[{"code": "EF03", "name": "10 Hit Combo", "type": "HIT_COMBO_10"}, {"code": "EF09", "name": "Random Character", "type": "RANDOM_CHARACTER"}]
\.


--
-- Data for Name: pack; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pack (id, name, description, price, active) FROM stdin;
1	Pacchetto Base	5 carte: 4 comuni, 1 rara	100	t
2	Pacchetto Avanzato	8 carte: 5 comuni, 2 rare, 1 epica	220	t
3	Pacchetto Leggendario	10 carte: 1 leggendaria garantita	500	t
\.


--
-- Data for Name: pack_content; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pack_content (pack_id, rarity_id, card_count) FROM stdin;
1	1	4
1	2	1
2	1	5
2	2	2
2	3	1
3	1	6
3	2	2
3	3	1
3	4	1
\.


--
-- Data for Name: pack_opening; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pack_opening (id, user_id, pack_id, cards, idempotency_key, created_at) FROM stdin;
\.


--
-- Data for Name: rarity; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.rarity (id, name, rank) FROM stdin;
1	Comune	1
2	Rara	2
3	Epica	3
4	Leggendaria	4
\.


--
-- Data for Name: subcard; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.subcard (id, code, name, description, atk_percent, def_percent, vel_percent, crt_percent) FROM stdin;
1	SC01	Guanti pesanti	Colpi più duri, movimenti più lenti.	12	0	-8	0
2	SC02	Corazza leggera	Più protezione al prezzo di un po' di agilità.	0	8	-6	0
3	SC03	Adrenalina	Più colpi critici, guardia più scoperta.	0	-8	0	11
4	SC04	Mirino tattico	Molti più critici, colpi base meno potenti.	-6	0	0	14
5	SC05	Stimolante	Attacco e critico salgono, la difesa cala.	5	-10	0	5
6	SC06	Scudo reattivo	Difesa solida, attacco più trattenuto.	-8	11	0	0
7	SC07	Colpo d'incontro	Più forza e precisione, meno rapidità.	5	0	-6	4
8	SC08	Colpo caricato	Un attacco devastante che lascia esposti.	11	-6	-6	0
9	SC09	Resistenza	Più tenuta, meno colpi critici.	0	7	0	-6
10	SC10	Concentrazione	Più critici e più tenuta, meno rapidità.	0	3	-8	8
11	SC11	Fasce rinforzate	Più robusto e un po' più forte, meno critici.	3	5	0	-8
12	SC12	Allenamento totale	Attacco e difesa migliorano, velocità e critico calano.	3	3	-5	-5
\.


--
-- Data for Name: trade; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.trade (id, sender_id, recipient_id, status, created_at, resolved_at) FROM stdin;
\.


--
-- Data for Name: trade_item; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.trade_item (trade_id, card_id, quantity, side) FROM stdin;
\.


--
-- Data for Name: user_card; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_card (user_id, card_id, quantity) FROM stdin;
1	2	1
1	3	2
1	4	2
1	6	1
1	7	2
1	9	1
1	10	1
1	12	2
1	13	2
1	14	2
1	15	2
1	16	2
1	34	1
1	37	1
1	38	2
1	39	2
1	41	1
1	42	2
1	43	2
1	44	1
1	45	2
1	46	2
1	47	2
1	48	2
1	18	1
1	20	1
1	23	1
1	24	2
1	25	2
1	26	1
1	27	2
1	28	2
1	29	2
1	30	2
1	31	2
1	32	2
1	50	1
1	51	2
1	53	1
1	55	1
1	56	1
1	57	2
1	58	2
1	59	2
1	60	2
1	61	2
1	62	2
1	64	2
1	66	1
1	67	2
1	68	2
1	71	1
1	72	2
1	73	2
1	75	1
1	76	2
1	77	1
1	78	2
1	79	2
1	80	2
2	2	1
2	3	2
2	4	2
2	6	1
2	7	2
2	9	1
2	10	1
2	12	2
2	13	2
2	14	2
2	15	2
2	16	2
2	34	1
2	37	1
2	38	2
2	39	2
2	41	1
2	42	2
2	43	2
2	44	1
2	45	2
2	46	2
2	47	2
2	48	2
2	18	1
2	20	1
2	23	1
2	24	2
2	25	2
2	26	1
2	27	2
2	28	2
2	29	2
2	30	2
2	31	2
2	32	2
2	50	1
2	51	2
2	53	1
2	55	1
2	56	1
2	57	2
2	58	2
2	59	2
2	60	2
2	61	2
2	62	2
2	64	2
2	66	1
2	67	2
2	68	2
2	71	1
2	72	2
2	73	2
2	75	1
2	76	2
2	77	1
2	78	2
2	79	2
2	80	2
3	2	1
3	3	2
3	4	2
3	6	1
3	7	2
3	9	1
3	10	1
3	12	2
3	13	2
3	14	2
3	15	2
3	16	2
3	34	1
3	37	1
3	38	2
3	39	2
3	41	1
3	42	2
3	43	2
3	44	1
3	45	2
3	46	2
3	47	2
3	48	2
3	18	1
3	20	1
3	23	1
3	24	2
3	25	2
3	26	1
3	27	2
3	28	2
3	29	2
3	30	2
3	31	2
3	32	2
3	50	1
3	51	2
3	53	1
3	55	1
3	56	1
3	57	2
3	58	2
3	59	2
3	60	2
3	61	2
3	62	2
3	64	2
3	66	1
3	67	2
3	68	2
3	71	1
3	72	2
3	73	2
3	75	1
3	76	2
3	77	1
3	78	2
3	79	2
3	80	2
4	2	1
4	3	2
4	4	2
4	6	1
4	7	2
4	9	1
4	10	1
4	12	2
4	13	2
4	14	2
4	15	2
4	16	2
4	34	1
4	37	1
4	38	2
4	39	2
4	41	1
4	42	2
4	43	2
4	44	1
4	45	2
4	46	2
4	47	2
4	48	2
4	18	1
4	20	1
4	23	1
4	24	2
4	25	2
4	26	1
4	27	2
4	28	2
4	29	2
4	30	2
4	31	2
4	32	2
4	50	1
4	51	2
4	53	1
4	55	1
4	56	1
4	57	2
4	58	2
4	59	2
4	60	2
4	61	2
4	62	2
4	64	2
4	66	1
4	67	2
4	68	2
4	71	1
4	72	2
4	73	2
4	75	1
4	76	2
4	77	1
4	78	2
4	79	2
4	80	2
\.


--
-- Data for Name: user_effect_card; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_effect_card (user_id, effect_card_id) FROM stdin;
1	14
1	8
1	2
2	12
2	15
2	5
3	8
3	11
3	13
4	9
4	3
4	10
\.


--
-- Name: app_user_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.app_user_id_seq', 4, true);


--
-- Name: card_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.card_id_seq', 80, true);


--
-- Name: credit_transaction_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.credit_transaction_id_seq', 7, true);


--
-- Name: deck_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.deck_id_seq', 4, true);


--
-- Name: effect_card_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.effect_card_id_seq', 15, true);


--
-- Name: friendship_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.friendship_id_seq', 1, true);


--
-- Name: match_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.match_id_seq', 3, true);


--
-- Name: pack_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pack_id_seq', 3, true);


--
-- Name: pack_opening_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pack_opening_id_seq', 1, false);


--
-- Name: subcard_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.subcard_id_seq', 12, true);


--
-- Name: trade_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.trade_id_seq', 1, false);


--
-- Name: app_user app_user_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_user
    ADD CONSTRAINT app_user_email_key UNIQUE (email);


--
-- Name: app_user app_user_nickname_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_user
    ADD CONSTRAINT app_user_nickname_key UNIQUE (nickname);


--
-- Name: app_user app_user_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_user
    ADD CONSTRAINT app_user_pkey PRIMARY KEY (id);


--
-- Name: card card_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.card
    ADD CONSTRAINT card_code_key UNIQUE (code);


--
-- Name: card card_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.card
    ADD CONSTRAINT card_pkey PRIMARY KEY (id);


--
-- Name: credit_transaction credit_transaction_idempotency_key_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.credit_transaction
    ADD CONSTRAINT credit_transaction_idempotency_key_key UNIQUE (idempotency_key);


--
-- Name: credit_transaction credit_transaction_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.credit_transaction
    ADD CONSTRAINT credit_transaction_pkey PRIMARY KEY (id);


--
-- Name: daily_claim daily_claim_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daily_claim
    ADD CONSTRAINT daily_claim_pkey PRIMARY KEY (user_id);


--
-- Name: deck_card deck_card_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deck_card
    ADD CONSTRAINT deck_card_pkey PRIMARY KEY (deck_id, card_id);


--
-- Name: deck_card_subcard deck_card_subcard_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deck_card_subcard
    ADD CONSTRAINT deck_card_subcard_pkey PRIMARY KEY (deck_id, card_id, subcard_id);


--
-- Name: deck_effect deck_effect_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deck_effect
    ADD CONSTRAINT deck_effect_pkey PRIMARY KEY (deck_id, effect_card_id);


--
-- Name: deck deck_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deck
    ADD CONSTRAINT deck_pkey PRIMARY KEY (id);


--
-- Name: deck deck_user_id_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deck
    ADD CONSTRAINT deck_user_id_name_key UNIQUE (user_id, name);


--
-- Name: effect_card effect_card_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.effect_card
    ADD CONSTRAINT effect_card_code_key UNIQUE (code);


--
-- Name: effect_card effect_card_effect_type_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.effect_card
    ADD CONSTRAINT effect_card_effect_type_key UNIQUE (effect_type);


--
-- Name: effect_card effect_card_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.effect_card
    ADD CONSTRAINT effect_card_pkey PRIMARY KEY (id);


--
-- Name: faction faction_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.faction
    ADD CONSTRAINT faction_name_key UNIQUE (name);


--
-- Name: faction faction_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.faction
    ADD CONSTRAINT faction_pkey PRIMARY KEY (id);


--
-- Name: fighter_class fighter_class_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fighter_class
    ADD CONSTRAINT fighter_class_name_key UNIQUE (name);


--
-- Name: fighter_class fighter_class_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fighter_class
    ADD CONSTRAINT fighter_class_pkey PRIMARY KEY (id);


--
-- Name: flyway_schema_history flyway_schema_history_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flyway_schema_history
    ADD CONSTRAINT flyway_schema_history_pk PRIMARY KEY (installed_rank);


--
-- Name: friendship friendship_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friendship
    ADD CONSTRAINT friendship_pkey PRIMARY KEY (id);


--
-- Name: match match_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.match
    ADD CONSTRAINT match_pkey PRIMARY KEY (id);


--
-- Name: pack_content pack_content_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pack_content
    ADD CONSTRAINT pack_content_pkey PRIMARY KEY (pack_id, rarity_id);


--
-- Name: pack pack_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pack
    ADD CONSTRAINT pack_name_key UNIQUE (name);


--
-- Name: pack_opening pack_opening_idempotency_key_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pack_opening
    ADD CONSTRAINT pack_opening_idempotency_key_key UNIQUE (idempotency_key);


--
-- Name: pack_opening pack_opening_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pack_opening
    ADD CONSTRAINT pack_opening_pkey PRIMARY KEY (id);


--
-- Name: pack pack_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pack
    ADD CONSTRAINT pack_pkey PRIMARY KEY (id);


--
-- Name: rarity rarity_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rarity
    ADD CONSTRAINT rarity_name_key UNIQUE (name);


--
-- Name: rarity rarity_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rarity
    ADD CONSTRAINT rarity_pkey PRIMARY KEY (id);


--
-- Name: rarity rarity_rank_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rarity
    ADD CONSTRAINT rarity_rank_key UNIQUE (rank);


--
-- Name: subcard subcard_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subcard
    ADD CONSTRAINT subcard_code_key UNIQUE (code);


--
-- Name: subcard subcard_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subcard
    ADD CONSTRAINT subcard_pkey PRIMARY KEY (id);


--
-- Name: trade_item trade_item_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trade_item
    ADD CONSTRAINT trade_item_pkey PRIMARY KEY (trade_id, card_id, side);


--
-- Name: trade trade_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trade
    ADD CONSTRAINT trade_pkey PRIMARY KEY (id);


--
-- Name: user_card user_card_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_card
    ADD CONSTRAINT user_card_pkey PRIMARY KEY (user_id, card_id);


--
-- Name: user_effect_card user_effect_card_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_effect_card
    ADD CONSTRAINT user_effect_card_pkey PRIMARY KEY (user_id, effect_card_id);


--
-- Name: flyway_schema_history_s_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX flyway_schema_history_s_idx ON public.flyway_schema_history USING btree (success);


--
-- Name: friendship_pair_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX friendship_pair_key ON public.friendship USING btree (LEAST(requester_id, addressee_id), GREATEST(requester_id, addressee_id));


--
-- Name: idx_card_faction; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_card_faction ON public.card USING btree (faction_id);


--
-- Name: idx_card_rarity; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_card_rarity ON public.card USING btree (rarity_id);


--
-- Name: idx_credit_transaction_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_credit_transaction_user ON public.credit_transaction USING btree (user_id);


--
-- Name: idx_deck_card_card; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_deck_card_card ON public.deck_card USING btree (card_id);


--
-- Name: idx_match_challenger; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_match_challenger ON public.match USING btree (challenger_id);


--
-- Name: idx_match_opponent; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_match_opponent ON public.match USING btree (opponent_id);


--
-- Name: idx_pack_opening_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pack_opening_user ON public.pack_opening USING btree (user_id);


--
-- Name: idx_trade_recipient; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_trade_recipient ON public.trade USING btree (recipient_id);


--
-- Name: idx_trade_sender; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_trade_sender ON public.trade USING btree (sender_id);


--
-- Name: idx_user_card_card; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_card_card ON public.user_card USING btree (card_id);


--
-- Name: card card_class_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.card
    ADD CONSTRAINT card_class_id_fkey FOREIGN KEY (class_id) REFERENCES public.fighter_class(id);


--
-- Name: card card_faction_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.card
    ADD CONSTRAINT card_faction_id_fkey FOREIGN KEY (faction_id) REFERENCES public.faction(id);


--
-- Name: card card_rarity_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.card
    ADD CONSTRAINT card_rarity_id_fkey FOREIGN KEY (rarity_id) REFERENCES public.rarity(id);


--
-- Name: credit_transaction credit_transaction_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.credit_transaction
    ADD CONSTRAINT credit_transaction_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id);


--
-- Name: daily_claim daily_claim_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daily_claim
    ADD CONSTRAINT daily_claim_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id);


--
-- Name: deck_card deck_card_card_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deck_card
    ADD CONSTRAINT deck_card_card_id_fkey FOREIGN KEY (card_id) REFERENCES public.card(id);


--
-- Name: deck_card deck_card_deck_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deck_card
    ADD CONSTRAINT deck_card_deck_id_fkey FOREIGN KEY (deck_id) REFERENCES public.deck(id) ON DELETE CASCADE;


--
-- Name: deck_card_subcard deck_card_subcard_deck_id_card_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deck_card_subcard
    ADD CONSTRAINT deck_card_subcard_deck_id_card_id_fkey FOREIGN KEY (deck_id, card_id) REFERENCES public.deck_card(deck_id, card_id) ON DELETE CASCADE;


--
-- Name: deck_card_subcard deck_card_subcard_subcard_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deck_card_subcard
    ADD CONSTRAINT deck_card_subcard_subcard_id_fkey FOREIGN KEY (subcard_id) REFERENCES public.subcard(id);


--
-- Name: deck_effect deck_effect_deck_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deck_effect
    ADD CONSTRAINT deck_effect_deck_id_fkey FOREIGN KEY (deck_id) REFERENCES public.deck(id) ON DELETE CASCADE;


--
-- Name: deck_effect deck_effect_effect_card_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deck_effect
    ADD CONSTRAINT deck_effect_effect_card_id_fkey FOREIGN KEY (effect_card_id) REFERENCES public.effect_card(id);


--
-- Name: deck deck_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deck
    ADD CONSTRAINT deck_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id);


--
-- Name: friendship friendship_addressee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friendship
    ADD CONSTRAINT friendship_addressee_id_fkey FOREIGN KEY (addressee_id) REFERENCES public.app_user(id);


--
-- Name: friendship friendship_requester_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friendship
    ADD CONSTRAINT friendship_requester_id_fkey FOREIGN KEY (requester_id) REFERENCES public.app_user(id);


--
-- Name: match match_challenger_deck_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.match
    ADD CONSTRAINT match_challenger_deck_id_fkey FOREIGN KEY (challenger_deck_id) REFERENCES public.deck(id) ON DELETE SET NULL;


--
-- Name: match match_challenger_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.match
    ADD CONSTRAINT match_challenger_id_fkey FOREIGN KEY (challenger_id) REFERENCES public.app_user(id);


--
-- Name: match match_opponent_deck_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.match
    ADD CONSTRAINT match_opponent_deck_id_fkey FOREIGN KEY (opponent_deck_id) REFERENCES public.deck(id) ON DELETE SET NULL;


--
-- Name: match match_opponent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.match
    ADD CONSTRAINT match_opponent_id_fkey FOREIGN KEY (opponent_id) REFERENCES public.app_user(id);


--
-- Name: match match_winner_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.match
    ADD CONSTRAINT match_winner_id_fkey FOREIGN KEY (winner_id) REFERENCES public.app_user(id);


--
-- Name: pack_content pack_content_pack_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pack_content
    ADD CONSTRAINT pack_content_pack_id_fkey FOREIGN KEY (pack_id) REFERENCES public.pack(id) ON DELETE CASCADE;


--
-- Name: pack_content pack_content_rarity_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pack_content
    ADD CONSTRAINT pack_content_rarity_id_fkey FOREIGN KEY (rarity_id) REFERENCES public.rarity(id);


--
-- Name: pack_opening pack_opening_pack_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pack_opening
    ADD CONSTRAINT pack_opening_pack_id_fkey FOREIGN KEY (pack_id) REFERENCES public.pack(id);


--
-- Name: pack_opening pack_opening_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pack_opening
    ADD CONSTRAINT pack_opening_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id);


--
-- Name: trade_item trade_item_card_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trade_item
    ADD CONSTRAINT trade_item_card_id_fkey FOREIGN KEY (card_id) REFERENCES public.card(id);


--
-- Name: trade_item trade_item_trade_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trade_item
    ADD CONSTRAINT trade_item_trade_id_fkey FOREIGN KEY (trade_id) REFERENCES public.trade(id) ON DELETE CASCADE;


--
-- Name: trade trade_recipient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trade
    ADD CONSTRAINT trade_recipient_id_fkey FOREIGN KEY (recipient_id) REFERENCES public.app_user(id);


--
-- Name: trade trade_sender_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trade
    ADD CONSTRAINT trade_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES public.app_user(id);


--
-- Name: user_card user_card_card_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_card
    ADD CONSTRAINT user_card_card_id_fkey FOREIGN KEY (card_id) REFERENCES public.card(id);


--
-- Name: user_card user_card_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_card
    ADD CONSTRAINT user_card_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id);


--
-- Name: user_effect_card user_effect_card_effect_card_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_effect_card
    ADD CONSTRAINT user_effect_card_effect_card_id_fkey FOREIGN KEY (effect_card_id) REFERENCES public.effect_card(id);


--
-- Name: user_effect_card user_effect_card_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_effect_card
    ADD CONSTRAINT user_effect_card_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id);


--
-- PostgreSQL database dump complete
--

\unrestrict yDOEZo8WPNdXk0pZJhU2mJeOjNWsADx57b2l1BSSeplLEkPgrNECc4pAkpvTOeJ

