--
-- PostgreSQL database dump
--

\restrict 8esYiE028RiuOY8SRWQIwieevJOb5bVRqOQ82Wq9fYYcykN0JIiAilYFdILDVz6

-- Dumped from database version 17.9
-- Dumped by pg_dump version 17.9

-- Started on 2026-05-11 20:26:48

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
-- TOC entry 2 (class 3079 OID 24671)
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- TOC entry 5086 (class 0 OID 0)
-- Dependencies: 2
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- TOC entry 3 (class 3079 OID 33050)
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- TOC entry 5087 (class 0 OID 0)
-- Dependencies: 3
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


--
-- TOC entry 265 (class 1255 OID 24853)
-- Name: set_updated_at(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.set_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;


ALTER FUNCTION public.set_updated_at() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 228 (class 1259 OID 24867)
-- Name: companies; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.companies (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name character varying(200) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by uuid
);


ALTER TABLE public.companies OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 24858)
-- Name: drug_categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.drug_categories (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name character varying(100) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.drug_categories OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 24744)
-- Name: parties; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.parties (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name character varying(200) NOT NULL,
    is_flagged boolean DEFAULT false NOT NULL,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.parties OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 24761)
-- Name: party_addresses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.party_addresses (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    party_id uuid NOT NULL,
    address text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.party_addresses OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 24776)
-- Name: party_contacts; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.party_contacts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    party_id uuid NOT NULL,
    contact_number character varying(30) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.party_contacts OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 24726)
-- Name: password_reset_otps; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.password_reset_otps (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    otp_hash text NOT NULL,
    verified boolean DEFAULT false NOT NULL,
    is_used boolean DEFAULT false NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.password_reset_otps OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 24836)
-- Name: product_salts; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_salts (
    product_id uuid NOT NULL,
    salt_id uuid NOT NULL
);


ALTER TABLE public.product_salts OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 24807)
-- Name: products; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.products (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    party_id uuid NOT NULL,
    product_name character varying(200) NOT NULL,
    company_name character varying(200) NOT NULL,
    purchase_amount numeric(12,2) NOT NULL,
    mrp numeric(12,2) NOT NULL,
    status character varying(20) DEFAULT 'complete'::character varying NOT NULL,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    quotation_number character varying(50),
    quotation_flag boolean DEFAULT true,
    CONSTRAINT mrp_gte_purchase CHECK ((mrp >= purchase_amount)),
    CONSTRAINT products_mrp_check CHECK ((mrp > (0)::numeric)),
    CONSTRAINT products_purchase_amount_check CHECK ((purchase_amount > (0)::numeric)),
    CONSTRAINT products_status_check CHECK (((status)::text = ANY ((ARRAY['complete'::character varying, 'uncomplete'::character varying, 'blocked'::character varying])::text[])))
);


ALTER TABLE public.products OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 24789)
-- Name: salts; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.salts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name character varying(200) NOT NULL,
    category character varying(100) NOT NULL,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.salts OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 24708)
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name character varying(100) NOT NULL,
    email character varying(255) NOT NULL,
    password_hash text NOT NULL,
    role character varying(20) DEFAULT 'employee'::character varying NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    last_login timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    is_activated boolean DEFAULT false NOT NULL,
    CONSTRAINT users_role_check CHECK (((role)::text = ANY ((ARRAY['admin'::character varying, 'employee'::character varying])::text[])))
);


ALTER TABLE public.users OWNER TO postgres;

--
-- TOC entry 5080 (class 0 OID 24867)
-- Dependencies: 228
-- Data for Name: companies; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.companies (id, name, created_at, updated_at, created_by) FROM stdin;
ca65a267-937f-4999-b645-6defe7e28ca5	XENDER BIOPHARMA & RESEARCH LLP	2026-03-22 22:49:39.829188+05:30	2026-03-22 22:51:08.109723+05:30	b225e78b-bbef-401a-a00b-d7bafcc26353
2bd101cb-5776-4ae3-8a0f-c4e9ddfb89cc	AKUMENTIS	2026-04-11 18:35:36.98389+05:30	2026-04-11 18:35:36.98389+05:30	b225e78b-bbef-401a-a00b-d7bafcc26353
\.


--
-- TOC entry 5079 (class 0 OID 24858)
-- Dependencies: 227
-- Data for Name: drug_categories; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.drug_categories (id, name, created_at) FROM stdin;
c00fc9d0-d6cd-4f9b-9732-ec02b5423088	TABLET	2026-03-22 22:51:43.94334+05:30
3bc344ad-1f96-4b56-ae92-b6b50de0fa19	CAPSULE	2026-03-22 22:52:04.242526+05:30
616e52f3-5639-4676-8968-36ae15ef1b35	INJECTION	2026-03-22 22:52:18.028772+05:30
6042487b-6b56-4929-b8b2-89b0b0039a0a	SYRUP	2026-03-22 22:52:25.865845+05:30
c159eda3-45fe-44fb-89ee-d62e56bfa6f1	IV FLUID	2026-03-22 22:52:33.132002+05:30
b722bfaf-6923-4438-a964-db63ace7bf33	GEL	2026-03-22 22:52:39.858758+05:30
bfd418da-0ec2-4d8a-9d6b-932b83db7370	POWDER	2026-03-22 22:52:45.450749+05:30
b0a4b1d1-00ce-402b-851f-99ee87c300bf	ROTA CAP	2026-03-22 22:52:53.510835+05:30
f5ebc441-e93c-4457-ab59-0d0b10bf43f6	RESPULS	2026-03-22 22:53:05.294218+05:30
cfb01068-0408-4e82-8c31-c3aa39d13a6e	OINTMENT	2026-03-22 22:53:13.252182+05:30
d421ca8c-70c6-4720-a446-0621a77b16a5	CREAM	2026-03-22 22:53:20.732634+05:30
42d8224d-5cdd-4a5d-b05e-4d4ad9236130	SPRAY	2026-03-22 22:53:26.78666+05:30
ed327421-93ff-4fda-bbe5-d6071ef88680	SURGICAL	2026-03-22 22:53:33.659381+05:30
7bae03d5-fe5c-4b0e-9f19-6834d078a754	GENERAL	2026-03-22 22:53:43.926827+05:30
a12c4f33-2dac-49f5-b04a-7540551bcfb5	BELT	2026-03-22 22:53:49.770063+05:30
ffc86596-d78a-4939-be6c-65d6b5a78186	DIAPER	2026-03-22 22:53:58.935464+05:30
82ca35d9-7cbd-491a-b0fc-0f246d515136	UNDER PAD	2026-03-22 22:54:05.611218+05:30
d3ce8a81-0637-4cdd-8b6e-11d05dd6996b	SYRINGE	2026-03-22 22:54:11.320867+05:30
430cbe3d-b44d-42d5-99d7-1dc66715cbf0	GLASS BOTTLE	2026-03-22 22:54:20.284231+05:30
cd6589bb-3a9a-47fe-a582-471371efc80b	SHEET	2026-03-22 22:54:25.670212+05:30
0df9e45e-7834-4b7b-b87b-e59cf8380fc1	INHALER	2026-03-22 22:54:31.613591+05:30
7a4bcc44-c686-4e40-9788-84d7a9646afb	LOTION	2026-03-22 22:54:36.316132+05:30
34f95106-412f-489b-9bb9-9a1b06a08679	AMPULE	2026-03-22 22:54:43.624305+05:30
46d9a7ac-65f4-47a0-9443-01494663c039	MACHINES	2026-03-22 22:58:00.751571+05:30
3edc7829-b63a-4291-83e7-a19df728464e	MOUTH DESOLVING	2026-03-23 15:44:34.937285+05:30
d03a0ca9-b997-4455-ac5b-0ba6a69526ea	SUSPENSION	2026-04-01 22:51:35.707433+05:30
\.


--
-- TOC entry 5073 (class 0 OID 24744)
-- Dependencies: 221
-- Data for Name: parties; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.parties (id, name, is_flagged, created_by, created_at, updated_at) FROM stdin;
63fbbcc2-938b-442f-bfad-d86d8f39a565	KRP SURGICAL	t	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 22:37:14.795137+05:30	2026-03-22 22:37:14.795137+05:30
87ff0659-2a91-4d2c-a235-462e805a9ff6	SUNSCRUTI	t	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 22:37:33.783759+05:30	2026-03-22 22:37:33.783759+05:30
c8ad86eb-9596-4a57-b902-a5704733a955	REGAL AGENCIES	t	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 22:37:47.745673+05:30	2026-03-22 22:37:47.745673+05:30
5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	RAVI MEDICOS	t	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 22:38:04.287672+05:30	2026-03-22 22:38:04.287672+05:30
9ead24c4-116b-4bab-bfb5-ef553c32adc7	LIFE CARE	t	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-12 20:14:01.279015+05:30	2026-04-12 22:59:17.757637+05:30
\.


--
-- TOC entry 5074 (class 0 OID 24761)
-- Dependencies: 222
-- Data for Name: party_addresses; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.party_addresses (id, party_id, address, created_at) FROM stdin;
7e586827-58e7-40b7-978b-ea8350c51d27	63fbbcc2-938b-442f-bfad-d86d8f39a565	NAGPUR	2026-03-22 22:37:14.795137+05:30
96450997-8e18-49f8-ad09-650dc8e11b58	87ff0659-2a91-4d2c-a235-462e805a9ff6	NAGPUR	2026-03-22 22:37:33.783759+05:30
aab4f2be-e4ca-40b1-afd6-117d9c9588dc	c8ad86eb-9596-4a57-b902-a5704733a955	NAGPUR	2026-03-22 22:37:47.745673+05:30
97f12a9f-c8a0-4ca1-a29e-07f8d845e089	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	NAGPUR	2026-03-22 22:38:04.287672+05:30
4e95552f-7bcc-41ce-b874-a2df3c279c9f	9ead24c4-116b-4bab-bfb5-ef553c32adc7	NAGPUR	2026-04-12 22:59:17.757637+05:30
\.


--
-- TOC entry 5075 (class 0 OID 24776)
-- Dependencies: 223
-- Data for Name: party_contacts; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.party_contacts (id, party_id, contact_number, created_at) FROM stdin;
\.


--
-- TOC entry 5072 (class 0 OID 24726)
-- Dependencies: 220
-- Data for Name: password_reset_otps; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.password_reset_otps (id, user_id, otp_hash, verified, is_used, expires_at, created_at) FROM stdin;
cd4e0231-82f6-4f13-aa27-f8fec0092a95	b225e78b-bbef-401a-a00b-d7bafcc26353	$2a$10$Xx3Ntkoebo5siQArElpzvOLfg1MkkFxzD0lwDrs5Dia7Db2OxNz4G	t	t	2026-04-01 15:56:55.781+05:30	2026-04-01 15:46:56.09442+05:30
d50095cc-b3de-4d9d-8112-80ee36b3239a	b225e78b-bbef-401a-a00b-d7bafcc26353	$2a$10$a74U/BXpCdYQpz.G9qy7MOVx7KVzZxpfmgV/jLY9qK3FpaHSEXFyu	t	f	2026-04-03 14:59:15.323+05:30	2026-04-03 14:49:15.468172+05:30
\.


