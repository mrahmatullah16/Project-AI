--
-- PostgreSQL database dump
--

\restrict Yf1JNLzEbBc7EXIEDUegozA4FzMMaGATg7sD9t0D3TtBJe9c8dDjqfHIezJ0fPI

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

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
-- Name: analysis_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.analysis_history (
    id integer NOT NULL,
    product_id integer,
    filename character varying(255) NOT NULL,
    model character varying(100),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    user_id bigint
);


--
-- Name: analysis_history_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.analysis_history_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: analysis_history_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.analysis_history_id_seq OWNED BY public.analysis_history.id;


--
-- Name: chat_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.chat_messages (
    id integer NOT NULL,
    product_id integer,
    role character varying(20) NOT NULL,
    message text NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    session_id character varying(100),
    user_id bigint
);


--
-- Name: chat_messages_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.chat_messages_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: chat_messages_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.chat_messages_id_seq OWNED BY public.chat_messages.id;


--
-- Name: product_knowledge; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_knowledge (
    id bigint NOT NULL,
    catalog_id bigint NOT NULL,
    topic text NOT NULL,
    question text NOT NULL,
    answer text NOT NULL,
    source_name text,
    source_url text,
    verified_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: product_knowledge_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.product_knowledge_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: product_knowledge_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.product_knowledge_id_seq OWNED BY public.product_knowledge.id;


--
-- Name: products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.products (
    id integer NOT NULL,
    product_name character varying(255) NOT NULL,
    brand character varying(150),
    category character varying(100),
    description text,
    packaging_info text,
    raw_analysis text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    user_id bigint,
    catalog_id bigint,
    composition_info text,
    nutrition_info text,
    usage_instructions text,
    storage_instructions text,
    source_url text,
    data_status text
);


--
-- Name: products_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.products_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: products_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.products_id_seq OWNED BY public.products.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    name character varying(100) NOT NULL,
    email character varying(254) NOT NULL,
    password_hash text NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: yolo_product_catalog; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.yolo_product_catalog (
    id bigint NOT NULL,
    class_name text NOT NULL,
    product_name text NOT NULL,
    brand text NOT NULL,
    category text NOT NULL,
    description text DEFAULT 'Informasi belum tersedia.'::text NOT NULL,
    packaging_info text DEFAULT 'Informasi kemasan belum tersedia.'::text NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    product_type text DEFAULT 'general'::text NOT NULL,
    specifications jsonb DEFAULT '{}'::jsonb NOT NULL,
    source_name text,
    source_url text,
    verified_at timestamp with time zone
);


--
-- Name: yolo_product_catalog_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.yolo_product_catalog_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: yolo_product_catalog_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.yolo_product_catalog_id_seq OWNED BY public.yolo_product_catalog.id;


--
-- Name: analysis_history id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analysis_history ALTER COLUMN id SET DEFAULT nextval('public.analysis_history_id_seq'::regclass);


--
-- Name: chat_messages id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages ALTER COLUMN id SET DEFAULT nextval('public.chat_messages_id_seq'::regclass);


--
-- Name: product_knowledge id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_knowledge ALTER COLUMN id SET DEFAULT nextval('public.product_knowledge_id_seq'::regclass);


--
-- Name: products id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products ALTER COLUMN id SET DEFAULT nextval('public.products_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Name: yolo_product_catalog id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.yolo_product_catalog ALTER COLUMN id SET DEFAULT nextval('public.yolo_product_catalog_id_seq'::regclass);


--
-- Data for Name: product_knowledge; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_knowledge (id, catalog_id, topic, question, answer, source_name, source_url, verified_at, created_at) FROM stdin;
1	1	deskripsi	Apa itu Aqua 600ml?	AQUA 600ml merupakan air minum dalam kemasan dari merek AQUA. Produk ini termasuk kategori air mineral yang dapat dikonsumsi sebagai kebutuhan hidrasi sehari-hari.	\N	\N	\N	2026-12-15 00:01:27.91685+07
2	2	deskripsi	Apa itu Chitato Sapi 35gr?	Chitato Sapi merupakan camilan keripik kentang dengan varian rasa sapi sesuai nama kelas deteksi. Produk dikenal dengan karakter keripik kentang bergelombang dan tekstur renyah.	\N	\N	\N	2026-12-15 00:01:27.91685+07
3	3	deskripsi	Apa itu Chitato Sapi 68gr?	Chitato Sapi merupakan camilan keripik kentang dengan varian rasa sapi sesuai nama kelas deteksi. Produk memiliki karakter potongan kentang bergelombang dengan tekstur renyah.	\N	\N	\N	2026-12-15 00:01:27.91685+07
4	4	deskripsi	Apa itu Closeup?	Closeup merupakan produk perawatan gigi dan mulut. Pasta gigi digunakan untuk membantu membersihkan gigi sebagai bagian dari rutinitas kebersihan mulut.	\N	\N	\N	2026-12-15 00:01:27.91685+07
5	5	deskripsi	Apa itu Coca-Cola?	Coca-Cola Original merupakan minuman ringan berkarbonasi dengan rasa kola. Produk tersedia dalam beberapa pilihan kemasan dan ukuran.	Coca-Cola	https://www.coca-cola.com/id/id/brands/coca-cola	\N	2026-12-15 00:01:27.91685+07
6	24	deskripsi	Apa itu Ultramilk Coklat 125ml?	Ultra Milk Cokelat merupakan minuman susu UHT dengan rasa cokelat. Produk diproses menggunakan teknologi UHT dan dikemas secara aseptik.	Ultra Jaya	https://www.ultrajaya.co.id/	\N	2026-12-15 00:01:27.91685+07
7	25	deskripsi	Apa itu Ultramilk Strawberry?	Ultra Milk Strawberry merupakan minuman susu UHT dengan rasa stroberi. Produk diproses menggunakan teknologi UHT dan dikemas secara aseptik.	Ultra Jaya	https://www.ultrajaya.co.id/	\N	2026-12-15 00:01:27.91685+07
8	6	deskripsi	Apa itu Fanta?	Fanta merupakan merek minuman ringan berkarbonasi dengan berbagai pilihan rasa buah. Varian rasa perlu dicocokkan dengan produk yang terdeteksi.	Coca-Cola	https://www.coca-cola.com/id/id/brands/fanta	\N	2026-12-15 00:01:27.91685+07
9	7	deskripsi	Apa itu Head and Shoulders?	Head & Shoulders merupakan merek produk perawatan rambut dan kulit kepala. Rangkaian produknya memiliki beberapa varian sampo dengan formula yang dapat berbeda.	\N	\N	\N	2026-12-15 00:01:27.91685+07
10	8	deskripsi	Apa itu Indomie Ayam Bawang?	Indomie Ayam Bawang merupakan mi instan dengan cita rasa ayam dan bawang. Produk disiapkan menjadi hidangan mi kuah menggunakan bumbu yang tersedia dalam kemasan.	Indomie	https://www.indomie.com/products	\N	2026-12-15 00:01:27.91685+07
11	9	deskripsi	Apa itu Indomie Goreng?	Indomie Goreng merupakan produk mi instan tanpa kuah. Mi yang telah dimasak dan ditiriskan dicampurkan dengan bumbu serta pelengkap yang tersedia dalam kemasan.	Indomie	https://www.indomie.com/products	\N	2026-12-15 00:01:27.91685+07
12	10	deskripsi	Apa itu Le Minerale 600ml?	Le Minerale merupakan air minum dalam kemasan yang menurut produsennya berasal dari pegunungan terpilih. Air dikemas menggunakan teknologi Mineral Protection System.	Le Minerale	https://www.leminerale.com/product	\N	2026-12-15 00:01:27.91685+07
13	11	deskripsi	Apa itu Mie Sedaap?	Mie Sedaap merupakan produk mi instan yang tersedia dalam berbagai varian rasa dan jenis sajian. Varian perlu dipastikan dari kemasan yang terdeteksi.	Wings Food	\N	\N	2026-12-15 00:01:27.91685+07
14	12	deskripsi	Apa itu Milo 110ml?	MILO 110 ml merupakan minuman siap konsumsi dengan perpaduan susu, malt, dan cokelat. Produk tersedia dalam kemasan UHT.	MILO	https://www.milo.co.id/produk/milo-uht-36x110ml	\N	2026-12-15 00:01:27.91685+07
15	13	deskripsi	Apa itu Pepsodent?	Pepsodent merupakan merek produk perawatan gigi dan mulut. Pasta gigi digunakan untuk membantu membersihkan gigi sebagai bagian dari kebiasaan menyikat gigi.	\N	\N	\N	2026-12-15 00:01:27.91685+07
16	14	deskripsi	Apa itu Potabee?	Potabee merupakan produk camilan berbahan dasar kentang. Varian rasa dan karakter produk perlu dicocokkan dengan kemasan yang terdeteksi.	\N	\N	\N	2026-12-15 00:01:27.91685+07
17	15	deskripsi	Apa itu Sabun Lifebuoy?	Lifebuoy merupakan merek produk kebersihan tubuh. Produk sabunnya digunakan untuk membersihkan tubuh, sedangkan formula berbeda menurut varian.	Lifebuoy	\N	\N	2026-12-15 00:01:27.91685+07
18	16	deskripsi	Apa itu Sariwangi Original?	SariWangi Original merupakan produk teh untuk diseduh menjadi minuman. Produk dapat disajikan sebagai minuman panas maupun dingin.	SariWangi	https://www.tehsariwangi.com/	\N	2026-12-15 00:01:27.91685+07
19	17	deskripsi	Apa itu Shampo Dove?	Dove merupakan merek produk perawatan rambut. Rangkaian sampo Dove memiliki varian untuk kebutuhan rambut berbeda.	Dove	https://www.dove.com/id/	\N	2026-12-15 00:01:27.91685+07
20	18	deskripsi	Apa itu SilverQueen Chunky Bar?	SilverQueen Chunky Bar merupakan produk cokelat batangan. Karakter, jenis cokelat, dan bahan tambahan harus dicocokkan dengan varian pada label.	\N	\N	\N	2026-12-15 00:01:27.91685+07
21	19	deskripsi	Apa itu Sprite?	Sprite merupakan minuman ringan berkarbonasi dengan karakter rasa lemon dan jeruk nipis.	Coca-Cola	https://www.coca-cola.com/id/id/brands/sprite	\N	2026-12-15 00:01:27.91685+07
22	20	deskripsi	Apa itu Teh Kepala Djenggot?	Teh Kepala Djenggot merupakan produk minuman teh. Jenis daun teh dan karakter rasa perlu dicocokkan dengan informasi pada kemasan.	\N	\N	\N	2026-12-15 00:01:27.91685+07
23	21	deskripsi	Apa itu Tisu Nice?	Nice merupakan merek produk tisu untuk kebutuhan kebersihan sehari-hari. Jenis dan fungsi tisu perlu dicocokkan dengan produk yang terdeteksi.	\N	\N	\N	2026-12-15 00:01:27.91685+07
24	22	deskripsi	Apa itu Tisu Paseo?	Paseo merupakan merek produk tisu untuk kebutuhan kebersihan sehari-hari. Produk memiliki jenis dan fungsi yang berbeda sesuai lini produknya.	\N	\N	\N	2026-12-15 00:01:27.91685+07
25	23	deskripsi	Apa itu Ultramilk 250ml?	Ultra Milk merupakan produk susu cair yang diproses menggunakan teknologi Ultra High Temperature atau UHT. Varian rasa harus dicocokkan dengan label produk.	Ultra Jaya	https://www.ultrajaya.co.id/	\N	2026-12-15 00:01:27.91685+07
26	1	kemasan	Bagaimana informasi kemasan Aqua 600ml?	Dikemas dalam botol air mineral dengan volume 600 ml sesuai kelas dataset.	\N	\N	\N	2026-12-15 00:01:27.91685+07
27	2	kemasan	Bagaimana informasi kemasan Chitato Sapi 35gr?	Kemasan camilan dengan berat bersih 35 gram sesuai kelas dataset.	\N	\N	\N	2026-12-15 00:01:27.91685+07
28	3	kemasan	Bagaimana informasi kemasan Chitato Sapi 68gr?	Kemasan camilan dengan berat bersih 68 gram sesuai kelas dataset.	\N	\N	\N	2026-12-15 00:01:27.91685+07
29	4	kemasan	Bagaimana informasi kemasan Closeup?	Umumnya dikemas dalam tube pasta gigi. Ukuran dan varian mengikuti produk yang terdeteksi.	\N	\N	\N	2026-12-15 00:01:27.91685+07
30	5	kemasan	Bagaimana informasi kemasan Coca-Cola?	Tersedia dalam kemasan botol PET maupun kaleng. Ukuran mengikuti produk yang diperiksa.	Coca-Cola	https://www.coca-cola.com/id/id/brands/coca-cola	\N	2026-12-15 00:01:27.91685+07
31	24	kemasan	Bagaimana informasi kemasan Ultramilk Coklat 125ml?	Kemasan karton aseptik dengan volume 125 ml sesuai kelas dataset.	Ultra Jaya	https://www.ultrajaya.co.id/	\N	2026-12-15 00:01:27.91685+07
70	18	komposisi	Apa komposisi SilverQueen Chunky Bar?	Komposisi, jenis kacang, kandungan susu, dan bahan tambahan harus diperiksa pada label.	\N	\N	\N	2026-12-15 00:01:27.91685+07
32	25	kemasan	Bagaimana informasi kemasan Ultramilk Strawberry?	Kemasan karton aseptik. Volume mengikuti angka pada kemasan yang terdeteksi.	Ultra Jaya	https://www.ultrajaya.co.id/	\N	2026-12-15 00:01:27.91685+07
33	6	kemasan	Bagaimana informasi kemasan Fanta?	Tersedia dalam beberapa pilihan botol dan ukuran. Detail mengikuti kemasan aktual.	Coca-Cola	https://www.coca-cola.com/id/id/brands/fanta	\N	2026-12-15 00:01:27.91685+07
34	7	kemasan	Bagaimana informasi kemasan Head and Shoulders?	Umumnya menggunakan kemasan botol atau sachet. Ukuran dan varian perlu dicocokkan dengan label.	\N	\N	\N	2026-12-15 00:01:27.91685+07
35	8	kemasan	Bagaimana informasi kemasan Indomie Ayam Bawang?	Umumnya berupa bungkus mi instan yang berisi mi kering dan sachet bumbu. Berat bersih mengikuti label.	Indomie	https://www.indomie.com/products	\N	2026-12-15 00:01:27.91685+07
36	9	kemasan	Bagaimana informasi kemasan Indomie Goreng?	Umumnya berupa bungkus mi instan berisi mi kering dan sachet bumbu serta pelengkap.	Indomie	https://www.indomie.com/products	\N	2026-12-15 00:01:27.91685+07
37	10	kemasan	Bagaimana informasi kemasan Le Minerale 600ml?	Botol air mineral dengan volume 600 ml sesuai kelas dataset.	Le Minerale	https://www.leminerale.com/product	\N	2026-12-15 00:01:27.91685+07
38	11	kemasan	Bagaimana informasi kemasan Mie Sedaap?	Umumnya berupa kemasan mi instan yang berisi mi kering dan bumbu. Ukuran mengikuti kemasan aktual.	Wings Food	\N	\N	2026-12-15 00:01:27.91685+07
39	12	kemasan	Bagaimana informasi kemasan Milo 110ml?	Kemasan karton minuman UHT dengan volume 110 ml sesuai kelas dataset.	MILO	https://www.milo.co.id/produk/milo-uht-36x110ml	\N	2026-12-15 00:01:27.91685+07
40	13	kemasan	Bagaimana informasi kemasan Pepsodent?	Umumnya menggunakan tube pasta gigi. Ukuran dan varian mengikuti produk yang terdeteksi.	\N	\N	\N	2026-12-15 00:01:27.91685+07
41	14	kemasan	Bagaimana informasi kemasan Potabee?	Kemasan camilan siap santap. Berat bersih mengikuti informasi pada label.	\N	\N	\N	2026-12-15 00:01:27.91685+07
42	15	kemasan	Bagaimana informasi kemasan Sabun Lifebuoy?	Dapat berupa sabun batang atau sabun cair. Bentuk dan ukuran harus dicocokkan dengan kemasan.	Lifebuoy	\N	\N	2026-12-15 00:01:27.91685+07
43	16	kemasan	Bagaimana informasi kemasan Sariwangi Original?	Produk teh dapat tersedia dalam bentuk teh celup. Jumlah kantong dan berat bersih mengikuti kemasan.	SariWangi	https://www.tehsariwangi.com/	\N	2026-12-15 00:01:27.91685+07
44	17	kemasan	Bagaimana informasi kemasan Shampo Dove?	Umumnya berupa botol atau kemasan sachet. Ukuran dan varian mengikuti label produk.	Dove	https://www.dove.com/id/	\N	2026-12-15 00:01:27.91685+07
45	18	kemasan	Bagaimana informasi kemasan SilverQueen Chunky Bar?	Dikemas dalam bentuk cokelat batangan. Berat bersih mengikuti kemasan aktual.	\N	\N	\N	2026-12-15 00:01:27.91685+07
46	19	kemasan	Bagaimana informasi kemasan Sprite?	Tersedia dalam kemasan botol PET dan kaleng dengan beberapa pilihan ukuran.	Coca-Cola	https://www.coca-cola.com/id/id/brands/sprite	\N	2026-12-15 00:01:27.91685+07
47	20	kemasan	Bagaimana informasi kemasan Teh Kepala Djenggot?	Bentuk kemasan, berat bersih, dan jenis teh mengikuti produk yang diperiksa.	\N	\N	\N	2026-12-15 00:01:27.91685+07
48	21	kemasan	Bagaimana informasi kemasan Tisu Nice?	Jumlah lembar, lapisan, ukuran, dan jenis tisu mengikuti keterangan pada bungkus.	\N	\N	\N	2026-12-15 00:01:27.91685+07
49	22	kemasan	Bagaimana informasi kemasan Tisu Paseo?	Jenis tisu, jumlah lembar, lapisan, dan ukuran mengikuti keterangan pada kemasan.	\N	\N	\N	2026-12-15 00:01:27.91685+07
50	23	kemasan	Bagaimana informasi kemasan Ultramilk 250ml?	Kemasan karton aseptik dengan volume 250 ml sesuai kelas dataset.	Ultra Jaya	https://www.ultrajaya.co.id/	\N	2026-12-15 00:01:27.91685+07
51	1	komposisi	Apa komposisi Aqua 600ml?	Kandungan mineral spesifik perlu diperiksa pada label botol.	\N	\N	\N	2026-12-15 00:01:27.91685+07
52	2	komposisi	Apa komposisi Chitato Sapi 35gr?	Komposisi dan bahan tambahan perlu diperiksa pada label varian rasa sapi.	\N	\N	\N	2026-12-15 00:01:27.91685+07
53	3	komposisi	Apa komposisi Chitato Sapi 68gr?	Komposisi dan bahan tambahan perlu diperiksa pada label varian rasa sapi.	\N	\N	\N	2026-12-15 00:01:27.91685+07
54	4	komposisi	Apa komposisi Closeup?	Komposisi dan kandungan fluoride berbeda menurut varian. Periksa label.	\N	\N	\N	2026-12-15 00:01:27.91685+07
55	5	komposisi	Apa komposisi Coca-Cola?	Komposisi lengkap harus dicocokkan dengan label Coca-Cola pada kemasan.	Coca-Cola	https://www.coca-cola.com/id/id/brands/coca-cola	\N	2026-12-15 00:01:27.91685+07
56	24	komposisi	Apa komposisi Ultramilk Coklat 125ml?	Komposisi susu, gula, kakao, penstabil, dan perisa harus dicocokkan dengan label aktual.	Ultra Jaya	https://www.ultrajaya.co.id/	\N	2026-12-15 00:01:27.91685+07
57	25	komposisi	Apa komposisi Ultramilk Strawberry?	Komposisi susu, gula, bahan stroberi, dan perisa harus dicocokkan dengan label aktual.	Ultra Jaya	https://www.ultrajaya.co.id/	\N	2026-12-15 00:01:27.91685+07
58	6	komposisi	Apa komposisi Fanta?	Komposisi berbeda menurut varian rasa. Periksa label produk.	Coca-Cola	https://www.coca-cola.com/id/id/brands/fanta	\N	2026-12-15 00:01:27.91685+07
59	7	komposisi	Apa komposisi Head and Shoulders?	Daftar bahan dan bahan aktif berbeda antarvarian. Periksa label.	\N	\N	\N	2026-12-15 00:01:27.91685+07
60	8	komposisi	Apa komposisi Indomie Ayam Bawang?	Komposisi mi dan bumbu perlu diperiksa pada label varian Ayam Bawang.	Indomie	https://www.indomie.com/products	\N	2026-12-15 00:01:27.91685+07
61	9	komposisi	Apa komposisi Indomie Goreng?	Komposisi mi, bumbu, dan informasi alergen perlu dicocokkan dengan label kemasan.	Indomie	https://www.indomie.com/products	\N	2026-12-15 00:01:27.91685+07
62	10	komposisi	Apa komposisi Le Minerale 600ml?	Kadar kalsium, magnesium, natrium, dan mineral lainnya harus mengikuti label botol aktual.	Le Minerale	https://www.leminerale.com/product	\N	2026-12-15 00:01:27.91685+07
63	11	komposisi	Apa komposisi Mie Sedaap?	Komposisi dan alergen berbeda menurut varian. Periksa label.	Wings Food	\N	\N	2026-12-15 00:01:27.91685+07
64	12	komposisi	Apa komposisi Milo 110ml?	Komposisi lengkap perlu dicocokkan dengan label kemasan MILO.	MILO	https://www.milo.co.id/produk/milo-uht-36x110ml	\N	2026-12-15 00:01:27.91685+07
65	13	komposisi	Apa komposisi Pepsodent?	Komposisi dan kandungan bahan aktif dapat berbeda antarvarian. Periksa label.	\N	\N	\N	2026-12-15 00:01:27.91685+07
66	14	komposisi	Apa komposisi Potabee?	Komposisi bahan, bumbu, dan alergen perlu diperiksa pada label.	\N	\N	\N	2026-12-15 00:01:27.91685+07
67	15	komposisi	Apa komposisi Sabun Lifebuoy?	Komposisi dan bahan aktif berbeda menurut bentuk dan varian produk.	Lifebuoy	\N	\N	2026-12-15 00:01:27.91685+07
68	16	komposisi	Apa komposisi Sariwangi Original?	Komposisi dan jenis daun teh mengikuti informasi pada label produk.	SariWangi	https://www.tehsariwangi.com/	\N	2026-12-15 00:01:27.91685+07
69	17	komposisi	Apa komposisi Shampo Dove?	Bahan dan formula berbeda menurut varian sampo Dove. Periksa daftar ingredients.	Dove	https://www.dove.com/id/	\N	2026-12-15 00:01:27.91685+07
71	19	komposisi	Apa komposisi Sprite?	Komposisi harus dicocokkan dengan varian Sprite yang tertera pada kemasan.	Coca-Cola	https://www.coca-cola.com/id/id/brands/sprite	\N	2026-12-15 00:01:27.91685+07
72	20	komposisi	Apa komposisi Teh Kepala Djenggot?	Daftar komposisi perlu diperiksa pada label kemasan.	\N	\N	\N	2026-12-15 00:01:27.91685+07
73	21	komposisi	Apa komposisi Tisu Nice?	Informasi bahan serat belum diverifikasi dari label produsen.	\N	\N	\N	2026-12-15 00:01:27.91685+07
74	22	komposisi	Apa komposisi Tisu Paseo?	Informasi bahan serat belum diverifikasi dari label produsen.	\N	\N	\N	2026-12-15 00:01:27.91685+07
75	23	komposisi	Apa komposisi Ultramilk 250ml?	Komposisi lengkap belum dipastikan karena varian produk perlu dicocokkan dengan label.	Ultra Jaya	https://www.ultrajaya.co.id/	\N	2026-12-15 00:01:27.91685+07
76	1	penyimpanan	Bagaimana cara menyimpan Aqua 600ml?	Simpan dalam kondisi tertutup di tempat bersih dan jauh dari panas langsung.	\N	\N	\N	2026-12-15 00:01:27.91685+07
77	2	penyimpanan	Bagaimana cara menyimpan Chitato Sapi 35gr?	Simpan di tempat kering dan sejuk. Tutup kembali setelah dibuka.	\N	\N	\N	2026-12-15 00:01:27.91685+07
78	3	penyimpanan	Bagaimana cara menyimpan Chitato Sapi 68gr?	Simpan di tempat kering dan sejuk. Tutup kembali setelah dibuka.	\N	\N	\N	2026-12-15 00:01:27.91685+07
79	4	penyimpanan	Bagaimana cara menyimpan Closeup?	Tutup tube setelah digunakan dan simpan di tempat bersih.	\N	\N	\N	2026-12-15 00:01:27.91685+07
80	5	penyimpanan	Bagaimana cara menyimpan Coca-Cola?	Simpan sesuai petunjuk kemasan. Tutup kembali setelah dibuka.	Coca-Cola	https://www.coca-cola.com/id/id/brands/coca-cola	\N	2026-12-15 00:01:27.91685+07
81	24	penyimpanan	Bagaimana cara menyimpan Ultramilk Coklat 125ml?	Simpan sebelum dibuka sesuai petunjuk kemasan. Setelah dibuka, simpan dalam lemari pendingin.	Ultra Jaya	https://www.ultrajaya.co.id/	\N	2026-12-15 00:01:27.91685+07
82	25	penyimpanan	Bagaimana cara menyimpan Ultramilk Strawberry?	Simpan sebelum dibuka sesuai petunjuk kemasan. Setelah dibuka, simpan dalam lemari pendingin.	Ultra Jaya	https://www.ultrajaya.co.id/	\N	2026-12-15 00:01:27.91685+07
83	6	penyimpanan	Bagaimana cara menyimpan Fanta?	Simpan sesuai petunjuk kemasan dan tutup kembali setelah dibuka.	Coca-Cola	https://www.coca-cola.com/id/id/brands/fanta	\N	2026-12-15 00:01:27.91685+07
84	7	penyimpanan	Bagaimana cara menyimpan Head and Shoulders?	Tutup kemasan setelah digunakan dan simpan di tempat kering.	\N	\N	\N	2026-12-15 00:01:27.91685+07
85	8	penyimpanan	Bagaimana cara menyimpan Indomie Ayam Bawang?	Simpan di tempat kering dan sejuk serta terhindar dari kelembapan.	Indomie	https://www.indomie.com/products	\N	2026-12-15 00:01:27.91685+07
86	9	penyimpanan	Bagaimana cara menyimpan Indomie Goreng?	Simpan di tempat kering dan sejuk serta hindari kelembapan.	Indomie	https://www.indomie.com/products	\N	2026-12-15 00:01:27.91685+07
87	10	penyimpanan	Bagaimana cara menyimpan Le Minerale 600ml?	Simpan dalam kondisi tertutup dan jauh dari panas langsung.	Le Minerale	https://www.leminerale.com/product	\N	2026-12-15 00:01:27.91685+07
88	11	penyimpanan	Bagaimana cara menyimpan Mie Sedaap?	Simpan di tempat kering dan sejuk.	Wings Food	\N	\N	2026-12-15 00:01:27.91685+07
89	12	penyimpanan	Bagaimana cara menyimpan Milo 110ml?	Simpan sesuai petunjuk pada kemasan.	MILO	https://www.milo.co.id/produk/milo-uht-36x110ml	\N	2026-12-15 00:01:27.91685+07
90	13	penyimpanan	Bagaimana cara menyimpan Pepsodent?	Tutup kemasan setelah digunakan dan simpan di tempat kering.	\N	\N	\N	2026-12-15 00:01:27.91685+07
91	14	penyimpanan	Bagaimana cara menyimpan Potabee?	Simpan di tempat kering dan sejuk serta tutup kemasan setelah dibuka.	\N	\N	\N	2026-12-15 00:01:27.91685+07
92	15	penyimpanan	Bagaimana cara menyimpan Sabun Lifebuoy?	Simpan sesuai petunjuk kemasan dan jaga produk tetap bersih.	Lifebuoy	\N	\N	2026-12-15 00:01:27.91685+07
93	16	penyimpanan	Bagaimana cara menyimpan Sariwangi Original?	Simpan dalam kemasan tertutup di tempat kering.	SariWangi	https://www.tehsariwangi.com/	\N	2026-12-15 00:01:27.91685+07
94	17	penyimpanan	Bagaimana cara menyimpan Shampo Dove?	Tutup kemasan setelah digunakan dan simpan di tempat kering.	Dove	https://www.dove.com/id/	\N	2026-12-15 00:01:27.91685+07
95	18	penyimpanan	Bagaimana cara menyimpan SilverQueen Chunky Bar?	Simpan di tempat sejuk dan kering serta jauhkan dari panas langsung.	\N	\N	\N	2026-12-15 00:01:27.91685+07
96	19	penyimpanan	Bagaimana cara menyimpan Sprite?	Simpan sesuai petunjuk kemasan. Tutup kembali setelah dibuka.	Coca-Cola	https://www.coca-cola.com/id/id/brands/sprite	\N	2026-12-15 00:01:27.91685+07
97	20	penyimpanan	Bagaimana cara menyimpan Teh Kepala Djenggot?	Simpan dalam kondisi tertutup di tempat kering.	\N	\N	\N	2026-12-15 00:01:27.91685+07
98	21	penyimpanan	Bagaimana cara menyimpan Tisu Nice?	Simpan di tempat kering dan hindari kelembapan.	\N	\N	\N	2026-12-15 00:01:27.91685+07
99	22	penyimpanan	Bagaimana cara menyimpan Tisu Paseo?	Simpan di tempat kering dan hindari kelembapan.	\N	\N	\N	2026-12-15 00:01:27.91685+07
100	23	penyimpanan	Bagaimana cara menyimpan Ultramilk 250ml?	Simpan sebelum dibuka sesuai petunjuk kemasan. Setelah dibuka, simpan dalam lemari pendingin.	Ultra Jaya	https://www.ultrajaya.co.id/	\N	2026-12-15 00:01:27.91685+07
101	1	kegunaan	Apa kegunaan Aqua 600ml?	Aqua 600ml merupakan air minum dalam kemasan untuk memenuhi kebutuhan minum sehari-hari.	\N	\N	\N	2026-12-15 14:09:45.889794+07
102	1	karakteristik	Apa karakteristik utama Aqua 600ml?	Produk berupa air minum kemasan dalam botol. Informasi kandungan mineral secara terperinci perlu merujuk pada label botol.	\N	\N	\N	2026-12-15 14:09:45.889794+07
104	1	penyimpanan	Bagaimana cara menjaga kualitas Aqua 600ml?	Simpan botol di tempat bersih dan hindari paparan panas serta sinar matahari langsung.	\N	\N	\N	2026-12-15 14:09:45.889794+07
105	1	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Aqua 600ml?	Periksa keutuhan segel, kondisi botol, label, dan tanggal kedaluwarsa sebelum diminum.	\N	\N	\N	2026-12-15 14:09:45.889794+07
106	2	kegunaan	Apa kegunaan Chitato Sapi 35gr?	Chitato Sapi 35gr merupakan makanan ringan untuk dikonsumsi sebagai camilan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
107	2	karakteristik	Apa karakteristik utama Chitato Sapi 35gr?	Produk berupa keripik kentang dengan varian rasa sapi. Detail bumbu dan komposisi harus diperiksa pada kemasannya.	\N	\N	\N	2026-12-15 14:09:45.889794+07
109	2	penyimpanan	Bagaimana cara menjaga kualitas Chitato Sapi 35gr?	Simpan di tempat kering dan tutup kemasan dengan baik setelah dibuka agar keripik tidak mudah melempem.	\N	\N	\N	2026-12-15 14:09:45.889794+07
110	2	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Chitato Sapi 35gr?	Periksa kemasan agar tidak bocor, tanggal kedaluwarsa, dan informasi alergen pada label.	\N	\N	\N	2026-12-15 14:09:45.889794+07
111	3	kegunaan	Apa kegunaan Chitato Sapi 68gr?	Chitato Sapi 68gr merupakan makanan ringan untuk dikonsumsi sebagai camilan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
112	3	karakteristik	Apa karakteristik utama Chitato Sapi 68gr?	Produk berupa keripik kentang dengan varian rasa sapi. Detail bahan dan bumbu mengikuti informasi pada kemasan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
114	3	penyimpanan	Bagaimana cara menjaga kualitas Chitato Sapi 68gr?	Simpan di tempat kering dan hindari kelembapan. Tutup kembali kemasan setelah dibuka.	\N	\N	\N	2026-12-15 14:09:45.889794+07
115	3	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Chitato Sapi 68gr?	Periksa kondisi kemasan, tanggal kedaluwarsa, dan informasi bahan pada label sebelum dikonsumsi.	\N	\N	\N	2026-12-15 14:09:45.889794+07
116	4	kegunaan	Apa kegunaan Closeup?	Closeup merupakan produk pasta gigi untuk membantu membersihkan gigi dalam perawatan kebersihan mulut sehari-hari.	\N	\N	\N	2026-12-15 14:09:45.889794+07
117	4	karakteristik	Apa karakteristik utama Closeup?	Produk perawatan gigi berbentuk pasta. Varian dan kandungan tertentu dapat berbeda sehingga perlu diperiksa pada kemasan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
118	4	cara_penggunaan	Bagaimana cara menggunakan atau menyiapkan Closeup?	Gunakan pada sikat gigi dan ikuti petunjuk pemakaian yang tercantum pada kemasan. Jangan ditelan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
119	4	penyimpanan	Bagaimana cara menjaga kualitas Closeup?	Simpan dalam kondisi tertutup di tempat bersih dan kering.	\N	\N	\N	2026-12-15 14:09:45.889794+07
120	4	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Closeup?	Periksa segel, kondisi kemasan, tanggal kedaluwarsa, serta petunjuk dan komposisi produk.	\N	\N	\N	2026-12-15 14:09:45.889794+07
121	5	kegunaan	Apa kegunaan Coca-Cola?	Coca-Cola merupakan minuman ringan berkarbonasi untuk dikonsumsi sebagai minuman sehari-hari.	\N	\N	\N	2026-12-15 14:09:45.889794+07
122	5	karakteristik	Apa karakteristik utama Coca-Cola?	Produk memiliki karakteristik minuman berkarbonasi dengan cita rasa khas cola. Kandungan dan varian perlu diperiksa pada label.	\N	\N	\N	2026-12-15 14:09:45.889794+07
124	5	penyimpanan	Bagaimana cara menjaga kualitas Coca-Cola?	Simpan sesuai petunjuk pada kemasan. Setelah dibuka, tutup kembali jika memungkinkan agar kualitas minuman lebih terjaga.	\N	\N	\N	2026-12-15 14:09:45.889794+07
125	5	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Coca-Cola?	Periksa kondisi botol atau kaleng, segel, tanggal kedaluwarsa, dan informasi kandungan pada label.	\N	\N	\N	2026-12-15 14:09:45.889794+07
126	6	kegunaan	Apa kegunaan Fanta?	Fanta merupakan minuman ringan berkarbonasi yang dapat dikonsumsi sebagai minuman penyegar.	\N	\N	\N	2026-12-15 14:09:45.889794+07
127	6	karakteristik	Apa karakteristik utama Fanta?	Produk termasuk minuman berkarbonasi dengan pilihan varian rasa. Rasa dan kandungan setiap varian harus diperiksa pada label.	\N	\N	\N	2026-12-15 14:09:45.889794+07
129	6	penyimpanan	Bagaimana cara menjaga kualitas Fanta?	Simpan sesuai petunjuk penyimpanan pada kemasan dan hindari paparan panas berlebihan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
130	6	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Fanta?	Periksa nama varian, kondisi kemasan, segel, tanggal kedaluwarsa, dan informasi kandungan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
131	7	kegunaan	Apa kegunaan Head and Shoulders?	Head and Shoulders merupakan produk sampo untuk membersihkan rambut dan kulit kepala.	\N	\N	\N	2026-12-15 14:09:45.889794+07
132	7	karakteristik	Apa karakteristik utama Head and Shoulders?	Produk perawatan rambut dengan beberapa pilihan varian. Formula dan fungsi khusus dapat berbeda berdasarkan variannya.	\N	\N	\N	2026-12-15 14:09:45.889794+07
133	7	cara_penggunaan	Bagaimana cara menggunakan atau menyiapkan Head and Shoulders?	Gunakan pada rambut sesuai petunjuk kemasan, kemudian bilas hingga bersih. Hindari kontak dengan mata.	\N	\N	\N	2026-12-15 14:09:45.889794+07
134	7	penyimpanan	Bagaimana cara menjaga kualitas Head and Shoulders?	Simpan botol dalam keadaan tertutup dan letakkan di tempat yang tidak terkena panas berlebihan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
135	7	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Head and Shoulders?	Periksa varian, keutuhan segel, tanggal kedaluwarsa, dan petunjuk penggunaan sebelum digunakan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
136	8	kegunaan	Apa kegunaan Indomie Ayam Bawang?	Indomie Ayam Bawang merupakan mi instan dengan varian rasa ayam bawang yang dapat disiapkan sebagai makanan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
137	8	karakteristik	Apa karakteristik utama Indomie Ayam Bawang?	Produk termasuk mi instan dengan bumbu rasa ayam bawang. Detail komposisi dan informasi gizi mengikuti label kemasan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
139	8	penyimpanan	Bagaimana cara menjaga kualitas Indomie Ayam Bawang?	Simpan di tempat kering, bersih, dan jauh dari kelembapan agar mi tetap terjaga.	\N	\N	\N	2026-12-15 14:09:45.889794+07
140	8	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Indomie Ayam Bawang?	Periksa kemasan, tanggal kedaluwarsa, kondisi mi, serta informasi komposisi dan alergen pada label.	\N	\N	\N	2026-12-15 14:09:45.889794+07
141	9	kegunaan	Apa kegunaan Indomie Goreng?	Indomie Goreng merupakan mi instan tanpa kuah yang disajikan dengan bumbu dan pelengkap.	\N	\N	\N	2026-12-15 14:09:45.889794+07
142	9	karakteristik	Apa karakteristik utama Indomie Goreng?	Produk memiliki karakteristik mi yang dimasak, ditiriskan, lalu dicampur dengan bumbu. Varian pelengkap mengikuti isi kemasan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
144	9	penyimpanan	Bagaimana cara menjaga kualitas Indomie Goreng?	Simpan di tempat kering dan sejuk serta hindari kemasan terkena air atau kelembapan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
145	9	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Indomie Goreng?	Periksa segel kemasan, tanggal kedaluwarsa, kondisi mi, dan kelengkapan sachet bumbu sebelum dimasak.	\N	\N	\N	2026-12-15 14:09:45.889794+07
146	10	kegunaan	Apa kegunaan Le Minerale 600ml?	Le Minerale 600ml merupakan air minum dalam kemasan untuk kebutuhan konsumsi air sehari-hari.	\N	\N	\N	2026-12-15 14:09:45.889794+07
147	10	karakteristik	Apa karakteristik utama Le Minerale 600ml?	Produk berupa air minum dalam botol. Rincian kandungan mineral perlu diperiksa langsung pada label produk.	\N	\N	\N	2026-12-15 14:09:45.889794+07
149	10	penyimpanan	Bagaimana cara menjaga kualitas Le Minerale 600ml?	Simpan di tempat bersih dan hindari sinar matahari langsung serta suhu panas berlebihan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
150	10	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Le Minerale 600ml?	Periksa keutuhan segel, kondisi botol, tanggal kedaluwarsa, dan informasi produk pada label.	\N	\N	\N	2026-12-15 14:09:45.889794+07
151	11	kegunaan	Apa kegunaan Mie Sedaap?	Mie Sedaap merupakan produk mi instan yang dapat disiapkan sebagai makanan praktis.	\N	\N	\N	2026-12-15 14:09:45.889794+07
152	11	karakteristik	Apa karakteristik utama Mie Sedaap?	Produk memiliki beberapa pilihan varian. Rasa, jenis penyajian, dan isi bumbu dapat berbeda antarvarian.	\N	\N	\N	2026-12-15 14:09:45.889794+07
154	11	penyimpanan	Bagaimana cara menjaga kualitas Mie Sedaap?	Simpan dalam kemasan tertutup di tempat yang kering dan bersih.	\N	\N	\N	2026-12-15 14:09:45.889794+07
155	11	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Mie Sedaap?	Periksa varian produk, tanggal kedaluwarsa, kondisi kemasan, dan daftar bahan sebelum dikonsumsi.	\N	\N	\N	2026-12-15 14:09:45.889794+07
156	12	kegunaan	Apa kegunaan Milo 110ml?	Milo 110ml merupakan minuman cokelat malt dalam kemasan untuk dikonsumsi sebagai minuman.	\N	\N	\N	2026-12-15 14:09:45.889794+07
157	12	karakteristik	Apa karakteristik utama Milo 110ml?	Produk termasuk minuman dengan karakteristik rasa cokelat malt. Rincian kandungan dan komposisi mengikuti label produk.	\N	\N	\N	2026-12-15 14:09:45.889794+07
159	12	penyimpanan	Bagaimana cara menjaga kualitas Milo 110ml?	Ikuti petunjuk penyimpanan pada kemasan. Setelah dibuka, ikuti instruksi penanganan produk yang tersisa.	\N	\N	\N	2026-12-15 14:09:45.889794+07
160	12	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Milo 110ml?	Periksa kondisi segel, kemasan, tanggal kedaluwarsa, dan informasi kandungan sebelum diminum.	\N	\N	\N	2026-12-15 14:09:45.889794+07
161	13	kegunaan	Apa kegunaan Pepsodent?	Pepsodent merupakan produk pasta gigi untuk membantu membersihkan gigi dalam rutinitas perawatan mulut.	\N	\N	\N	2026-12-15 14:09:45.889794+07
162	13	karakteristik	Apa karakteristik utama Pepsodent?	Produk termasuk perlengkapan perawatan gigi. Pilihan formula dan kandungan dapat berbeda berdasarkan varian.	\N	\N	\N	2026-12-15 14:09:45.889794+07
163	13	cara_penggunaan	Bagaimana cara menggunakan atau menyiapkan Pepsodent?	Gunakan pasta pada sikat gigi sesuai petunjuk kemasan. Jangan menelan pasta gigi.	\N	\N	\N	2026-12-15 14:09:45.889794+07
164	13	penyimpanan	Bagaimana cara menjaga kualitas Pepsodent?	Simpan dalam keadaan tertutup di tempat yang bersih dan kering.	\N	\N	\N	2026-12-15 14:09:45.889794+07
165	13	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Pepsodent?	Periksa varian, komposisi, petunjuk pemakaian, segel, dan tanggal kedaluwarsa.	\N	\N	\N	2026-12-15 14:09:45.889794+07
166	14	kegunaan	Apa kegunaan Potabee?	Potabee merupakan produk makanan ringan yang dapat dikonsumsi sebagai camilan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
167	14	karakteristik	Apa karakteristik utama Potabee?	Produk termasuk makanan ringan berbahan dasar kentang. Varian rasa dan detail bahan perlu diperiksa pada kemasan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
169	14	penyimpanan	Bagaimana cara menjaga kualitas Potabee?	Simpan di tempat kering dan tutup kembali kemasan setelah dibuka.	\N	\N	\N	2026-12-15 14:09:45.889794+07
170	14	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Potabee?	Periksa kondisi kemasan, tanggal kedaluwarsa, serta informasi bahan dan alergen.	\N	\N	\N	2026-12-15 14:09:45.889794+07
171	15	kegunaan	Apa kegunaan Sabun Lifebuoy?	Sabun Lifebuoy merupakan produk sabun untuk membantu membersihkan tubuh atau tangan sesuai jenis variannya.	\N	\N	\N	2026-12-15 14:09:45.889794+07
172	15	karakteristik	Apa karakteristik utama Sabun Lifebuoy?	Produk termasuk kategori perawatan kebersihan tubuh. Bentuk dan formulanya dapat berbeda antarvarian.	\N	\N	\N	2026-12-15 14:09:45.889794+07
173	15	cara_penggunaan	Bagaimana cara menggunakan atau menyiapkan Sabun Lifebuoy?	Gunakan sesuai petunjuk pada kemasan untuk membersihkan bagian tubuh yang dianjurkan, lalu bilas jika petunjuk produk mengharuskannya.	\N	\N	\N	2026-12-15 14:09:45.889794+07
174	15	penyimpanan	Bagaimana cara menjaga kualitas Sabun Lifebuoy?	Simpan di tempat kering dan bersih. Pastikan kemasan tertutup untuk produk berbentuk cair.	\N	\N	\N	2026-12-15 14:09:45.889794+07
175	15	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Sabun Lifebuoy?	Periksa jenis varian, kondisi kemasan, komposisi, petunjuk penggunaan, dan tanggal kedaluwarsa.	\N	\N	\N	2026-12-15 14:09:45.889794+07
176	16	kegunaan	Apa kegunaan Sariwangi Original?	Sariwangi Original merupakan produk teh untuk disiapkan sebagai minuman teh.	\N	\N	\N	2026-12-15 14:09:45.889794+07
177	16	karakteristik	Apa karakteristik utama Sariwangi Original?	Produk termasuk kategori teh. Bentuk penyajian dan isi kemasan perlu diperiksa pada produk yang digunakan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
179	16	penyimpanan	Bagaimana cara menjaga kualitas Sariwangi Original?	Simpan di tempat kering, bersih, dan tertutup agar produk tidak menyerap kelembapan atau bau dari sekitarnya.	\N	\N	\N	2026-12-15 14:09:45.889794+07
180	16	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Sariwangi Original?	Periksa kondisi kemasan, tanggal kedaluwarsa, dan petunjuk penyajian sebelum digunakan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
181	17	kegunaan	Apa kegunaan Shampo Dove?	Shampo Dove merupakan produk perawatan rambut untuk membantu membersihkan rambut dan kulit kepala.	\N	\N	\N	2026-12-15 14:09:45.889794+07
182	17	karakteristik	Apa karakteristik utama Shampo Dove?	Produk memiliki beberapa pilihan varian perawatan rambut. Karakteristik dan formula khusus bergantung pada varian.	\N	\N	\N	2026-12-15 14:09:45.889794+07
183	17	cara_penggunaan	Bagaimana cara menggunakan atau menyiapkan Shampo Dove?	Gunakan pada rambut sesuai petunjuk kemasan, kemudian bilas hingga bersih. Hindari kontak dengan mata.	\N	\N	\N	2026-12-15 14:09:45.889794+07
184	17	penyimpanan	Bagaimana cara menjaga kualitas Shampo Dove?	Simpan botol dalam keadaan tertutup dan letakkan di tempat bersih.	\N	\N	\N	2026-12-15 14:09:45.889794+07
185	17	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Shampo Dove?	Periksa varian, segel, komposisi, petunjuk penggunaan, dan tanggal kedaluwarsa.	\N	\N	\N	2026-12-15 14:09:45.889794+07
186	18	kegunaan	Apa kegunaan SilverQueen Chunky Bar?	Silverqueen Chunky Bar merupakan produk cokelat batangan yang dapat dinikmati sebagai camilan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
187	18	karakteristik	Apa karakteristik utama SilverQueen Chunky Bar?	Produk termasuk kategori cokelat batangan. Detail bahan tambahan dan komposisi harus diperiksa pada label kemasan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
189	18	penyimpanan	Bagaimana cara menjaga kualitas SilverQueen Chunky Bar?	Simpan di tempat sejuk dan kering serta hindari panas berlebihan yang dapat mengubah bentuk cokelat.	\N	\N	\N	2026-12-15 14:09:45.889794+07
190	18	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi SilverQueen Chunky Bar?	Periksa kondisi bungkus, tanggal kedaluwarsa, komposisi, dan informasi alergen sebelum dikonsumsi.	\N	\N	\N	2026-12-15 14:09:45.889794+07
191	19	kegunaan	Apa kegunaan Sprite?	Sprite merupakan minuman ringan berkarbonasi dengan karakteristik rasa lemon-lime.	\N	\N	\N	2026-12-15 14:09:45.889794+07
192	19	karakteristik	Apa karakteristik utama Sprite?	Produk termasuk minuman berkarbonasi. Informasi kandungan dan varian harus dilihat pada label kemasan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
194	19	penyimpanan	Bagaimana cara menjaga kualitas Sprite?	Simpan sesuai petunjuk pada kemasan dan hindari paparan panas berlebihan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
195	19	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Sprite?	Periksa segel, kondisi botol atau kaleng, tanggal kedaluwarsa, dan informasi kandungan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
196	20	kegunaan	Apa kegunaan Teh Kepala Djenggot?	Teh Kepala Djenggot merupakan produk teh untuk disiapkan sebagai minuman.	\N	\N	\N	2026-12-15 14:09:45.889794+07
197	20	karakteristik	Apa karakteristik utama Teh Kepala Djenggot?	Produk termasuk kategori teh. Informasi bentuk, jenis, dan petunjuk penyajian perlu merujuk pada kemasan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
199	20	penyimpanan	Bagaimana cara menjaga kualitas Teh Kepala Djenggot?	Simpan di tempat kering, bersih, dan tertutup agar aroma serta kondisi produk tetap terjaga.	\N	\N	\N	2026-12-15 14:09:45.889794+07
200	20	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Teh Kepala Djenggot?	Periksa kondisi kemasan, tanggal kedaluwarsa, dan petunjuk penyeduhan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
201	21	kegunaan	Apa kegunaan Tisu Nice?	Tisu Nice merupakan produk tisu untuk membantu kegiatan membersihkan atau mengeringkan permukaan sesuai jenis produknya.	\N	\N	\N	2026-12-15 14:09:45.889794+07
202	21	karakteristik	Apa karakteristik utama Tisu Nice?	Produk termasuk perlengkapan kebersihan berbahan tisu. Jenis, jumlah lembar, dan karakteristiknya perlu diperiksa pada kemasan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
203	21	cara_penggunaan	Bagaimana cara menggunakan atau menyiapkan Tisu Nice?	Ambil lembar tisu secukupnya dan gunakan sesuai kebutuhan serta jenis tisu.	\N	\N	\N	2026-12-15 14:09:45.889794+07
204	21	penyimpanan	Bagaimana cara menjaga kualitas Tisu Nice?	Simpan di tempat kering dan bersih serta lindungi dari air dan debu.	\N	\N	\N	2026-12-15 14:09:45.889794+07
205	21	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Tisu Nice?	Periksa kemasan agar tetap bersih dan tertutup serta pastikan jenis tisu sesuai dengan kebutuhan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
206	22	kegunaan	Apa kegunaan Tisu Paseo?	Tisu Paseo merupakan produk tisu untuk kebutuhan kebersihan sehari-hari sesuai jenis produknya.	\N	\N	\N	2026-12-15 14:09:45.889794+07
207	22	karakteristik	Apa karakteristik utama Tisu Paseo?	Produk termasuk perlengkapan kebersihan berbahan tisu. Detail jenis dan karakteristik mengikuti keterangan pada kemasan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
208	22	cara_penggunaan	Bagaimana cara menggunakan atau menyiapkan Tisu Paseo?	Ambil lembar tisu secukupnya dan gunakan sesuai kebutuhan serta peruntukan produk.	\N	\N	\N	2026-12-15 14:09:45.889794+07
209	22	penyimpanan	Bagaimana cara menjaga kualitas Tisu Paseo?	Simpan di tempat kering, bersih, dan terlindung dari air agar tisu tidak rusak.	\N	\N	\N	2026-12-15 14:09:45.889794+07
210	22	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Tisu Paseo?	Periksa kondisi pembungkus, kebersihan produk, dan keterangan jenis tisu pada kemasan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
211	23	kegunaan	Apa kegunaan Ultramilk 250ml?	Ultramilk 250ml merupakan minuman susu dalam kemasan UHT untuk dikonsumsi sebagai minuman.	\N	\N	\N	2026-12-15 14:09:45.889794+07
212	23	karakteristik	Apa karakteristik utama Ultramilk 250ml?	Produk termasuk susu UHT dalam kemasan. Komposisi, kandungan gizi, dan informasi alergen perlu merujuk pada label.	\N	\N	\N	2026-12-15 14:09:45.889794+07
214	23	penyimpanan	Bagaimana cara menjaga kualitas Ultramilk 250ml?	Simpan kemasan yang belum dibuka sesuai petunjuk label. Setelah dibuka, ikuti instruksi penyimpanan pada kemasan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
215	23	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Ultramilk 250ml?	Periksa kondisi kemasan, tanggal kedaluwarsa, segel, komposisi, dan informasi alergen.	\N	\N	\N	2026-12-15 14:09:45.889794+07
216	24	kegunaan	Apa kegunaan Ultramilk Coklat 125ml?	Ultramilk Coklat 125ml merupakan minuman susu UHT dengan varian rasa cokelat.	\N	\N	\N	2026-12-15 14:09:45.889794+07
217	24	karakteristik	Apa karakteristik utama Ultramilk Coklat 125ml?	Produk menggabungkan minuman susu UHT dan varian rasa cokelat. Detail komposisi serta kandungan gizi mengikuti label.	\N	\N	\N	2026-12-15 14:09:45.889794+07
219	24	penyimpanan	Bagaimana cara menjaga kualitas Ultramilk Coklat 125ml?	Simpan sebelum dibuka sesuai petunjuk kemasan. Setelah dibuka, ikuti instruksi penyimpanan yang tercantum.	\N	\N	\N	2026-12-15 14:09:45.889794+07
220	24	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Ultramilk Coklat 125ml?	Periksa segel, kondisi kemasan, tanggal kedaluwarsa, komposisi, dan informasi alergen.	\N	\N	\N	2026-12-15 14:09:45.889794+07
221	25	kegunaan	Apa kegunaan Ultramilk Strawberry?	Ultramilk Strawberry merupakan minuman susu UHT dengan varian rasa stroberi.	\N	\N	\N	2026-12-15 14:09:45.889794+07
222	25	karakteristik	Apa karakteristik utama Ultramilk Strawberry?	Produk termasuk minuman susu UHT dengan varian stroberi. Informasi kandungan dan ukuran kemasan harus diperiksa pada label.	\N	\N	\N	2026-12-15 14:09:45.889794+07
224	25	penyimpanan	Bagaimana cara menjaga kualitas Ultramilk Strawberry?	Simpan sebelum dibuka sesuai petunjuk kemasan. Setelah dibuka, ikuti instruksi penyimpanan yang tercantum.	\N	\N	\N	2026-12-15 14:09:45.889794+07
225	25	pemeriksaan	Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Ultramilk Strawberry?	Periksa segel, kondisi kemasan, tanggal kedaluwarsa, komposisi, dan informasi alergen.	\N	\N	\N	2026-12-15 14:09:45.889794+07
103	1	cara_konsumsi	Bagaimana cara mengonsumsi atau menyajikan Aqua 600ml?	Produk siap diminum. Buka segel dan tutup botol dengan baik setelah digunakan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
108	2	cara_konsumsi	Bagaimana cara mengonsumsi atau menyajikan Chitato Sapi 35gr?	Produk siap dikonsumsi langsung tanpa perlu dimasak.	\N	\N	\N	2026-12-15 14:09:45.889794+07
113	3	cara_konsumsi	Bagaimana cara mengonsumsi atau menyajikan Chitato Sapi 68gr?	Produk siap dikonsumsi langsung tanpa perlu dimasak.	\N	\N	\N	2026-12-15 14:09:45.889794+07
123	5	cara_konsumsi	Bagaimana cara mengonsumsi atau menyajikan Coca-Cola?	Minuman siap dikonsumsi. Buka kemasan secara hati-hati dan tuangkan ke gelas bila diperlukan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
128	6	cara_konsumsi	Bagaimana cara mengonsumsi atau menyajikan Fanta?	Minuman siap dikonsumsi. Sajikan sesuai preferensi dan petunjuk pada kemasan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
138	8	cara_konsumsi	Bagaimana cara mengonsumsi atau menyajikan Indomie Ayam Bawang?	Siapkan mi sesuai petunjuk memasak pada kemasan dan gunakan bumbu serta pelengkap yang tersedia.	\N	\N	\N	2026-12-15 14:09:45.889794+07
143	9	cara_konsumsi	Bagaimana cara mengonsumsi atau menyajikan Indomie Goreng?	Rebus mi sesuai petunjuk kemasan, tiriskan, lalu campurkan dengan bumbu dan pelengkap yang tersedia.	\N	\N	\N	2026-12-15 14:09:45.889794+07
148	10	cara_konsumsi	Bagaimana cara mengonsumsi atau menyajikan Le Minerale 600ml?	Produk siap diminum setelah segel dibuka. Tutup kembali botol jika belum dihabiskan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
153	11	cara_konsumsi	Bagaimana cara mengonsumsi atau menyajikan Mie Sedaap?	Ikuti petunjuk memasak yang tertera pada kemasan sesuai varian produk yang dipilih.	\N	\N	\N	2026-12-15 14:09:45.889794+07
158	12	cara_konsumsi	Bagaimana cara mengonsumsi atau menyajikan Milo 110ml?	Periksa petunjuk pada kemasan. Kocok terlebih dahulu hanya apabila dianjurkan pada label.	\N	\N	\N	2026-12-15 14:09:45.889794+07
168	14	cara_konsumsi	Bagaimana cara mengonsumsi atau menyajikan Potabee?	Produk siap dikonsumsi langsung tanpa perlu dimasak.	\N	\N	\N	2026-12-15 14:09:45.889794+07
178	16	cara_konsumsi	Bagaimana cara mengonsumsi atau menyajikan Sariwangi Original?	Siapkan minuman dengan mengikuti petunjuk penyeduhan pada kemasan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
188	18	cara_konsumsi	Bagaimana cara mengonsumsi atau menyajikan SilverQueen Chunky Bar?	Produk siap dikonsumsi langsung. Buka kemasan ketika akan dimakan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
193	19	cara_konsumsi	Bagaimana cara mengonsumsi atau menyajikan Sprite?	Minuman siap dikonsumsi. Buka kemasan secara perlahan karena minuman mengandung karbonasi.	\N	\N	\N	2026-12-15 14:09:45.889794+07
198	20	cara_konsumsi	Bagaimana cara mengonsumsi atau menyajikan Teh Kepala Djenggot?	Seduh atau siapkan teh mengikuti petunjuk penyajian yang tersedia pada kemasan.	\N	\N	\N	2026-12-15 14:09:45.889794+07
213	23	cara_konsumsi	Bagaimana cara mengonsumsi atau menyajikan Ultramilk 250ml?	Periksa kondisi kemasan sebelum dibuka. Konsumsi sesuai petunjuk yang tertera pada label.	\N	\N	\N	2026-12-15 14:09:45.889794+07
218	24	cara_konsumsi	Bagaimana cara mengonsumsi atau menyajikan Ultramilk Coklat 125ml?	Periksa kondisi kemasan sebelum dibuka dan konsumsi sesuai petunjuk pada label.	\N	\N	\N	2026-12-15 14:09:45.889794+07
223	25	cara_konsumsi	Bagaimana cara mengonsumsi atau menyajikan Ultramilk Strawberry?	Periksa kondisi kemasan sebelum dibuka dan konsumsi sesuai petunjuk pada label.	\N	\N	\N	2026-12-15 14:09:45.889794+07
\.


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.products (id, product_name, brand, category, description, packaging_info, raw_analysis, created_at, user_id, catalog_id, composition_info, nutrition_info, usage_instructions, storage_instructions, source_url, data_status) FROM stdin;
1	Pristine 8.6+	Pristine	Minuman / Air Minum Dalam Kemasan (Air Mineral / Air Alkali)	Air minum dalam kemasan dengan kandungan pH tinggi (8.6+) yang dikemas dalam botol plastik transparan.	Botol plastik bening dengan tutup ulir berwarna hijau toska dan label bernuansa putih-hijau toska yang memuat nama merek 'pristine 8.6+'. Ukuran volume spesifik tidak terbaca jelas dari gambar.	\nBerikut adalah hasil analisis produk berdasarkan gambar:\n\n**1. NAMA PRODUK**\n\nPristine 8.6+\n\n**2. MEREK**\n\nPristine\n\n**3. KATEGORI**\n\nMinuman / Air Minum Dalam Kemasan (Air Mineral / Air Alkali)\n\n**4. DESKRIPSI PRODUK**\n\nAir minum dalam kemasan dengan kandungan pH tinggi (8.6+) yang dikemas dalam botol plastik transparan.\n\n**5. INFORMASI KEMASAN**\n\nBotol plastik bening dengan tutup ulir berwarna hijau toska dan label bernuansa putih-hijau toska yang memuat nama merek 'pristine 8.6+'. Ukuran volume spesifik tidak terbaca jelas dari gambar.\n\n**6. KESIMPULAN**\n\nProduk utama yang diidentifikasi adalah air minum beralkali merek Pristine 8.6+ dalam kemasan botol plastik.\n	2026-11-07 17:11:43.236694	\N	\N	\N	\N	\N	\N	\N	\N
2	Air Mineral	Pristine 8+	Minuman	Air mineral dalam kemasan botol plastik transparan.	Botol plastik dengan tutup botol berwarna hijau toska dan label putih hijau bertuliskan 'pristine 8+'	\nBerikut adalah hasil analisis produk berdasarkan gambar:\n\n**1. NAMA PRODUK**\n\nAir Mineral\n\n**2. MEREK**\n\nPristine 8+\n\n**3. KATEGORI**\n\nMinuman\n\n**4. DESKRIPSI PRODUK**\n\nAir mineral dalam kemasan botol plastik transparan.\n\n**5. INFORMASI KEMASAN**\n\nBotol plastik dengan tutup botol berwarna hijau toska dan label putih hijau bertuliskan 'pristine 8+'\n\n**6. KESIMPULAN**\n\nProduk ini adalah air mineral merek Pristine 8+ kemasan botol.\n	2026-11-07 17:39:53.89451	\N	\N	\N	\N	\N	\N	\N	\N
3	Air Mineral 8+ Alkaline	Pristine	Minuman dan air mineral	Pristine 8+ adalah produk air minum dalam kemasan yang dirancang untuk kesegaran harian Anda. Air mineral ini dikemas dalam botol plastik transparan berkualitas tinggi yang kokoh dan mudah digenggam. Produk ini menjadi pilihan tepat untuk menghidrasi tubuh kapan saja dan di mana saja. Label putih hijau yang khas memperkuat identitas merek produk ini.	Produk ini dikemas dalam botol plastik jernih berukuran sedang dengan permukaan bertekstur. Tutup botol menggunakan warna hijau muda yang senada dengan desain labelnya. Label utama berwarna putih dengan kombinasi warna hijau dan tulisan merek Pristine 8+ yang jelas terbaca.	\nBerikut adalah hasil analisis produk berdasarkan gambar:\n\n**1. NAMA PRODUK**\n\nAir Mineral 8+ Alkaline\n\n**2. MEREK**\n\nPristine\n\n**3. KATEGORI**\n\nMinuman dan air mineral\n\n**4. DESKRIPSI PRODUK**\n\nPristine 8+ adalah produk air minum dalam kemasan yang dirancang untuk kesegaran harian Anda. Air mineral ini dikemas dalam botol plastik transparan berkualitas tinggi yang kokoh dan mudah digenggam. Produk ini menjadi pilihan tepat untuk menghidrasi tubuh kapan saja dan di mana saja. Label putih hijau yang khas memperkuat identitas merek produk ini.\n\n**5. INFORMASI KEMASAN**\n\nProduk ini dikemas dalam botol plastik jernih berukuran sedang dengan permukaan bertekstur. Tutup botol menggunakan warna hijau muda yang senada dengan desain labelnya. Label utama berwarna putih dengan kombinasi warna hijau dan tulisan merek Pristine 8+ yang jelas terbaca.\n\n**6. KESIMPULAN**\n\nPristine 8+ adalah produk air mineral dari merek Pristine yang termasuk dalam kategori minuman dan air mineral kemasan botol.\n	2026-11-07 17:44:13.553869	\N	\N	\N	\N	\N	\N	\N	\N
4	Pristine 8+ Air Mineral	Pristine	Minuman dan air mineral	Produk ini merupakan minuman air mineral dalam kemasan yang dirancang untuk memenuhi kebutuhan hidrasi sehari-hari. Botol ini dipegang oleh seseorang dengan latar belakang dedaunan hijau yang tampak di luar ruangan. Air mineral ini dikemas dalam botol plastik transparan yang memperlihatkan kejernihan air di dalamnya. Pada bagian depan botol terdapat label merek dengan desain khusus yang mencantumkan angka varian produk.	Kemasan produk menggunakan botol plastik bening dengan bentuk silinder yang memiliki tekstur pegangan bergelombang di bagian bawahnya. Tutup botol menggunakan warna hijau muda yang serasi dengan desain label. Label utama didominasi warna putih dengan kombinasi warna hijau dan tulisan merek yang jelas terbaca.	\nBerikut adalah hasil analisis produk berdasarkan gambar:\n\n**1. NAMA PRODUK**\n\nPristine 8+ Air Mineral\n\n**2. MEREK**\n\nPristine\n\n**3. KATEGORI**\n\nMinuman dan air mineral\n\n**4. DESKRIPSI PRODUK**\n\nProduk ini merupakan minuman air mineral dalam kemasan yang dirancang untuk memenuhi kebutuhan hidrasi sehari-hari. Botol ini dipegang oleh seseorang dengan latar belakang dedaunan hijau yang tampak di luar ruangan. Air mineral ini dikemas dalam botol plastik transparan yang memperlihatkan kejernihan air di dalamnya. Pada bagian depan botol terdapat label merek dengan desain khusus yang mencantumkan angka varian produk.\n\n**5. INFORMASI KEMASAN**\n\nKemasan produk menggunakan botol plastik bening dengan bentuk silinder yang memiliki tekstur pegangan bergelombang di bagian bawahnya. Tutup botol menggunakan warna hijau muda yang serasi dengan desain label. Label utama didominasi warna putih dengan kombinasi warna hijau dan tulisan merek yang jelas terbaca.\n\n**6. KESIMPULAN**\n\nProduk ini adalah air mineral merek Pristine dalam kemasan botol plastik sekali pakai yang termasuk dalam kategori minuman.\n	2026-11-07 17:49:35.036051	\N	\N	\N	\N	\N	\N	\N	\N
7	Coffee Candy	KOPIKO	Makanan	Kopiko Coffee Candy adalah permen keras rasa kopi yang populer di dunia. Produk ini memberikan sensasi menikmati cita rasa kopi kapan saja dan di mana saja. Permen berbentuk kotak dengan warna cokelat tua ini dikemas praktis dalam bentuk blister pack. Varian ini menawarkan kemudahan konsumsi langsung tanpa perlu diseduh.	Produk ini dikemas menggunakan kombinasi kemasan blister putih tempat permen bersarang dan selongsong kertas karton pelindung berwarna dasar hitam dan merah. Bagian depan kemasan dihiasi tulisan merek dan deskripsi produk berwarna putih serta kuning emas. Terdapat pula informasi World's No. 1 Coffee Hard Candy dan tulisan Blister Pack pada sisi kiri kemasan.	\nBerikut adalah hasil analisis produk berdasarkan gambar:\n\n**1. NAMA PRODUK**\n\nCoffee Candy\n\n**2. MEREK**\n\nKOPIKO\n\n**3. KATEGORI**\n\nMakanan\n\n**4. DESKRIPSI PRODUK**\n\nKopiko Coffee Candy adalah permen keras rasa kopi yang populer di dunia. Produk ini memberikan sensasi menikmati cita rasa kopi kapan saja dan di mana saja. Permen berbentuk kotak dengan warna cokelat tua ini dikemas praktis dalam bentuk blister pack. Varian ini menawarkan kemudahan konsumsi langsung tanpa perlu diseduh.\n\n**5. INFORMASI KEMASAN**\n\nProduk ini dikemas menggunakan kombinasi kemasan blister putih tempat permen bersarang dan selongsong kertas karton pelindung berwarna dasar hitam dan merah. Bagian depan kemasan dihiasi tulisan merek dan deskripsi produk berwarna putih serta kuning emas. Terdapat pula informasi World's No. 1 Coffee Hard Candy dan tulisan Blister Pack pada sisi kiri kemasan.\n\n**6. KESIMPULAN**\n\nProduk ini adalah Kopiko Coffee Candy dalam kemasan blister pack praktis yang siap dinikmati kapan saja.\n	2026-11-08 23:01:22.309205	\N	\N	\N	\N	\N	\N	\N	\N
8	Coffee Candy Blister Pack	Kopiko	Makanan	Produk ini merupakan permen keras rasa kopi yang dirancang untuk dinikmati kapan saja dan di mana saja. Permen ini berbentuk kotak kecil dengan warna cokelat tua khas ekstrak kopi berkualitas. Karakteristik rasanya menonjolkan cita rasa kopi yang kuat dan khas. Permen ini dikemas unik agar mudah dikonsumsi secara praktis.	Kemasan produk menggunakan kombinasi blister pack putih transparan untuk bagian permen dan selongsong kertas karton berawarna dominan cokelat tua serta merah. Label kemasan menampilkan tulisan merek putih berbingkai merah dengan logo World's No.1. Bagian luar kemasan juga mencantumkan teks informasi varian dan ilustrasi biji kopi.	\nBerikut adalah hasil analisis produk berdasarkan gambar:\n\n**1. NAMA PRODUK**\n\nCoffee Candy Blister Pack\n\n**2. MEREK**\n\nKopiko\n\n**3. KATEGORI**\n\nMakanan\n\n**4. DESKRIPSI PRODUK**\n\nProduk ini merupakan permen keras rasa kopi yang dirancang untuk dinikmati kapan saja dan di mana saja. Permen ini berbentuk kotak kecil dengan warna cokelat tua khas ekstrak kopi berkualitas. Karakteristik rasanya menonjolkan cita rasa kopi yang kuat dan khas. Permen ini dikemas unik agar mudah dikonsumsi secara praktis.\n\n**5. INFORMASI KEMASAN**\n\nKemasan produk menggunakan kombinasi blister pack putih transparan untuk bagian permen dan selongsong kertas karton berawarna dominan cokelat tua serta merah. Label kemasan menampilkan tulisan merek putih berbingkai merah dengan logo World's No.1. Bagian luar kemasan juga mencantumkan teks informasi varian dan ilustrasi biji kopi.\n\n**6. KESIMPULAN**\n\nKopiko Coffee Candy Blister Pack adalah produk permen kopi keras populer dengan kemasan blister praktis yang menampilkan identitas merek khas berwarna merah dan cokelat.\n	2026-11-08 23:03:11.83903	\N	\N	\N	\N	\N	\N	\N	\N
5	Air Mineral 8+	Pristine	Minuman	Produk ini merupakan air mineral dalam kemasan botol transparan yang siap dikonsumsi untuk memenuhi kebutuhan hidrasi harian. Cairannya tampak jernih tidak berwarna, dengan permukaan botol bertekstur lekukan artistik untuk pegangan yang nyaman. Label utamanya didominasi warna putih dengan logo merek hijau serta lambang varian 8+ yang khas.	Kemasan produk menggunakan botol plastik transparan berukuran sedang dengan tutup botol berwarna hijau cerah. Label melingkar di bagian badan botol menampilkan kombinasi warna putih dan hijau serta teks merek yang jelas.	\nBerikut adalah hasil analisis produk berdasarkan gambar:\n\n**1. NAMA PRODUK**\n\nAir Mineral 8+\n\n**2. MEREK**\n\nPristine\n\n**3. KATEGORI**\n\nMinuman\n\n**4. DESKRIPSI PRODUK**\n\nProduk ini merupakan air mineral dalam kemasan botol transparan yang siap dikonsumsi untuk memenuhi kebutuhan hidrasi harian. Cairannya tampak jernih tidak berwarna, dengan permukaan botol bertekstur lekukan artistik untuk pegangan yang nyaman. Label utamanya didominasi warna putih dengan logo merek hijau serta lambang varian 8+ yang khas.\n\n**5. INFORMASI KEMASAN**\n\nKemasan produk menggunakan botol plastik transparan berukuran sedang dengan tutup botol berwarna hijau cerah. Label melingkar di bagian badan botol menampilkan kombinasi warna putih dan hijau serta teks merek yang jelas.\n\n**6. KESIMPULAN**\n\nProduk ini adalah minuman air mineral merek Pristine dalam botol plastik transparan berlabel putih-hijau dengan tutup hijau.\n	2026-11-07 17:53:31.456024	\N	\N	\N	\N	\N	\N	\N	\N
6	Mi Instan Mi Goreng	Indomie	Makanan	Produk ini merupakan mi instan goreng yang populer dan praktis disajikan sebagai makanan siap saji. Kemasan menampilkan ilustrasi sajian mi goreng lengkap dengan telur mata sapi, sayuran, dan potongan udang. Varian ini memiliki cita rasa khas mi goreng kering yang disajikan dengan bumbu pelengkap.	Produk dikemas menggunakan bungkus plastik fleksibel berwarna dominan putih, merah, dan hijau. Pada bagian depan kemasan terdapat logo merek, ilustrasi piring sajian mi goreng, serta teks nama produk yang tercetak jelas.	\nBerikut adalah hasil analisis produk berdasarkan gambar:\n\n**1. NAMA PRODUK**\n\nMi Instan Mi Goreng\n\n**2. MEREK**\n\nIndomie\n\n**3. KATEGORI**\n\nMakanan\n\n**4. DESKRIPSI PRODUK**\n\nProduk ini merupakan mi instan goreng yang populer dan praktis disajikan sebagai makanan siap saji. Kemasan menampilkan ilustrasi sajian mi goreng lengkap dengan telur mata sapi, sayuran, dan potongan udang. Varian ini memiliki cita rasa khas mi goreng kering yang disajikan dengan bumbu pelengkap.\n\n**5. INFORMASI KEMASAN**\n\nProduk dikemas menggunakan bungkus plastik fleksibel berwarna dominan putih, merah, dan hijau. Pada bagian depan kemasan terdapat logo merek, ilustrasi piring sajian mi goreng, serta teks nama produk yang tercetak jelas.\n\n**6. KESIMPULAN**\n\nIndomie Mi Instan Mi Goreng adalah produk makanan siap saji berbentuk mi instan dalam kemasan plastik dengan ilustrasi sajian lengkap di bagian depan.\n	2026-11-08 22:47:02.382771	\N	\N	\N	\N	\N	\N	\N	\N
9	Milkuat Minuman Rasa Susu Stroberi Krim	Milkuat	Minuman	Milkuat Minuman Rasa Susu Stroberi Krim adalah minuman susu kemasan saset dengan varian rasa stroberi krim yang manis dan menyegarkan. Minuman ini dirancang sebagai camilan cair siap minum yang disukai anak-anak. Kemasannya menampilkan ilustrasi buah stroberi segar dan cipratan susu berwarna merah muda yang menarik. Produk ini praktis dikonsumsi langsung untuk menemani aktivitas harian.	Produk ini dikemas dalam bentuk saset fleksibel berwarna merah cerah. Pada bagian depan terdapat logo merek Milkuat, gambar maskot macan, serta ilustrasi buah stroberi dan susu. Kemasan ini mencantumkan informasi berat bersih sebesar 50 ml pada sudut kanan bawah.	\nBerikut adalah hasil analisis produk berdasarkan gambar:\n\n**1. NAMA PRODUK**\n\nMilkuat Minuman Rasa Susu Stroberi Krim\n\n**2. MEREK**\n\nMilkuat\n\n**3. KATEGORI**\n\nMinuman\n\n**4. DESKRIPSI PRODUK**\n\nMilkuat Minuman Rasa Susu Stroberi Krim adalah minuman susu kemasan saset dengan varian rasa stroberi krim yang manis dan menyegarkan. Minuman ini dirancang sebagai camilan cair siap minum yang disukai anak-anak. Kemasannya menampilkan ilustrasi buah stroberi segar dan cipratan susu berwarna merah muda yang menarik. Produk ini praktis dikonsumsi langsung untuk menemani aktivitas harian.\n\n**5. INFORMASI KEMASAN**\n\nProduk ini dikemas dalam bentuk saset fleksibel berwarna merah cerah. Pada bagian depan terdapat logo merek Milkuat, gambar maskot macan, serta ilustrasi buah stroberi dan susu. Kemasan ini mencantumkan informasi berat bersih sebesar 50 ml pada sudut kanan bawah.\n\n**6. KESIMPULAN**\n\nMilkuat Minuman Rasa Susu Stroberi Krim adalah produk minuman susu saset 50 ml rasa stroberi krim bermerek Milkuat dengan kemasan praktis berwarna merah.\n	2026-11-16 21:55:32.103618	\N	\N	\N	\N	\N	\N	\N	\N
10	Milkuat Minuman Rasa Susu Stroberi Krim	Milkkuat	Minuman	Milkkuat Minuman Rasa Susu Stroberi Krim adalah produk minuman susu siap minum dengan varian rasa stroberi krim yang lezat. Minuman ini dirancang sebagai sajian penyegar yang disukai anak-anak maupun dewasa. Produk dikemas dalam bentuk sachet praktis yang mudah dikonsumsi kapan saja. Terdapat gambar ilustrasi buah stroberi segar dan cipratan susu pada bagian depan kemasan.	Produk ini dikemas menggunakan sachet plastik fleksibel berwarna dasar merah. Bagian depan kemasan menampilkan logo merek Milkkuat dengan warna biru putih, ilustrasi harimau, serta gambar buah stroberi dan susu. Kemasan mencantumkan informasi nama produk serta isi bersih sebesar 50ml.	\nBerikut adalah hasil analisis produk berdasarkan gambar:\n\n**1. NAMA PRODUK**\n\nMilkuat Minuman Rasa Susu Stroberi Krim\n\n**2. MEREK**\n\nMilkkuat\n\n**3. KATEGORI**\n\nMinuman\n\n**4. DESKRIPSI PRODUK**\n\nMilkkuat Minuman Rasa Susu Stroberi Krim adalah produk minuman susu siap minum dengan varian rasa stroberi krim yang lezat. Minuman ini dirancang sebagai sajian penyegar yang disukai anak-anak maupun dewasa. Produk dikemas dalam bentuk sachet praktis yang mudah dikonsumsi kapan saja. Terdapat gambar ilustrasi buah stroberi segar dan cipratan susu pada bagian depan kemasan.\n\n**5. INFORMASI KEMASAN**\n\nProduk ini dikemas menggunakan sachet plastik fleksibel berwarna dasar merah. Bagian depan kemasan menampilkan logo merek Milkkuat dengan warna biru putih, ilustrasi harimau, serta gambar buah stroberi dan susu. Kemasan mencantumkan informasi nama produk serta isi bersih sebesar 50ml.\n\n**6. KESIMPULAN**\n\nMilkkuat Minuman Rasa Susu Stroberi Krim adalah minuman susu siap minum berukuran 50ml dalam kemasan sachet merah praktis dengan varian rasa stroberi.\n	2026-11-16 22:49:28.863176	\N	\N	\N	\N	\N	\N	\N	\N
12	Mi Goreng Mi Instan	Indomie	Makanan instan	Produk ini adalah mi instan goreng dalam kemasan siap saji yang populer. Kemasan menampilkan ilustrasi sajian mi goreng lengkap dengan telur mata sapi dan sayuran di dalam piring hitam. Mi instan ini dirancang untuk diolah secara cepat dan mudah sebagai hidangan praktis sehari-hari.	Dikemas menggunakan bungkus plastik fleksibel dengan kombinasi warna dominan merah, putih, dan hijau. Bagian depan kemasan menampilkan logo merek Indomie pada area merah serta ilustrasi piring berisi mi goreng lengkap dengan lauk di sebelah kanan.	\nBerikut adalah hasil analisis produk berdasarkan gambar:\n\n**1. NAMA PRODUK**\n\nMi Goreng Mi Instan\n\n**2. MEREK**\n\nIndomie\n\n**3. KATEGORI**\n\nMakanan instan\n\n**4. DESKRIPSI PRODUK**\n\nProduk ini adalah mi instan goreng dalam kemasan siap saji yang populer. Kemasan menampilkan ilustrasi sajian mi goreng lengkap dengan telur mata sapi dan sayuran di dalam piring hitam. Mi instan ini dirancang untuk diolah secara cepat dan mudah sebagai hidangan praktis sehari-hari.\n\n**5. INFORMASI KEMASAN**\n\nDikemas menggunakan bungkus plastik fleksibel dengan kombinasi warna dominan merah, putih, dan hijau. Bagian depan kemasan menampilkan logo merek Indomie pada area merah serta ilustrasi piring berisi mi goreng lengkap dengan lauk di sebelah kanan.\n\n**6. KESIMPULAN**\n\nProduk ini berhasil diidentifikasi sebagai mi instan goreng merek Indomie dengan tingkat kepastian yang sangat tinggi berdasarkan tulisan dan logo pada kemasan.\n	2026-11-16 22:57:13.529631	\N	\N	\N	\N	\N	\N	\N	\N
11	Minuman Rasa Susu Stroberi Krim	Milkuat	Minuman kemasan	Produk ini merupakan minuman rasa susu stroberi krim yang dikemas dalam sachet praktis. Kemasan menampilkan ilustrasi buah stroberi segar dan cipratan susu berwarna merah muda yang mencolok. Minuman ini ditujukan untuk konsumsi langsung sebagai produk hidrasi siap saji dengan karakteristik rasa manis stroberi.	Kemasan berbentuk sachet lentur dengan warna dominan merah pada bagian latar belakangnya. Terdapat tulisan merek 'Milkuat' berukuran besar dengan warna biru bergaris putih, serta logo Indofood Nutrition di bagian atas. Informasi berat bersih yang tercantum pada kemasan adalah 50 ml.	\nBerikut adalah hasil analisis produk berdasarkan gambar:\n\n**1. NAMA PRODUK**\n\nMinuman Rasa Susu Stroberi Krim\n\n**2. MEREK**\n\nMilkuat\n\n**3. KATEGORI**\n\nMinuman kemasan\n\n**4. DESKRIPSI PRODUK**\n\nProduk ini merupakan minuman rasa susu stroberi krim yang dikemas dalam sachet praktis. Kemasan menampilkan ilustrasi buah stroberi segar dan cipratan susu berwarna merah muda yang mencolok. Minuman ini ditujukan untuk konsumsi langsung sebagai produk hidrasi siap saji dengan karakteristik rasa manis stroberi.\n\n**5. INFORMASI KEMASAN**\n\nKemasan berbentuk sachet lentur dengan warna dominan merah pada bagian latar belakangnya. Terdapat tulisan merek 'Milkuat' berukuran besar dengan warna biru bergaris putih, serta logo Indofood Nutrition di bagian atas. Informasi berat bersih yang tercantum pada kemasan adalah 50 ml.\n\n**6. KESIMPULAN**\n\nProduk ini berhasil diidentifikasi sebagai minuman rasa susu stroberi krim dari merek Milkuat dalam kemasan sachet 50 ml berdasarkan bukti visual yang jelas pada kemasan.\n	2026-11-16 22:55:33.070054	\N	\N	\N	\N	\N	\N	\N	\N
38	Chitato Sapi 35gr	Chitato	Keripik kentang	Camilan keripik kentang Chitato dengan rasa sapi sesuai nama kelas deteksi. Chitato dikenal dengan potongan kentang bergelombang dan tekstur renyah.	Kemasan camilan dengan berat bersih 35 gram sesuai kelas dataset.	{}	2026-12-14 23:41:15.151624	\N	2	Komposisi lengkap dan daftar alergen perlu diperiksa pada label varian rasa sapi yang digunakan.	Nilai energi, lemak, karbohidrat, protein, dan natrium belum diverifikasi.	Siap dikonsumsi langsung sebagai camilan. Tutup kembali kemasan setelah dibuka.	Simpan di tempat kering dan sejuk. Jaga kemasan tetap tertutup agar kerenyahan terpelihara.	https://www.indofood.com/product/chitato/news	Deskripsi umum; rincian varian perlu diverifikasi
39	Pepsodent	Pepsodent	Pasta gigi	Pepsodent merupakan merek produk perawatan gigi dan mulut. Pasta gigi digunakan untuk membantu membersihkan gigi sebagai bagian dari kebiasaan menyikat gigi.	Umumnya menggunakan tube pasta gigi. Ukuran dan varian mengikuti produk yang terdeteksi.	{}	2026-12-14 23:41:15.151624	\N	13	Kandungan bahan aktif dan fluoride dapat berbeda antarvarian. Periksa label kemasan.	Informasi nilai gizi tidak relevan untuk penggunaan pasta gigi.	Gunakan pada sikat gigi sesuai petunjuk kemasan. Jangan ditelan.	Tutup kemasan setelah digunakan dan simpan di tempat kering.	\N	Deskripsi umum; varian perlu diverifikasi
13	anti-bacterial body wash	Dove	Produk perawatan tubuh	Produk ini adalah sabun mandi cair antibakteri yang dikemas dalam botol berukuran besar. Cairan pembersih ini dirancang untuk membersihkan tubuh dari kuman sekaligus merawat kelembapan kulit. Kemasan putih polos dilengkapi dengan label bertuliskan varian anti-bacterial dan ilustrasi cairan berwarna biru muda.	Kemasan berupa botol plastik berwarna putih dengan desain melengkung di bagian bawah. Botol ini dilengkapi dengan tutup pompa atau pump berwarna biru muda di bagian atas. Label depan menampilkan logo Dove berwarna emas serta tulisan deskripsi produk berwarna hitam dan biru.	\nBerikut adalah hasil analisis produk berdasarkan gambar:\n\n**1. NAMA PRODUK**\n\nAnti-Bacterial Body Wash\n\n**2. MEREK**\n\nDove\n\n**3. KATEGORI**\n\nProduk perawatan tubuh\n\n**4. DESKRIPSI PRODUK**\n\nProduk ini adalah sabun mandi cair antibakteri yang dikemas dalam botol berukuran besar. Cairan pembersih ini dirancang untuk membersihkan tubuh dari kuman sekaligus merawat kelembapan kulit. Kemasan putih polos dilengkapi dengan label bertuliskan varian anti-bacterial dan ilustrasi cairan berwarna biru muda.\n\n**5. INFORMASI KEMASAN**\n\nKemasan berupa botol plastik berwarna putih dengan desain melengkung di bagian bawah. Botol ini dilengkapi dengan tutup pompa atau pump berwarna biru muda di bagian atas. Label depan menampilkan logo Dove berwarna emas serta tulisan deskripsi produk berwarna hitam dan biru.\n\n**6. KESIMPULAN**\n\nProduk ini adalah sabun mandi cair antibakteri dari merek Dove yang dikemas dalam botol putih berukuran besar dengan tutup pompa biru.\n	2026-11-17 22:37:15.585352	\N	\N	\N	\N	\N	\N	\N	\N
14	Richoco Chocolate Cream Wafer	Nabati	makanan ringan	Produk ini merupakan wafer renyah berlapis krim cokelat yang lezat. Makanan ringan ini sering dikonsumsi sebagai camilan sehari-hari atau teman minum teh. Produk ini hadir dengan varian rasa krim cokelat yang manis dan khas. Setiap kemasan berisi wafer berbentuk persegi panjang dengan taburan remahan wafer di sekitarnya.	Kemasan menggunakan jenis plastik fleksibel dengan kombinasi warna dasar cokelat tua dan merah terang. Terdapat logo merek nabati berwarna putih pada latar merah, serta logo Richoco pada label bawah. Di bagian atas terdapat teks bertuliskan kemasan baru dengan latar warna biru.	{"product_name": "Richoco Chocolate Cream Wafer", "brand": "Nabati", "category": "makanan ringan", "description": "Produk ini merupakan wafer renyah berlapis krim cokelat yang lezat. Makanan ringan ini sering dikonsumsi sebagai camilan sehari-hari atau teman minum teh. Produk ini hadir dengan varian rasa krim cokelat yang manis dan khas. Setiap kemasan berisi wafer berbentuk persegi panjang dengan taburan remahan wafer di sekitarnya.", "packaging_info": "Kemasan menggunakan jenis plastik fleksibel dengan kombinasi warna dasar cokelat tua dan merah terang. Terdapat logo merek nabati berwarna putih pada latar merah, serta logo Richoco pada label bawah. Di bagian atas terdapat teks bertuliskan kemasan baru dengan latar warna biru.", "conclusion": "Produk ini adalah Richoco Chocolate Cream Wafer dari merek Nabati yang termasuk dalam kategori makanan ringan."}	2026-11-19 20:14:28.307521	\N	\N	\N	\N	\N	\N	\N	\N
15	Kulkas Pintu Tunggal	Polytron	Elektronik	Kulkas pintu tunggal berukuran sedang dengan desain eksterior berwarna merah gradasi yang elegan. Bodi depan dihiasi ilustrasi motif bunga berwarna merah muda yang memberikan sentuhan estetis. Alat rumah tangga ini dirancang untuk mendinginkan dan menyimpan bahan makanan sehari-hari secara praktis.	Berbentuk unit pendingin rumah tangga berpintu tunggal dengan balutan warna merah menyala pada bagian depan. Terdapat logo merek bertuliskan POLYTRON di bagian atas serta desain grafis bunga merah muda yang membentang secara vertikal di tengah bodi kulkas.	{"product_name": "Kulkas Pintu Tunggal", "brand": "POLYTRON", "category": "Elektronik", "description": "Kulkas pintu tunggal berukuran sedang dengan desain eksterior berwarna merah gradasi yang elegan. Bodi depan dihiasi ilustrasi motif bunga berwarna merah muda yang memberikan sentuhan estetis. Alat rumah tangga ini dirancang untuk mendinginkan dan menyimpan bahan makanan sehari-hari secara praktis.", "packaging_info": "Berbentuk unit pendingin rumah tangga berpintu tunggal dengan balutan warna merah menyala pada bagian depan. Terdapat logo merek bertuliskan POLYTRON di bagian atas serta desain grafis bunga merah muda yang membentang secara vertikal di tengah bodi kulkas.", "conclusion": "Produk ini merupakan kulkas satu pintu dari merek POLYTRON yang termasuk dalam kategori elektronik rumah tangga dengan desain motif bunga khas."}	2026-11-20 22:21:16.339467	\N	\N	\N	\N	\N	\N	\N	\N
16	Sapi Panggang	Chitato	makanan ringan	Produk ini merupakan makanan ringan keripik kentang bergelombang rasa sapi panggang yang populer. Keripik ini memiliki tekstur renyah dengan potongan bergelombang yang khas untuk menahan bumbu. Biasanya dikonsumsi sebagai camilan siap saji di berbagai kesempatan santai.	Kemasan berupa bungkus plastik fleksibel berwarna dominan cokelat tua. Pada bagian depan terdapat logo merek Chitato berwarna kuning dengan latar belakang ilustrasi potongan daging sapi panggang dan keripik kentang.	{"product_name": "Sapi Panggang", "brand": "Chitato", "category": "makanan ringan", "description": "Produk ini merupakan makanan ringan keripik kentang bergelombang rasa sapi panggang yang populer. Keripik ini memiliki tekstur renyah dengan potongan bergelombang yang khas untuk menahan bumbu. Biasanya dikonsumsi sebagai camilan siap saji di berbagai kesempatan santai.", "packaging_info": "Kemasan berupa bungkus plastik fleksibel berwarna dominan cokelat tua. Pada bagian depan terdapat logo merek Chitato berwarna kuning dengan latar belakang ilustrasi potongan daging sapi panggang dan keripik kentang.", "conclusion": "Produk ini adalah keripik kentang rasa sapi panggang dari merek Chitato yang termasuk dalam kategori makanan ringan."}	2026-11-24 22:10:14.195204	\N	\N	\N	\N	\N	\N	\N	\N
17	Chitato Sapi Panggang	Chitato	makanan ringan	Chitato Sapi Panggang adalah makanan ringan keripik kentang bergelombang yang populer di Indonesia. Produk ini memiliki rasa gurih khas daging sapi panggang yang kuat pada setiap kepingannya. Keripik kentang ini sangat cocok dinikmati sebagai camilan santai bersama keluarga atau teman. Produk dikemas dalam kemasan plastik fleksibel berwarna cokelat tua.	Kemasan produk berupa kantong plastik fleksibel berwarna dominan cokelat tua. Pada bagian depan terdapat logo merek Chitato berwarna kuning dengan aksen putih, ilustrasi daging sapi panggang, serta gambar keripik kentang bergelombang. Terdapat pula tulisan Sapi Panggang dan label halal pada bagian kemasan.	{"product_name": "Chitato Sapi Panggang", "brand": "Chitato", "category": "makanan ringan", "description": "Chitato Sapi Panggang adalah makanan ringan keripik kentang bergelombang yang populer di Indonesia. Produk ini memiliki rasa gurih khas daging sapi panggang yang kuat pada setiap kepingannya. Keripik kentang ini sangat cocok dinikmati sebagai camilan santai bersama keluarga atau teman. Produk dikemas dalam kemasan plastik fleksibel berwarna cokelat tua.", "packaging_info": "Kemasan produk berupa kantong plastik fleksibel berwarna dominan cokelat tua. Pada bagian depan terdapat logo merek Chitato berwarna kuning dengan aksen putih, ilustrasi daging sapi panggang, serta gambar keripik kentang bergelombang. Terdapat pula tulisan Sapi Panggang dan label halal pada bagian kemasan.", "conclusion": "Produk ini adalah makanan ringan keripik kentang dengan merek Chitato varian Sapi Panggang yang dikemas dalam kantong plastik berwarna cokelat."}	2026-11-24 22:29:44.693788	\N	\N	\N	\N	\N	\N	\N	\N
18	Chitato Rasa Sapi Panggang	Chitato	Makanan ringan	Chitato Rasa Sapi Panggang adalah makanan ringan keripik kentang bergelombang yang memiliki cita rasa gurih dan lezat. Produk ini dikemas secara higienis dalam kemasan plastik fleksibel yang kedap udara untuk menjaga kerenyahan keripik. Keripik ini cocok dikonsumsi sebagai camilan santai bersama keluarga atau teman di berbagai kesempatan.	Kemasan produk menggunakan jenis bungkus plastik fleksibel atau bantal berwarna dominan cokelat gelap. Pada bagian depan terdapat logo merek Chitato berwarna kuning dengan aksen putih, gambar potongan daging sapi panggang, serta ilustrasi keripik kentang bergelombang. Terdapat pula tulisan 'Rasa Sapi Panggang' beserta label halal pada kemasan.	{"product_name": "Chitato Rasa Sapi Panggang", "brand": "Chitato", "category": "Makanan ringan", "description": "Chitato Rasa Sapi Panggang adalah makanan ringan keripik kentang bergelombang yang memiliki cita rasa gurih dan lezat. Produk ini dikemas secara higienis dalam kemasan plastik fleksibel yang kedap udara untuk menjaga kerenyahan keripik. Keripik ini cocok dikonsumsi sebagai camilan santai bersama keluarga atau teman di berbagai kesempatan.", "packaging_info": "Kemasan produk menggunakan jenis bungkus plastik fleksibel atau bantal berwarna dominan cokelat gelap. Pada bagian depan terdapat logo merek Chitato berwarna kuning dengan aksen putih, gambar potongan daging sapi panggang, serta ilustrasi keripik kentang bergelombang. Terdapat pula tulisan 'Rasa Sapi Panggang' beserta label halal pada kemasan.", "conclusion": "Produk ini adalah keripik kentang Chitato dengan varian rasa sapi panggang yang termasuk dalam kategori makanan ringan."}	2026-12-01 21:07:35.25734	\N	\N	\N	\N	\N	\N	\N	\N
20	Minuman Serbuk Cokelat Paduan dengan Malt Active-Go	Nestle Milo	Minuman kemasan	Minuman serbuk cokelat paduan dengan malt yang dikemas praktis untuk diseduh menjadi minuman bernutrisi. Produk ini dilengkapi dengan formula Activ-Go dan memiliki netto 22 gram per kemasan sachet. Minuman ini populer dikonsumsi sehari-hari baik dalam keadaan hangat maupun dingin sebagai penunjang energi.	Kemasan berbentuk sachet fleksibel dengan kombinasi warna dominan hijau dan kuning. Terdapat logo merek Milo yang besar di bagian tengah, ilustrasi pemain sepak bola, serta informasi kandungan gizi dan label promo beli 10 gratis 1 pada bagian atas kemasan.	{"product_name": "Minuman Serbuk Cokelat Paduan dengan Malt Active-Go", "brand": "Nestle Milo", "category": "Minuman kemasan", "description": "Minuman serbuk cokelat paduan dengan malt yang dikemas praktis untuk diseduh menjadi minuman bernutrisi. Produk ini dilengkapi dengan formula Activ-Go dan memiliki netto 22 gram per kemasan sachet. Minuman ini populer dikonsumsi sehari-hari baik dalam keadaan hangat maupun dingin sebagai penunjang energi.", "packaging_info": "Kemasan berbentuk sachet fleksibel dengan kombinasi warna dominan hijau dan kuning. Terdapat logo merek Milo yang besar di bagian tengah, ilustrasi pemain sepak bola, serta informasi kandungan gizi dan label promo beli 10 gratis 1 pada bagian atas kemasan.", "conclusion": "Produk ini adalah minuman serbuk cokelat instan dari merek Nestle Milo yang dikemas dalam bentuk sachet praktis."}	2026-12-01 22:53:04.50245	\N	\N	\N	\N	\N	\N	\N	\N
19	XT-50 Motorcycle SAE 20W 50 JASO MA / API SG 4T 800mL	A-TEN	Oli motor	Produk ini merupakan minyak pelumas mesin sepeda motor empat langkah atau 4T dengan tingkat kekentalan SAE 20W-50. Oli ini dirancang khusus untuk mesin kendaraan roda dua dengan standar JASO MA dan API SG. Kemasan produk ini memiliki volume 800 mL yang ditujukan untuk perawatan rutin kendaraan.	Botol plastik berwarna hitam legam dengan desain ergonomis dan tutup botol berulir berwarna merah mencolok. Label bagian depan menampilkan logo merek A-TEN dengan latar belakang kombinasi warna kuning, putih, dan abu-abu. Terdapat ilustrasi pengendara motor bersama teks informasi produk yang jelas terbaca.	{"product_name": "XT-50 Motorcycle SAE 20W 50 JASO MA / API SG 4T 800mL", "brand": "A-TEN", "category": "Oli motor", "description": "Produk ini merupakan minyak pelumas mesin sepeda motor empat langkah atau 4T dengan tingkat kekentalan SAE 20W-50. Oli ini dirancang khusus untuk mesin kendaraan roda dua dengan standar JASO MA dan API SG. Kemasan produk ini memiliki volume 800 mL yang ditujukan untuk perawatan rutin kendaraan.", "packaging_info": "Botol plastik berwarna hitam legam dengan desain ergonomis dan tutup botol berulir berwarna merah mencolok. Label bagian depan menampilkan logo merek A-TEN dengan latar belakang kombinasi warna kuning, putih, dan abu-abu. Terdapat ilustrasi pengendara motor bersama teks informasi produk yang jelas terbaca.", "conclusion": "Produk ini adalah oli mesin motor XT-50 dari merek A-TEN yang termasuk dalam kategori produk perawatan kendaraan bermotor."}	2026-12-01 22:29:11.046455	\N	\N	\N	\N	\N	\N	\N	\N
32	Ultramilk 250ml	Ultra Milk	Susu UHT full cream	Ultra Milk Full Cream merupakan susu cair yang diproses dengan metode Ultra High Temperature (UHT). Produsen menjelaskan bahwa susu dipanaskan pada suhu tinggi dalam waktu singkat untuk mengurangi mikroorganisme patogen.	Kemasan karton aseptik dengan volume 250 ml. Produsen menjelaskan penggunaan kemasan berlapis untuk melindungi isi produk.	{}	2026-12-14 23:41:15.151624	\N	23	Bahan dasar produk Ultra Milk Full Cream menurut produsen adalah susu segar. Periksa label aktual untuk daftar bahan lengkap.	Nilai gizi lengkap harus mengikuti label Ultra Milk Full Cream pada kemasan.	Siap diminum. Dapat dikonsumsi langsung atau digunakan sebagai bahan campuran makanan sesuai kebutuhan.	Sebelum dibuka, simpan di tempat kering, bersih, dan sejuk pada suhu ruang. Setelah dibuka, tutup rapat dan simpan pada suhu sekitar 4°C; habiskan maksimal dalam 7 hari sesuai petunjuk produsen.	https://www.ultrajaya.co.id/products/ultra-milk-full-Cream/ind	Referensi produsen tersedia; cocokkan varian dan label aktual
21	Air Mineral Pegunungan	Le Minerale	Minuman kemasan	Le Minerale adalah produk air mineral pegunungan dalam kemasan botol plastik transparan yang praktis untuk dikonsumsi sehari-hari. Air ini berasal dari sumber mata air pegunungan pilihan yang diproses secara higienis untuk menjaga kesegarannya. Produk ini sangat populer di Indonesia sebagai pelepas dahaga yang menyegarkan setiap saat.	Dikemas dalam botol plastik bening bergelombang dengan tutup botol berwarna biru muda. Label produk menampilkan logo merek Le Minerale berwarna merah dengan ilustrasi pegunungan hijau dan tetesan air berwarna biru di bagian tengah depan.	{"product_name": "Air Mineral Pegunungan", "brand": "Le Minerale", "category": "Minuman kemasan", "description": "Le Minerale adalah produk air mineral pegunungan dalam kemasan botol plastik transparan yang praktis untuk dikonsumsi sehari-hari. Air ini berasal dari sumber mata air pegunungan pilihan yang diproses secara higienis untuk menjaga kesegarannya. Produk ini sangat populer di Indonesia sebagai pelepas dahaga yang menyegarkan setiap saat.", "packaging_info": "Dikemas dalam botol plastik bening bergelombang dengan tutup botol berwarna biru muda. Label produk menampilkan logo merek Le Minerale berwarna merah dengan ilustrasi pegunungan hijau dan tetesan air berwarna biru di bagian tengah depan.", "conclusion": "Produk ini adalah air mineral pegunungan bermerek Le Minerale yang termasuk dalam kategori minuman kemasan."}	2026-12-02 10:56:17.388119	\N	\N	\N	\N	\N	\N	\N	\N
22	XT-50 Motorcycle SAE 20W 50	A-TEN	Oli dan pelumas kendaraan	Produk ini adalah oli mesin motor semi sintetik dengan teknologi ester yang dirancang untuk memberikan performa optimal pada mesin kendaraan roda dua. Oli ini memiliki spesifikasi SAE 20W 50, JASO MA, dan API SG yang membantu melindungi komponen internal mesin. Pelumas ini dikemas dalam botol hitam dengan volume delapan ratus mililiter untuk kebutuhan perawatan mesin sepeda motor.	Kemasan berupa botol plastik berwarna hitam pekat dengan tutup botol putar berwarna merah mencolok di bagian atas. Label depan menampilkan logo merek A-TEN di bagian atas dengan ilustrasi pengendara sepeda motor dan informasi teknis seperti viskositas SAE 20W 50, standar JASO MA, API SG, serta kode 4T dan kapasitas 800mL.	{"product_name": "XT-50 Motorcycle SAE 20W 50", "brand": "A-TEN", "category": "Oli dan pelumas kendaraan", "description": "Produk ini adalah oli mesin motor semi sintetik dengan teknologi ester yang dirancang untuk memberikan performa optimal pada mesin kendaraan roda dua. Oli ini memiliki spesifikasi SAE 20W 50, JASO MA, dan API SG yang membantu melindungi komponen internal mesin. Pelumas ini dikemas dalam botol hitam dengan volume delapan ratus mililiter untuk kebutuhan perawatan mesin sepeda motor.", "packaging_info": "Kemasan berupa botol plastik berwarna hitam pekat dengan tutup botol putar berwarna merah mencolok di bagian atas. Label depan menampilkan logo merek A-TEN di bagian atas dengan ilustrasi pengendara sepeda motor dan informasi teknis seperti viskositas SAE 20W 50, standar JASO MA, API SG, serta kode 4T dan kapasitas 800mL.", "conclusion": "Produk ini adalah oli mesin motor XT-50 Motorcycle dari merek A-TEN, yang termasuk dalam kategori oli dan pelumas kendaraan."}	2026-12-09 10:01:23.079788	\N	\N	\N	\N	\N	\N	\N	\N
23	XT-50 Motorcycle SAE 20W 50 JASO MA / API SG 4T	A-TEN	Oli dan pelumas kendaraan	Produk ini adalah oli mesin motor jenis semi sintetik yang dirancang untuk memberikan perlindungan dan performa optimal pada mesin kendaraan roda dua empat tak. Oli ini memiliki spesifikasi viskositas SAE 20W-50 dengan standar JASO MA dan API SG yang cocok untuk penggunaan sehari-hari. Kemasannya dilengkapi dengan label bergambar pengendara motor dan berbagai informasi teknis mengenai keunggulan produk.	Botol plastik berwarna hitam dengan desain ergonomis dan tutup botol berulir berwarna merah mencolok. Label depan menampilkan logo merek A-TEN, ilustrasi pengendara sepeda motor, serta keterangan teks mengenai spesifikasi oli, viskositas, dan volume kemasan.	{"product_name": "XT-50 Motorcycle SAE 20W 50 JASO MA / API SG 4T", "brand": "A-TEN", "category": "Oli dan pelumas kendaraan", "description": "Produk ini adalah oli mesin motor jenis semi sintetik yang dirancang untuk memberikan perlindungan dan performa optimal pada mesin kendaraan roda dua empat tak. Oli ini memiliki spesifikasi viskositas SAE 20W-50 dengan standar JASO MA dan API SG yang cocok untuk penggunaan sehari-hari. Kemasannya dilengkapi dengan label bergambar pengendara motor dan berbagai informasi teknis mengenai keunggulan produk.", "packaging_info": "Botol plastik berwarna hitam dengan desain ergonomis dan tutup botol berulir berwarna merah mencolok. Label depan menampilkan logo merek A-TEN, ilustrasi pengendara sepeda motor, serta keterangan teks mengenai spesifikasi oli, viskositas, dan volume kemasan.", "conclusion": "Produk ini adalah oli mesin motor 4T bermerek A-TEN dengan varian XT-50 Motorcycle yang termasuk dalam kategori pelumas kendaraan."}	2026-12-09 10:01:29.830675	\N	\N	\N	\N	\N	\N	\N	\N
27	Le Minerale 600ml	Le Minerale	Air mineral	Le Minerale merupakan air minum dalam kemasan yang menurut produsennya berasal dari pegunungan terpilih. Air dikemas menggunakan teknologi Mineral Protection System.	Botol air mineral dengan volume 600 ml sesuai kelas dataset.	{"class_name": "Le Minerale 600ml", "product_name": "Le Minerale 600ml", "brand": "Le Minerale", "category": "Air mineral", "product_type": "bottled_water", "product_type_label": "Air mineral", "description": "Le Minerale merupakan air minum dalam kemasan yang menurut produsennya berasal dari pegunungan terpilih. Air dikemas menggunakan teknologi Mineral Protection System.", "packaging_info": "Botol air mineral dengan volume 600 ml sesuai kelas dataset.", "specifications": {"composition": "Kadar kalsium, magnesium, natrium, dan mineral lainnya harus mengikuti label botol aktual.", "net_content": "600 ml", "manufacturer": "Le Minerale", "serving_info": "Siap dikonsumsi sebagai air minum. Pastikan segel botol utuh.", "storage_info": "Simpan dalam kondisi tertutup dan jauh dari panas langsung.", "nutrition_info": "Rincian kandungan mineral spesifik belum diverifikasi."}, "knowledge": [{"topic": "deskripsi", "question": "Apa itu Le Minerale 600ml?", "answer": "Le Minerale merupakan air minum dalam kemasan yang menurut produsennya berasal dari pegunungan terpilih. Air dikemas menggunakan teknologi Mineral Protection System.", "source_name": "Le Minerale", "source_url": "https://www.leminerale.com/product", "verified_at": null}, {"topic": "kemasan", "question": "Bagaimana informasi kemasan Le Minerale 600ml?", "answer": "Botol air mineral dengan volume 600 ml sesuai kelas dataset.", "source_name": "Le Minerale", "source_url": "https://www.leminerale.com/product", "verified_at": null}, {"topic": "komposisi", "question": "Apa komposisi Le Minerale 600ml?", "answer": "Kadar kalsium, magnesium, natrium, dan mineral lainnya harus mengikuti label botol aktual.", "source_name": "Le Minerale", "source_url": "https://www.leminerale.com/product", "verified_at": null}, {"topic": "penyimpanan", "question": "Bagaimana cara menyimpan Le Minerale 600ml?", "answer": "Simpan dalam kondisi tertutup dan jauh dari panas langsung.", "source_name": "Le Minerale", "source_url": "https://www.leminerale.com/product", "verified_at": null}, {"topic": "kegunaan", "question": "Apa kegunaan Le Minerale 600ml?", "answer": "Le Minerale 600ml merupakan air minum dalam kemasan untuk kebutuhan konsumsi air sehari-hari.", "source_name": null, "source_url": null, "verified_at": null}, {"topic": "karakteristik", "question": "Apa karakteristik utama Le Minerale 600ml?", "answer": "Produk berupa air minum dalam botol. Rincian kandungan mineral perlu diperiksa langsung pada label produk.", "source_name": null, "source_url": null, "verified_at": null}, {"topic": "cara_konsumsi", "question": "Bagaimana cara mengonsumsi atau menyajikan Le Minerale 600ml?", "answer": "Produk siap diminum setelah segel dibuka. Tutup kembali botol jika belum dihabiskan.", "source_name": null, "source_url": null, "verified_at": null}, {"topic": "penyimpanan", "question": "Bagaimana cara menjaga kualitas Le Minerale 600ml?", "answer": "Simpan di tempat bersih dan hindari sinar matahari langsung serta suhu panas berlebihan.", "source_name": null, "source_url": null, "verified_at": null}, {"topic": "pemeriksaan", "question": "Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Le Minerale 600ml?", "answer": "Periksa keutuhan segel, kondisi botol, tanggal kedaluwarsa, dan informasi produk pada label.", "source_name": null, "source_url": null, "verified_at": null}], "conclusion": "Model YOLO26s mengenali produk Le Minerale 600ml dengan merek Le Minerale. Skor confidence deteksi sebesar 60.65%. Produk termasuk kategori Air mineral.", "confidence": 0.6065, "detected_objects": [{"class_id": 9, "class_name": "Le Minerale 600ml", "confidence": 0.6065}], "model": "YOLO26s", "source_name": "Le Minerale", "source_url": "https://www.leminerale.com/product"}	2026-12-14 22:49:06.578124	\N	10	Informasi mineral spesifik seperti kadar kalsium, magnesium, natrium, dan komponen lainnya harus mengikuti label botol yang diperiksa.	Tabel kandungan mineral spesifik belum dimasukkan karena perlu dicocokkan dengan label produk aktual.	Siap dikonsumsi sebagai air minum. Pastikan segel botol utuh sebelum dibuka.	Simpan dalam kondisi tertutup dan jauh dari panas langsung. Ikuti ketentuan penyimpanan pada kemasan.	https://www.leminerale.com/product	Referensi produsen tersedia; rincian mineral perlu dicocokkan dengan label
24	Sports Water Bottle	Tidak dapat dipastikan	Perlengkapan rumah tangga	Botol air minum ini dirancang khusus untuk kebutuhan olahraga dan aktivitas fisik sehari-hari. Produk ini memiliki bentuk silinder tinggi dengan warna hijau transparan dan dilengkapi tulisan mencolok bertuliskan sports di bagian bodi depan. Bagian tutup botol menggunakan sistem ulir dengan tambahan tali pengikat berwarna oranye untuk memudahkan proses membawa.	Kemasan berupa botol minum plastik transparan berwarna hijau tua dengan desain silinder tinggi. Bagian tutup menggunakan model ulir berwarna hijau yang dipadukan dengan pengait atau tali pegangan fleksibel berwarna oranye cerah. Pada bodi botol terdapat label grafis dan tulisan sports berwarna oranye keemasan dengan aksen kotak-kotak kecil.	{"product_name": "Sports Water Bottle", "brand": "Tidak dapat dipastikan", "category": "Perlengkapan rumah tangga", "description": "Botol air minum ini dirancang khusus untuk kebutuhan olahraga dan aktivitas fisik sehari-hari. Produk ini memiliki bentuk silinder tinggi dengan warna hijau transparan dan dilengkapi tulisan mencolok bertuliskan sports di bagian bodi depan. Bagian tutup botol menggunakan sistem ulir dengan tambahan tali pengikat berwarna oranye untuk memudahkan proses membawa.", "packaging_info": "Kemasan berupa botol minum plastik transparan berwarna hijau tua dengan desain silinder tinggi. Bagian tutup menggunakan model ulir berwarna hijau yang dipadukan dengan pengait atau tali pegangan fleksibel berwarna oranye cerah. Pada bodi botol terdapat label grafis dan tulisan sports berwarna oranye keemasan dengan aksen kotak-kotak kecil.", "conclusion": "Produk ini merupakan botol minum olahraga atau sports water bottle yang termasuk dalam kategori perlengkapan rumah tangga dan aktivitas luar ruangan."}	2026-12-09 10:05:32.982207	\N	\N	\N	\N	\N	\N	\N	\N
28	Chitato Sapi 68gr	Chitato	Keripik kentang	Camilan keripik kentang Chitato dengan rasa sapi sesuai nama kelas deteksi. Produk memiliki karakter keripik kentang renyah dengan potongan bergelombang.	Kemasan camilan dengan berat bersih 68 gram sesuai kelas dataset.	{"class_name": "Chitato Sapi 68gr", "product_name": "Chitato Sapi 68gr", "brand": "Chitato", "category": "Makanan ringan", "product_type": "snack", "product_type_label": "Makanan ringan", "description": "Informasi belum tersedia.", "packaging_info": "Informasi kemasan belum tersedia.", "specifications": {}, "knowledge": [], "conclusion": "Model YOLO26s mengenali produk Chitato Sapi 68gr dengan merek Chitato. Skor confidence deteksi sebesar 35.92%. Produk termasuk kategori Makanan ringan.", "confidence": 0.3592, "detected_objects": [{"class_id": 2, "class_name": "Chitato Sapi 68gr", "confidence": 0.3592}, {"class_id": 0, "class_name": "Aqua 600ml", "confidence": 0.341}], "model": "YOLO26s", "source_name": null, "source_url": null}	2026-12-14 23:16:46.094656	\N	3	Komposisi lengkap dan daftar alergen perlu diperiksa pada label varian rasa sapi yang digunakan.	Nilai energi, lemak, karbohidrat, protein, dan natrium belum diverifikasi.	Siap dikonsumsi langsung sebagai camilan. Tutup kembali kemasan setelah dibuka.	Simpan di tempat kering dan sejuk. Jaga kemasan tetap tertutup agar kerenyahan terpelihara.	https://www.indofood.com/product/chitato/news	Deskripsi umum; rincian varian perlu diverifikasi
26	Silverqueen Chunky Bar	SilverQueen	Cokelat batangan	SilverQueen Chunky Bar merupakan produk cokelat batangan dari merek SilverQueen. Varian Chunky memiliki tekstur dengan potongan atau tambahan bahan yang memberikan sensasi renyah.	Kemasan cokelat batangan. Berat bersih, jenis cokelat, dan tambahan bahan mengikuti varian pada label.	{"class_name": "Silverqueen Chunky Bar", "product_name": "Silverqueen Chunky Bar", "brand": "SilverQueen", "category": "Cokelat", "product_type": "chocolate", "product_type_label": "Cokelat", "description": "Informasi belum tersedia.", "packaging_info": "Informasi kemasan belum tersedia.", "specifications": {}, "knowledge": [], "conclusion": "Model YOLO26s mengenali produk Silverqueen Chunky Bar dengan merek SilverQueen. Skor confidence deteksi sebesar 63.54%. Produk termasuk kategori Cokelat.", "confidence": 0.6354, "detected_objects": [{"class_id": 17, "class_name": "Silverqueen Chunky Bar", "confidence": 0.6354}, {"class_id": 17, "class_name": "Silverqueen Chunky Bar", "confidence": 0.413}, {"class_id": 2, "class_name": "Chitato Sapi 68gr", "confidence": 0.3065}], "model": "YOLO26s", "source_name": null, "source_url": null}	2026-12-14 22:45:44.990303	\N	18	Komposisi, jenis kacang, kandungan susu, kedelai, dan informasi alergen harus diperiksa pada label aktual.	Informasi nilai gizi belum diverifikasi untuk ukuran dan varian kelas ini.	Siap dikonsumsi langsung. Hindari paparan panas yang dapat menyebabkan cokelat meleleh.	Simpan di tempat sejuk dan kering serta hindari paparan sinar matahari langsung.	\N	Deskripsi umum; komposisi dan alergen perlu diverifikasi
25	Indomie Goreng	Indomie	Mi instan goreng	Indomie Goreng merupakan produk mi instan tanpa kuah. Mi yang telah dimasak dan ditiriskan dicampurkan dengan bumbu serta pelengkap yang tersedia dalam kemasan.	Umumnya berupa bungkus mi instan berisi mi kering dan sachet bumbu serta pelengkap.	{"class_name": "Indomie Goreng", "product_name": "Indomie Goreng", "brand": "Indomie", "category": "Mi instan goreng", "product_type": "instant_noodles", "product_type_label": "Mi instan", "description": "Indomie Goreng merupakan produk mi instan tanpa kuah. Mi yang telah dimasak dan ditiriskan dicampurkan dengan bumbu serta pelengkap yang tersedia dalam kemasan.", "packaging_info": "Umumnya berupa bungkus mi instan berisi mi kering dan sachet bumbu serta pelengkap.", "specifications": {"composition": "Komposisi mi, bumbu, dan informasi alergen perlu dicocokkan dengan label kemasan.", "cooking_info": "Rebus mi sesuai petunjuk kemasan, tiriskan, lalu campurkan dengan bumbu dan pelengkap.", "storage_info": "Simpan di tempat kering dan sejuk serta hindari kelembapan.", "allergen_info": "Periksa pernyataan alergen pada kemasan.", "nutrition_info": "Informasi nilai gizi mengikuti tabel pada kemasan aktual."}, "knowledge": [{"topic": "deskripsi", "question": "Apa itu Indomie Goreng?", "answer": "Indomie Goreng merupakan produk mi instan tanpa kuah. Mi yang telah dimasak dan ditiriskan dicampurkan dengan bumbu serta pelengkap yang tersedia dalam kemasan.", "source_name": "Indomie", "source_url": "https://www.indomie.com/products", "verified_at": null}, {"topic": "kemasan", "question": "Bagaimana informasi kemasan Indomie Goreng?", "answer": "Umumnya berupa bungkus mi instan berisi mi kering dan sachet bumbu serta pelengkap.", "source_name": "Indomie", "source_url": "https://www.indomie.com/products", "verified_at": null}, {"topic": "komposisi", "question": "Apa komposisi Indomie Goreng?", "answer": "Komposisi mi, bumbu, dan informasi alergen perlu dicocokkan dengan label kemasan.", "source_name": "Indomie", "source_url": "https://www.indomie.com/products", "verified_at": null}, {"topic": "penyimpanan", "question": "Bagaimana cara menyimpan Indomie Goreng?", "answer": "Simpan di tempat kering dan sejuk serta hindari kelembapan.", "source_name": "Indomie", "source_url": "https://www.indomie.com/products", "verified_at": null}, {"topic": "kegunaan", "question": "Apa kegunaan Indomie Goreng?", "answer": "Indomie Goreng merupakan mi instan tanpa kuah yang disajikan dengan bumbu dan pelengkap.", "source_name": null, "source_url": null, "verified_at": null}, {"topic": "karakteristik", "question": "Apa karakteristik utama Indomie Goreng?", "answer": "Produk memiliki karakteristik mi yang dimasak, ditiriskan, lalu dicampur dengan bumbu. Varian pelengkap mengikuti isi kemasan.", "source_name": null, "source_url": null, "verified_at": null}, {"topic": "cara_konsumsi", "question": "Bagaimana cara mengonsumsi atau menyajikan Indomie Goreng?", "answer": "Rebus mi sesuai petunjuk kemasan, tiriskan, lalu campurkan dengan bumbu dan pelengkap yang tersedia.", "source_name": null, "source_url": null, "verified_at": null}, {"topic": "penyimpanan", "question": "Bagaimana cara menjaga kualitas Indomie Goreng?", "answer": "Simpan di tempat kering dan sejuk serta hindari kemasan terkena air atau kelembapan.", "source_name": null, "source_url": null, "verified_at": null}, {"topic": "pemeriksaan", "question": "Apa yang perlu diperiksa sebelum menggunakan atau mengonsumsi Indomie Goreng?", "answer": "Periksa segel kemasan, tanggal kedaluwarsa, kondisi mi, dan kelengkapan sachet bumbu sebelum dimasak.", "source_name": null, "source_url": null, "verified_at": null}], "conclusion": "Model YOLO26s mengenali produk Indomie Goreng dengan merek Indomie. Skor confidence deteksi sebesar 90.61%. Produk termasuk kategori Mi instan goreng.", "confidence": 0.9061, "detected_objects": [{"class_id": 8, "class_name": "Indomie Goreng", "confidence": 0.9061}], "model": "YOLO26s", "source_name": "Indomie", "source_url": "https://www.indomie.com/products"}	2026-12-13 22:48:39.289071	\N	9	Komposisi mi dan bumbu, termasuk informasi alergen, harus diperiksa pada label varian yang terdeteksi.	Nilai energi dan zat gizi harus mengikuti tabel informasi nilai gizi pada kemasan aktual.	Rebus mi sesuai petunjuk kemasan, tiriskan, kemudian campurkan dengan bumbu dan pelengkap.	Simpan di tempat kering dan sejuk serta hindari kelembapan.	https://www.indomie.com/products	Referensi produk tersedia; rincian label perlu diverifikasi
31	Tisu Nice	Nice	Produk tisu	Nice merupakan merek produk tisu untuk kebutuhan kebersihan sehari-hari. Jenis penggunaan perlu disesuaikan dengan produk yang terdeteksi.	Jenis tisu, jumlah lembar, lapisan, dan ukuran belum ditentukan dari nama kelas. Periksa keterangan pada bungkus.	{}	2026-12-14 23:41:15.151624	\N	21	Bahan serat dan rincian proses produksi belum diverifikasi.	Informasi nilai gizi tidak relevan untuk produk tisu.	Gunakan untuk kebutuhan mengelap atau membersihkan sesuai jenis tisu.	Simpan di tempat kering dan hindari kelembapan.	\N	Deskripsi umum; jenis dan spesifikasi perlu diverifikasi
40	Coca-Cola	Coca-Cola	Minuman berkarbonasi	Coca-Cola Original merupakan minuman ringan berkarbonasi dengan rasa kola. Produk umumnya dikonsumsi dalam keadaan dingin.	Tersedia dalam beberapa pilihan kemasan seperti botol PET dan kaleng. Ukuran kemasan harus disesuaikan dengan produk yang difoto.	{}	2026-12-14 23:41:15.151624	\N	5	Komposisi Coca-Cola Original yang tercantum pada referensi produsen meliputi air berkarbonasi, gula, pewarna karamel kelas IV, pengatur keasaman asam fosfat, konsentrat kola, dan kafein. Periksa label varian aktual.	Referensi produsen per 250 ml: energi 100 kkal, karbohidrat 27 g, gula 27 g, lemak 0 g, protein 0 g, dan natrium 15 mg.	Siap diminum. Dapat disajikan dingin sesuai petunjuk produsen.	Simpan sesuai petunjuk pada kemasan. Setelah dibuka, tutup kembali dengan rapat.	https://www.coca-cola.com/id/id/brands/coca-cola	Referensi produsen tersedia; ukuran dan label aktual perlu dicocokkan
41	Shampo Dove	Dove	Sampo	Dove merupakan merek produk perawatan rambut. Rangkaian sampo Dove memiliki varian untuk kebutuhan rambut berbeda, seperti rambut kering, rusak, dan perawatan rambut sehari-hari.	Umumnya menggunakan botol atau kemasan sachet. Ukuran dan varian harus dicocokkan dengan label produk yang difoto.	{}	2026-12-14 23:41:15.151624	\N	17	Bahan dan formula berbeda menurut varian sampo Dove. Periksa daftar ingredients pada kemasan.	Informasi nilai gizi tidak relevan untuk produk sampo.	Gunakan pada rambut basah, pijat hingga berbusa, kemudian bilas sampai bersih sesuai petunjuk kemasan.	Tutup botol atau kemasan setelah digunakan dan simpan di tempat kering.	https://www.dove.com/id/hair-care/shampoo.html	Referensi produsen tersedia; varian perlu diverifikasi
42	Tisu Paseo	Paseo	Produk tisu	Paseo merupakan merek produk tisu untuk kebutuhan kebersihan sehari-hari. Produk dapat memiliki jenis dan fungsi yang berbeda sesuai lini produknya.	Jenis tisu, jumlah lembar, lapisan, dan ukuran perlu diperiksa pada kemasan yang difoto.	{}	2026-12-14 23:41:15.151624	\N	22	Bahan serat dan rincian proses produksi belum diverifikasi.	Informasi nilai gizi tidak relevan untuk produk tisu.	Gunakan sesuai fungsi jenis tisu yang tertera pada kemasan.	Simpan di tempat kering dan hindari kelembapan.	\N	Deskripsi umum; jenis dan spesifikasi perlu diverifikasi
36	Teh Kepala Djenggot	Kepala Djenggot	Teh	Teh Kepala Djenggot merupakan produk minuman teh. Jenis daun teh, campuran, aroma, dan karakter rasa perlu dipastikan berdasarkan label kemasan.	Bentuk kemasan dan berat bersih belum ditentukan dari nama kelas. Periksa apakah produk berupa teh celup atau teh seduh.	{}	2026-12-14 23:41:15.151624	\N	20	Daftar komposisi belum diverifikasi dari sumber produsen.	Informasi nilai gizi belum tersedia.	Seduh atau siapkan sesuai petunjuk penyajian pada kemasan.	Simpan dalam kondisi tertutup di tempat kering dan terhindar dari kelembapan.	\N	Informasi dasar; jenis dan label perlu diverifikasi
37	Fanta	Fanta	Minuman berkarbonasi rasa buah	Fanta merupakan merek minuman ringan berkarbonasi dengan berbagai pilihan rasa buah. Rasa dan karakter produk perlu disesuaikan dengan varian pada kemasan yang difoto.	Tersedia dalam pilihan kemasan botol dan ukuran berbeda. Varian serta volume produk belum ditentukan dari nama kelas.	{}	2026-12-14 23:41:15.151624	\N	6	Komposisi berbeda menurut varian rasa. Periksa label produk untuk mengetahui bahan dan bahan tambahan yang digunakan.	Nilai energi dan kandungan gula berbeda menurut varian serta ukuran sajian. Belum ditetapkan untuk kelas ini.	Siap diminum. Ikuti petunjuk penyajian pada kemasan.	Simpan sesuai petunjuk kemasan dan tutup kembali setelah dibuka.	https://www.coca-cola.com/id/id/brands/fanta	Referensi merek tersedia; varian perlu diverifikasi
33	Indomie Ayam Bawang	Indomie	Mi instan kuah	Indomie Ayam Bawang merupakan produk mi instan dengan cita rasa ayam dan bawang. Produk terdiri atas mi kering dan bumbu untuk disiapkan menjadi hidangan mi kuah.	Umumnya dikemas dalam bungkus mi instan dengan mi kering dan sachet bumbu. Berat bersih mengikuti varian kemasan.	{}	2026-12-14 23:41:15.151624	\N	8	Komposisi mi, minyak, bumbu, dan kemungkinan alergen harus diperiksa pada label kemasan varian Ayam Bawang.	Informasi energi, lemak, protein, karbohidrat, dan natrium perlu mengikuti tabel nilai gizi pada kemasan.	Masak mi dan siapkan bumbu sesuai petunjuk penyajian yang tercetak pada kemasan.	Simpan di tempat kering, sejuk, dan terhindar dari kelembapan.	https://www.indomie.com/products	Deskripsi umum; komposisi perlu diverifikasi dari label
34	Sariwangi Original	Sariwangi	Teh	SariWangi merupakan merek teh Indonesia. Produk SariWangi 100 Teh Asli dijelaskan sebagai teh hitam yang dapat disajikan sebagai minuman panas maupun dingin.	Produk teh tersedia dalam format teh celup. Jumlah kantong dan berat bersih harus mengikuti kemasan yang digunakan.	{}	2026-12-14 23:41:15.151624	\N	16	Referensi produk SariWangi 100 Teh Asli mencantumkan teh hitam. Periksa label untuk memastikan kecocokan dengan varian pada gambar.	Informasi nilai gizi belum dicantumkan untuk kelas ini.	Seduh menggunakan air sesuai petunjuk pada kemasan. Dapat disajikan panas atau dingin.	Simpan dalam kemasan tertutup di tempat kering agar aroma dan kualitas teh terjaga.	https://www.tehsariwangi.com/product/sariwangi-100-teh-asli/	Referensi produsen tersedia; kecocokan varian perlu diperiksa
35	Head and Shoulders	Head & Shoulders	Sampo	Head & Shoulders merupakan produk perawatan rambut dan kulit kepala yang memiliki rangkaian sampo anti-ketombe. Setiap varian memiliki formula dan manfaat yang dapat berbeda.	Umumnya menggunakan botol atau kemasan sachet. Ukuran dan jenis kemasan mengikuti varian yang terdeteksi.	{}	2026-12-14 23:41:15.151624	\N	7	Komposisi bahan berbeda antarvarian. Daftar bahan dan bahan aktif harus mengacu pada label produk yang digunakan.	Informasi nilai gizi tidak relevan untuk produk sampo.	Gunakan pada rambut dan kulit kepala yang basah, pijat hingga berbusa, lalu bilas sesuai petunjuk kemasan.	Tutup kemasan setelah digunakan dan simpan di tempat kering.	https://www.headandshoulders.co.id/id-id/belanja-produk/shampo-anti-ketombe	Referensi produsen tersedia; varian perlu diverifikasi
29	Aqua 600ml	Aqua	Air mineral	Air minum dalam kemasan dari merek AQUA. Produk kelas ini dikenali sebagai air mineral dalam botol dengan volume 600 ml.	Botol air minum dengan ukuran 600 ml sesuai kelas dataset. Detail material dan informasi label mengikuti botol yang diperiksa.	{"class_name": "Aqua 600ml", "product_name": "Aqua 600ml", "brand": "Aqua", "category": "Minuman kemasan", "product_type": "bottled_water", "product_type_label": "Air mineral", "description": "Informasi belum tersedia.", "packaging_info": "Informasi kemasan belum tersedia.", "specifications": {}, "knowledge": [], "conclusion": "Model YOLO26s mengenali produk Aqua 600ml dengan merek Aqua. Skor confidence deteksi sebesar 35.70%. Produk termasuk kategori Minuman kemasan.", "confidence": 0.357, "detected_objects": [{"class_id": 0, "class_name": "Aqua 600ml", "confidence": 0.357}, {"class_id": 2, "class_name": "Chitato Sapi 68gr", "confidence": 0.3145}], "model": "YOLO26s", "source_name": null, "source_url": null}	2026-12-14 23:17:22.146269	\N	1	Rincian kandungan mineral spesifik belum diverifikasi dari label produk.	Informasi nilai mineral dan nutrisi spesifik belum tersedia.	Dikonsumsi sebagai air minum. Pastikan segel kemasan masih utuh sebelum digunakan.	Simpan dalam kondisi tertutup, di tempat bersih, dan jauh dari paparan panas langsung. Ikuti petunjuk pada kemasan.	\N	Informasi dasar; rincian label perlu diverifikasi
30	Milo 110ml	MILO	Minuman susu cokelat	MILO UHT Kotak 110 ml merupakan minuman siap konsumsi berbahan dasar susu dengan rasa cokelat dan malt. Produk dikemas menggunakan kemasan karton untuk minuman UHT.	Kemasan karton UHT dengan volume 110 ml.	{}	2026-12-14 23:41:15.151624	\N	12	Daftar komposisi lengkap perlu dicocokkan dengan label kemasan yang digunakan.	Referensi produsen per 110 ml: energi total 70 kkal, lemak total 2,5 g, protein 2 g, karbohidrat total 11 g, gula total 9 g, dan natrium 65 mg.	Siap diminum. Periksa kondisi kemasan sebelum dikonsumsi.	Simpan sesuai petunjuk pada kemasan. Setelah dibuka, segera konsumsi atau ikuti ketentuan penyimpanan produk.	https://www.milo.co.id/produk/milo-kotak-uht-110ml	Referensi produsen tersedia; komposisi lengkap perlu dicocokkan
43	Sabun Lifebuoy	Lifebuoy	Sabun mandi	Lifebuoy merupakan merek produk kebersihan tubuh. Produk sabunnya digunakan untuk membersihkan tubuh, sedangkan formula dan manfaat tambahan berbeda menurut varian.	Bentuk produk dapat berupa sabun batang atau sabun cair. Jenis, ukuran, dan bentuk harus dicocokkan dengan kemasan yang difoto.	{}	2026-12-14 23:41:15.151624	\N	15	Komposisi dan bahan aktif berbeda antara sabun batang, sabun cair, serta tiap varian.	Informasi nilai gizi tidak relevan untuk penggunaan sabun.	Gunakan pada tubuh sesuai petunjuk kemasan, kemudian bilas dengan air.	Simpan dalam kondisi tertutup atau kering sesuai jenis kemasan.	https://www.lifebuoy.co.id/products.html	Referensi merek tersedia; bentuk dan varian perlu diverifikasi
44	Ultramilk Strawberry	Ultra Milk	Susu UHT rasa stroberi	Ultra Milk Strawberry merupakan minuman susu UHT dengan rasa stroberi. Produk diproses menggunakan teknologi UHT dan dikemas secara aseptik.	Kemasan karton aseptik. Volume harus dicocokkan dengan angka pada kemasan yang terdeteksi.	{}	2026-12-14 23:41:15.151624	\N	25	Referensi produsen untuk varian stroberi mencantumkan susu segar, gula, penstabil, stroberi, perisa, dan pewarna karmin. Periksa label varian aktual.	Nilai energi dan zat gizi belum ditentukan untuk ukuran sajian kelas ini.	Siap diminum. Periksa kondisi kemasan sebelum dikonsumsi.	Simpan sebelum dibuka di tempat kering, bersih, dan sejuk sesuai petunjuk kemasan. Setelah dibuka, simpan di lemari pendingin dan segera habiskan sesuai label.	https://www.ultrajaya.co.id/products/ultra-milk-flavour/ind	Referensi produsen tersedia; volume dan label aktual perlu dicocokkan
45	Ultramilk Coklat 125ml	Ultra Milk	Susu UHT rasa cokelat	Ultra Milk Cokelat merupakan minuman susu UHT dengan rasa cokelat. Produk diproses melalui pemanasan suhu tinggi dan dikemas secara aseptik.	Kemasan karton aseptik dengan volume 125 ml sesuai kelas dataset.	{}	2026-12-14 23:41:15.151624	\N	24	Referensi produsen untuk Ultra Milk rasa cokelat mencantumkan susu segar, gula, bubuk kakao, penstabil, dan perisa cokelat. Cocokkan dengan label produk aktual.	Nilai energi dan zat gizi harus mengikuti tabel informasi nilai gizi pada kemasan.	Siap diminum. Periksa kondisi kemasan sebelum dikonsumsi.	Simpan sebelum dibuka di tempat kering, bersih, dan sejuk sesuai petunjuk kemasan. Setelah dibuka, simpan di lemari pendingin dan segera habiskan sesuai label.	https://www.ultrajaya.co.id/products/ultra-milk-flavour/ind	Referensi produsen tersedia; cocokkan label aktual
46	Potabee	Potabee	Camilan kentang	Potabee merupakan produk camilan berbahan dasar kentang. Varian rasa dan karakter potongan perlu disesuaikan dengan produk yang terdeteksi.	Kemasan camilan siap santap. Berat bersih dan jenis kemasan mengikuti label produk aktual.	{}	2026-12-14 23:41:15.151624	\N	14	Komposisi bahan, minyak, bumbu, dan alergen belum diverifikasi.	Informasi energi dan zat gizi belum tersedia untuk varian kelas ini.	Siap dikonsumsi langsung sebagai camilan.	Simpan dalam kondisi tertutup di tempat kering dan sejuk.	\N	Deskripsi umum; varian dan label perlu diverifikasi
47	Closeup	Closeup	Pasta gigi	Produk perawatan gigi dan mulut dari merek Closeup. Pasta gigi digunakan untuk membantu membersihkan gigi sebagai bagian dari rutinitas kebersihan mulut.	Umumnya tersedia dalam bentuk pasta gigi di dalam tube. Ukuran dan varian produk harus mengikuti kemasan yang terdeteksi.	{}	2026-12-14 23:41:15.151624	\N	4	Komposisi serta kandungan fluoride berbeda menurut varian. Periksa daftar bahan pada kemasan.	Informasi nilai gizi tidak relevan untuk penggunaan pasta gigi.	Gunakan pada sikat gigi sesuai petunjuk kemasan. Jangan ditelan.	Tutup tube setelah digunakan dan simpan di tempat bersih serta kering.	https://www.close-up.com/id/semua-produk.html	Deskripsi umum; varian perlu diverifikasi
48	Mie Sedaap	Mie Sedaap	Mi instan	Mie Sedaap merupakan produk mi instan yang tersedia dalam berbagai varian rasa dan jenis sajian. Jenis rasa dan karakter produk harus dipastikan dari kemasan yang terdeteksi.	Umumnya berupa kemasan mi instan dengan mi kering dan bumbu. Ukuran serta jenis kemasan belum ditentukan dari nama kelas.	{}	2026-12-14 23:41:15.151624	\N	11	Komposisi dan alergen berbeda menurut varian. Periksa daftar bahan pada kemasan.	Nilai energi dan informasi gizi belum diverifikasi untuk varian kelas ini.	Siapkan mi sesuai petunjuk memasak pada kemasan.	Simpan di tempat kering, sejuk, dan terhindar dari kelembapan.	\N	Deskripsi umum; varian dan label perlu diverifikasi
49	Sprite	Sprite	Minuman berkarbonasi lemon dan jeruk nipis	Sprite merupakan minuman ringan berkarbonasi dengan rasa lemon dan jeruk nipis. Produk memiliki karakter rasa asam dan menyegarkan.	Tersedia dalam pilihan botol PET dan kaleng dengan beberapa ukuran. Ukuran kemasan harus mengikuti produk yang difoto.	{}	2026-12-14 23:41:15.151624	\N	19	Referensi produsen untuk Sprite Original mencantumkan air berkarbonasi, gula, pengatur keasaman asam sitrat dan trinatrium sitrat, pengawet natrium benzoat, minyak jeruk nipis, dan minyak lemon. Cocokkan dengan label varian aktual.	Nilai gizi bergantung pada ukuran sajian dan varian. Belum ditetapkan untuk kelas ini.	Siap diminum. Produsen menyarankan penyajian dalam keadaan dingin.	Simpan sesuai petunjuk kemasan. Tutup kembali setelah dibuka.	https://www.coca-cola.com/id/id/brands/sprite	Referensi produsen tersedia; varian dan label perlu dicocokkan
\.


--
-- Data for Name: yolo_product_catalog; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.yolo_product_catalog (id, class_name, product_name, brand, category, description, packaging_info, created_at, product_type, specifications, source_name, source_url, verified_at) FROM stdin;
1	Aqua 600ml	Aqua 600ml	AQUA	Air mineral	AQUA 600ml merupakan air minum dalam kemasan dari merek AQUA. Produk ini termasuk kategori air mineral yang dapat dikonsumsi sebagai kebutuhan hidrasi sehari-hari.	Dikemas dalam botol air mineral dengan volume 600 ml sesuai kelas dataset.	2026-12-13 22:26:36.148205+07	bottled_water	{"composition": "Kandungan mineral spesifik perlu diperiksa pada label botol.", "net_content": "600 ml", "manufacturer": "AQUA", "serving_info": "Siap dikonsumsi sebagai air minum.", "storage_info": "Simpan dalam kondisi tertutup di tempat bersih dan jauh dari panas langsung.", "nutrition_info": "Informasi mineral spesifik belum diverifikasi."}	\N	\N	\N
2	Chitato Sapi 35gr	Chitato Sapi 35gr	Chitato	Keripik kentang	Chitato Sapi merupakan camilan keripik kentang dengan varian rasa sapi sesuai nama kelas deteksi. Produk dikenal dengan karakter keripik kentang bergelombang dan tekstur renyah.	Kemasan camilan dengan berat bersih 35 gram sesuai kelas dataset.	2026-12-13 22:26:36.148205+07	snack	{"usage_info": "Siap dikonsumsi langsung sebagai camilan.", "composition": "Komposisi dan bahan tambahan perlu diperiksa pada label varian rasa sapi.", "net_content": "35 gram", "storage_info": "Simpan di tempat kering dan sejuk. Tutup kembali setelah dibuka.", "allergen_info": "Periksa keterangan alergen pada kemasan.", "nutrition_info": "Informasi nilai gizi belum diverifikasi dari kemasan."}	\N	\N	\N
3	Chitato Sapi 68gr	Chitato Sapi 68gr	Chitato	Keripik kentang	Chitato Sapi merupakan camilan keripik kentang dengan varian rasa sapi sesuai nama kelas deteksi. Produk memiliki karakter potongan kentang bergelombang dengan tekstur renyah.	Kemasan camilan dengan berat bersih 68 gram sesuai kelas dataset.	2026-12-13 22:26:36.148205+07	snack	{"usage_info": "Siap dikonsumsi langsung sebagai camilan.", "composition": "Komposisi dan bahan tambahan perlu diperiksa pada label varian rasa sapi.", "net_content": "68 gram", "storage_info": "Simpan di tempat kering dan sejuk. Tutup kembali setelah dibuka.", "allergen_info": "Periksa keterangan alergen pada kemasan.", "nutrition_info": "Informasi nilai gizi belum diverifikasi dari kemasan."}	\N	\N	\N
4	Closeup	Closeup	Closeup	Pasta gigi	Closeup merupakan produk perawatan gigi dan mulut. Pasta gigi digunakan untuk membantu membersihkan gigi sebagai bagian dari rutinitas kebersihan mulut.	Umumnya dikemas dalam tube pasta gigi. Ukuran dan varian mengikuti produk yang terdeteksi.	2026-12-13 22:26:36.148205+07	oral_care	{"usage_info": "Gunakan pada sikat gigi sesuai petunjuk kemasan. Jangan ditelan.", "composition": "Komposisi dan kandungan fluoride berbeda menurut varian. Periksa label.", "storage_info": "Tutup tube setelah digunakan dan simpan di tempat bersih.", "warning_info": "Ikuti petunjuk dan peringatan pada kemasan.", "nutrition_info": "Informasi nilai gizi tidak relevan untuk pasta gigi."}	\N	\N	\N
5	Coca-Cola	Coca-Cola	Coca-Cola	Minuman berkarbonasi	Coca-Cola Original merupakan minuman ringan berkarbonasi dengan rasa kola. Produk tersedia dalam beberapa pilihan kemasan dan ukuran.	Tersedia dalam kemasan botol PET maupun kaleng. Ukuran mengikuti produk yang diperiksa.	2026-12-13 22:26:36.148205+07	carbonated_drink	{"composition": "Komposisi lengkap harus dicocokkan dengan label Coca-Cola pada kemasan.", "manufacturer": "Coca-Cola", "serving_info": "Siap diminum. Dapat disajikan dingin.", "storage_info": "Simpan sesuai petunjuk kemasan. Tutup kembali setelah dibuka.", "nutrition_info": "Nilai energi dan gula mengikuti tabel informasi gizi pada varian dan ukuran aktual."}	Coca-Cola	https://www.coca-cola.com/id/id/brands/coca-cola	\N
24	Ultramilk Coklat 125ml	Ultramilk Coklat 125ml	Ultra Milk	Susu UHT rasa cokelat	Ultra Milk Cokelat merupakan minuman susu UHT dengan rasa cokelat. Produk diproses menggunakan teknologi UHT dan dikemas secara aseptik.	Kemasan karton aseptik dengan volume 125 ml sesuai kelas dataset.	2026-12-13 22:26:36.148205+07	uht_milk	{"composition": "Komposisi susu, gula, kakao, penstabil, dan perisa harus dicocokkan dengan label aktual.", "net_content": "125 ml", "serving_info": "Siap diminum.", "storage_info": "Simpan sebelum dibuka sesuai petunjuk kemasan. Setelah dibuka, simpan dalam lemari pendingin.", "allergen_info": "Periksa label alergen. Produk mengandung komponen susu.", "nutrition_info": "Informasi nilai gizi mengikuti tabel pada kemasan."}	Ultra Jaya	https://www.ultrajaya.co.id/	\N
25	Ultramilk Strawberry	Ultramilk Strawberry	Ultra Milk	Susu UHT rasa stroberi	Ultra Milk Strawberry merupakan minuman susu UHT dengan rasa stroberi. Produk diproses menggunakan teknologi UHT dan dikemas secara aseptik.	Kemasan karton aseptik. Volume mengikuti angka pada kemasan yang terdeteksi.	2026-12-13 22:26:36.148205+07	uht_milk	{"composition": "Komposisi susu, gula, bahan stroberi, dan perisa harus dicocokkan dengan label aktual.", "serving_info": "Siap diminum.", "storage_info": "Simpan sebelum dibuka sesuai petunjuk kemasan. Setelah dibuka, simpan dalam lemari pendingin.", "allergen_info": "Periksa label alergen. Produk mengandung komponen susu.", "nutrition_info": "Informasi nilai gizi mengikuti tabel pada kemasan."}	Ultra Jaya	https://www.ultrajaya.co.id/	\N
6	Fanta	Fanta	Fanta	Minuman berkarbonasi rasa buah	Fanta merupakan merek minuman ringan berkarbonasi dengan berbagai pilihan rasa buah. Varian rasa perlu dicocokkan dengan produk yang terdeteksi.	Tersedia dalam beberapa pilihan botol dan ukuran. Detail mengikuti kemasan aktual.	2026-12-13 22:26:36.148205+07	carbonated_drink	{"composition": "Komposisi berbeda menurut varian rasa. Periksa label produk.", "serving_info": "Siap diminum. Ikuti petunjuk penyajian pada kemasan.", "storage_info": "Simpan sesuai petunjuk kemasan dan tutup kembali setelah dibuka.", "nutrition_info": "Informasi energi dan kandungan gula berbeda menurut varian."}	Coca-Cola	https://www.coca-cola.com/id/id/brands/fanta	\N
7	Head and Shoulders	Head and Shoulders	Head & Shoulders	Sampo	Head & Shoulders merupakan merek produk perawatan rambut dan kulit kepala. Rangkaian produknya memiliki beberapa varian sampo dengan formula yang dapat berbeda.	Umumnya menggunakan kemasan botol atau sachet. Ukuran dan varian perlu dicocokkan dengan label.	2026-12-13 22:26:36.148205+07	shampoo	{"usage_info": "Gunakan pada rambut basah, pijat hingga berbusa, kemudian bilas.", "composition": "Daftar bahan dan bahan aktif berbeda antarvarian. Periksa label.", "storage_info": "Tutup kemasan setelah digunakan dan simpan di tempat kering.", "warning_info": "Hindari kontak dengan mata dan ikuti petunjuk kemasan.", "nutrition_info": "Informasi nilai gizi tidak relevan untuk sampo."}	\N	\N	\N
8	Indomie Ayam Bawang	Indomie Ayam Bawang	Indomie	Mi instan kuah	Indomie Ayam Bawang merupakan mi instan dengan cita rasa ayam dan bawang. Produk disiapkan menjadi hidangan mi kuah menggunakan bumbu yang tersedia dalam kemasan.	Umumnya berupa bungkus mi instan yang berisi mi kering dan sachet bumbu. Berat bersih mengikuti label.	2026-12-13 22:26:36.148205+07	instant_noodles	{"composition": "Komposisi mi dan bumbu perlu diperiksa pada label varian Ayam Bawang.", "cooking_info": "Masak mi dan siapkan bumbu sesuai petunjuk penyajian pada kemasan.", "storage_info": "Simpan di tempat kering dan sejuk serta terhindar dari kelembapan.", "allergen_info": "Periksa pernyataan alergen pada kemasan.", "nutrition_info": "Informasi nilai gizi mengikuti tabel pada kemasan."}	Indomie	https://www.indomie.com/products	\N
9	Indomie Goreng	Indomie Goreng	Indomie	Mi instan goreng	Indomie Goreng merupakan produk mi instan tanpa kuah. Mi yang telah dimasak dan ditiriskan dicampurkan dengan bumbu serta pelengkap yang tersedia dalam kemasan.	Umumnya berupa bungkus mi instan berisi mi kering dan sachet bumbu serta pelengkap.	2026-12-13 22:26:36.148205+07	instant_noodles	{"composition": "Komposisi mi, bumbu, dan informasi alergen perlu dicocokkan dengan label kemasan.", "cooking_info": "Rebus mi sesuai petunjuk kemasan, tiriskan, lalu campurkan dengan bumbu dan pelengkap.", "storage_info": "Simpan di tempat kering dan sejuk serta hindari kelembapan.", "allergen_info": "Periksa pernyataan alergen pada kemasan.", "nutrition_info": "Informasi nilai gizi mengikuti tabel pada kemasan aktual."}	Indomie	https://www.indomie.com/products	\N
10	Le Minerale 600ml	Le Minerale 600ml	Le Minerale	Air mineral	Le Minerale merupakan air minum dalam kemasan yang menurut produsennya berasal dari pegunungan terpilih. Air dikemas menggunakan teknologi Mineral Protection System.	Botol air mineral dengan volume 600 ml sesuai kelas dataset.	2026-12-13 22:26:36.148205+07	bottled_water	{"composition": "Kadar kalsium, magnesium, natrium, dan mineral lainnya harus mengikuti label botol aktual.", "net_content": "600 ml", "manufacturer": "Le Minerale", "serving_info": "Siap dikonsumsi sebagai air minum. Pastikan segel botol utuh.", "storage_info": "Simpan dalam kondisi tertutup dan jauh dari panas langsung.", "nutrition_info": "Rincian kandungan mineral spesifik belum diverifikasi."}	Le Minerale	https://www.leminerale.com/product	\N
11	Mie Sedaap	Mie Sedaap	Mie Sedaap	Mi instan	Mie Sedaap merupakan produk mi instan yang tersedia dalam berbagai varian rasa dan jenis sajian. Varian perlu dipastikan dari kemasan yang terdeteksi.	Umumnya berupa kemasan mi instan yang berisi mi kering dan bumbu. Ukuran mengikuti kemasan aktual.	2026-12-13 22:26:36.148205+07	instant_noodles	{"composition": "Komposisi dan alergen berbeda menurut varian. Periksa label.", "cooking_info": "Siapkan mi sesuai petunjuk memasak pada kemasan.", "storage_info": "Simpan di tempat kering dan sejuk.", "allergen_info": "Periksa pernyataan alergen pada kemasan.", "nutrition_info": "Informasi nilai gizi perlu dicocokkan dengan varian dan kemasan."}	Wings Food	\N	\N
12	Milo 110ml	Milo 110ml	MILO	Minuman susu cokelat malt	MILO 110 ml merupakan minuman siap konsumsi dengan perpaduan susu, malt, dan cokelat. Produk tersedia dalam kemasan UHT.	Kemasan karton minuman UHT dengan volume 110 ml sesuai kelas dataset.	2026-12-13 22:26:36.148205+07	chocolate_drink	{"composition": "Komposisi lengkap perlu dicocokkan dengan label kemasan MILO.", "net_content": "110 ml", "serving_info": "Siap diminum. Periksa kondisi kemasan sebelum dikonsumsi.", "storage_info": "Simpan sesuai petunjuk pada kemasan.", "allergen_info": "Periksa informasi alergen, termasuk kandungan susu dan malt.", "nutrition_info": "Nilai gizi mengikuti informasi pada kemasan 110 ml."}	MILO	https://www.milo.co.id/produk/milo-uht-36x110ml	\N
13	Pepsodent	Pepsodent	Pepsodent	Pasta gigi	Pepsodent merupakan merek produk perawatan gigi dan mulut. Pasta gigi digunakan untuk membantu membersihkan gigi sebagai bagian dari kebiasaan menyikat gigi.	Umumnya menggunakan tube pasta gigi. Ukuran dan varian mengikuti produk yang terdeteksi.	2026-12-13 22:26:36.148205+07	oral_care	{"usage_info": "Gunakan pada sikat gigi sesuai petunjuk kemasan. Jangan ditelan.", "composition": "Komposisi dan kandungan bahan aktif dapat berbeda antarvarian. Periksa label.", "storage_info": "Tutup kemasan setelah digunakan dan simpan di tempat kering.", "warning_info": "Ikuti petunjuk dan peringatan pada kemasan.", "nutrition_info": "Informasi nilai gizi tidak relevan untuk pasta gigi."}	\N	\N	\N
14	Potabee	Potabee	Potabee	Camilan kentang	Potabee merupakan produk camilan berbahan dasar kentang. Varian rasa dan karakter produk perlu dicocokkan dengan kemasan yang terdeteksi.	Kemasan camilan siap santap. Berat bersih mengikuti informasi pada label.	2026-12-13 22:26:36.148205+07	snack	{"usage_info": "Siap dikonsumsi langsung sebagai camilan.", "composition": "Komposisi bahan, bumbu, dan alergen perlu diperiksa pada label.", "storage_info": "Simpan di tempat kering dan sejuk serta tutup kemasan setelah dibuka.", "allergen_info": "Periksa pernyataan alergen pada kemasan.", "nutrition_info": "Informasi nilai gizi belum diverifikasi untuk varian ini."}	\N	\N	\N
15	Sabun Lifebuoy	Sabun Lifebuoy	Lifebuoy	Sabun mandi	Lifebuoy merupakan merek produk kebersihan tubuh. Produk sabunnya digunakan untuk membersihkan tubuh, sedangkan formula berbeda menurut varian.	Dapat berupa sabun batang atau sabun cair. Bentuk dan ukuran harus dicocokkan dengan kemasan.	2026-12-13 22:26:36.148205+07	body_soap	{"usage_info": "Gunakan pada tubuh sesuai petunjuk kemasan, kemudian bilas dengan air.", "composition": "Komposisi dan bahan aktif berbeda menurut bentuk dan varian produk.", "storage_info": "Simpan sesuai petunjuk kemasan dan jaga produk tetap bersih.", "warning_info": "Hindari kontak dengan mata.", "nutrition_info": "Informasi nilai gizi tidak relevan untuk sabun mandi."}	Lifebuoy	\N	\N
16	Sariwangi Original	Sariwangi Original	SariWangi	Teh	SariWangi Original merupakan produk teh untuk diseduh menjadi minuman. Produk dapat disajikan sebagai minuman panas maupun dingin.	Produk teh dapat tersedia dalam bentuk teh celup. Jumlah kantong dan berat bersih mengikuti kemasan.	2026-12-13 22:26:36.148205+07	tea	{"composition": "Komposisi dan jenis daun teh mengikuti informasi pada label produk.", "serving_info": "Seduh menggunakan air sesuai petunjuk pada kemasan.", "storage_info": "Simpan dalam kemasan tertutup di tempat kering.", "nutrition_info": "Informasi nilai gizi belum diverifikasi."}	SariWangi	https://www.tehsariwangi.com/	\N
17	Shampo Dove	Shampo Dove	Dove	Sampo	Dove merupakan merek produk perawatan rambut. Rangkaian sampo Dove memiliki varian untuk kebutuhan rambut berbeda.	Umumnya berupa botol atau kemasan sachet. Ukuran dan varian mengikuti label produk.	2026-12-13 22:26:36.148205+07	shampoo	{"usage_info": "Gunakan pada rambut basah, pijat hingga berbusa, lalu bilas sampai bersih.", "composition": "Bahan dan formula berbeda menurut varian sampo Dove. Periksa daftar ingredients.", "storage_info": "Tutup kemasan setelah digunakan dan simpan di tempat kering.", "warning_info": "Hindari kontak dengan mata.", "nutrition_info": "Informasi nilai gizi tidak relevan untuk sampo."}	Dove	https://www.dove.com/id/	\N
18	Silverqueen Chunky Bar	SilverQueen Chunky Bar	SilverQueen	Cokelat batangan	SilverQueen Chunky Bar merupakan produk cokelat batangan. Karakter, jenis cokelat, dan bahan tambahan harus dicocokkan dengan varian pada label.	Dikemas dalam bentuk cokelat batangan. Berat bersih mengikuti kemasan aktual.	2026-12-13 22:26:36.148205+07	chocolate	{"usage_info": "Siap dikonsumsi langsung.", "composition": "Komposisi, jenis kacang, kandungan susu, dan bahan tambahan harus diperiksa pada label.", "storage_info": "Simpan di tempat sejuk dan kering serta jauhkan dari panas langsung.", "allergen_info": "Periksa informasi alergen pada kemasan.", "nutrition_info": "Informasi nilai gizi belum diverifikasi untuk varian ini."}	\N	\N	\N
19	Sprite	Sprite	Sprite	Minuman berkarbonasi rasa lemon dan jeruk nipis	Sprite merupakan minuman ringan berkarbonasi dengan karakter rasa lemon dan jeruk nipis.	Tersedia dalam kemasan botol PET dan kaleng dengan beberapa pilihan ukuran.	2026-12-13 22:26:36.148205+07	carbonated_drink	{"composition": "Komposisi harus dicocokkan dengan varian Sprite yang tertera pada kemasan.", "serving_info": "Siap diminum dan dapat disajikan dingin.", "storage_info": "Simpan sesuai petunjuk kemasan. Tutup kembali setelah dibuka.", "nutrition_info": "Nilai gizi mengikuti varian dan ukuran sajian pada label."}	Coca-Cola	https://www.coca-cola.com/id/id/brands/sprite	\N
20	Teh Kepala Djenggot	Teh Kepala Djenggot	Kepala Djenggot	Teh	Teh Kepala Djenggot merupakan produk minuman teh. Jenis daun teh dan karakter rasa perlu dicocokkan dengan informasi pada kemasan.	Bentuk kemasan, berat bersih, dan jenis teh mengikuti produk yang diperiksa.	2026-12-13 22:26:36.148205+07	tea	{"composition": "Daftar komposisi perlu diperiksa pada label kemasan.", "serving_info": "Seduh atau siapkan sesuai petunjuk penyajian pada kemasan.", "storage_info": "Simpan dalam kondisi tertutup di tempat kering.", "nutrition_info": "Informasi nilai gizi belum tersedia."}	\N	\N	\N
21	Tisu Nice	Tisu Nice	Nice	Produk tisu	Nice merupakan merek produk tisu untuk kebutuhan kebersihan sehari-hari. Jenis dan fungsi tisu perlu dicocokkan dengan produk yang terdeteksi.	Jumlah lembar, lapisan, ukuran, dan jenis tisu mengikuti keterangan pada bungkus.	2026-12-13 22:26:36.148205+07	tissue	{"usage_info": "Gunakan untuk kebutuhan mengelap atau membersihkan sesuai jenis tisu.", "composition": "Informasi bahan serat belum diverifikasi dari label produsen.", "storage_info": "Simpan di tempat kering dan hindari kelembapan.", "nutrition_info": "Informasi nilai gizi tidak relevan untuk produk tisu."}	\N	\N	\N
22	Tisu Paseo	Tisu Paseo	Paseo	Produk tisu	Paseo merupakan merek produk tisu untuk kebutuhan kebersihan sehari-hari. Produk memiliki jenis dan fungsi yang berbeda sesuai lini produknya.	Jenis tisu, jumlah lembar, lapisan, dan ukuran mengikuti keterangan pada kemasan.	2026-12-13 22:26:36.148205+07	tissue	{"usage_info": "Gunakan sesuai fungsi jenis tisu yang tertera pada kemasan.", "composition": "Informasi bahan serat belum diverifikasi dari label produsen.", "storage_info": "Simpan di tempat kering dan hindari kelembapan.", "nutrition_info": "Informasi nilai gizi tidak relevan untuk produk tisu."}	\N	\N	\N
23	Ultramilk 250ml	Ultramilk 250ml	Ultra Milk	Susu UHT	Ultra Milk merupakan produk susu cair yang diproses menggunakan teknologi Ultra High Temperature atau UHT. Varian rasa harus dicocokkan dengan label produk.	Kemasan karton aseptik dengan volume 250 ml sesuai kelas dataset.	2026-12-13 22:26:36.148205+07	uht_milk	{"composition": "Komposisi lengkap belum dipastikan karena varian produk perlu dicocokkan dengan label.", "net_content": "250 ml", "serving_info": "Siap diminum.", "storage_info": "Simpan sebelum dibuka sesuai petunjuk kemasan. Setelah dibuka, simpan dalam lemari pendingin.", "allergen_info": "Periksa label alergen. Produk susu mengandung komponen susu.", "nutrition_info": "Informasi nilai gizi mengikuti varian pada kemasan."}	Ultra Jaya	https://www.ultrajaya.co.id/	\N
\.


--
-- Name: analysis_history_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.analysis_history_id_seq', 66, true);


--
-- Name: chat_messages_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.chat_messages_id_seq', 170, true);


--
-- Name: product_knowledge_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_knowledge_id_seq', 225, true);


--
-- Name: products_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.products_id_seq', 49, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 2, true);


--
-- Name: yolo_product_catalog_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.yolo_product_catalog_id_seq', 150, true);


--
-- Name: analysis_history analysis_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analysis_history
    ADD CONSTRAINT analysis_history_pkey PRIMARY KEY (id);


--
-- Name: chat_messages chat_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_pkey PRIMARY KEY (id);


--
-- Name: product_knowledge product_knowledge_catalog_id_question_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_knowledge
    ADD CONSTRAINT product_knowledge_catalog_id_question_key UNIQUE (catalog_id, question);


--
-- Name: product_knowledge product_knowledge_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_knowledge
    ADD CONSTRAINT product_knowledge_pkey PRIMARY KEY (id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: yolo_product_catalog yolo_product_catalog_class_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.yolo_product_catalog
    ADD CONSTRAINT yolo_product_catalog_class_name_key UNIQUE (class_name);


--
-- Name: yolo_product_catalog yolo_product_catalog_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.yolo_product_catalog
    ADD CONSTRAINT yolo_product_catalog_pkey PRIMARY KEY (id);


--
-- Name: idx_analysis_history_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_analysis_history_user_id ON public.analysis_history USING btree (user_id);


--
-- Name: idx_chat_messages_session; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_chat_messages_session ON public.chat_messages USING btree (session_id, created_at DESC);


--
-- Name: idx_chat_messages_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_chat_messages_user_id ON public.chat_messages USING btree (user_id);


--
-- Name: idx_product_knowledge_catalog; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_product_knowledge_catalog ON public.product_knowledge USING btree (catalog_id);


--
-- Name: idx_products_catalog_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_products_catalog_id ON public.products USING btree (catalog_id);


--
-- Name: idx_products_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_products_user_id ON public.products USING btree (user_id);


--
-- Name: uq_yolo_product_catalog_class_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_yolo_product_catalog_class_name ON public.yolo_product_catalog USING btree (class_name);


--
-- Name: users_email_lower_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_email_lower_idx ON public.users USING btree (lower((email)::text));


--
-- Name: analysis_history analysis_history_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analysis_history
    ADD CONSTRAINT analysis_history_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE SET NULL;


--
-- Name: analysis_history analysis_history_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analysis_history
    ADD CONSTRAINT analysis_history_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: chat_messages chat_messages_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE SET NULL;


--
-- Name: chat_messages chat_messages_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: products fk_products_yolo_catalog; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT fk_products_yolo_catalog FOREIGN KEY (catalog_id) REFERENCES public.yolo_product_catalog(id) ON DELETE SET NULL;


--
-- Name: product_knowledge product_knowledge_catalog_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_knowledge
    ADD CONSTRAINT product_knowledge_catalog_id_fkey FOREIGN KEY (catalog_id) REFERENCES public.yolo_product_catalog(id) ON DELETE CASCADE;


--
-- Name: products products_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

\unrestrict Yf1JNLzEbBc7EXIEDUegozA4FzMMaGATg7sD9t0D3TtBJe9c8dDjqfHIezJ0fPI