--
-- TOC entry 5078 (class 0 OID 24836)
-- Dependencies: 226
-- Data for Name: product_salts; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_salts (product_id, salt_id) FROM stdin;
540ba0ca-4980-43ca-9b93-23ad1b5376d1	3907b2e9-a7b7-4aab-9cf5-2e2c5a076a53
3b831858-358d-4a87-8cb5-670cb02e01d1	f4c5fdca-9d62-487e-b4ae-63d5311a5185
327d6a6b-4d43-40dd-b4ec-b8d295c36f10	57bbb5e1-e2bf-4fe6-8a84-c999c91226c3
e6e00754-4cda-405b-a2e5-bc46a3c0c39a	b1b55771-5b9b-4b08-afaf-7c344b8b68e0
caac5b6b-ae16-4614-9828-10e4bcf238a1	f0c69a85-e4a5-43a2-a632-716b5194a1ff
11e5178c-ba18-484d-97c7-a37fbb9b714b	7ecfba30-0b07-48f0-af99-6474ff11e9e2
d7b6ee2f-4b07-4892-8439-9b7a687bcc25	bdd79536-953c-4ce8-8e1c-2c7acadb983a
a0dd4a70-cc44-433c-8a8e-17208776b6f4	f83f8829-b621-414b-9c4e-72d521bac4d9
ef212d81-11f3-4189-8e7c-b36bff69c88a	aa48de7b-9d36-4d8b-a5b5-3e786917846c
8e878f22-acec-4613-a6e0-8cd02e8c33a1	42cc48d5-c5f9-4d3a-a5d8-30aaf803f3a6
207c47a9-634d-4dac-898b-f3dbb6a80e10	74aca992-bf17-4192-ba84-a00dcf0e6506
b77e21ea-672d-4a53-9415-2a918f36ebf1	d17edea4-412a-469f-95b6-ec188c37715d
e829402f-14bd-49ab-a0fb-3274b0517901	7885d07b-a1e8-49a0-b1e6-01649e0a209e
9d737af0-dbdf-4501-ba42-a9e5ffea5e38	6d18a716-45ef-4b48-940c-dcb01acdb8dd
f6952b19-7a72-4d63-874f-b2a4ef052cbd	a3e0916b-909a-4578-a2c8-d90bedc13b61
b8023f02-07d7-4242-a6a5-46e0c1faa14f	fcdbebed-3f40-4933-b2cd-b25be968a525
c17bdef7-6972-497a-878e-a6adaf6ed038	1f619148-471d-4aef-b75a-8033828690ce
89554037-9c4f-4231-b608-4e207c0f5dd4	26b8b97f-0c1d-4b9d-98c0-72609ab79d9b
e953bb9f-efcd-45ad-85f1-23e6cccb9363	019e1c33-ef17-4042-a946-c38e960f6381
9a307898-6ff6-464e-9228-f9f003c16c81	51643c93-fcc5-409b-b3d3-1cb4f8960886
de21f678-f448-4c32-88fc-548dfbc20bc8	694299f8-d725-4685-b883-6cd7d4f605b7
d644840b-9c59-4d8e-8b2f-d1acf6e3d62d	fe6a4cc9-e1b6-437d-8c7b-cee46cc23f2f
15d3d022-38bd-497a-89c6-c7977fd80267	53098bf0-8f49-4456-b377-3918ce7dca43
117413a3-afc7-4369-84af-dc1f9f4d8920	d1da2418-1cf8-49be-82f1-62b718cbec45
74ed6c7f-25ad-471d-b7d1-713229fdc075	0f0d6def-bb45-4a9c-9e38-939d1479e3f4
f716caa9-2916-406c-aea1-80b154fafe70	0060b513-2b75-43b6-8632-632afc3f04ee
92df1fd7-3421-4642-baac-5c55bb498474	fe6a4cc9-e1b6-437d-8c7b-cee46cc23f2f
81a89597-cd59-45ff-92a0-4c47dd1bf288	720272d1-bced-416f-800d-3d79cb510e98
87d5551a-61b7-4f51-803c-3337cd68226b	15845f51-55a3-41da-b66c-13f9e62f5ec7
31a0fb18-df07-41d4-a1a3-74c8c45801db	d13677c7-84e5-49a1-967d-2ea37996c10e
81469405-ba17-48ef-944b-2a3119214629	b0d960ae-a729-4364-ba26-51dddc9debd0
1092f2c9-e17c-45af-8537-a02ef5cbd05d	4cc23417-7c39-4b84-b451-b0b406f84744
41e143b5-d7cd-490f-bf85-9163a5b2de83	0ddbd6f6-3fef-4a0c-816c-9c27a87557ed
2db19535-3719-4cc6-a943-aef6054ca563	107b46fe-0736-4adb-8b4b-1d2bfad3925a
5dcfc4e8-52d4-4446-8c4f-a24faf1daa5a	a0877dfd-f0dd-4d58-a4a7-57731d348ca9
76b165da-7d9c-483d-b489-afc2f7be13db	7ace231c-af39-445f-9a32-c3310ad7d099
2c93e01d-8d8f-4da0-87c8-385d687c579c	e6bd0660-e4a7-4da7-bf2d-1c55226eac96
c1e3fe76-e6c6-4c82-9ec2-0628ff3106af	275a0c41-653e-40a9-8bab-6c62acc7252a
df46cc1d-aba0-4004-a2cd-95a7cf2ea6dc	994f6eab-1e6e-422f-99c7-fe787b3d5bc9
23def755-9127-4bd2-ae54-b60eee1007d1	1862f099-e5cd-465a-b378-7b20fbfd36c7
64928c09-39fd-462d-9a01-2b5931b2ee13	e6229944-52ed-4ee2-95e0-a5edc00e6a6c
2151850d-73ef-454e-8164-81b96f552528	c86974f3-ba7e-4e6c-a911-bd8d835c0db5
f7975d17-0d17-41ac-bcbd-282f81809ed3	6f939770-a758-4d0e-923b-7282a2563073
53f4acce-7e6e-47d2-8386-3323cac143d8	36954148-706b-44e7-b7b0-12581c168759
2b7bc651-9067-45cd-90e0-d113914a9a1d	b97d6f5a-d972-4846-bb95-b95cd83bf4e3
dd30f0ae-bb16-4057-a978-44d30d7f455b	13558e1a-631d-4e7d-9042-aff55ef9b8c6
37ccf811-41f3-4fcd-ad18-880dfc573fd5	08bd795a-508c-4dc9-9302-b5089997a2aa
d7e7c74b-171d-47b5-a93d-603646799c20	29e2a2ee-1ce5-48f7-b7c7-fd196e8079bd
3ac58580-020d-4ac3-aea7-c14375baa56c	e21316d0-17d3-482a-bc92-a4b2f2bebf8e
c0bd1383-1438-4476-8e9c-ad443c3fce99	cc100e65-b915-4d8e-a372-4419b491d8d9
a9a6ccc8-aa0d-4a18-a75b-02c573f2627d	9fc7dbfa-e5fc-48e0-a681-08b65e88c835
5caa10de-f4b0-4568-a1a5-c1e570d016e2	935c23b8-6eea-4656-b585-dfe152c3c34f
4ef978aa-f8e7-4ab7-9974-3c1034710b08	2cabed7a-c41e-440f-901b-aa443328007a
5e473ddb-534d-481f-b515-4c568320847a	b3478f55-5fb4-4503-bb67-44af8fd0e68f
93906c96-892a-4f0f-be16-e09ea0267b63	4835b318-0cf1-461e-bce7-92df82f12aee
6871b241-3c2f-4cdb-b398-d52eeb406965	067f3ada-64c6-45b4-83b8-69ba79a8f0bd
a1001ced-4320-48fd-9d7b-bb44688e4668	81f8a0fa-fd44-4327-b443-12d4ad59a5e8
2fc4eb5b-94d8-4d3a-b171-618857b1394a	3c4516a1-791c-43f8-8e96-4d0134160294
24da8264-7032-4d0d-ae0e-660b3298e01a	e5e3ded6-43af-4e13-aba1-c69a003a5c7e
913b01bf-48b5-418a-a642-c0a93290de23	78e2e179-8096-4620-9abf-7b2adcca237c
80c7fe48-e201-4864-a120-5a8279135aae	14709bee-a26f-4f0e-ac06-f89d4adb24e2
2a8df8b6-cef1-462f-ba2d-11dc6b9e8217	0fedf866-e1fa-48aa-8d16-ca7402bebab9
bb82f46e-7157-4a2b-b70c-f1a9907361e9	cbd0ee5b-1901-4585-95a9-dbb1cd9e6e1a
0c35df77-1b06-45df-bcf4-7ef547f40c81	dcd386a4-25f5-4d0d-a7b8-0fed40ba4886
449f3a9f-4b56-4459-8907-469e3830a22e	f5644adb-7c84-49ed-9e4e-cd4ea648c2b2
b52fcd77-8e11-4c19-a05d-909552abbc36	bb0510bb-f199-403f-8ea7-4f31ca162f6e
3c66f588-224e-42a0-889f-be759e1096c8	153f3135-9168-46c9-af89-d5b958ab9c7c
b7712746-8763-480e-8f05-bedd6dddc629	5e0f4065-fd0d-422f-9051-2fbf1b574578
8c8d6e1d-8485-43cb-8988-db774db83ed8	33c2dfdf-92bb-4d48-9950-d17a4f75982e
e76709b9-ebfd-43a0-8efa-871b8efe35f5	74307ff3-069f-4b7b-a71a-fc334db88d67
a3729a46-2797-4d5d-ba85-61b9283fdca8	a6e6247c-6d73-4bb8-a817-a27344c14de4
4cc121f0-018f-4e9c-9035-d785c5c32888	48b914d9-cb2a-412e-bbc3-628138c8487c
046d659f-7fad-43d3-874d-1b437c1d8183	cbe63edf-4712-42e5-a55b-edd6a144dfd4
dbb8f6c8-7fa5-435a-a247-a4e1dab4b6b4	89ec169d-a046-4b0f-819e-b68477924cb5
7d24481b-ecce-4732-b2eb-bf6e98b3b4e3	53439714-4f99-4b54-a28e-c9101114e7c1
c4d9a6f3-5c2f-4d05-bea0-5fe337cfbee6	ef8ab338-9468-4fcc-abcf-4f7f9354f197
618b0547-2765-4d91-b584-a5589fa8174a	7870e306-af42-4e28-b498-3cc55c5499b0
212fa8fb-2332-4b1e-87a9-e115ed641d7e	ea877287-ed0b-4857-be95-d9f0ab80464f
118f0361-faf4-47b2-9edc-2dacd237fb03	a3abe9f0-fbc9-4b86-ba04-b75ea96b56f4
c39fe260-cbb3-48da-8526-ba9400fae3f2	b465a10f-5e20-4315-b1f8-7c7792bc564d
518598a2-0661-439c-a06c-f74b274948bb	6e8bb12a-ca67-4f80-a5de-9c4353052922
e6b33798-23ed-400a-9594-7bb29d718ae0	1b702a9b-4e0b-40cd-934f-265bd383ba0f
c35a4682-3530-4b5d-9c8d-eaef48c23f9a	f25d12c6-014c-4797-9f29-3ba2aab357cb
a9263ed1-92b0-4672-a8bf-e1488d815c99	e1532283-6c7e-4686-920d-24ea283121d3
bd0b4dbc-c9be-400a-adbd-d4463bbf80d0	059f36c5-9cb7-449b-84a6-dfeb75730c5f
d1414866-c820-4950-bfe9-622f0dae8664	5223ec1c-96fc-4bb5-9587-37629d6094a6
a6708fda-2d3c-4833-92d5-cfa5995eb4bb	8f8ac746-0ff7-44b1-ad56-9a4b264ed9bf
dce6f508-7a46-44cf-b192-05652d8feef5	d755c4f3-06d9-47be-9a84-cf67f827e326
444c7ad1-1714-436d-9d48-9ca5ab234164	72c60a95-1ab0-472e-9d15-9def052961f9
f64e0130-f77e-463e-8405-1862b787735f	86e80e40-425b-4d74-a32f-1bad0eb1312a
745021e6-6a80-4a28-9f9f-178595e4ad12	10789c6c-6a83-46fb-b1e2-86eaa3cad1ab
1deb3edd-25ab-47b4-9db8-336c781d8124	ebb8f075-6490-4222-bb28-635090469cd0
cbf07bbc-756c-4349-afbc-c257a26d30ac	c58c01ff-b50a-4d80-a43c-4a9e35360668
d9cfb363-06ad-4aec-bbcd-1d6f36b93a6e	10241076-fda1-46b0-a044-4570fa83b4d5
ca71c92c-7f39-41b5-88bf-6fdf9043e902	05bcffbf-bf2f-4061-bfb5-b4335c210c81
c9b3b571-5139-4aab-a855-04efec90514e	6bf0f6d8-4cda-4b92-b8e2-c02c41db3096
0fd41aed-dbe5-4e2b-a2ee-f267ba3cd4a5	5fd528e9-394a-4233-86b4-5daa6a6f221b
8f471c7a-b0a5-44ad-b134-536c075dbc4f	8f484243-dcbe-48c4-b9ac-622b3c6d8ffe
3af0d538-2214-447d-984d-ee9637e70d5e	8c6250ac-5d70-4001-af77-24c01593aa6e
3a981290-f441-4d89-baf5-e688918eaad4	71242eea-01e9-41a7-b69c-4c8cb7efc878
d9102766-3674-4104-a259-8a253f772211	ca6e261a-004e-4ed6-b663-346b245604df
ec62e518-145f-417d-b2b1-c09f31387a63	b6da1520-9f4e-4095-8c1b-44b67298ffa6
9e6291b3-8253-4a4b-9b95-c6e187a428c8	a4b90a4d-82a8-4f4d-94bf-cf9127d9771a
1ce582d4-0c47-44bc-aed7-75a9d6fa79ba	28804639-d346-40b6-803b-5f6790fa94fb
f3aba537-3476-4ef2-9864-9a738a93a146	636a99c2-c22b-434c-9cbf-bba29ae53618
d8382e9f-a856-4978-9388-27b076010691	8c427525-53b0-4ce3-9d4b-668da8b024f2
6b47c296-7300-44d1-a370-d73d301a9eed	5f79041f-0d51-43a8-a165-715878a97de1
7d759a55-b140-4625-bb1e-30a5275740a1	261d7401-fc38-4b75-bcd8-6021020faa53
e3e40eec-fbcf-4e63-befd-190188d47e02	73548fb3-0833-4ecc-9540-464b807db1d6
be5b0990-0f5a-4081-bc7a-c0e51742fe4d	a2ca426a-1759-4919-bcfd-1a864e13cabd
5c2a4b34-5ed9-402c-99b4-0c8bf9c23560	13ab4d8c-4647-4372-b487-3bf12b4e972c
9f2ae6f3-b797-4808-8453-7c745eabfb45	81ee054b-50f2-4d4c-8390-67c2298f42f7
038b8e3f-14b6-470e-aec7-50d7e90fa858	795aef14-aa23-4b58-bcb4-c737c2057185
6f60decd-5f32-40ea-ab84-5d8826919d7c	80826722-8e86-4825-9ef2-baf80c94d3ba
042f64e6-973e-4210-94e3-f0ff9431e498	c636e5e9-7bd5-4a60-ba63-a9c5bba9e191
abc4b90c-8525-4307-8337-d2742f30855c	1f839a63-8b28-401d-af82-0b9013dc566a
b17af8ca-0885-4e33-90d3-ab5fd54f4557	4763cc5a-705f-4321-bc52-95bf63ff3888
bb844814-8489-456e-948e-06cd7d294e0c	aab2061b-2817-4353-a79e-0abbc4d15596
596fabf3-0d40-46ba-94bc-38c4f0bbb4ab	6112f621-696f-42dd-bbd2-0bcea0d859b0
7107d7db-2e32-4b3a-8d87-06d3a1ca87fd	7eac3a02-8df6-4717-bb1b-9ddfc4405049
d88386ba-ac45-4560-adc1-d5cdcfde201d	7723fa38-834b-4646-927d-c542c7735a0e
bf8a0f2a-1018-4f86-ad12-21a369b8f4d9	332bbd01-bf7b-4914-8fa4-01d2bb9e9ad4
d1f97ea5-5dd9-46ad-9394-718af232744f	0a08e1d3-fec4-4349-86e7-11ecf3dc611b
e5b06bc7-a8b5-4687-8469-a5908453699e	28aa1df9-3d6d-4b65-8184-8973ca3c09d1
ba196f1f-8fa0-47cc-b739-2e53ded6e8c9	ba94a04f-016d-4968-8b16-36c1f0badad0
1c534dca-f21d-42fc-835d-49e8570b3a0e	a93ae508-8e58-4b31-8f09-ef11ce6bfa9f
443a2e57-a0e0-4513-8e71-079566cfcce2	7885d07b-a1e8-49a0-b1e6-01649e0a209e
b785f432-0405-40ae-b0a1-997cf3c8ecc7	6d18a716-45ef-4b48-940c-dcb01acdb8dd
38a2d7b6-4b1c-43e4-93c9-2407ff16aaef	ba3c8ff2-ade8-459d-873c-a86211b7fb8e
c3e55c42-e11f-4dec-9090-1a46a5709fd7	a756cef8-1277-4f09-a1e7-c20e8f47ac13
b9d1dfd3-6556-4b9f-acd4-34ed86b7a99f	f20b3ab9-c2a5-49d1-9a06-08547403e948
185d5247-cc1d-485b-9402-0034e15dc7d2	4ec5332a-61c5-4c27-bf2f-7ae027f47835
3b24df97-db32-4d50-a4a6-a1e4af0e76c8	40c8dc23-e212-4a7a-8642-cc6f9da5a569
161b11b6-be2b-4dbe-92f8-7cef40a5a31f	4ffd0d3a-8c67-4332-a0f7-8d73e7b126ed
8c4c9945-b5c7-4429-a807-b25a4b8e4c66	e34a239f-d6e3-4f18-967a-9f71b804faf7
f7151293-c48f-45bf-8796-a2be04693066	df72fbaa-af02-419f-9fca-50cd6c3b24ef
4b3dfadd-8de1-468d-a3dc-7d1d4c2ae000	7f9f2eb1-f931-4b57-b075-d73852fe5096
4d85dd19-dd75-4d38-a817-ab99820b55ea	2f58f188-23ef-4749-be26-83f2cf7c3259
ba165a42-dcca-458e-8ea3-8717da9f36bd	5fa805be-553b-4a21-ab86-7df2b028690f
5c37dff0-f7ec-4046-9d12-2adc7e873fb6	37260894-efa9-4881-b388-6a96d3105aa6
ee17162a-7861-4008-9eb0-521b3daa1da8	aac74c62-9af1-49e9-ad4f-5633c5e3c29e
961bfc4a-bde8-496a-affe-195a9437ce07	b0e072a0-0128-4c06-b91f-fe2ee9ccc929
4dd4fe5b-83dc-4063-b7ca-208e6a86f734	cce6b566-1ce6-4bcf-ade7-72b3ce50021b
7a4eca6c-5b20-4754-977e-3474deba161b	5e80ed5e-8a9d-43cf-8e92-2633904d61fe
0d33e50c-7b41-437a-b5b0-61f5a97e84c4	0d921af4-3ad5-4a99-97b6-a6a01931b114
9dd3e75d-4d5a-443a-a81b-45fcbb728946	6d5d7bb6-a9f9-4df7-9189-aee8f3543a42
775ea230-9da5-434d-8449-63b981329649	dc836138-a89c-469e-8f7d-02879e850cbd
e6f45fcc-f5e4-4a97-a963-3d201b58ea90	5717f3cd-1c3b-4a84-a084-f47ace03e2a4
6508fbfa-0e41-48ac-9d14-8c72b312ff74	d9b961e2-2a34-4526-b271-cf69f74d86df
21abf869-0554-4db7-8b96-93c59c1cf8d5	5530bc60-ee0f-4ec4-bcd9-5db0ea1b05b9
e324cf33-fe83-4538-b010-f9c322300a25	5530bc60-ee0f-4ec4-bcd9-5db0ea1b05b9
f4d4c5f8-eb32-49a8-a0f5-fc50e6c88ac5	e2cb1ce2-7930-4f78-8874-d82c2295c30d
ffc5cdb4-81bc-49d0-9534-7388d3cb96dd	a26d2316-12ed-491f-8c51-a9e871e2a70b
650503cb-29e7-4842-bb76-73f8d284bb1b	2d5c1e52-e170-4145-bd14-024ffb74bac9
a54c69f6-e6d4-44e2-8399-11ead112d55f	48b914d9-cb2a-412e-bbc3-628138c8487c
abf7d72d-3969-401a-9966-d42c7b3fb492	40abc970-f960-4b77-b7e2-5ce3b282f472
cd026ef4-9fa4-4e3a-a493-33c8d0d40cd3	d471cee0-51b5-4843-af46-0d6b65c410d5
fff0e818-dfff-4f82-b7de-b8248a078b39	74d5c6cf-8150-4f31-807a-680be52aa9da
ee444bfc-0ceb-4ff0-87d1-a432300aff65	0631908c-eecf-4b21-bc8c-1e134815f7f7
e58a5ec5-879c-4517-a979-f9e0fb7dfb26	8798729d-6c73-4a24-80d8-02d6073e40df
aaf334b2-6c93-46b9-9b30-33ebf02209ce	91af3894-2476-42c5-8393-ccf1f7d02f97
7feb653f-175d-4f5b-b0e2-d16cc305e1d9	cccf65a6-f3b0-4d96-854f-59de847dcae6
aebf8e93-a21e-4c0e-bd5a-7b08a2a2a262	8e2bb0ea-5090-4106-a7f5-21681d4f68c0
8f020f6c-c42a-4054-8571-544bcf6c44da	cea8af1e-59d3-44bc-b347-85d370a14788
246058a2-52d8-43bc-986e-aca8643ee9c4	86421c73-b13b-41ce-a9c8-699e53386f72
e0928409-4f93-4f4e-b62f-231caab80e43	5693fe5f-fdf6-4846-9c73-1ffc15ce200e
32f54b96-633d-457e-9e3f-527773e9e3ad	8d6d5c6b-c1b9-489a-aa93-f2efb4a9ac17
6f653893-a14a-44b9-b990-bb3dbbf7e68e	a5bf9136-9948-40f2-b61d-44823a77d09e
95422c4f-2a8c-4438-96ca-5632e26bb612	386f3544-af3f-46d4-b55e-ce4108912032
9c7cd98e-181d-4b71-b0c1-f74c2bc288d7	e2f85540-978e-4b9b-88c7-01c4c0fdab97
16ce0cf2-ab05-4945-a50c-60c257b4a439	d38678c1-4ce3-4656-a5c8-95e88ca04004
b034437f-a8fc-4a37-872f-263a5993b0dc	a6732599-c982-4c22-b2e6-cc22411d2baa
cddb46fa-da0f-4a12-97a2-a424b7f92905	ae5a8d0d-c50d-4651-8cd6-d8dc456d892f
58e8835b-8a60-4e79-8d34-f5d0557bc731	95d476f0-7ee8-4184-a518-837c8468c6ad
c5ebaf51-2f0e-4c89-a367-4ffee1447557	bbc72242-8e77-4fac-a072-22f44c43f2bb
4b1c4351-367d-49ee-971c-ac3f0bc2859c	e7fe2bf6-30f9-4d33-acf3-ebfa81fbad5d
9e39ee61-e41b-4a18-a018-8d284d1654e4	1a29e10c-5660-45b5-92ba-490780cc197d
e469c847-8089-4c8f-808c-83b51e65b91e	1a29e10c-5660-45b5-92ba-490780cc197d
d6a8bfa7-3699-48d2-8c8b-f26f47ce4b94	e0501b61-8745-4064-959a-2986d8aacb11
9e96e4ac-fa15-4474-b907-16f38e50125b	5891beda-3b03-4b69-bb5f-88c966db2a12
7190fd30-1032-4835-bcc2-5e096a32b530	e7fe2bf6-30f9-4d33-acf3-ebfa81fbad5d
90d5470b-7014-4f66-90f8-3375affaac21	04fd702f-328e-4255-ac50-c854353594f4
03466a24-d72c-4186-b516-7676528d2a34	28aa87fe-1215-407c-9952-476b235cae92
57d5cd72-0dbd-43b5-ab24-506e80832fe1	8c4a1f1a-f038-43ed-abf5-21c8ce122fe6
4ec110fb-38e9-4991-9467-062db5927362	a901f096-2904-487e-8c31-44f05bf877eb
512e59c3-8c26-4d5e-bba6-d498940bd0bc	13ab4d8c-4647-4372-b487-3bf12b4e972c
49b1cc78-9a81-4cec-bd0c-fdf67e628628	81ee054b-50f2-4d4c-8390-67c2298f42f7
55a88f6e-f937-4ecc-a31e-f2583f95447d	795aef14-aa23-4b58-bcb4-c737c2057185
dfad87b3-fff2-4880-a540-1115fc93677d	80826722-8e86-4825-9ef2-baf80c94d3ba
e2faec4b-df68-4f73-a56f-3832f09d1c03	c636e5e9-7bd5-4a60-ba63-a9c5bba9e191
ce397ef6-503b-4a2c-b6aa-e6d51003deb4	1f839a63-8b28-401d-af82-0b9013dc566a
ce1fe538-c247-47ec-a5d8-86a340894b75	4763cc5a-705f-4321-bc52-95bf63ff3888
18bb3ffd-ac21-4bc7-aa63-1e952b8542c2	aab2061b-2817-4353-a79e-0abbc4d15596
5b522704-8016-4bd4-bd4d-dfe122e28a49	6112f621-696f-42dd-bbd2-0bcea0d859b0
4488f0e2-5d14-4517-ba92-347453cffedd	7eac3a02-8df6-4717-bb1b-9ddfc4405049
2e714cb8-d7ad-46e7-892f-949cd3768325	7723fa38-834b-4646-927d-c542c7735a0e
2874dcad-6dd3-4bee-8c29-24280bf5bf21	332bbd01-bf7b-4914-8fa4-01d2bb9e9ad4
3ee7a5d6-c737-4650-998a-214f03b103fe	0a08e1d3-fec4-4349-86e7-11ecf3dc611b
4f54c928-931d-4e7d-852a-2cc3d97d1811	28aa1df9-3d6d-4b65-8184-8973ca3c09d1
82f58b0b-c4f6-400a-9fa1-21990d33a30c	ba94a04f-016d-4968-8b16-36c1f0badad0
653314e2-a2b7-4999-af44-ad7b0858fdd5	a93ae508-8e58-4b31-8f09-ef11ce6bfa9f
e1474079-cee5-4ac1-9c56-004be3ad6540	7885d07b-a1e8-49a0-b1e6-01649e0a209e
050030ed-318f-4d45-9781-766865cca34a	6d18a716-45ef-4b48-940c-dcb01acdb8dd
c5959a3f-0299-4d93-80c2-8f365f8247f5	ba3c8ff2-ade8-459d-873c-a86211b7fb8e
b96547b1-de5a-4d07-a4df-f42c04667e2c	a756cef8-1277-4f09-a1e7-c20e8f47ac13
45cd18e9-ef0b-4315-ad8b-12eebf894f6e	f20b3ab9-c2a5-49d1-9a06-08547403e948
f42376dd-517b-48d4-8e22-e25e11c068fb	4ec5332a-61c5-4c27-bf2f-7ae027f47835
054f7529-2781-448e-9416-f92a1cb77ef2	40c8dc23-e212-4a7a-8642-cc6f9da5a569
0aa6e314-a79b-44ba-a5de-c8bbc56afd63	4ffd0d3a-8c67-4332-a0f7-8d73e7b126ed
04121457-db42-4bb2-ba46-97ffda0882f5	e34a239f-d6e3-4f18-967a-9f71b804faf7
68ddabb8-de09-447d-8d35-64b1466e3ede	df72fbaa-af02-419f-9fca-50cd6c3b24ef
94a11244-2d91-4a86-9f82-eec5bc2073e9	7f9f2eb1-f931-4b57-b075-d73852fe5096
61f566dd-5d20-49c0-bc82-6a78f4d4c13c	2f58f188-23ef-4749-be26-83f2cf7c3259
f3a9b777-bdd9-4c4d-a1ee-e4eff1149c0f	5fa805be-553b-4a21-ab86-7df2b028690f
c8d6bc09-6243-41e5-b5c0-1ccb49b56dd9	a6732599-c982-4c22-b2e6-cc22411d2baa
d752d0e9-5563-4a8a-a5a9-c6c9f69aa6de	37260894-efa9-4881-b388-6a96d3105aa6
1f6bbb8c-2e4e-4faf-b925-45bc36598ae2	aac74c62-9af1-49e9-ad4f-5633c5e3c29e
8e338b14-8a0a-44d0-8c72-d17c7aef5442	b0e072a0-0128-4c06-b91f-fe2ee9ccc929
5fbfa902-94bb-4fa9-b265-56f3c30f4d5d	cce6b566-1ce6-4bcf-ade7-72b3ce50021b
6dd7bb00-782c-4f7f-99ee-dd59b7ea4552	5e80ed5e-8a9d-43cf-8e92-2633904d61fe
844d7bef-136b-4bc3-b31a-e2c3047bff7a	0d921af4-3ad5-4a99-97b6-a6a01931b114
17dc60fc-10ad-4e63-9885-f8826eb9cd9c	6d5d7bb6-a9f9-4df7-9189-aee8f3543a42
35f3bb29-e7e0-4008-9e82-6278688f46a9	dc836138-a89c-469e-8f7d-02879e850cbd
ac889fcb-2d2a-41d2-a146-05710d14fd77	5717f3cd-1c3b-4a84-a084-f47ace03e2a4
0c5b0dc4-f7fc-42e2-870a-7c37ed66aa3a	d9b961e2-2a34-4526-b271-cf69f74d86df
cf37c738-b8c4-42b5-a7e7-80c84996bd71	5530bc60-ee0f-4ec4-bcd9-5db0ea1b05b9
11df5b3d-05c5-4019-a558-3ed9a4f99ac7	5530bc60-ee0f-4ec4-bcd9-5db0ea1b05b9
bfdd86e7-a7cd-4494-8759-6429f1d53b68	e2cb1ce2-7930-4f78-8874-d82c2295c30d
15896ada-6d23-4a50-956b-18e570b64046	a26d2316-12ed-491f-8c51-a9e871e2a70b
a0943f9c-103c-4a21-9f42-bd4c4d6a8345	2d5c1e52-e170-4145-bd14-024ffb74bac9
ff5a699e-88df-4baa-bd12-c740ef9e1eab	48b914d9-cb2a-412e-bbc3-628138c8487c
29d71da3-0dc7-4f2a-9220-ae09a6029fc0	40abc970-f960-4b77-b7e2-5ce3b282f472
59f587d8-34af-40a7-85f9-50a476431eaf	d471cee0-51b5-4843-af46-0d6b65c410d5
0b1b196c-b0e8-456b-af98-4d12f3245c25	74d5c6cf-8150-4f31-807a-680be52aa9da
28cf2dce-b640-461e-b735-d2519feda990	0631908c-eecf-4b21-bc8c-1e134815f7f7
1ed05e70-696a-4e20-926c-034b27eef9fd	8798729d-6c73-4a24-80d8-02d6073e40df
69ceaa7b-a612-4843-8aed-c5cd0bdf0cd9	91af3894-2476-42c5-8393-ccf1f7d02f97
303d26e5-3bfc-42e9-8aec-3509103a1bd8	cccf65a6-f3b0-4d96-854f-59de847dcae6
5b335007-6c88-4f11-8a21-006cd1864d3c	8e2bb0ea-5090-4106-a7f5-21681d4f68c0
89e7938c-4b23-4c79-8282-26607bbabd9c	cea8af1e-59d3-44bc-b347-85d370a14788
b7e6c044-8981-49b4-afd0-5285e28e966e	86421c73-b13b-41ce-a9c8-699e53386f72
7af7f2d6-f6d8-4dee-8237-f25b22720ef5	5693fe5f-fdf6-4846-9c73-1ffc15ce200e
ccba0dc7-ca57-4212-a39e-a9991febded3	8d6d5c6b-c1b9-489a-aa93-f2efb4a9ac17
fd2422d8-0066-47f8-9956-05228a536036	a5bf9136-9948-40f2-b61d-44823a77d09e
840cd452-09cb-466e-8a67-5ba62ce5d1b4	386f3544-af3f-46d4-b55e-ce4108912032
f2739c38-45bc-4fb7-bdc5-467c78f8077e	e2f85540-978e-4b9b-88c7-01c4c0fdab97
b781aef7-ebc7-40da-a8d4-488a19792595	d38678c1-4ce3-4656-a5c8-95e88ca04004
b3db7099-bf3d-42a4-bc22-e17d6258f3be	a6732599-c982-4c22-b2e6-cc22411d2baa
21db653e-e67d-4d65-8f05-272e3a46cac9	ae5a8d0d-c50d-4651-8cd6-d8dc456d892f
afdd9ea1-d7cd-4853-a323-1259698c7f0d	95d476f0-7ee8-4184-a518-837c8468c6ad
a07a8eeb-37b9-45b6-ad12-c1e210874fea	bbc72242-8e77-4fac-a072-22f44c43f2bb
30f42fd1-f8f1-422e-abda-6dfee496f462	e7fe2bf6-30f9-4d33-acf3-ebfa81fbad5d
1bb10084-c43b-4b83-8c78-4a13393ee1e7	1a29e10c-5660-45b5-92ba-490780cc197d
8532dd16-4a6a-4cbf-befd-98809f67ba75	1a29e10c-5660-45b5-92ba-490780cc197d
d672b7af-2dd8-4699-b083-f8c8f9327069	e0501b61-8745-4064-959a-2986d8aacb11
dd9c5791-bc66-4009-9ff2-b1cea4daf617	5891beda-3b03-4b69-bb5f-88c966db2a12
592cc7f5-bf7b-4128-accc-72d610080084	e7fe2bf6-30f9-4d33-acf3-ebfa81fbad5d
c159d94f-36b4-4123-807c-966cfa8242a1	04fd702f-328e-4255-ac50-c854353594f4
54fe273d-f1b2-4679-9cc0-7f1427049e9a	28aa87fe-1215-407c-9952-476b235cae92
3cfd7ffc-7072-4a55-9ce1-651d9993a4e8	8c4a1f1a-f038-43ed-abf5-21c8ce122fe6
6867965e-08b9-4f6d-861d-ec429ba7662a	a901f096-2904-487e-8c31-44f05bf877eb
e8a28ece-e14c-4d9b-acbf-60ee98d01eee	088ebe2e-2560-4489-b2a4-4f0afc8bccc2
caff36ea-ae01-41ba-822a-042a02be764e	34f9ccff-4a69-4e34-bf31-090b4e190aac
5925ba42-f3d5-4196-a49b-3c406dd16ad1	3907b2e9-a7b7-4aab-9cf5-2e2c5a076a53
cfc9bcfe-b535-4cca-9ba4-b936046f2557	f4c5fdca-9d62-487e-b4ae-63d5311a5185
b3b9a5da-47ec-4e05-ad25-4bb430242ced	57bbb5e1-e2bf-4fe6-8a84-c999c91226c3
40248bb0-9460-47a0-9770-d2c550f4fa1e	b1b55771-5b9b-4b08-afaf-7c344b8b68e0
301c6933-3cc9-44e9-a3cc-7b65caedba89	f0c69a85-e4a5-43a2-a632-716b5194a1ff
e707548d-4564-44f8-9a4c-1006c3f427dc	7ecfba30-0b07-48f0-af99-6474ff11e9e2
348e89a2-60c8-4367-b087-2311ad32be54	bdd79536-953c-4ce8-8e1c-2c7acadb983a
2749c872-645b-4991-bc96-50eaeb3d0e27	f83f8829-b621-414b-9c4e-72d521bac4d9
ac07ccc0-6e41-4d70-aeff-7531159657f1	aa48de7b-9d36-4d8b-a5b5-3e786917846c
8976c8cf-9949-450b-aabe-c7156d31a34f	42cc48d5-c5f9-4d3a-a5d8-30aaf803f3a6
3d8f1428-6349-40b3-bd1c-01f9c8763ba4	7baab530-9f31-49ce-9ffe-0782744e4c2c
b0cf469c-343f-4c5e-99fe-63d1aba7f5f6	74aca992-bf17-4192-ba84-a00dcf0e6506
64514729-46d6-422d-9475-f3b0366b6279	d17edea4-412a-469f-95b6-ec188c37715d
69cc96df-6832-401b-9e5b-c061d4a0b887	7885d07b-a1e8-49a0-b1e6-01649e0a209e
6cbf5c6b-ca81-46e3-921e-0a17f9b7b07d	6d18a716-45ef-4b48-940c-dcb01acdb8dd
3ba1b0b4-4e80-436b-9f0e-0e98351060ba	a3e0916b-909a-4578-a2c8-d90bedc13b61
649e2864-4642-4f21-8ed5-161d211938c0	fcdbebed-3f40-4933-b2cd-b25be968a525
60713280-0748-4e87-85f7-c62b0fe18ee5	1f619148-471d-4aef-b75a-8033828690ce
e4b843d4-15c8-4032-972e-979731cd8579	26b8b97f-0c1d-4b9d-98c0-72609ab79d9b
89198d18-b69b-47c3-a3b9-d57e9b356ccf	019e1c33-ef17-4042-a946-c38e960f6381
8be725be-70da-4aec-b2d0-21878ca2badb	51643c93-fcc5-409b-b3d3-1cb4f8960886
1d648c3a-dde1-4f59-b617-99dd810ae9f9	d13677c7-84e5-49a1-967d-2ea37996c10e
83c617a3-df74-40a6-8904-295f7533d55c	15845f51-55a3-41da-b66c-13f9e62f5ec7
81bcd6e1-b1ac-485a-84e8-9b940f8eaf8a	694299f8-d725-4685-b883-6cd7d4f605b7
323c93d5-dd5f-47b8-8960-eb35af57f5cc	fe6a4cc9-e1b6-437d-8c7b-cee46cc23f2f
12f26797-8839-44dc-b86f-4fdaee2548e9	0de9cf69-0cff-4eeb-b197-29f58f0e0689
12f26797-8839-44dc-b86f-4fdaee2548e9	53098bf0-8f49-4456-b377-3918ce7dca43
a715d3b6-6c31-4fbb-9f2e-87503517ddaa	0060b513-2b75-43b6-8632-632afc3f04ee
b956ecb0-ef96-44f5-b319-a51158c7682e	720272d1-bced-416f-800d-3d79cb510e98
63387c27-49db-4a1b-804e-3b43347bc577	0f0d6def-bb45-4a9c-9e38-939d1479e3f4
5d3d7ba6-b55f-4bc2-8f14-035801c10117	d1da2418-1cf8-49be-82f1-62b718cbec45
f2df017b-8c77-4e46-9569-13a15496b951	b0d960ae-a729-4364-ba26-51dddc9debd0
7174bc25-2983-45f0-86fc-20d0226309e9	4cc23417-7c39-4b84-b451-b0b406f84744
0f5cb017-547f-47c3-b495-cc768c9eea83	0ddbd6f6-3fef-4a0c-816c-9c27a87557ed
646fc5db-d1f7-4929-b393-d5608843db3c	107b46fe-0736-4adb-8b4b-1d2bfad3925a
682d4153-4c1b-4ab0-af5d-82f66b497968	a0877dfd-f0dd-4d58-a4a7-57731d348ca9
\.


--
-- TOC entry 5077 (class 0 OID 24807)
-- Dependencies: 225
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.products (id, party_id, product_name, company_name, purchase_amount, mrp, status, created_by, created_at, updated_at, quotation_number, quotation_flag) FROM stdin;
cfc9bcfe-b535-4cca-9ba4-b936046f2557	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	AMLER A TAB	XENDER BIOPHARMA & RESEARCH LLP	11.10	35.62	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:22:42.730929+05:30	2026-04-21 22:22:42.730929+05:30	RAVI/2026/1	t
ac07ccc0-6e41-4d70-aeff-7531159657f1	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	BLOKBETA 40 SR TAB	XENDER BIOPHARMA & RESEARCH LLP	10.52	33.75	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:28:41.68138+05:30	2026-04-21 22:28:41.68138+05:30	RAVI/2026/1	t
6cbf5c6b-ca81-46e3-921e-0a17f9b7b07d	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CEFXEN 2 GM	XENDER BIOPHARMA & RESEARCH LLP	44.96	144.25	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:35:33.087663+05:30	2026-04-21 22:35:33.087663+05:30	RAVI/2026/1	t
8be725be-70da-4aec-b2d0-21878ca2badb	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CONTRAVIL 250 TAB	XENDER BIOPHARMA & RESEARCH LLP	94.97	304.68	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:45:10.152446+05:30	2026-04-21 22:45:10.152446+05:30	RAVI/2026/1	t
646fc5db-d1f7-4929-b393-d5608843db3c	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ESZY PLUS 5 TAB	XENDER BIOPHARMA & RESEARCH LLP	26.59	85.31	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:56:15.79472+05:30	2026-05-11 00:57:19.470603+05:30	RAVI/2026/1	t
49b1cc78-9a81-4cec-bd0c-fdf67e628628	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akulevo	AKUMENTIS	23.10	284.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:26:12.824637+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
e2faec4b-df68-4f73-a56f-3832f09d1c03	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akunor-AD	AKUMENTIS	13.20	43.09	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:31:09.027636+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
5b522704-8016-4bd4-bd4d-dfe122e28a49	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akusol 40 mg	AKUMENTIS	24.40	48.74	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:36:14.491129+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
4488f0e2-5d14-4517-ba92-347453cffedd	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akusol 500 mg	AKUMENTIS	143.00	820.31	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:36:54.553154+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
2e714cb8-d7ad-46e7-892f-949cd3768325	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akutrane	AKUMENTIS	13.50	73.23	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:37:42.255443+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
2874dcad-6dd3-4bee-8c29-24280bf5bf21	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Amikafine	AKUMENTIS	24.50	115.52	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:38:22.174728+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
3ee7a5d6-c737-4650-998a-214f03b103fe	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Atycy 1000 mg	AKUMENTIS	29.15	112.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:39:04.71945+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
4f54c928-931d-4e7d-852a-2cc3d97d1811	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Atycy 400 mg	AKUMENTIS	22.00	49.22	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:39:48.775885+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
82f58b0b-c4f6-400a-9fa1-21990d33a30c	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Aztregard 1g	AKUMENTIS	180.00	984.38	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:40:30.198299+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
653314e2-a2b7-4999-af44-ad7b0858fdd5	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Aztregard 2g	AKUMENTIS	330.00	1912.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:41:06.302024+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
e1474079-cee5-4ac1-9c56-004be3ad6540	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Brodcef 1g	AKUMENTIS	21.50	66.65	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:41:41.373907+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
050030ed-318f-4d45-9781-766865cca34a	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Brodcef 2g	AKUMENTIS	36.00	147.73	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:42:12.55082+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
c5959a3f-0299-4d93-80c2-8f365f8247f5	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Brodcef 500 mg	AKUMENTIS	16.50	53.70	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:42:56.175001+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
0aa6e314-a79b-44ba-a5de-c8bbc56afd63	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Clindastar 600 mg	AKUMENTIS	50.60	258.93	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:46:27.777062+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
68ddabb8-de09-447d-8d35-64b1466e3ede	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Criticef 750 mg	AKUMENTIS	35.20	271.88	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:48:02.049352+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
844d7bef-136b-4bc3-b31a-e2c3047bff7a	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Fytopenem 500 mg	AKUMENTIS	60.00	772.34	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:54:48.714301+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
17dc60fc-10ad-4e63-9885-f8826eb9cd9c	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Fytopenem XP 1500 mg	AKUMENTIS	145.00	2479.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:55:25.551197+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
35f3bb29-e7e0-4008-9e82-6278688f46a9	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Glutaplen	AKUMENTIS	180.00	1856.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:56:09.479377+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
ac889fcb-2d2a-41d2-a146-05710d14fd77	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Ibux-RTS	AKUMENTIS	100.00	492.19	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:56:42.423848+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
0c5b0dc4-f7fc-42e2-870a-7c37ed66aa3a	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Nikolav 1.2 mg inj	AKUMENTIS	41.80	150.24	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:57:19.422972+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
cf37c738-b8c4-42b5-a7e7-80c84996bd71	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Lab Injection 100 mg	AKUMENTIS	148.00	1067.20	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:57:56.591109+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
11df5b3d-05c5-4019-a558-3ed9a4f99ac7	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Lab Injection 20 mg	AKUMENTIS	55.00	213.57	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:58:31.031047+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
bfdd86e7-a7cd-4494-8759-6429f1d53b68	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Levocarmay Inj	AKUMENTIS	27.50	156.85	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:59:05.558933+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
15896ada-6d23-4a50-956b-18e570b64046	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Mastertaz	AKUMENTIS	88.00	918.75	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:59:43.00986+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
b3b9a5da-47ec-4e05-ad25-4bb430242ced	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	AMYTY 10	XENDER BIOPHARMA & RESEARCH LLP	7.95	25.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:23:33.414536+05:30	2026-04-21 22:23:33.414536+05:30	RAVI/2026/1	t
8976c8cf-9949-450b-aabe-c7156d31a34f	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	BONEVIL FORTE TAB	XENDER BIOPHARMA & RESEARCH LLP	57.82	185.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:29:38.880213+05:30	2026-04-21 22:29:38.880213+05:30	RAVI/2026/1	t
3ba1b0b4-4e80-436b-9f0e-0e98351060ba	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CEFXEN SB 750	XENDER BIOPHARMA & RESEARCH LLP	27.74	89.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:40:32.935848+05:30	2026-04-21 22:40:32.935848+05:30	RAVI/2026/1	t
1d648c3a-dde1-4f59-b617-99dd810ae9f9	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CONTRAVIL 500 TAB	XENDER BIOPHARMA & RESEARCH LLP	168.31	540.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:46:04.898574+05:30	2026-04-21 22:46:04.898574+05:30	RAVI/2026/1	t
83c617a3-df74-40a6-8904-295f7533d55c	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CORTEX 6 TAB	XENDER BIOPHARMA & RESEARCH LLP	40.05	128.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:46:47.003626+05:30	2026-04-21 22:46:47.003626+05:30	RAVI/2026/1	t
0f5cb017-547f-47c3-b495-cc768c9eea83	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ESZY LITE TAB	XENDER BIOPHARMA & RESEARCH LLP	24.86	79.75	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:55:24.629029+05:30	2026-05-11 00:53:37.840511+05:30	RAVI/2026/1	t
682d4153-4c1b-4ab0-af5d-82f66b497968	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ESZY PLUS H TAB	XENDER BIOPHARMA & RESEARCH LLP	16.07	51.56	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:57:25.239693+05:30	2026-05-11 00:59:47.176201+05:30	RAVI/2026/1	t
512e59c3-8c26-4d5e-bba6-d498940bd0bc	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akavicef	AKUMENTIS	495.00	6348.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:25:10.00528+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
55a88f6e-f937-4ecc-a31e-f2583f95447d	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akulin / Plenzolid	AKUMENTIS	66.00	840.04	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:29:34.170822+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
dfad87b3-fff2-4880-a540-1115fc93677d	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akumino	AKUMENTIS	260.00	4059.38	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:30:15.706185+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
ce397ef6-503b-4a2c-b6aa-e6d51003deb4	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akurab	AKUMENTIS	21.00	255.94	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:32:24.795019+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
ce1fe538-c247-47ec-a5d8-86a340894b75	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akusol 1000 mg	AKUMENTIS	280.00	1635.94	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:33:04.984464+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
18bb3ffd-ac21-4bc7-aa63-1e952b8542c2	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akusol 125 mg	AKUMENTIS	62.00	405.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:33:41.25427+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
b96547b1-de5a-4d07-a4df-f42c04667e2c	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Brodcef S	AKUMENTIS	37.40	237.19	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:43:44.1172+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
45cd18e9-ef0b-4315-ad8b-12eebf894f6e	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Ceeti	AKUMENTIS	38.50	158.81	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:44:23.056887+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
f42376dd-517b-48d4-8e22-e25e11c068fb	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Clarmac / Clariten	AKUMENTIS	198.00	1622.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:44:59.916592+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
054f7529-2781-448e-9416-f92a1cb77ef2	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Clindastar 300 mg	AKUMENTIS	25.30	129.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:45:44.816427+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
04121457-db42-4bb2-ba46-97ffda0882f5	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Criticef 1.5 g	AKUMENTIS	53.80	361.37	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:47:17.050303+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
94a11244-2d91-4a86-9f82-eec5bc2073e9	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Cromay	AKUMENTIS	27.50	41.16	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:48:48.988234+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
61f566dd-5d20-49c0-bc82-6a78f4d4c13c	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Dexanic	AKUMENTIS	4.95	10.88	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:49:27.839076+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
f3a9b777-bdd9-4c4d-a1ee-e4eff1149c0f	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Dolentia Fast	AKUMENTIS	4.25	38.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:50:03.759136+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
c8d6bc09-6243-41e5-b5c0-1ccb49b56dd9	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Mayrapin 25 k	AKUMENTIS	4.25	38.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:50:51.575464+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
d752d0e9-5563-4a8a-a5a9-c6c9f69aa6de	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Doxypure	AKUMENTIS	55.00	536.92	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:51:27.879845+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
1f6bbb8c-2e4e-4faf-b925-45bc36598ae2	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Ertapure	AKUMENTIS	1100.00	4467.19	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:52:11.930571+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
8e338b14-8a0a-44d0-8c72-d17c7aef5442	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Furomay	AKUMENTIS	3.85	6.38	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:52:48.157934+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
40248bb0-9460-47a0-9770-d2c550f4fa1e	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	AMYTY PLUS	XENDER BIOPHARMA & RESEARCH LLP	14.32	45.94	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:24:37.371741+05:30	2026-04-21 22:24:37.371741+05:30	RAVI/2026/1	t
3d8f1428-6349-40b3-bd1c-01f9c8763ba4	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	BYCRAMP TAB	XENDER BIOPHARMA & RESEARCH LLP	83.53	268.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:31:56.076601+05:30	2026-04-21 22:31:56.076601+05:30	RAVI/2026/1	t
649e2864-4642-4f21-8ed5-161d211938c0	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CEFXEN-SB 1.5 INJ	XENDER BIOPHARMA & RESEARCH LLP	46.75	150.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:41:32.237992+05:30	2026-04-21 22:41:32.237992+05:30	RAVI/2026/1	t
81bcd6e1-b1ac-485a-84e8-9b940f8eaf8a	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	D VALER 250 TAB	XENDER BIOPHARMA & RESEARCH LLP	25.71	82.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:47:38.764781+05:30	2026-04-21 22:47:38.764781+05:30	RAVI/2026/1	t
5c2a4b34-5ed9-402c-99b4-0c8bf9c23560	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akavicef	AKUMENTIS	495.00	6348.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 11:52:38.406061+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
042f64e6-973e-4210-94e3-f0ff9431e498	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akunor-AD 4 mg	AKUMENTIS	10.50	43.09	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 11:59:20.226443+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
596fabf3-0d40-46ba-94bc-38c4f0bbb4ab	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akusol 40 mg	AKUMENTIS	24.40	48.74	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:27:42.768283+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
e5b06bc7-a8b5-4687-8469-a5908453699e	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Atycy 400 mg	AKUMENTIS	22.00	49.22	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:53:37.928217+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
b785f432-0405-40ae-b0a1-997cf3c8ecc7	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Brodcef 2g	AKUMENTIS	34.00	147.73	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:05:22.353523+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
185d5247-cc1d-485b-9402-0034e15dc7d2	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Clarmac / Clariten	AKUMENTIS	198.00	1622.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:23:52.958669+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
3b24df97-db32-4d50-a4a6-a1e4af0e76c8	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Clindastar 300 mg	AKUMENTIS	25.30	129.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:24:43.676484+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
4b3dfadd-8de1-468d-a3dc-7d1d4c2ae000	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Cromay	AKUMENTIS	27.50	41.16	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:37:37.934489+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
7a4eca6c-5b20-4754-977e-3474deba161b	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Fytopenem	AKUMENTIS	95.00	1017.92	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:46:19.236704+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
6508fbfa-0e41-48ac-9d14-8c72b312ff74	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Nikolav 1.2 mg inj	AKUMENTIS	41.80	150.24	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:58:36.09183+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
650503cb-29e7-4842-bb76-73f8d284bb1b	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Maxzole	AKUMENTIS	23.50	217.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:06:28.837694+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
ee444bfc-0ceb-4ff0-87d1-a432300aff65	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Metashine	AKUMENTIS	11.00	22.05	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:12:58.96903+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
7feb653f-175d-4f5b-b0e2-d16cc305e1d9	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Oflofast	AKUMENTIS	19.80	132.66	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:41:20.847213+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
e0928409-4f93-4f4e-b62f-231caab80e43	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Polybset B 500000 IU	AKUMENTIS	120.00	3468.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:47:11.616621+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
32f54b96-633d-457e-9e3f-527773e9e3ad	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Polybset B 750000 IU	AKUMENTIS	220.00	4757.81	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:47:59.444052+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
6f653893-a14a-44b9-b990-bb3dbbf7e68e	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Resilistin 1 MIU	AKUMENTIS	60.00	1687.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:48:50.501049+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
95422c4f-2a8c-4438-96ca-5632e26bb612	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Resilistin 2 MIU	AKUMENTIS	120.00	2882.81	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:49:37.563575+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
b034437f-a8fc-4a37-872f-263a5993b0dc	9ead24c4-116b-4bab-bfb5-ef553c32adc7	SuperHep 25k	AKUMENTIS	88.00	320.25	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 21:54:22.854592+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
cddb46fa-da0f-4a12-97a2-a424b7f92905	9ead24c4-116b-4bab-bfb5-ef553c32adc7	SuperHep 5k	AKUMENTIS	38.50	113.30	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 21:55:21.500134+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
58e8835b-8a60-4e79-8d34-f5d0557bc731	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Superlev	AKUMENTIS	24.20	122.81	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 21:56:10.835122+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
c5ebaf51-2f0e-4c89-a367-4ffee1447557	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Superpenem	AKUMENTIS	286.00	2053.81	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 21:57:04.81228+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
4b1c4351-367d-49ee-971c-ac3f0bc2859c	9ead24c4-116b-4bab-bfb5-ef553c32adc7	TG Fast	AKUMENTIS	220.00	1635.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 21:57:52.26778+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
9e39ee61-e41b-4a18-a018-8d284d1654e4	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Thermochill-G	AKUMENTIS	44.00	661.82	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 21:58:53.972549+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
e469c847-8089-4c8f-808c-83b51e65b91e	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Thermochill P	AKUMENTIS	22.20	553.13	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 21:59:44.356117+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
90d5470b-7014-4f66-90f8-3375affaac21	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Todaycef 1 g	AKUMENTIS	33.00	703.13	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 22:03:13.99619+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
03466a24-d72c-4186-b516-7676528d2a34	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Todaycef 1.5 g	AKUMENTIS	37.50	1059.03	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 22:03:59.642346+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
57d5cd72-0dbd-43b5-ab24-506e80832fe1	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Todaycef 2 g	AKUMENTIS	66.00	984.03	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 22:04:45.649134+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
4ec110fb-38e9-4991-9467-062db5927362	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Todaycef 3 g	AKUMENTIS	95.00	1465.20	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 22:05:31.844457+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
9f2ae6f3-b797-4808-8453-7c745eabfb45	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akulevo	AKUMENTIS	23.10	284.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 11:53:38.176444+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
abc4b90c-8525-4307-8337-d2742f30855c	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akurab	AKUMENTIS	21.00	255.94	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:17:33.06763+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
7107d7db-2e32-4b3a-8d87-06d3a1ca87fd	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akusol 500 mg	AKUMENTIS	143.00	820.31	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:45:21.344048+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
ba196f1f-8fa0-47cc-b739-2e53ded6e8c9	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Aztregrad 1g	AKUMENTIS	150.00	984.38	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:55:31.037604+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
38a2d7b6-4b1c-43e4-93c9-2407ff16aaef	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Brodcef 500 mg	AKUMENTIS	16.50	53.70	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:08:55.53295+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
161b11b6-be2b-4dbe-92f8-7cef40a5a31f	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Clindastar 600 mg	AKUMENTIS	50.60	258.93	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:30:20.752262+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
4d85dd19-dd75-4d38-a817-ab99820b55ea	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Dexanic	AKUMENTIS	4.95	10.88	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:39:36.463989+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
ba165a42-dcca-458e-8ea3-8717da9f36bd	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Dolentia Fast	AKUMENTIS	4.25	38.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:40:31.650646+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
5c37dff0-f7ec-4046-9d12-2adc7e873fb6	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Doxypure	AKUMENTIS	55.00	536.92	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:41:28.507523+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
0d33e50c-7b41-437a-b5b0-61f5a97e84c4	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Fytopenem 500 mg	AKUMENTIS	60.50	772.34	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:48:10.774718+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
21abf869-0554-4db7-8b96-93c59c1cf8d5	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Lab Injection 100 mg	AKUMENTIS	165.00	1067.20	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:00:02.211888+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
a54c69f6-e6d4-44e2-8399-11ead112d55f	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Mentipam 40 mg Inj	AKUMENTIS	8.25	56.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:07:41.522328+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
abf7d72d-3969-401a-9966-d42c7b3fb492	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Mentiset 4 mg/2ml	AKUMENTIS	3.30	12.72	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:08:35.210625+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
e58a5ec5-879c-4517-a979-f9e0fb7dfb26	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Msunate	AKUMENTIS	27.50	256.88	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:14:25.589113+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
aebf8e93-a21e-4c0e-bd5a-7b08a2a2a262	9ead24c4-116b-4bab-bfb5-ef553c32adc7	P & T 2.25 g	AKUMENTIS	38.50	204.60	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:42:32.371413+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
9c7cd98e-181d-4b71-b0c1-f74c2bc288d7	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Resilistin 3 MIU	AKUMENTIS	180.00	4007.81	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:57:52.14896+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
d6a8bfa7-3699-48d2-8c8b-f26f47ce4b94	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Ticobrave 200 mg	AKUMENTIS	198.00	1980.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 22:00:41.718838+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
9e96e4ac-fa15-4474-b907-16f38e50125b	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Ticobrave 400 mg	AKUMENTIS	374.00	3300.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 22:01:27.044323+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
038b8e3f-14b6-470e-aec7-50d7e90fa858	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akulin / Plenzolid	AKUMENTIS	66.00	840.04	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 11:54:57.322427+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
b17af8ca-0885-4e33-90d3-ab5fd54f4557	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akusol 1000 mg	AKUMENTIS	286.00	1635.94	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:20:56.7587+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
d88386ba-ac45-4560-adc1-d5cdcfde201d	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akutrane	AKUMENTIS	12.00	73.23	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:46:43.649242+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
bf8a0f2a-1018-4f86-ad12-21a369b8f4d9	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Amikafine	AKUMENTIS	24.50	115.52	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:47:37.654114+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
1c534dca-f21d-42fc-835d-49e8570b3a0e	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Aztregrad 2g	AKUMENTIS	350.00	1912.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:56:35.35309+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
c3e55c42-e11f-4dec-9090-1a46a5709fd7	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Brodcef S	AKUMENTIS	37.40	237.19	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:12:43.437223+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
8c4c9945-b5c7-4429-a807-b25a4b8e4c66	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Criticef 1.5 g	AKUMENTIS	53.80	361.37	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:34:21.82351+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
ee17162a-7861-4008-9eb0-521b3daa1da8	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Ertapure	AKUMENTIS	1100.00	4467.19	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:42:42.312327+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
961bfc4a-bde8-496a-affe-195a9437ce07	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Furomay	AKUMENTIS	3.85	6.38	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:43:48.439904+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
9dd3e75d-4d5a-443a-a81b-45fcbb728946	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Fytopenem XP 1500 mg	AKUMENTIS	145.00	2479.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:49:21.11135+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
775ea230-9da5-434d-8449-63b981329649	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Glutaplen	AKUMENTIS	220.00	1856.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:50:28.600127+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
e324cf33-fe83-4538-b010-f9c322300a25	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Lab Injection 20 mg	AKUMENTIS	55.00	213.57	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:02:55.585575+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
cd026ef4-9fa4-4e3a-a493-33c8d0d40cd3	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Mentiset 8 mg/4ml	AKUMENTIS	5.50	25.45	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:09:36.078577+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
5fbfa902-94bb-4fa9-b265-56f3c30f4d5d	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Furon	AKUMENTIS	27.50	96.94	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:53:25.983567+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
6dd7bb00-782c-4f7f-99ee-dd59b7ea4552	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Fytopenem	AKUMENTIS	93.50	1017.92	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 15:54:04.23063+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
a0943f9c-103c-4a21-9f42-bd4c4d6a8345	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Maxzole	AKUMENTIS	23.50	217.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:00:17.32732+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
ff5a699e-88df-4baa-bd12-c740ef9e1eab	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Mentipan 40 mg Inj	AKUMENTIS	8.25	56.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:00:49.878542+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
29d71da3-0dc7-4f2a-9220-ae09a6029fc0	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Mentiset 4 mg/2ml	AKUMENTIS	3.30	12.72	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:01:27.455429+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
59f587d8-34af-40a7-85f9-50a476431eaf	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Mentiset 8 mg/4ml	AKUMENTIS	5.50	25.45	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:02:03.182427+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
0b1b196c-b0e8-456b-af98-4d12f3245c25	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Mentisone	AKUMENTIS	15.50	47.85	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:02:54.187791+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
28cf2dce-b640-461e-b735-d2519feda990	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Metashine	AKUMENTIS	11.00	22.05	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:03:34.342546+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
1ed05e70-696a-4e20-926c-034b27eef9fd	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Msunate	AKUMENTIS	27.50	256.88	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:04:10.254421+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
69ceaa7b-a612-4843-8aed-c5cd0bdf0cd9	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Niclovir	AKUMENTIS	88.00	480.42	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:04:46.846499+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
303d26e5-3bfc-42e9-8aec-3509103a1bd8	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Oflofast	AKUMENTIS	19.80	132.66	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:05:27.766092+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
5b335007-6c88-4f11-8a21-006cd1864d3c	9ead24c4-116b-4bab-bfb5-ef553c32adc7	P & T 2.25 g	AKUMENTIS	38.50	204.60	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:06:13.646673+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
89e7938c-4b23-4c79-8282-26607bbabd9c	9ead24c4-116b-4bab-bfb5-ef553c32adc7	P & T 4.5 g	AKUMENTIS	58.00	426.65	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:06:59.839837+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
b7e6c044-8981-49b4-afd0-5285e28e966e	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Paramay	AKUMENTIS	21.00	459.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:07:40.255666+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
7af7f2d6-f6d8-4dee-8237-f25b22720ef5	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Polybest B 500000 IU	AKUMENTIS	110.00	3468.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:08:14.569315+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
ccba0dc7-ca57-4212-a39e-a9991febded3	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Polybest B 750000 IU	AKUMENTIS	220.00	4757.81	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:08:53.829662+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
840cd452-09cb-466e-8a67-5ba62ce5d1b4	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Resilistin 2 MIU	AKUMENTIS	120.00	2882.81	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:10:10.599993+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
f2739c38-45bc-4fb7-bdc5-467c78f8077e	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Resilistin 3 MIU	AKUMENTIS	180.00	4007.81	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:10:46.487301+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
b781aef7-ebc7-40da-a8d4-488a19792595	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Resilistin 4.5 MIU	AKUMENTIS	240.00	5718.21	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:11:26.534056+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
b3db7099-bf3d-42a4-bc22-e17d6258f3be	9ead24c4-116b-4bab-bfb5-ef553c32adc7	SuperHep 25k	AKUMENTIS	88.00	320.25	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:12:00.247646+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
21db653e-e67d-4d65-8f05-272e3a46cac9	9ead24c4-116b-4bab-bfb5-ef553c32adc7	SuperHep 5k	AKUMENTIS	38.50	113.30	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:12:40.589541+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
afdd9ea1-d7cd-4853-a323-1259698c7f0d	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Superlev	AKUMENTIS	24.20	122.81	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:13:17.189744+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
a07a8eeb-37b9-45b6-ad12-c1e210874fea	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Superpenem	AKUMENTIS	286.00	2053.81	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:13:54.151474+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
30f42fd1-f8f1-422e-abda-6dfee496f462	9ead24c4-116b-4bab-bfb5-ef553c32adc7	TG Fast	AKUMENTIS	220.00	1635.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:14:25.486995+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
1bb10084-c43b-4b83-8c78-4a13393ee1e7	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Thermochill- G	AKUMENTIS	39.50	661.82	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:15:00.045862+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
8532dd16-4a6a-4cbf-befd-98809f67ba75	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Thermochill P	AKUMENTIS	22.20	553.13	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:15:41.230937+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
d672b7af-2dd8-4699-b083-f8c8f9327069	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Ticobrave 200 mg	AKUMENTIS	198.00	1980.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:16:10.88701+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
dd9c5791-bc66-4009-9ff2-b1cea4daf617	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Ticobrave 400 mg	AKUMENTIS	374.00	3300.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:16:41.415652+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
592cc7f5-bf7b-4128-accc-72d610080084	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Tigeplen Inj	AKUMENTIS	242.00	4424.06	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:17:39.947243+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
c159d94f-36b4-4123-807c-966cfa8242a1	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Todaycef 1 g	AKUMENTIS	33.00	703.13	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:18:12.596847+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
54fe273d-f1b2-4679-9cc0-7f1427049e9a	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Todaycef 1.5 g	AKUMENTIS	38.50	1059.03	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:18:47.206307+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
3cfd7ffc-7072-4a55-9ce1-651d9993a4e8	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Todaycef 2 g	AKUMENTIS	66.00	984.03	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:19:14.631649+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
6f60decd-5f32-40ea-ab84-5d8826919d7c	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akumino 100mg	AKUMENTIS	280.00	4059.38	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 11:56:45.199992+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
bb844814-8489-456e-948e-06cd7d294e0c	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Akusol 125 mg	AKUMENTIS	55.00	405.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:26:40.516077+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
d1f97ea5-5dd9-46ad-9394-718af232744f	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Atycy 1000 mg	AKUMENTIS	29.15	112.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:51:59.22211+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
443a2e57-a0e0-4513-8e71-079566cfcce2	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Brodcef 1g	AKUMENTIS	21.50	66.65	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:03:18.85383+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
b9d1dfd3-6556-4b9f-acd4-34ed86b7a99f	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Ceeti	AKUMENTIS	38.50	158.81	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:22:45.07116+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
f7151293-c48f-45bf-8796-a2be04693066	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Criticef 750 mg	AKUMENTIS	35.20	271.88	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:35:46.158506+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
4dd4fe5b-83dc-4063-b7ca-208e6a86f734	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Furon	AKUMENTIS	27.50	96.94	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:45:08.171365+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
e6f45fcc-f5e4-4a97-a963-3d201b58ea90	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Ibux-RTS	AKUMENTIS	100.00	492.19	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:57:24.88552+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
f4d4c5f8-eb32-49a8-a0f5-fc50e6c88ac5	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Levocarmy Inj	AKUMENTIS	27.50	156.85	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:04:22.648366+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
ffc5cdb4-81bc-49d0-9534-7388d3cb96dd	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Mastertaz	AKUMENTIS	95.00	918.75	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:05:18.893616+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
fff0e818-dfff-4f82-b7de-b8248a078b39	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Mentisone	AKUMENTIS	15.50	47.85	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:11:25.679019+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
aaf334b2-6c93-46b9-9b30-33ebf02209ce	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Niclovir	AKUMENTIS	88.00	480.42	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:40:10.875516+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
8f020f6c-c42a-4054-8571-544bcf6c44da	9ead24c4-116b-4bab-bfb5-ef553c32adc7	P & T 4.5 g	AKUMENTIS	60.50	426.65	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:44:34.230679+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
246058a2-52d8-43bc-986e-aca8643ee9c4	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Paramay	AKUMENTIS	21.00	459.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:45:26.267306+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
16ce0cf2-ab05-4945-a50c-60c257b4a439	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Resilistin 4.5 MIU	AKUMENTIS	240.00	5718.21	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 21:53:37.600936+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
7190fd30-1032-4835-bcc2-5e096a32b530	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Tigeplen Inj	AKUMENTIS	242.00	4424.06	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 22:02:25.173851+05:30	2026-04-21 22:19:55.383865+05:30	Life/2024-25/1	t
6867965e-08b9-4f6d-861d-ec429ba7662a	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Todaycef 3 g	AKUMENTIS	95.00	1465.20	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:19:48.190339+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
e8a28ece-e14c-4d9b-acbf-60ee98d01eee	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Ulistorm	AKUMENTIS	715.00	4312.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:22:11.377524+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
caff36ea-ae01-41ba-822a-042a02be764e	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Vancresin	AKUMENTIS	59.40	297.44	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:23:15.799989+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
301c6933-3cc9-44e9-a3cc-7b65caedba89	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ANZITY TAB	XENDER BIOPHARMA & RESEARCH LLP	27.76	89.06	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:25:31.827184+05:30	2026-04-21 22:25:31.827184+05:30	RAVI/2026/1	t
e707548d-4564-44f8-9a4c-1006c3f427dc	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ATOER ASP 150 CAP	XENDER BIOPHARMA & RESEARCH LLP	21.91	70.30	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:26:14.87785+05:30	2026-04-21 22:26:14.87785+05:30	RAVI/2026/1	t
b0cf469c-343f-4c5e-99fe-63d1aba7f5f6	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CEFOXEN 1.5 INJ	XENDER BIOPHARMA & RESEARCH LLP	81.19	260.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:32:57.089995+05:30	2026-04-21 22:32:57.089995+05:30	RAVI/2026/1	t
60713280-0748-4e87-85f7-c62b0fe18ee5	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CITIXEN 4ML INJ	XENDER BIOPHARMA & RESEARCH LLP	79.19	254.06	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:42:27.358601+05:30	2026-04-21 22:42:27.358601+05:30	RAVI/2026/1	t
323c93d5-dd5f-47b8-8960-eb35af57f5cc	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	D VALER 500 TAB	XENDER BIOPHARMA & RESEARCH LLP	46.75	150.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:48:22.735218+05:30	2026-04-21 22:48:22.735218+05:30	RAVI/2026/1	t
348e89a2-60c8-4367-b087-2311ad32be54	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ATOER GOLD 10 CAP	XENDER BIOPHARMA & RESEARCH LLP	22.50	72.19	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:27:05.630902+05:30	2026-04-21 22:27:05.630902+05:30	RAVI/2026/1	t
64514729-46d6-422d-9475-f3b0366b6279	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CEFOXEN 3 GM INJ	XENDER BIOPHARMA & RESEARCH LLP	135.88	435.94	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:33:50.134986+05:30	2026-04-21 22:33:50.134986+05:30	RAVI/2026/1	t
e4b843d4-15c8-4032-972e-979731cd8579	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CITIXEN P TAB	XENDER BIOPHARMA & RESEARCH LLP	224.42	720.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:43:23.170679+05:30	2026-04-21 22:43:23.170679+05:30	RAVI/2026/1	t
12f26797-8839-44dc-b86f-4fdaee2548e9	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	DESEX 100 TAB	XENDER BIOPHARMA & RESEARCH LLP	64.21	206.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:50:15.923453+05:30	2026-04-21 22:50:15.923453+05:30	RAVI/2026/1	t
a715d3b6-6c31-4fbb-9f2e-87503517ddaa	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	DESEX 50 TAB	XENDER BIOPHARMA & RESEARCH LLP	35.22	113.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:50:56.19828+05:30	2026-04-21 22:50:56.19828+05:30	RAVI/2026/1	t
b956ecb0-ef96-44f5-b319-a51158c7682e	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	EPIVIRA 250 TAB	XENDER BIOPHARMA & RESEARCH LLP	17.53	56.25	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:51:40.435224+05:30	2026-04-21 22:51:40.435224+05:30	RAVI/2026/1	t
63387c27-49db-4a1b-804e-3b43347bc577	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	EPIVIRA 500 TAB	XENDER BIOPHARMA & RESEARCH LLP	35.68	114.46	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:52:24.206886+05:30	2026-04-21 22:52:24.206886+05:30	RAVI/2026/1	t
5d3d7ba6-b55f-4bc2-8f14-035801c10117	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ESZY 10 TAB	XENDER BIOPHARMA & RESEARCH LLP	25.12	80.60	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:53:13.527945+05:30	2026-04-21 22:53:13.527945+05:30	RAVI/2026/1	t
5925ba42-f3d5-4196-a49b-3c406dd16ad1	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ALEXY 10 TAB	XENDER BIOPHARMA & RESEARCH LLP	8.04	25.78	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:01:03.626963+05:30	2026-04-21 22:12:25.679255+05:30	RAVI/2026/1	t
540ba0ca-4980-43ca-9b93-23ad1b5376d1	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ALEXY 10 TAB	XENDER BIOPHARMA & RESEARCH LLP	8.93	27.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:31:51.18096+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
3b831858-358d-4a87-8cb5-670cb02e01d1	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	AMLER A TAB	XENDER BIOPHARMA & RESEARCH LLP	12.34	38.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:33:13.413416+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
327d6a6b-4d43-40dd-b4ec-b8d295c36f10	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	AMYTY 10 TAB	XENDER BIOPHARMA & RESEARCH LLP	8.67	26.70	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:34:59.536451+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
e6e00754-4cda-405b-a2e5-bc46a3c0c39a	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	AMYTY PLUS TAB	XENDER BIOPHARMA & RESEARCH LLP	15.91	49.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:36:42.736676+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
caac5b6b-ae16-4614-9828-10e4bcf238a1	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ANZITY TAB	XENDER BIOPHARMA & RESEARCH LLP	30.85	95.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:38:10.825055+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
41e143b5-d7cd-490f-bf85-9163a5b2de83	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ESZY LITE TAB	XENDER BIOPHARMA & RESEARCH LLP	27.60	85.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:23:08.551483+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
2db19535-3719-4cc6-a943-aef6054ca563	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ESZY PLUS 5 TAB	XENDER BIOPHARMA & RESEARCH LLP	29.55	91.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:24:18.660664+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
5dcfc4e8-52d4-4446-8c4f-a24faf1daa5a	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ESZY PLUS H TAB	XENDER BIOPHARMA & RESEARCH LLP	17.86	55.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:25:26.686414+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
11e5178c-ba18-484d-97c7-a37fbb9b714b	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ATOER ASP 150 CAP	XENDER BIOPHARMA & RESEARCH LLP	24.35	75.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-23 15:45:30.258821+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
d7b6ee2f-4b07-4892-8439-9b7a687bcc25	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ATOER GOLD 10 CAP	XENDER BIOPHARMA & RESEARCH LLP	25.00	77.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-23 20:25:24.925919+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
a0dd4a70-cc44-433c-8a8e-17208776b6f4	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	BENFOZ CD3 TAB	XENDER BIOPHARMA & RESEARCH LLP	94.58	306.90	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-23 20:28:22.654958+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
ef212d81-11f3-4189-8e7c-b36bff69c88a	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	BLOKBETA 40 SR TAB	XENDER BIOPHARMA & RESEARCH LLP	11.69	36.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-23 20:32:17.424519+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
8e878f22-acec-4613-a6e0-8cd02e8c33a1	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	BONEVIL FORTE TAB	XENDER BIOPHARMA & RESEARCH LLP	64.61	199.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-23 20:35:17.233198+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
207c47a9-634d-4dac-898b-f3dbb6a80e10	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CEFOXEN 1.5 INJ	XENDER BIOPHARMA & RESEARCH LLP	90.26	278.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-23 20:39:29.362352+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
b77e21ea-672d-4a53-9415-2a918f36ebf1	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CEFOXEN 3GM INJ	XENDER BIOPHARMA & RESEARCH LLP	150.97	465.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-23 20:41:28.539495+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
e829402f-14bd-49ab-a0fb-3274b0517901	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CEFXEN 1 GM INJ	XENDER BIOPHARMA & RESEARCH LLP	22.66	69.80	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-23 20:46:09.284002+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
9d737af0-dbdf-4501-ba42-a9e5ffea5e38	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CEFXEN 2 GM INJ	XENDER BIOPHARMA & RESEARCH LLP	50.00	154.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-23 20:47:58.480232+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
f6952b19-7a72-4d63-874f-b2a4ef052cbd	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CEFXEN SB 750 INJ	XENDER BIOPHARMA & RESEARCH LLP	30.85	95.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-23 20:50:18.144104+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
b8023f02-07d7-4242-a6a5-46e0c1faa14f	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CEFXEN-SB 1.5 INJ	XENDER BIOPHARMA & RESEARCH LLP	51.95	160.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-23 20:51:57.910261+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
c17bdef7-6972-497a-878e-a6adaf6ed038	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CITIXEN INJ	XENDER BIOPHARMA & RESEARCH LLP	87.99	271.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-23 20:53:56.23122+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
89554037-9c4f-4231-b608-4e207c0f5dd4	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CITIXEN P TAB	XENDER BIOPHARMA & RESEARCH LLP	249.35	768.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-23 20:55:22.104903+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
e953bb9f-efcd-45ad-85f1-23e6cccb9363	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CLIPEX 50 TAB	XENDER BIOPHARMA & RESEARCH LLP	18.83	58.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-23 21:01:14.98569+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
9a307898-6ff6-464e-9228-f9f003c16c81	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CONTRAVIL 250 TAB	XENDER BIOPHARMA & RESEARCH LLP	105.52	325.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-23 21:02:40.84353+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
de21f678-f448-4c32-88fc-548dfbc20bc8	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	D VALER 250 TAB	XENDER BIOPHARMA & RESEARCH LLP	25.97	80.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 15:56:37.686699+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
d644840b-9c59-4d8e-8b2f-d1acf6e3d62d	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	DAPPA 10 TAB	XENDER BIOPHARMA & RESEARCH LLP	35.71	110.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 15:59:25.593127+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
15d3d022-38bd-497a-89c6-c7977fd80267	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	DESEX 100 TAB	XENDER BIOPHARMA & RESEARCH LLP	64.94	200.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:00:26.626149+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
fd2422d8-0066-47f8-9956-05228a536036	9ead24c4-116b-4bab-bfb5-ef553c32adc7	Resilistin 1 MIU	AKUMENTIS	66.00	1687.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:09:29.374681+05:30	2026-04-21 22:20:36.959304+05:30	Life/2026-27/1	t
117413a3-afc7-4369-84af-dc1f9f4d8920	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ESZY 10 TAB	XENDER BIOPHARMA & RESEARCH LLP	27.92	86.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:07:00.506198+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
74ed6c7f-25ad-471d-b7d1-713229fdc075	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	EPIVIRA 500 TAB	XENDER BIOPHARMA & RESEARCH LLP	38.96	120.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:05:47.568876+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
f716caa9-2916-406c-aea1-80b154fafe70	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	DESEX 50 TAB	XENDER BIOPHARMA & RESEARCH LLP	35.71	110.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:01:36.493495+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
92df1fd7-3421-4642-baac-5c55bb498474	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	D VALER 500 TAB	XENDER BIOPHARMA & RESEARCH LLP	51.95	160.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 15:58:14.812754+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
81a89597-cd59-45ff-92a0-4c47dd1bf288	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	EPIVIRA 250 TAB	XENDER BIOPHARMA & RESEARCH LLP	19.48	60.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:02:57.659604+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
87d5551a-61b7-4f51-803c-3337cd68226b	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CONTRAVIL 500 TAB	XENDER BIOPHARMA & RESEARCH LLP	44.48	137.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 15:55:10.344193+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
31a0fb18-df07-41d4-a1a3-74c8c45801db	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CONTRAVIL 500 TAB	XENDER BIOPHARMA & RESEARCH LLP	187.01	576.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-23 21:03:53.393077+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
81469405-ba17-48ef-944b-2a3119214629	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ESZY 20 TAB	XENDER BIOPHARMA & RESEARCH LLP	43.18	133.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:19:22.271324+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
1092f2c9-e17c-45af-8537-a02ef5cbd05d	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ESZY 5 TAB	XENDER BIOPHARMA & RESEARCH LLP	15.91	49.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:21:03.334632+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
76b165da-7d9c-483d-b489-afc2f7be13db	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ESZY PLUS TAB	XENDER BIOPHARMA & RESEARCH LLP	30.36	93.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:26:42.495426+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
2c93e01d-8d8f-4da0-87c8-385d687c579c	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	FABULUS D3 NANO SHOT	XENDER BIOPHARMA & RESEARCH LLP	101.30	312.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:27:55.351473+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
c1e3fe76-e6c6-4c82-9ec2-0628ff3106af	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	GABAXEN 100 TAB	XENDER BIOPHARMA & RESEARCH LLP	24.35	75.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:29:39.382005+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
df46cc1d-aba0-4004-a2cd-95a7cf2ea6dc	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	GABAXEN 300 TAB	XENDER BIOPHARMA & RESEARCH LLP	58.44	180.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:30:48.049934+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
23def755-9127-4bd2-ae54-b60eee1007d1	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	GABAXEN NT 400 TAB	XENDER BIOPHARMA & RESEARCH LLP	70.45	217.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:45:50.929552+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
64928c09-39fd-462d-9a01-2b5931b2ee13	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	GLIMISYM M1 FORTE TAB	XENDER BIOPHARMA & RESEARCH LLP	24.35	75.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:53:01.790521+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
2151850d-73ef-454e-8164-81b96f552528	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	GLIMISYM M1 TAB	XENDER BIOPHARMA & RESEARCH LLP	21.10	65.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:55:09.657508+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
f7975d17-0d17-41ac-bcbd-282f81809ed3	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	GLIMISYM M2 FORTE TAB	XENDER BIOPHARMA & RESEARCH LLP	29.22	90.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:57:03.954263+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
53f4acce-7e6e-47d2-8386-3323cac143d8	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	GLIMISYM M2 TAB	XENDER BIOPHARMA & RESEARCH LLP	24.35	75.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:58:10.455536+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
2b7bc651-9067-45cd-90e0-d113914a9a1d	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	GLIMISYM PM1 TAB	XENDER BIOPHARMA & RESEARCH LLP	25.97	80.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 16:59:29.016059+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
dd30f0ae-bb16-4057-a978-44d30d7f455b	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	GLIMISYM PM2 TAB	XENDER BIOPHARMA & RESEARCH LLP	35.71	110.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 17:00:53.870882+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
37ccf811-41f3-4fcd-ad18-880dfc573fd5	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	IBADA 5 TAB	XENDER BIOPHARMA & RESEARCH LLP	61.69	90.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 17:04:18.860936+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
d7e7c74b-171d-47b5-a93d-603646799c20	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	IONEX GT TAB	XENDER BIOPHARMA & RESEARCH LLP	40.59	125.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 17:06:24.339696+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
3ac58580-020d-4ac3-aea7-c14375baa56c	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	IONEX XT TAB	XENDER BIOPHARMA & RESEARCH LLP	30.85	95.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 17:07:35.62246+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
c0bd1383-1438-4476-8e9c-ad443c3fce99	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	KLAVER 625 TAB	XENDER BIOPHARMA & RESEARCH LLP	67.71	208.54	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:24:14.011169+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
a9a6ccc8-aa0d-4a18-a75b-02c573f2627d	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	LEXFLO 500 TAB	XENDER BIOPHARMA & RESEARCH LLP	31.82	98.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:25:53.157747+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
5caa10de-f4b0-4568-a1a5-c1e570d016e2	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	LOPEC MD 1 TAB	XENDER BIOPHARMA & RESEARCH LLP	8.44	26.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:27:30.357352+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
4ef978aa-f8e7-4ab7-9974-3c1034710b08	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	LOPEC MD 2 TAB	XENDER BIOPHARMA & RESEARCH LLP	10.06	31.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:28:44.406774+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
5e473ddb-534d-481f-b515-4c568320847a	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	LOV M TAB	XENDER BIOPHARMA & RESEARCH LLP	34.09	105.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:29:57.649844+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
93906c96-892a-4f0f-be16-e09ea0267b63	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	METLO A TAB	XENDER BIOPHARMA & RESEARCH LLP	27.60	85.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:31:09.588587+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
6871b241-3c2f-4cdb-b398-d52eeb406965	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	METLO XL 25 TAB	XENDER BIOPHARMA & RESEARCH LLP	13.64	42.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:32:31.744853+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
a1001ced-4320-48fd-9d7b-bb44688e4668	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	METLO XL 50 TAB	XENDER BIOPHARMA & RESEARCH LLP	17.86	55.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:34:03.683126+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
2fc4eb5b-94d8-4d3a-b171-618857b1394a	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	NERVIER P TAB	XENDER BIOPHARMA & RESEARCH LLP	48.70	150.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:34:52.08036+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
24da8264-7032-4d0d-ae0e-660b3298e01a	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	NERVIER TAB	XENDER BIOPHARMA & RESEARCH LLP	51.95	160.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:36:05.698681+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
913b01bf-48b5-418a-a642-c0a93290de23	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	NEWPRA D TAB	XENDER BIOPHARMA & RESEARCH LLP	43.83	135.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:37:10.332589+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
80c7fe48-e201-4864-a120-5a8279135aae	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	NEWZAM 10 TAB	XENDER BIOPHARMA & RESEARCH LLP	30.85	95.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:39:23.632699+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
2a8df8b6-cef1-462f-ba2d-11dc6b9e8217	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	NEWZAM 5 TAB	XENDER BIOPHARMA & RESEARCH LLP	16.23	50.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:44:51.856008+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
bb82f46e-7157-4a2b-b70c-f1a9907361e9	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	OLAX MD 5 TAB	XENDER BIOPHARMA & RESEARCH LLP	13.80	42.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:47:52.391516+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
0c35df77-1b06-45df-bcf4-7ef547f40c81	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	OMPOD CAP	XENDER BIOPHARMA & RESEARCH LLP	14.94	46.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:50:40.068877+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
449f3a9f-4b56-4459-8907-469e3830a22e	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	PARRA 650 TAB	XENDER BIOPHARMA & RESEARCH LLP	6.47	19.93	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:52:41.444832+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
b52fcd77-8e11-4c19-a05d-909552abbc36	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	PARRA AP TAB	XENDER BIOPHARMA & RESEARCH LLP	21.10	65.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:54:22.454786+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
3c66f588-224e-42a0-889f-be759e1096c8	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	PARRA IV 100ML	XENDER BIOPHARMA & RESEARCH LLP	176.95	545.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:56:24.806508+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
b7712746-8763-480e-8f05-bedd6dddc629	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	PARRA SP TAB	XENDER BIOPHARMA & RESEARCH LLP	34.09	105.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:58:13.64892+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
8c8d6e1d-8485-43cb-8988-db774db83ed8	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	PARRA T SEMI TAB	XENDER BIOPHARMA & RESEARCH LLP	21.10	65.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:59:08.572209+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
e76709b9-ebfd-43a0-8efa-871b8efe35f5	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	PARRA T TAB	XENDER BIOPHARMA & RESEARCH LLP	28.90	89.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:00:22.136909+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
a3729a46-2797-4d5d-ba85-61b9283fdca8	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	PEXEN 25 TAB	XENDER BIOPHARMA & RESEARCH LLP	63.96	197.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:01:48.708498+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
4cc121f0-018f-4e9c-9035-d785c5c32888	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	PTOCID 40 INJ	XENDER BIOPHARMA & RESEARCH LLP	18.35	56.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:05:05.267387+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
046d659f-7fad-43d3-874d-1b437c1d8183	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	PTOCID 40 TAB	XENDER BIOPHARMA & RESEARCH LLP	21.10	65.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:41:26.644129+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
dbb8f6c8-7fa5-435a-a247-a4e1dab4b6b4	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	PTOCID D TAB	XENDER BIOPHARMA & RESEARCH LLP	29.22	90.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:42:39.188008+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
7d24481b-ecce-4732-b2eb-bf6e98b3b4e3	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	QUITEX 100 TAB	XENDER BIOPHARMA & RESEARCH LLP	35.71	110.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:43:47.718651+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
c4d9a6f3-5c2f-4d05-bea0-5fe337cfbee6	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	QUITEX 25 TAB	XENDER BIOPHARMA & RESEARCH LLP	17.21	53.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:45:02.404093+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
618b0547-2765-4d91-b584-a5589fa8174a	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	QUITEX 50 TAB	XENDER BIOPHARMA & RESEARCH LLP	24.35	75.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:46:08.324544+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
212fa8fb-2332-4b1e-87a9-e115ed641d7e	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	RAR 20 TAB	XENDER BIOPHARMA & RESEARCH LLP	19.48	60.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:47:15.006737+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
118f0361-faf4-47b2-9edc-2dacd237fb03	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	RAR DSR CAP	XENDER BIOPHARMA & RESEARCH LLP	35.71	110.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:48:11.247662+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
c39fe260-cbb3-48da-8526-ba9400fae3f2	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	RELAXEN 0.25 TAB	XENDER BIOPHARMA & RESEARCH LLP	7.30	22.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:49:22.282926+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
518598a2-0661-439c-a06c-f74b274948bb	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	RELAXEN 0.50 MD TAB	XENDER BIOPHARMA & RESEARCH LLP	12.50	38.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:50:29.990081+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
e6b33798-23ed-400a-9594-7bb29d718ae0	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	RELAXEN 1 TAB	XENDER BIOPHARMA & RESEARCH LLP	17.35	53.42	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:51:41.578404+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
c35a4682-3530-4b5d-9c8d-eaef48c23f9a	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ROZUREX ASP 75 CAP	XENDER BIOPHARMA & RESEARCH LLP	28.57	88.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:52:45.954727+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
a9263ed1-92b0-4672-a8bf-e1488d815c99	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ROZUREX GOLD 10 CAP	XENDER BIOPHARMA & RESEARCH LLP	47.08	145.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:55:25.874497+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
bd0b4dbc-c9be-400a-adbd-d4463bbf80d0	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ROZUREX GOLD 20 CAP	XENDER BIOPHARMA & RESEARCH LLP	53.57	165.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:56:28.205791+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
d1414866-c820-4950-bfe9-622f0dae8664	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	SALTA 100 TAB	XENDER BIOPHARMA & RESEARCH LLP	32.47	100.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:57:25.747918+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
1deb3edd-25ab-47b4-9db8-336c781d8124	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	SKIZOMAX 50 TAB	XENDER BIOPHARMA & RESEARCH LLP	30.85	95.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:21:07.126909+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
a6708fda-2d3c-4833-92d5-cfa5995eb4bb	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	SALTA 50 TAB	XENDER BIOPHARMA & RESEARCH LLP	21.10	65.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:58:24.14188+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
dce6f508-7a46-44cf-b192-05652d8feef5	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	SEIZPURE 150 TAB	XENDER BIOPHARMA & RESEARCH LLP	29.22	90.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:13:09.203908+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
444c7ad1-1714-436d-9d48-9ca5ab234164	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	SEIZPURE 450 TAB	XENDER BIOPHARMA & RESEARCH LLP	76.30	235.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:17:09.220435+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
f64e0130-f77e-463e-8405-1862b787735f	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	SEIZPURE 300 TAB	XENDER BIOPHARMA & RESEARCH LLP	47.08	145.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:15:56.667954+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
745021e6-6a80-4a28-9f9f-178595e4ad12	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	SEIZPURE 600 TAB	XENDER BIOPHARMA & RESEARCH LLP	87.66	270.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:19:54.578763+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
cbf07bbc-756c-4349-afbc-c257a26d30ac	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	SKIZOMAX 100 TAB	XENDER BIOPHARMA & RESEARCH LLP	50.32	155.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:22:08.333806+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
d9cfb363-06ad-4aec-bbcd-1d6f36b93a6e	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	AMISULPRIDE 200 MG	XENDER BIOPHARMA & RESEARCH LLP	103.90	320.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:24:04.114021+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
ca71c92c-7f39-41b5-88bf-6fdf9043e902	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	TELMER 40 TAB	XENDER BIOPHARMA & RESEARCH LLP	23.05	71.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:26:37.264116+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
c9b3b571-5139-4aab-a855-04efec90514e	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	TELMER 80 AM TAB	XENDER BIOPHARMA & RESEARCH LLP	42.21	130.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:27:43.109208+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
0fd41aed-dbe5-4e2b-a2ee-f267ba3cd4a5	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	TELMER AM TAB	XENDER BIOPHARMA & RESEARCH LLP	27.60	85.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:28:35.35589+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
8f471c7a-b0a5-44ad-b134-536c075dbc4f	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	TELMER AMH TAB	XENDER BIOPHARMA & RESEARCH LLP	29.22	90.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:29:17.244029+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
3af0d538-2214-447d-984d-ee9637e70d5e	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	TELMER CH TAB	XENDER BIOPHARMA & RESEARCH LLP	28.57	88.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:30:11.676027+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
3a981290-f441-4d89-baf5-e688918eaad4	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	TELMER H TAB	XENDER BIOPHARMA & RESEARCH LLP	22.73	70.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:30:53.682125+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
d9102766-3674-4104-a259-8a253f772211	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	TEPZO 1.125 INJ	XENDER BIOPHARMA & RESEARCH LLP	34.09	105.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:31:45.355523+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
ec62e518-145f-417d-b2b1-c09f31387a63	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	TIPIRA 25 TAB	XENDER BIOPHARMA & RESEARCH LLP	16.88	52.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:32:43.010426+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
9e6291b3-8253-4a4b-9b95-c6e187a428c8	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	TIPIRA 50 TAB	XENDER BIOPHARMA & RESEARCH LLP	25.00	77.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:33:18.291462+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
1ce582d4-0c47-44bc-aed7-75a9d6fa79ba	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	TRIGIL 100 TAB	XENDER BIOPHARMA & RESEARCH LLP	34.09	105.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:34:01.291917+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
f3aba537-3476-4ef2-9864-9a738a93a146	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	TRIGIL 25 TAB	XENDER BIOPHARMA & RESEARCH LLP	15.59	48.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:34:50.243516+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
d8382e9f-a856-4978-9388-27b076010691	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	TRIGIL 50 TAB	XENDER BIOPHARMA & RESEARCH LLP	23.38	72.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:35:46.60446+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
6b47c296-7300-44d1-a370-d73d301a9eed	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	TRIXEN TAB	XENDER BIOPHARMA & RESEARCH LLP	5.03	15.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:36:38.819936+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
7d759a55-b140-4625-bb1e-30a5275740a1	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	VUFEX 37.5 TAB	XENDER BIOPHARMA & RESEARCH LLP	20.13	62.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:37:32.196049+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
e3e40eec-fbcf-4e63-befd-190188d47e02	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	VUFEX 75 TAB	XENDER BIOPHARMA & RESEARCH LLP	32.47	100.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:38:12.763334+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
be5b0990-0f5a-4081-bc7a-c0e51742fe4d	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	XERMINA SUSP	XENDER BIOPHARMA & RESEARCH LLP	17.86	55.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:52:07.7695+05:30	2026-04-21 22:17:45.527247+05:30	RAVI/2025-26/1	t
2749c872-645b-4991-bc96-50eaeb3d0e27	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	BENFOZ CD3 TAB	XENDER BIOPHARMA & RESEARCH LLP	85.09	273.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:27:58.715445+05:30	2026-04-21 22:27:58.715445+05:30	RAVI/2026/1	t
69cc96df-6832-401b-9e5b-c061d4a0b887	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CEFXEN 1 GM	XENDER BIOPHARMA & RESEARCH LLP	20.42	65.50	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:34:41.673375+05:30	2026-04-21 22:34:41.673375+05:30	RAVI/2026/1	t
89198d18-b69b-47c3-a3b9-d57e9b356ccf	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	CLIPEX 50 TAB	XENDER BIOPHARMA & RESEARCH LLP	16.95	54.38	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:44:10.70647+05:30	2026-04-21 22:44:10.70647+05:30	RAVI/2026/1	t
f2df017b-8c77-4e46-9569-13a15496b951	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ESZY 20 TAB	XENDER BIOPHARMA & RESEARCH LLP	38.86	124.69	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:54:00.813548+05:30	2026-04-21 22:54:00.813548+05:30	RAVI/2026/1	t
7174bc25-2983-45f0-86fc-20d0226309e9	5062fc14-674b-4a44-a5dd-20bcb1b6b3d4	ESZY 5 TAB	XENDER BIOPHARMA & RESEARCH LLP	14.34	46.00	complete	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:54:41.549061+05:30	2026-04-21 22:54:41.549061+05:30	RAVI/2026/1	t
\.


--
-- TOC entry 5076 (class 0 OID 24789)
-- Dependencies: 224
-- Data for Name: salts; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.salts (id, name, category, created_by, created_at, updated_at) FROM stdin;
3907b2e9-a7b7-4aab-9cf5-2e2c5a076a53	CHLORDIAZEPOXIDE 10 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 22:58:45.517558+05:30	2026-03-22 22:58:45.517558+05:30
f4c5fdca-9d62-487e-b4ae-63d5311a5185	AMLODIPINE 5 MG + ATENOLOL 50 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 22:59:04.987644+05:30	2026-03-22 22:59:04.987644+05:30
57bbb5e1-e2bf-4fe6-8a84-c999c91226c3	AMITRIPTYLINE HCL 10 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 22:59:32.207218+05:30	2026-03-22 22:59:32.207218+05:30
b1b55771-5b9b-4b08-afaf-7c344b8b68e0	AMITRIPTYLINE HCL 12.5 MG + CHLORDIAZEPOXIDE 5 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:00:13.765099+05:30	2026-03-22 23:00:13.765099+05:30
f0c69a85-e4a5-43a2-a632-716b5194a1ff	FLUPENTIXOL 0.5 MG + MELITRACEN 10 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:00:28.847868+05:30	2026-03-22 23:00:28.847868+05:30
7ecfba30-0b07-48f0-af99-6474ff11e9e2	ATORVASTATIN CALCIUM 10 MG + ASPIRIN 150 MG	CAPSULE	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:01:05.511907+05:30	2026-03-22 23:01:05.511907+05:30
bdd79536-953c-4ce8-8e1c-2c7acadb983a	ATORVASTATIN CALCIUM 10 MG + CLOPIDOGREL 75 MG TAB + ASPIRIN 75 MG	CAPSULE	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:01:29.032781+05:30	2026-03-22 23:01:29.032781+05:30
f83f8829-b621-414b-9c4e-72d521bac4d9	BENFOTIAMINE 150 MG + CALCIUM CITRATE MALATE 500 MG + ALA 200 MG + INOSITOL 100 MG + PYRIDOXINE HCL 3MG + VIṬAMIN B12 1500 MCG + FOLIC ACID 1.5 MG + CHROMIUM PICOLINATE 200 MCG + VITAMIN D3 1000 I.U.	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:01:55.784953+05:30	2026-03-22 23:01:55.784953+05:30
aa48de7b-9d36-4d8b-a5b5-3e786917846c	PROPRANOLOL 40 MG (SR)	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:02:43.293932+05:30	2026-03-22 23:02:43.293932+05:30
42cc48d5-c5f9-4d3a-a5d8-30aaf803f3a6	CALCIUM ASPARTATE 500 MG + CALCIUM OROTATE 500 MG + CALCITRIOL 0.25 MCG + ZINC SULPHATE 7.5 MG + MAGNESIUM 50 MG + HYDROXYCOBALAMIN 100 MG + FOLIC ACID 1.5 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:03:14.998305+05:30	2026-03-22 23:03:14.998305+05:30
74aca992-bf17-4192-ba84-a00dcf0e6506	CEFOPERAZONE 1 GM + SULBACTAM 500 MG	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:03:54.597356+05:30	2026-03-22 23:03:54.597356+05:30
d17edea4-412a-469f-95b6-ec188c37715d	CEFOPERAZONE 2 GM + SULBACTAM 1000 MG	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:04:33.09247+05:30	2026-03-22 23:04:33.09247+05:30
7885d07b-a1e8-49a0-b1e6-01649e0a209e	CEFTRIAXONE 1 GM	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:05:04.461525+05:30	2026-03-22 23:05:04.461525+05:30
6d18a716-45ef-4b48-940c-dcb01acdb8dd	CEFTRIAXONE 2 GM	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:05:24.707591+05:30	2026-03-22 23:05:24.707591+05:30
a3e0916b-909a-4578-a2c8-d90bedc13b61	CEFTRIAXONE 500 MG + SULBACTAM 250 MG	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:06:00.131068+05:30	2026-03-22 23:06:00.131068+05:30
fcdbebed-3f40-4933-b2cd-b25be968a525	CEFTRIAXONE 1 GM + SULBACTAM 500 MG	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:06:26.228986+05:30	2026-03-22 23:06:26.228986+05:30
1f619148-471d-4aef-b75a-8033828690ce	CITICOLINE 4 ML INJ. (250 MG/ML)	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:07:44.363348+05:30	2026-03-22 23:07:44.363348+05:30
26b8b97f-0c1d-4b9d-98c0-72609ab79d9b	CITICOLINE 500 MG + PIRACETAM 800 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:08:48.285905+05:30	2026-03-22 23:08:48.285905+05:30
019e1c33-ef17-4042-a946-c38e960f6381	CLOZAPINE 50 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:09:38.447447+05:30	2026-03-22 23:09:38.447447+05:30
51643c93-fcc5-409b-b3d3-1cb4f8960886	CEFUROXIME AXETIL 250 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:09:59.703202+05:30	2026-03-22 23:09:59.703202+05:30
d13677c7-84e5-49a1-967d-2ea37996c10e	CEFUROXIME AXETIL 500 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:10:50.700601+05:30	2026-03-22 23:10:50.700601+05:30
15845f51-55a3-41da-b66c-13f9e62f5ec7	DEFLAZACORT 6 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:11:25.635922+05:30	2026-03-22 23:11:25.635922+05:30
694299f8-d725-4685-b883-6cd7d4f605b7	DIVALPROEX (ER) 250 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:11:52.985104+05:30	2026-03-22 23:11:52.985104+05:30
fe6a4cc9-e1b6-437d-8c7b-cee46cc23f2f	DIVALPROEX (ER) 500 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:12:22.534638+05:30	2026-03-22 23:12:22.534638+05:30
0de9cf69-0cff-4eeb-b197-29f58f0e0689	DAPAGLIFLOZIN 10 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:12:49.651881+05:30	2026-03-22 23:12:49.651881+05:30
53098bf0-8f49-4456-b377-3918ce7dca43	DESVENLAFAXINE ER 100 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:13:17.261866+05:30	2026-03-22 23:13:17.261866+05:30
0060b513-2b75-43b6-8632-632afc3f04ee	DESVENLAFAXINE ER 50 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:13:45.005475+05:30	2026-03-22 23:13:45.005475+05:30
720272d1-bced-416f-800d-3d79cb510e98	LEVETIRACETAM 250 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:14:02.490973+05:30	2026-03-22 23:14:02.490973+05:30
0f0d6def-bb45-4a9c-9e38-939d1479e3f4	LEVETIRACETAM 500 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:14:18.518747+05:30	2026-03-22 23:14:18.518747+05:30
d1da2418-1cf8-49be-82f1-62b718cbec45	ESCITALOPRAM 10 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:14:40.569358+05:30	2026-03-22 23:14:40.569358+05:30
b0d960ae-a729-4364-ba26-51dddc9debd0	ESCITALOPRAM 20 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:14:55.810517+05:30	2026-03-22 23:14:55.810517+05:30
4cc23417-7c39-4b84-b451-b0b406f84744	ESCITALOPRAM 5 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:15:10.491944+05:30	2026-03-22 23:15:10.491944+05:30
0ddbd6f6-3fef-4a0c-816c-9c27a87557ed	ESCITALOPRAM 10 MG + CLONAZEPAM 0.25 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:15:42.16307+05:30	2026-03-22 23:15:42.16307+05:30
107b46fe-0736-4adb-8b4b-1d2bfad3925a	ESCITALOPRAM 5 MG + CLONAZEPAM 0.50 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:16:02.771562+05:30	2026-03-22 23:16:02.771562+05:30
a0877dfd-f0dd-4d58-a4a7-57731d348ca9	ESCITALOPRAM 5 MG + CLONAZEPAM 0.25 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:16:32.304015+05:30	2026-03-22 23:16:32.304015+05:30
7ace231c-af39-445f-9a32-c3310ad7d099	ESCITALOPRAM 10 MG + CLONAZEPAM 0.50 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:16:50.872949+05:30	2026-03-22 23:16:50.872949+05:30
e6bd0660-e4a7-4da7-bf2d-1c55226eac96	VITAMIN D3 60000 I.U. ORAL LIQ.	SYRUP	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:18:37.654578+05:30	2026-03-22 23:18:37.654578+05:30
275a0c41-653e-40a9-8bab-6c62acc7252a	GABAPENTINE 100 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:19:00.360488+05:30	2026-03-22 23:19:00.360488+05:30
994f6eab-1e6e-422f-99c7-fe787b3d5bc9	GABAPENTINE 300 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:19:17.07798+05:30	2026-03-22 23:19:17.07798+05:30
1862f099-e5cd-465a-b378-7b20fbfd36c7	GABAPENTINE 400 MG + NORTRIPTYLINE 10 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:20:01.709363+05:30	2026-03-22 23:20:01.709363+05:30
e6229944-52ed-4ee2-95e0-a5edc00e6a6c	GLIMEPIRIDE 1 MG + METFORMIN SR 1000 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:20:20.099627+05:30	2026-03-22 23:20:20.099627+05:30
c86974f3-ba7e-4e6c-a911-bd8d835c0db5	GLIMEPIRIDE 1 MG + METFORMIN SR 500 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:20:37.509386+05:30	2026-03-22 23:20:37.509386+05:30
6f939770-a758-4d0e-923b-7282a2563073	GLIMEPIRIDE 2 MG + METFORMIN SR 1000 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:20:49.373351+05:30	2026-03-22 23:20:49.373351+05:30
36954148-706b-44e7-b7b0-12581c168759	GLIMEPIRIDE 2 MG + METFORMIN SR 500 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:21:08.132386+05:30	2026-03-22 23:21:08.132386+05:30
b97d6f5a-d972-4846-bb95-b95cd83bf4e3	GLIMEPIRIDE 1 MG + METFORMIN SR 500 MG + PIOGLITAZONE 15 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:21:22.324394+05:30	2026-03-22 23:21:22.324394+05:30
13558e1a-631d-4e7d-9042-aff55ef9b8c6	GLIMEPIRIDE 2 MG + METFORMIN SR 500 MG + PIOGLITAZONE 15 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:21:51.485267+05:30	2026-03-22 23:21:51.485267+05:30
08bd795a-508c-4dc9-9302-b5089997a2aa	IVABRADIN 5 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:22:47.750488+05:30	2026-03-22 23:22:47.750488+05:30
29e2a2ee-1ce5-48f7-b7c7-fd196e8079bd	FERROUS BIS GLYCINATE 60 MG + FOLIC ACID 1 MG + ZINC 15 MG + METHYLCOBALAMIN 500 MCG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:23:43.505122+05:30	2026-03-22 23:23:43.505122+05:30
e21316d0-17d3-482a-bc92-a4b2f2bebf8e	FERROUS ASCORBATE 100 MG + FOLIC ACID 1.5 MG + ZINC 22.5 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:24:04.596546+05:30	2026-03-22 23:24:04.596546+05:30
cc100e65-b915-4d8e-a372-4419b491d8d9	AMOXY 500 MG + CLAV 125 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:24:46.468928+05:30	2026-03-22 23:24:46.468928+05:30
9fc7dbfa-e5fc-48e0-a681-08b65e88c835	LEVOFLOXACIN 500 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:25:40.806965+05:30	2026-03-22 23:25:40.806965+05:30
935c23b8-6eea-4656-b585-dfe152c3c34f	LORAZEPAM 1 MG MOUTH DISSOLVING	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:26:07.423148+05:30	2026-03-22 23:26:07.423148+05:30
2cabed7a-c41e-440f-901b-aa443328007a	LORAZEPAM 2 MG MOUTH DISSOLVING	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:26:34.478997+05:30	2026-03-22 23:26:34.478997+05:30
b3478f55-5fb4-4503-bb67-44af8fd0e68f	LEVOCETIRIZINE 5 MG + MONTELUKAST 10 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:26:53.97327+05:30	2026-03-22 23:26:53.97327+05:30
4835b318-0cf1-461e-bce7-92df82f12aee	AMLODIPINE 5 MG + METOPROLOL SUCCINATE 50 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:27:23.903866+05:30	2026-03-22 23:27:23.903866+05:30
067f3ada-64c6-45b4-83b8-69ba79a8f0bd	METOPROLOL SUCCINATE 25 MG (ER) (SCORE TABLET)	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:27:55.867436+05:30	2026-03-22 23:27:55.867436+05:30
81f8a0fa-fd44-4327-b443-12d4ad59a5e8	METOPROLOL SUCCINATE 50 MG (ER) (SCORE TABLET)	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:28:12.667005+05:30	2026-03-22 23:28:12.667005+05:30
3c4516a1-791c-43f8-8e96-4d0134160294	PREGABELIN 75 MG + METHYCOBALAMINE 1500 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:28:44.786866+05:30	2026-03-22 23:28:44.786866+05:30
e5e3ded6-43af-4e13-aba1-c69a003a5c7e	METHYCOBALAMINE 1500MCG + ALA 100MG + FOLIC ACID 1.5MG + VIT. D3 1000 IU + PYRIDOXINE 3MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:29:08.502746+05:30	2026-03-22 23:29:08.502746+05:30
78e2e179-8096-4620-9abf-7b2adcca237c	NAPROXEN 500 MG + DOMPERIDONE 10 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-22 23:29:39.403026+05:30	2026-03-22 23:29:39.403026+05:30
0fedf866-e1fa-48aa-8d16-ca7402bebab9	CLOBAZAM 5 MG (MOUTH DISSOLVING)	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:43:13.277357+05:30	2026-04-01 20:43:13.277357+05:30
14709bee-a26f-4f0e-ac06-f89d4adb24e2	CLOBAZAM 10 MG  (MOUTH DISSOLVING)	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-03-23 15:44:39.028785+05:30	2026-04-01 20:38:17.49405+05:30
cbd0ee5b-1901-4585-95a9-dbb1cd9e6e1a	OLANZAPINE 5 MG MOUTH DISSOLVING	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:45:55.24816+05:30	2026-04-01 20:46:33.257216+05:30
dcd386a4-25f5-4d0d-a7b8-0fed40ba4886	OMEPRAZOLE 20 MG + DOMPERIDONE 10 MG	CAPSULE	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:49:36.161861+05:30	2026-04-01 20:49:36.161861+05:30
f5644adb-7c84-49ed-9e4e-cd4ea648c2b2	PARACETAMOL 650 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:51:53.203469+05:30	2026-04-01 20:51:53.203469+05:30
bb0510bb-f199-403f-8ea7-4f31ca162f6e	PARACETAMOL 325 MG + ACECLOFENAC 100 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:53:48.649872+05:30	2026-04-01 20:53:48.649872+05:30
153f3135-9168-46c9-af89-d5b958ab9c7c	PARACETAMOL INFUSSION 1GM	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:55:16.861259+05:30	2026-04-01 20:55:16.861259+05:30
5e0f4065-fd0d-422f-9051-2fbf1b574578	PARACETAMOL 325 MG + ACECLOFENAC 100 MG+ SERRATIOPEPTIDASE 15 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:57:42.338818+05:30	2026-04-01 20:57:42.338818+05:30
33c2dfdf-92bb-4d48-9950-d17a4f75982e	TRAMADOL 18.75 MG + ACETAMINOPHEN 162.5 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:58:47.49398+05:30	2026-04-01 20:58:47.49398+05:30
74307ff3-069f-4b7b-a71a-fc334db88d67	TRAMADOL 37.5 MG TAB. + ACETAMINOPHEN 325 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 20:59:38.953517+05:30	2026-04-01 20:59:38.953517+05:30
a6e6247c-6d73-4bb8-a817-a27344c14de4	PAROXETINE 25 MG (PR)	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:01:19.54697+05:30	2026-04-01 21:01:19.54697+05:30
cbe63edf-4712-42e5-a55b-edd6a144dfd4	PANTOPRAZOLE 40 MG TAB	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:08:45.382738+05:30	2026-04-01 21:08:45.382738+05:30
48b914d9-cb2a-412e-bbc3-628138c8487c	PANTOPRAZOLE 40 MG INJ	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:04:19.703446+05:30	2026-04-01 21:09:14.116815+05:30
89ec169d-a046-4b0f-819e-b68477924cb5	PANTOPRAZOLE 40 MG + DOMPERIDONE 10 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:42:01.112566+05:30	2026-04-01 21:42:01.112566+05:30
53439714-4f99-4b54-a28e-c9101114e7c1	QUETIAPINE 100 MG (SR)	SYRUP	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:43:19.198115+05:30	2026-04-01 21:43:19.198115+05:30
ef8ab338-9468-4fcc-abcf-4f7f9354f197	QUETIAPINE 25 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:44:09.989933+05:30	2026-04-01 21:44:09.989933+05:30
7870e306-af42-4e28-b498-3cc55c5499b0	QUETIAPINE 50 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:45:36.256607+05:30	2026-04-01 21:45:36.256607+05:30
a3abe9f0-fbc9-4b86-ba04-b75ea96b56f4	RABEPRAZOLE 20 MG + DOMPERIDONE 30 MG	CAPSULE	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:47:48.550604+05:30	2026-04-01 21:47:48.550604+05:30
b465a10f-5e20-4315-b1f8-7c7792bc564d	CLONAZEPAM 0.25 MG (MOUTH DISSOLVING)	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:48:39.45447+05:30	2026-04-01 21:48:39.45447+05:30
6e8bb12a-ca67-4f80-a5de-9c4353052922	CLONAZEPAM 0.50 MG (MOUTH DISSOLVING)	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:49:56.235655+05:30	2026-04-01 21:49:56.235655+05:30
1b702a9b-4e0b-40cd-934f-265bd383ba0f	CLONAZEPAM 1 MG (MOUTH DISSOLVING)	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:50:54.116794+05:30	2026-04-01 21:50:54.116794+05:30
f25d12c6-014c-4797-9f29-3ba2aab357cb	ROSUVASTATIN 10 MG + ASPIRIN 75 MG	CAPSULE	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:52:03.315592+05:30	2026-04-01 21:52:03.315592+05:30
e1532283-6c7e-4686-920d-24ea283121d3	ROSUVASTATIN 10 MG + ASPIRIN 75 MG + CLOPIDOGREL 75 MG	CAPSULE	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:53:12.471355+05:30	2026-04-01 21:54:26.726299+05:30
059f36c5-9cb7-449b-84a6-dfeb75730c5f	ROSUVASTATIN 20 MG + ASPIRIN 75 MG + CLOPIDOGREL 75 MG	CAPSULE	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:55:59.994805+05:30	2026-04-01 21:55:59.994805+05:30
5223ec1c-96fc-4bb5-9587-37629d6094a6	SERTRALINE 100 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:57:02.18522+05:30	2026-04-01 21:57:02.18522+05:30
d755c4f3-06d9-47be-9a84-cf67f827e326	OXCARBAZAPINE 150 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:57:59.940917+05:30	2026-04-01 21:57:59.940917+05:30
8f8ac746-0ff7-44b1-ad56-9a4b264ed9bf	SERTRALINE 50 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:02:44.361184+05:30	2026-04-01 22:02:44.361184+05:30
86e80e40-425b-4d74-a32f-1bad0eb1312a	OXCARBAZAPINE 300 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:15:19.892647+05:30	2026-04-01 22:15:19.892647+05:30
72c60a95-1ab0-472e-9d15-9def052961f9	OXCARBAZAPINE 450 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:16:27.4457+05:30	2026-04-01 22:16:27.4457+05:30
10789c6c-6a83-46fb-b1e2-86eaa3cad1ab	OXCARBAZAPINE 600 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:19:12.204539+05:30	2026-04-01 22:19:12.204539+05:30
ebb8f075-6490-4222-bb28-635090469cd0	AMISULPRIDE 50 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:20:31.528502+05:30	2026-04-01 22:20:31.528502+05:30
c58c01ff-b50a-4d80-a43c-4a9e35360668	AMISULPRIDE 100 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:21:42.948609+05:30	2026-04-01 22:21:42.948609+05:30
10241076-fda1-46b0-a044-4570fa83b4d5	AMISULPRIDE 200 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:23:01.411782+05:30	2026-04-01 22:23:01.411782+05:30
05bcffbf-bf2f-4061-bfb5-b4335c210c81	TELMISARTAN 40MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:26:12.84775+05:30	2026-04-01 22:26:12.84775+05:30
6bf0f6d8-4cda-4b92-b8e2-c02c41db3096	TELMISARTAN 80 MG + AMLODIPINE 5 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:26:58.936652+05:30	2026-04-01 22:26:58.936652+05:30
5fd528e9-394a-4233-86b4-5daa6a6f221b	TELMISARTAN 40 MG + AMLODIPINE 5 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:28:09.768732+05:30	2026-04-01 22:28:09.768732+05:30
8f484243-dcbe-48c4-b9ac-622b3c6d8ffe	TELMISARTAN 40 MG + AMLODIPINE 5 MG  + HYDROCHLOROTHIAZIDE 12.5 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:28:57.012368+05:30	2026-04-01 22:28:57.012368+05:30
8c6250ac-5d70-4001-af77-24c01593aa6e	TELMISARTAN 40MG + CHLORTHALIDONE 12.5MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:29:44.363092+05:30	2026-04-01 22:29:44.363092+05:30
71242eea-01e9-41a7-b69c-4c8cb7efc878	TELMISARTAN 40 MG + HYDROCHLOROTHIAZIDE 12.5 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:30:36.136803+05:30	2026-04-01 22:30:36.136803+05:30
ca6e261a-004e-4ed6-b663-346b245604df	PIPERACILLIN 1 GM + TAZOBACTAM  0.125 GM	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:31:21.590253+05:30	2026-04-01 22:31:21.590253+05:30
b6da1520-9f4e-4095-8c1b-44b67298ffa6	TOPIRAMATE 25 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:32:16.787493+05:30	2026-04-01 22:32:16.787493+05:30
a4b90a4d-82a8-4f4d-94bf-cf9127d9771a	TOPIRAMATE 50 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:33:00.650314+05:30	2026-04-01 22:33:00.650314+05:30
28804639-d346-40b6-803b-5f6790fa94fb	LAMOTRIGIN 100 MG (DT)	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:33:41.176676+05:30	2026-04-01 22:33:41.176676+05:30
636a99c2-c22b-434c-9cbf-bba29ae53618	LAMOTRIGIN  25 MG (DT)	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:34:26.178789+05:30	2026-04-01 22:34:26.178789+05:30
8c427525-53b0-4ce3-9d4b-668da8b024f2	LAMOTRIGIN 50 MG (DT)	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:35:18.957363+05:30	2026-04-01 22:35:18.957363+05:30
5f79041f-0d51-43a8-a165-715878a97de1	TRIHEXYPHENIDYL HCL 2 MG	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:36:14.89028+05:30	2026-04-01 22:36:14.89028+05:30
261d7401-fc38-4b75-bcd8-6021020faa53	VENLAFAXINE 37.5 MG (PR)	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:37:03.565077+05:30	2026-04-01 22:37:03.565077+05:30
73548fb3-0833-4ecc-9540-464b807db1d6	VENLAFAXINE 75 MG (PR)	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:37:54.814628+05:30	2026-04-01 22:37:54.814628+05:30
a2ca426a-1759-4919-bcfd-1a864e13cabd	BACILLUS CLAUSII SPORES SUSPENSION	SUSPENSION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 22:51:40.314163+05:30	2026-04-01 22:51:40.314163+05:30
13ab4d8c-4647-4372-b487-3bf12b4e972c	Ceftazidime 2 g + Avibactam 500 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 11:51:18.341338+05:30	2026-04-14 11:51:18.341338+05:30
81ee054b-50f2-4d4c-8390-67c2298f42f7	Levofloxacin IV	IV FLUID	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 11:53:07.902367+05:30	2026-04-14 11:53:07.902367+05:30
795aef14-aa23-4b58-bcb4-c737c2057185	Linezolid	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 11:54:21.679604+05:30	2026-04-14 11:54:21.679604+05:30
80826722-8e86-4825-9ef2-baf80c94d3ba	Minocycline 100 mg	CAPSULE	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 11:55:25.441364+05:30	2026-04-14 11:55:25.441364+05:30
c636e5e9-7bd5-4a60-ba63-a9c5bba9e191	Noradrenaline	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 11:58:21.658418+05:30	2026-04-14 11:58:21.658418+05:30
1f839a63-8b28-401d-af82-0b9013dc566a	RABEPRAZOLE 20 MG (INJECTION)	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 12:01:13.69957+05:30	2026-04-14 12:09:23.685643+05:30
ea877287-ed0b-4857-be95-d9f0ab80464f	RABEPRAZOLE 20 MG (TABLET)	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-01 21:46:30.25958+05:30	2026-04-14 17:56:10.533855+05:30
4763cc5a-705f-4321-bc52-95bf63ff3888	Methyl Prednisolone 1000 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:19:50.2914+05:30	2026-04-14 18:19:50.2914+05:30
aab2061b-2817-4353-a79e-0abbc4d15596	Methyl Prednisolone 125 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:21:29.208473+05:30	2026-04-14 18:21:29.208473+05:30
6112f621-696f-42dd-bbd2-0bcea0d859b0	Methyl Prednisolone 40 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:27:11.112998+05:30	2026-04-14 18:27:11.112998+05:30
7eac3a02-8df6-4717-bb1b-9ddfc4405049	Methyl Prednisolone 500 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:44:35.298272+05:30	2026-04-14 18:44:35.298272+05:30
7723fa38-834b-4646-927d-c542c7735a0e	Tranexamic Acid 500 MG	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:45:51.228044+05:30	2026-04-14 18:45:51.228044+05:30
332bbd01-bf7b-4914-8fa4-01d2bb9e9ad4	Amikacin Sulphate 500 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:47:13.453629+05:30	2026-04-14 18:47:13.453629+05:30
0a08e1d3-fec4-4349-86e7-11ecf3dc611b	Acetylcysteine 1000 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:51:18.128319+05:30	2026-04-14 18:51:18.128319+05:30
28aa1df9-3d6d-4b65-8184-8973ca3c09d1	Acetylcysteine 400 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:52:47.591285+05:30	2026-04-14 18:52:47.591285+05:30
ba94a04f-016d-4968-8b16-36c1f0badad0	Aztreonam Inj 1g	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:54:48.952694+05:30	2026-04-14 18:54:48.952694+05:30
a93ae508-8e58-4b31-8f09-ef11ce6bfa9f	Aztreonam Inj 2g	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 18:56:01.802392+05:30	2026-04-14 18:56:01.802392+05:30
ba3c8ff2-ade8-459d-873c-a86211b7fb8e	Ceftriaxone 500 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:07:24.353357+05:30	2026-04-14 19:07:24.353357+05:30
a756cef8-1277-4f09-a1e7-c20e8f47ac13	Ceftriaxone 1000 mg + Sulbactam 500 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:12:15.398481+05:30	2026-04-14 19:12:15.398481+05:30
f20b3ab9-c2a5-49d1-9a06-08547403e948	Citicoline 500 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:22:06.339213+05:30	2026-04-14 19:22:06.339213+05:30
4ec5332a-61c5-4c27-bf2f-7ae027f47835	Clarithromycin 500 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:23:14.311612+05:30	2026-04-14 19:23:14.311612+05:30
40c8dc23-e212-4a7a-8642-cc6f9da5a569	Clindamycin 300 mg Inj	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:24:18.725848+05:30	2026-04-14 19:24:18.725848+05:30
4ffd0d3a-8c67-4332-a0f7-8d73e7b126ed	Clindamycin 600 mg Inj	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:29:39.102373+05:30	2026-04-14 19:29:39.102373+05:30
e34a239f-d6e3-4f18-967a-9f71b804faf7	Cefuroxime Sodium 1.5 g Inj	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:33:22.713035+05:30	2026-04-14 19:33:22.713035+05:30
df72fbaa-af02-419f-9fca-50cd6c3b24ef	Cefuroxime Sodium 750 mg Inj	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:34:47.307376+05:30	2026-04-14 19:34:47.307376+05:30
7f9f2eb1-f931-4b57-b075-d73852fe5096	Cefotaxime 1 gm	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:36:29.839793+05:30	2026-04-14 19:36:29.839793+05:30
2f58f188-23ef-4749-be26-83f2cf7c3259	Dexamethasone 4mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:38:56.287832+05:30	2026-04-14 19:38:56.287832+05:30
5fa805be-553b-4a21-ab86-7df2b028690f	Diclofenac Sodium 75 mg/1 ml Amp	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:40:07.036637+05:30	2026-04-14 19:40:07.036637+05:30
37260894-efa9-4881-b388-6a96d3105aa6	Doxycycline 100 mg Inj	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:41:00.505074+05:30	2026-04-14 19:41:00.505074+05:30
aac74c62-9af1-49e9-ad4f-5633c5e3c29e	Ertapenem 1000 MG Inj	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:42:01.669776+05:30	2026-04-14 19:42:01.669776+05:30
b0e072a0-0128-4c06-b91f-fe2ee9ccc929	Frusemide 20 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:43:23.350902+05:30	2026-04-14 19:43:23.350902+05:30
cce6b566-1ce6-4bcf-ade7-72b3ce50021b	Fluconazole 200 mg	IV FLUID	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:44:36.263334+05:30	2026-04-14 19:44:36.263334+05:30
5e80ed5e-8a9d-43cf-8e92-2633904d61fe	Meropenem 1 g	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:45:44.35318+05:30	2026-04-14 19:45:44.35318+05:30
0d921af4-3ad5-4a99-97b6-a6a01931b114	Meropenem 500 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:47:12.663372+05:30	2026-04-14 19:47:12.663372+05:30
6d5d7bb6-a9f9-4df7-9189-aee8f3543a42	Meropenem 1000 mg + Sulbactam 500 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:48:48.983963+05:30	2026-04-14 19:48:48.983963+05:30
5717f3cd-1c3b-4a84-a084-f47ace03e2a4	Ibuprofen	IV FLUID	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:51:03.694626+05:30	2026-04-14 19:51:03.694626+05:30
dc836138-a89c-469e-8f7d-02879e850cbd	Glutathione 600 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:50:01.222965+05:30	2026-04-14 19:55:27.09677+05:30
d9b961e2-2a34-4526-b271-cf69f74d86df	Amoxycillin 1000 mg + Clavulanic Acid 200 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:58:00.702728+05:30	2026-04-14 19:58:00.702728+05:30
5530bc60-ee0f-4ec4-bcd9-5db0ea1b05b9	Labetalol 5 mg/ml	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 19:59:25.506084+05:30	2026-04-14 19:59:25.506084+05:30
e2cb1ce2-7930-4f78-8874-d82c2295c30d	Levocarnitine 1 gm	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:03:39.274311+05:30	2026-04-14 20:03:39.274311+05:30
a26d2316-12ed-491f-8c51-a9e871e2a70b	Cefepime 1000 mg + Tazobactam 125 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:04:52.277515+05:30	2026-04-14 20:04:52.277515+05:30
2d5c1e52-e170-4145-bd14-024ffb74bac9	Esomeprazole 40 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:06:03.551949+05:30	2026-04-14 20:06:03.551949+05:30
40abc970-f960-4b77-b7e2-5ce3b282f472	Ondansetron 4 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:08:11.869695+05:30	2026-04-14 20:08:11.869695+05:30
d471cee0-51b5-4843-af46-0d6b65c410d5	Ondansetron 8 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:08:59.145451+05:30	2026-04-14 20:08:59.145451+05:30
74d5c6cf-8150-4f31-807a-680be52aa9da	Hydrocortisone Sodium Succinate 100 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:10:22.526997+05:30	2026-04-14 20:10:22.526997+05:30
0631908c-eecf-4b21-bc8c-1e134815f7f7	Metronidazole 500 mg	IV FLUID	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:12:22.8232+05:30	2026-04-14 20:12:22.8232+05:30
8798729d-6c73-4a24-80d8-02d6073e40df	ARTESUNATE 60 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:13:49.775299+05:30	2026-04-14 20:13:49.775299+05:30
91af3894-2476-42c5-8393-ccf1f7d02f97	Acyclovir 500 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:39:40.69486+05:30	2026-04-14 20:39:40.69486+05:30
cccf65a6-f3b0-4d96-854f-59de847dcae6	Ofloxacin 200 mg	IV FLUID	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:40:40.542949+05:30	2026-04-14 20:40:40.542949+05:30
8e2bb0ea-5090-4106-a7f5-21681d4f68c0	Piperacillin 2 g + Tazobactam 250 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:41:54.226442+05:30	2026-04-14 20:41:54.226442+05:30
cea8af1e-59d3-44bc-b347-85d370a14788	Piperacillin 4 g + Tazobactam 500 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:43:49.712635+05:30	2026-04-14 20:43:49.712635+05:30
86421c73-b13b-41ce-a9c8-699e53386f72	Paracetamol 1 gm	IV FLUID	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:45:04.160785+05:30	2026-04-14 20:45:04.160785+05:30
5693fe5f-fdf6-4846-9c73-1ffc15ce200e	Polymyxin B 500000 IU	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:46:32.729153+05:30	2026-04-14 20:46:32.729153+05:30
8d6d5c6b-c1b9-489a-aa93-f2efb4a9ac17	Polymyxin B 750000 IU	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:47:34.045665+05:30	2026-04-14 20:47:34.045665+05:30
a5bf9136-9948-40f2-b61d-44823a77d09e	Colistimethate Sodium 1 MIU	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:48:30.107539+05:30	2026-04-14 20:48:30.107539+05:30
386f3544-af3f-46d4-b55e-ce4108912032	Colistimethate Sodium 2 MIU	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:49:13.793035+05:30	2026-04-14 20:49:13.793035+05:30
e2f85540-978e-4b9b-88c7-01c4c0fdab97	Colistimethate Sodium 3 MIU	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 20:50:14.524698+05:30	2026-04-14 20:50:14.524698+05:30
d38678c1-4ce3-4656-a5c8-95e88ca04004	Colistimethate Sodium 4.5 MIU	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 21:53:07.286149+05:30	2026-04-14 21:53:07.286149+05:30
a6732599-c982-4c22-b2e6-cc22411d2baa	Heparine Sodium Inj 25000 IU	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 21:54:02.351521+05:30	2026-04-14 21:54:02.351521+05:30
ae5a8d0d-c50d-4651-8cd6-d8dc456d892f	Heparine Sodium Inj 5000 IU	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 21:55:00.512569+05:30	2026-04-14 21:55:00.512569+05:30
95d476f0-7ee8-4184-a518-837c8468c6ad	Levetiracetam IV	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 21:55:47.829219+05:30	2026-04-14 21:55:47.829219+05:30
bbc72242-8e77-4fac-a072-22f44c43f2bb	Imipenem 500 mg + Cilastatin 500 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 21:56:40.383749+05:30	2026-04-14 21:56:40.383749+05:30
e7fe2bf6-30f9-4d33-acf3-ebfa81fbad5d	Tigecycline 50 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 21:57:32.44169+05:30	2026-04-14 21:57:32.44169+05:30
1a29e10c-5660-45b5-92ba-490780cc197d	Paracetamol 10 mg/ml	IV FLUID	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 21:58:24.869644+05:30	2026-04-14 21:58:24.869644+05:30
e0501b61-8745-4064-959a-2986d8aacb11	Teicoplanin 200 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 22:00:10.814706+05:30	2026-04-14 22:00:10.814706+05:30
5891beda-3b03-4b69-bb5f-88c966db2a12	Teicoplanin 400 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 22:01:06.153756+05:30	2026-04-14 22:01:06.153756+05:30
04fd702f-328e-4255-ac50-c854353594f4	Cefoperazone 500 mg + Sulbactam 500 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 22:02:52.19939+05:30	2026-04-14 22:02:52.19939+05:30
28aa87fe-1215-407c-9952-476b235cae92	Cefoperazone 1000 mg + Sulbactam 500 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 22:03:33.447378+05:30	2026-04-14 22:03:33.447378+05:30
8c4a1f1a-f038-43ed-abf5-21c8ce122fe6	Cefoperazone 1000 mg + Sulbactam 1000 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 22:04:22.047691+05:30	2026-04-14 22:04:22.047691+05:30
a901f096-2904-487e-8c31-44f05bf877eb	Cefoperazone 2000 mg + Sulbactam 1000 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-14 22:05:09.438198+05:30	2026-04-14 22:05:09.438198+05:30
088ebe2e-2560-4489-b2a4-4f0afc8bccc2	Ulinastatin	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:21:20.549067+05:30	2026-04-16 16:21:20.549067+05:30
34f9ccff-4a69-4e34-bf31-090b4e190aac	Vancomycin 500 mg	INJECTION	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-16 16:22:52.12294+05:30	2026-04-16 16:22:52.12294+05:30
7baab530-9f31-49ce-9ffe-0782744e4c2c	MAGNESIUM BISGLYCINATE 250 MG + POTASSIUM CITRATE 50 MG + L-CARNITINE 500 MG + CALCIUM CITRATE MALATE 500 MG + VITAMIN B12 1500 MCG + VITAMIN D3 1000 I.U.+ VITAMIN E 400 I.U	TABLET	b225e78b-bbef-401a-a00b-d7bafcc26353	2026-04-21 22:30:37.599465+05:30	2026-04-21 22:30:37.599465+05:30
\.


--
-- TOC entry 5071 (class 0 OID 24708)
-- Dependencies: 219
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, name, email, password_hash, role, is_active, last_login, created_at, updated_at, is_activated) FROM stdin;
c295ddef-7888-4b38-b7dc-de93a02003c4	user1	user1@gmail.com	$2a$12$Cu3QZQPTRTrOoaEVN66JH.0e5E2lxZ3r3/e87q8HBrSteRdgOFYUC	employee	t	\N	2026-04-03 15:14:00.48093+05:30	2026-04-03 15:14:00.48093+05:30	t
b225e78b-bbef-401a-a00b-d7bafcc26353	VIJAY KALAMKHEDE	vbkalamkhede@gmail.com	$2a$12$HY9N5u/ZMJuCXZWLTj9WFOeGxxcJkPdzkrqhQaoJyJHoPTtFt24SC	employee	t	2026-05-07 17:34:18.305904+05:30	2026-03-19 18:45:08.620107+05:30	2026-04-01 22:09:09.202766+05:30	t
\.


--
-- TOC entry 4908 (class 2606 OID 24876)
-- Name: companies companies_name_unique; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT companies_name_unique UNIQUE (name);


--
-- TOC entry 4910 (class 2606 OID 24874)
-- Name: companies companies_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT companies_pkey PRIMARY KEY (id);


--
-- TOC entry 4904 (class 2606 OID 24866)
-- Name: drug_categories drug_categories_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.drug_categories
    ADD CONSTRAINT drug_categories_name_key UNIQUE (name);


--
-- TOC entry 4906 (class 2606 OID 24864)
-- Name: drug_categories drug_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.drug_categories
    ADD CONSTRAINT drug_categories_pkey PRIMARY KEY (id);


--
-- TOC entry 4877 (class 2606 OID 24752)
-- Name: parties parties_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.parties
    ADD CONSTRAINT parties_pkey PRIMARY KEY (id);


--
-- TOC entry 4880 (class 2606 OID 24769)
-- Name: party_addresses party_addresses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.party_addresses
    ADD CONSTRAINT party_addresses_pkey PRIMARY KEY (id);


--
-- TOC entry 4883 (class 2606 OID 24782)
-- Name: party_contacts party_contacts_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.party_contacts
    ADD CONSTRAINT party_contacts_pkey PRIMARY KEY (id);


--
-- TOC entry 4872 (class 2606 OID 24736)
-- Name: password_reset_otps password_reset_otps_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_reset_otps
    ADD CONSTRAINT password_reset_otps_pkey PRIMARY KEY (id);


--
-- TOC entry 4902 (class 2606 OID 24840)
-- Name: product_salts product_salts_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_salts
    ADD CONSTRAINT product_salts_pkey PRIMARY KEY (product_id, salt_id);


--
-- TOC entry 4898 (class 2606 OID 24819)
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- TOC entry 4888 (class 2606 OID 24798)
-- Name: salts salts_name_unique; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.salts
    ADD CONSTRAINT salts_name_unique UNIQUE (name);


--
-- TOC entry 4890 (class 2606 OID 24796)
-- Name: salts salts_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.salts
    ADD CONSTRAINT salts_pkey PRIMARY KEY (id);


--
-- TOC entry 4866 (class 2606 OID 24722)
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- TOC entry 4868 (class 2606 OID 24720)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 4911 (class 1259 OID 24931)
-- Name: idx_companies_created_by; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_companies_created_by ON public.companies USING btree (created_by);


--
-- TOC entry 4869 (class 1259 OID 24743)
-- Name: idx_otp_expires; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_otp_expires ON public.password_reset_otps USING btree (expires_at);


--
-- TOC entry 4870 (class 1259 OID 24742)
-- Name: idx_otp_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_otp_user_id ON public.password_reset_otps USING btree (user_id);


--
-- TOC entry 4873 (class 1259 OID 24760)
-- Name: idx_parties_created_by; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_parties_created_by ON public.parties USING btree (created_by);


--
-- TOC entry 4874 (class 1259 OID 24759)
-- Name: idx_parties_is_flagged; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_parties_is_flagged ON public.parties USING btree (is_flagged);


--
-- TOC entry 4875 (class 1259 OID 24758)
-- Name: idx_parties_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_parties_name ON public.parties USING btree (name);


--
-- TOC entry 4878 (class 1259 OID 24775)
-- Name: idx_party_addresses_party_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_party_addresses_party_id ON public.party_addresses USING btree (party_id);


--
-- TOC entry 4881 (class 1259 OID 24788)
-- Name: idx_party_contacts_party_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_party_contacts_party_id ON public.party_contacts USING btree (party_id);


--
-- TOC entry 4899 (class 1259 OID 24851)
-- Name: idx_product_salts_product_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_product_salts_product_id ON public.product_salts USING btree (product_id);


--
-- TOC entry 4900 (class 1259 OID 24852)
-- Name: idx_product_salts_salt_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_product_salts_salt_id ON public.product_salts USING btree (salt_id);


--
-- TOC entry 4891 (class 1259 OID 24833)
-- Name: idx_products_created_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_products_created_at ON public.products USING btree (created_at DESC);


--
-- TOC entry 4892 (class 1259 OID 24832)
-- Name: idx_products_created_by; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_products_created_by ON public.products USING btree (created_by);


--
-- TOC entry 4893 (class 1259 OID 24834)
-- Name: idx_products_mrp; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_products_mrp ON public.products USING btree (mrp);


--
-- TOC entry 4894 (class 1259 OID 24835)
-- Name: idx_products_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_products_name ON public.products USING btree (product_name);


--
-- TOC entry 4895 (class 1259 OID 24830)
-- Name: idx_products_party_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_products_party_id ON public.products USING btree (party_id);


--
-- TOC entry 4896 (class 1259 OID 24831)
-- Name: idx_products_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_products_status ON public.products USING btree (status);


--
-- TOC entry 4884 (class 1259 OID 24804)
-- Name: idx_salts_category; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_salts_category ON public.salts USING btree (category);


--
-- TOC entry 4885 (class 1259 OID 24806)
-- Name: idx_salts_created_by; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_salts_created_by ON public.salts USING btree (created_by);


--
-- TOC entry 4886 (class 1259 OID 24805)
-- Name: idx_salts_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_salts_name ON public.salts USING btree (name);


--
-- TOC entry 4862 (class 1259 OID 24723)
-- Name: idx_users_email; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_email ON public.users USING btree (email);


--
-- TOC entry 4863 (class 1259 OID 24725)
-- Name: idx_users_is_active; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_is_active ON public.users USING btree (is_active);


--
-- TOC entry 4864 (class 1259 OID 24724)
-- Name: idx_users_role; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_role ON public.users USING btree (role);


--
-- TOC entry 4925 (class 2620 OID 24877)
-- Name: companies trg_companies_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_companies_updated_at BEFORE UPDATE ON public.companies FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- TOC entry 4922 (class 2620 OID 24855)
-- Name: parties trg_parties_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_parties_updated_at BEFORE UPDATE ON public.parties FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- TOC entry 4924 (class 2620 OID 24857)
-- Name: products trg_products_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_products_updated_at BEFORE UPDATE ON public.products FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- TOC entry 4923 (class 2620 OID 24856)
-- Name: salts trg_salts_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_salts_updated_at BEFORE UPDATE ON public.salts FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- TOC entry 4921 (class 2606 OID 24926)
-- Name: companies companies_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT companies_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- TOC entry 4913 (class 2606 OID 24753)
-- Name: parties parties_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.parties
    ADD CONSTRAINT parties_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- TOC entry 4914 (class 2606 OID 24770)
-- Name: party_addresses party_addresses_party_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.party_addresses
    ADD CONSTRAINT party_addresses_party_id_fkey FOREIGN KEY (party_id) REFERENCES public.parties(id) ON DELETE CASCADE;


--
-- TOC entry 4915 (class 2606 OID 24783)
-- Name: party_contacts party_contacts_party_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.party_contacts
    ADD CONSTRAINT party_contacts_party_id_fkey FOREIGN KEY (party_id) REFERENCES public.parties(id) ON DELETE CASCADE;


--
-- TOC entry 4912 (class 2606 OID 24737)
-- Name: password_reset_otps password_reset_otps_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_reset_otps
    ADD CONSTRAINT password_reset_otps_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 4919 (class 2606 OID 24841)
-- Name: product_salts product_salts_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_salts
    ADD CONSTRAINT product_salts_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- TOC entry 4920 (class 2606 OID 24846)
-- Name: product_salts product_salts_salt_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_salts
    ADD CONSTRAINT product_salts_salt_id_fkey FOREIGN KEY (salt_id) REFERENCES public.salts(id) ON DELETE RESTRICT;


--
-- TOC entry 4917 (class 2606 OID 24825)
-- Name: products products_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- TOC entry 4918 (class 2606 OID 24820)
-- Name: products products_party_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_party_id_fkey FOREIGN KEY (party_id) REFERENCES public.parties(id) ON DELETE RESTRICT;


--
-- TOC entry 4916 (class 2606 OID 24799)
-- Name: salts salts_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.salts
    ADD CONSTRAINT salts_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


-- Completed on 2026-05-11 20:26:49

--
-- PostgreSQL database dump complete
--

\unrestrict 8esYiE028RiuOY8SRWQIwieevJOb5bVRqOQ82Wq9fYYcykN0JIiAilYFdILDVz6

