--
-- PostgreSQL database dump
--

\restrict vmDawfFGFUjOWUDnpUE7qGRBQGneccm9uCHUcZdFwyzMOIdx5w6dJVLvXfBgsiD

-- Dumped from database version 17.6 (Debian 17.6-2.pgdg13+1)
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

--
-- Name: public; Type: SCHEMA; Schema: -; Owner: sample_handling
--

-- *not* creating schema, since initdb creates it


ALTER SCHEMA public OWNER TO sample_handling;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: Container; Type: TABLE; Schema: public; Owner: sample_handling
--

CREATE TABLE public."Container" (
    "containerId" integer NOT NULL,
    "shipmentId" integer,
    "topLevelContainerId" integer,
    "parentId" integer,
    type character varying(25) DEFAULT 'genericContainer'::character varying NOT NULL,
    location smallint,
    details json,
    "requestedReturn" boolean NOT NULL,
    "registeredContainer" character varying,
    name character varying(80) NOT NULL,
    "externalId" integer,
    comments character varying(255),
    "isInternal" boolean NOT NULL,
    "isCurrent" boolean NOT NULL,
    "subType" character varying(40),
    "creationDate" timestamp with time zone DEFAULT now() NOT NULL,
    "registeredContainerId" integer
);


ALTER TABLE public."Container" OWNER TO sample_handling;

--
-- Name: COLUMN "Container".details; Type: COMMENT; Schema: public; Owner: sample_handling
--

COMMENT ON COLUMN public."Container".details IS 'Generic additional details';


--
-- Name: COLUMN "Container"."externalId"; Type: COMMENT; Schema: public; Owner: sample_handling
--

COMMENT ON COLUMN public."Container"."externalId" IS 'Item ID in ISPyB';


--
-- Name: COLUMN "Container"."isInternal"; Type: COMMENT; Schema: public; Owner: sample_handling
--

COMMENT ON COLUMN public."Container"."isInternal" IS 'Whether this container is for internal facility storage use only';


--
-- Name: COLUMN "Container"."isCurrent"; Type: COMMENT; Schema: public; Owner: sample_handling
--

COMMENT ON COLUMN public."Container"."isCurrent" IS 'Whether container position is current';


--
-- Name: ContainerSlotOwnership; Type: TABLE; Schema: public; Owner: sample_handling
--

CREATE TABLE public."ContainerSlotOwnership" (
    "containerSlotOwnershipId" integer NOT NULL,
    "containerId" integer NOT NULL,
    slot smallint NOT NULL,
    "proposalCode" character varying(10) NOT NULL,
    "proposalNumber" integer NOT NULL
);


ALTER TABLE public."ContainerSlotOwnership" OWNER TO sample_handling;

--
-- Name: ContainerSlotOwnership_containerSlotOwnershipId_seq; Type: SEQUENCE; Schema: public; Owner: sample_handling
--

CREATE SEQUENCE public."ContainerSlotOwnership_containerSlotOwnershipId_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."ContainerSlotOwnership_containerSlotOwnershipId_seq" OWNER TO sample_handling;

--
-- Name: ContainerSlotOwnership_containerSlotOwnershipId_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: sample_handling
--

ALTER SEQUENCE public."ContainerSlotOwnership_containerSlotOwnershipId_seq" OWNED BY public."ContainerSlotOwnership"."containerSlotOwnershipId";


--
-- Name: ContainerType; Type: TABLE; Schema: public; Owner: sample_handling
--

CREATE TABLE public."ContainerType" (
    "containerTypeId" character varying(25) NOT NULL,
    capacity smallint,
    "externalId" smallint,
    name character varying(80) NOT NULL,
    comments character varying(255),
    "creationDate" timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public."ContainerType" OWNER TO sample_handling;

--
-- Name: COLUMN "ContainerType"."externalId"; Type: COMMENT; Schema: public; Owner: sample_handling
--

COMMENT ON COLUMN public."ContainerType"."externalId" IS 'Container type ID in ISPyB';


--
-- Name: Container_containerId_seq; Type: SEQUENCE; Schema: public; Owner: sample_handling
--

CREATE SEQUENCE public."Container_containerId_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Container_containerId_seq" OWNER TO sample_handling;

--
-- Name: Container_containerId_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: sample_handling
--

ALTER SEQUENCE public."Container_containerId_seq" OWNED BY public."Container"."containerId";


--
-- Name: PreSession; Type: TABLE; Schema: public; Owner: sample_handling
--

CREATE TABLE public."PreSession" (
    "preSessionId" integer NOT NULL,
    "shipmentId" integer NOT NULL,
    details json
);


ALTER TABLE public."PreSession" OWNER TO sample_handling;

--
-- Name: COLUMN "PreSession".details; Type: COMMENT; Schema: public; Owner: sample_handling
--

COMMENT ON COLUMN public."PreSession".details IS 'Generic additional details';


--
-- Name: PreSession_preSessionId_seq; Type: SEQUENCE; Schema: public; Owner: sample_handling
--

CREATE SEQUENCE public."PreSession_preSessionId_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."PreSession_preSessionId_seq" OWNER TO sample_handling;

--
-- Name: PreSession_preSessionId_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: sample_handling
--

ALTER SEQUENCE public."PreSession_preSessionId_seq" OWNED BY public."PreSession"."preSessionId";


--
-- Name: Sample; Type: TABLE; Schema: public; Owner: sample_handling
--

CREATE TABLE public."Sample" (
    "sampleId" integer NOT NULL,
    "shipmentId" integer NOT NULL,
    "proteinId" integer NOT NULL,
    type character varying(40) DEFAULT 'sample'::character varying NOT NULL,
    location smallint,
    details json,
    "containerId" integer,
    name character varying(80) NOT NULL,
    "externalId" integer,
    comments character varying(255),
    "subLocation" smallint,
    "creationDate" timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public."Sample" OWNER TO sample_handling;

--
-- Name: COLUMN "Sample".details; Type: COMMENT; Schema: public; Owner: sample_handling
--

COMMENT ON COLUMN public."Sample".details IS 'Generic additional details';


--
-- Name: COLUMN "Sample"."externalId"; Type: COMMENT; Schema: public; Owner: sample_handling
--

COMMENT ON COLUMN public."Sample"."externalId" IS 'Item ID in ISPyB';


--
-- Name: COLUMN "Sample"."subLocation"; Type: COMMENT; Schema: public; Owner: sample_handling
--

COMMENT ON COLUMN public."Sample"."subLocation" IS 'Additional location, such as cassette slot or multi-sample pin position';


--
-- Name: SampleParentChild; Type: TABLE; Schema: public; Owner: sample_handling
--

CREATE TABLE public."SampleParentChild" (
    "parentId" integer NOT NULL,
    "childId" integer NOT NULL,
    "creationDate" timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public."SampleParentChild" OWNER TO sample_handling;

--
-- Name: COLUMN "SampleParentChild"."parentId"; Type: COMMENT; Schema: public; Owner: sample_handling
--

COMMENT ON COLUMN public."SampleParentChild"."parentId" IS 'Sample(s) from which the child(ren) was derived from';


--
-- Name: COLUMN "SampleParentChild"."childId"; Type: COMMENT; Schema: public; Owner: sample_handling
--

COMMENT ON COLUMN public."SampleParentChild"."childId" IS 'Sample(s) derived from parent(s)';


--
-- Name: Sample_sampleId_seq; Type: SEQUENCE; Schema: public; Owner: sample_handling
--

CREATE SEQUENCE public."Sample_sampleId_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Sample_sampleId_seq" OWNER TO sample_handling;

--
-- Name: Sample_sampleId_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: sample_handling
--

ALTER SEQUENCE public."Sample_sampleId_seq" OWNED BY public."Sample"."sampleId";


--
-- Name: SessionType; Type: TABLE; Schema: public; Owner: sample_handling
--

CREATE TABLE public."SessionType" (
    "sessionTypeId" integer NOT NULL,
    name character varying(40) NOT NULL,
    "sampleCapacity" smallint NOT NULL
);


ALTER TABLE public."SessionType" OWNER TO sample_handling;

--
-- Name: COLUMN "SessionType"."sampleCapacity"; Type: COMMENT; Schema: public; Owner: sample_handling
--

COMMENT ON COLUMN public."SessionType"."sampleCapacity" IS 'Number of samples that can be loaded in a session of this type';


--
-- Name: SessionType_sessionTypeId_seq; Type: SEQUENCE; Schema: public; Owner: sample_handling
--

CREATE SEQUENCE public."SessionType_sessionTypeId_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."SessionType_sessionTypeId_seq" OWNER TO sample_handling;

--
-- Name: SessionType_sessionTypeId_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: sample_handling
--

ALTER SEQUENCE public."SessionType_sessionTypeId_seq" OWNED BY public."SessionType"."sessionTypeId";


--
-- Name: Shipment; Type: TABLE; Schema: public; Owner: sample_handling
--

CREATE TABLE public."Shipment" (
    "shipmentId" integer NOT NULL,
    "creationDate" timestamp with time zone DEFAULT now() NOT NULL,
    "shipmentRequest" integer,
    status character varying(25) DEFAULT 'Created'::character varying,
    name character varying(80) NOT NULL,
    "externalId" integer,
    comments character varying(255),
    "proposalCode" character varying(2) NOT NULL,
    "proposalNumber" integer NOT NULL,
    "visitNumber" integer,
    "lastStatusUpdate" timestamp with time zone DEFAULT now() NOT NULL,
    "sessionTypeId" integer DEFAULT 1 NOT NULL
);


ALTER TABLE public."Shipment" OWNER TO sample_handling;

--
-- Name: COLUMN "Shipment"."externalId"; Type: COMMENT; Schema: public; Owner: sample_handling
--

COMMENT ON COLUMN public."Shipment"."externalId" IS 'Item ID in ISPyB';


--
-- Name: Shipment_shipmentId_seq; Type: SEQUENCE; Schema: public; Owner: sample_handling
--

CREATE SEQUENCE public."Shipment_shipmentId_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Shipment_shipmentId_seq" OWNER TO sample_handling;

--
-- Name: Shipment_shipmentId_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: sample_handling
--

ALTER SEQUENCE public."Shipment_shipmentId_seq" OWNED BY public."Shipment"."shipmentId";


--
-- Name: TopLevelContainer; Type: TABLE; Schema: public; Owner: sample_handling
--

CREATE TABLE public."TopLevelContainer" (
    "topLevelContainerId" integer NOT NULL,
    "shipmentId" integer,
    details json,
    code character varying(20),
    type character varying(40) DEFAULT 'dewar'::character varying NOT NULL,
    name character varying(80) NOT NULL,
    "externalId" integer,
    comments character varying(255),
    "isInternal" boolean NOT NULL,
    "barCode" character varying(40),
    "creationDate" timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public."TopLevelContainer" OWNER TO sample_handling;

--
-- Name: COLUMN "TopLevelContainer"."externalId"; Type: COMMENT; Schema: public; Owner: sample_handling
--

COMMENT ON COLUMN public."TopLevelContainer"."externalId" IS 'Item ID in ISPyB';


--
-- Name: COLUMN "TopLevelContainer"."isInternal"; Type: COMMENT; Schema: public; Owner: sample_handling
--

COMMENT ON COLUMN public."TopLevelContainer"."isInternal" IS 'Whether this container is for internal facility storage use only';


--
-- Name: TopLevelContainer_topLevelContainerId_seq; Type: SEQUENCE; Schema: public; Owner: sample_handling
--

CREATE SEQUENCE public."TopLevelContainer_topLevelContainerId_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."TopLevelContainer_topLevelContainerId_seq" OWNER TO sample_handling;

--
-- Name: TopLevelContainer_topLevelContainerId_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: sample_handling
--

ALTER SEQUENCE public."TopLevelContainer_topLevelContainerId_seq" OWNED BY public."TopLevelContainer"."topLevelContainerId";


--
-- Name: alembic_version; Type: TABLE; Schema: public; Owner: sample_handling
--

CREATE TABLE public.alembic_version (
    version_num character varying(32) NOT NULL
);


ALTER TABLE public.alembic_version OWNER TO sample_handling;

--
-- Name: Container containerId; Type: DEFAULT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Container" ALTER COLUMN "containerId" SET DEFAULT nextval('public."Container_containerId_seq"'::regclass);


--
-- Name: ContainerSlotOwnership containerSlotOwnershipId; Type: DEFAULT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."ContainerSlotOwnership" ALTER COLUMN "containerSlotOwnershipId" SET DEFAULT nextval('public."ContainerSlotOwnership_containerSlotOwnershipId_seq"'::regclass);


--
-- Name: PreSession preSessionId; Type: DEFAULT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."PreSession" ALTER COLUMN "preSessionId" SET DEFAULT nextval('public."PreSession_preSessionId_seq"'::regclass);


--
-- Name: Sample sampleId; Type: DEFAULT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Sample" ALTER COLUMN "sampleId" SET DEFAULT nextval('public."Sample_sampleId_seq"'::regclass);


--
-- Name: SessionType sessionTypeId; Type: DEFAULT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."SessionType" ALTER COLUMN "sessionTypeId" SET DEFAULT nextval('public."SessionType_sessionTypeId_seq"'::regclass);


--
-- Name: Shipment shipmentId; Type: DEFAULT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Shipment" ALTER COLUMN "shipmentId" SET DEFAULT nextval('public."Shipment_shipmentId_seq"'::regclass);


--
-- Name: TopLevelContainer topLevelContainerId; Type: DEFAULT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."TopLevelContainer" ALTER COLUMN "topLevelContainerId" SET DEFAULT nextval('public."TopLevelContainer_topLevelContainerId_seq"'::regclass);


--
-- Data for Name: Container; Type: TABLE DATA; Schema: public; Owner: sample_handling
--

COPY public."Container" ("containerId", "shipmentId", "topLevelContainerId", "parentId", type, location, details, "requestedReturn", "registeredContainer", name, "externalId", comments, "isInternal", "isCurrent", "subType", "creationDate", "registeredContainerId") FROM stdin;
1	1	1	\N	puck	\N	\N	f	\N	Container_01	\N	\N	f	f	\N	2025-01-10 08:54:42.073855+00	\N
3	1	\N	\N	falconTube	\N	\N	f	\N	Container_02	\N	\N	f	f	\N	2025-01-10 08:54:42.073855+00	\N
341	89	\N	\N	puck	\N	\N	f	\N	Container_03	10	\N	f	f	\N	2025-01-10 08:54:42.073855+00	\N
4	1	\N	\N	gridBox	\N	\N	f	\N	Grid_Box_02	\N	\N	f	f	\N	2025-01-10 08:54:42.073855+00	\N
5	1	\N	\N	gridBox	\N	\N	f	\N	Grid_Box_03	\N	\N	f	f	\N	2025-01-10 08:54:42.073855+00	\N
2	1	\N	1	gridBox	\N	\N	f	\N	Grid_Box_01	\N	Test Comment!	f	f	\N	2025-01-10 08:54:42.073855+00	\N
712	97	171	\N	puck	\N	\N	f	\N	Container_03	20	\N	f	f	\N	2025-01-10 08:54:42.073855+00	\N
777	117	199	\N	puck	\N	{}	f	\N	Puck_2	303612		f	f	\N	2025-01-10 08:54:42.073855+00	\N
776	117	\N	777	gridBox	1	{"lid": "Screw", "fibSession": false, "store": false}	f	\N	Grid_Box_1	303613		f	f	\N	2025-01-10 08:54:42.073855+00	\N
646	97	152	\N	puck	\N	\N	f	\N	Container_01	\N	\N	f	f	\N	2025-01-10 08:54:42.073855+00	\N
788	117	\N	784	gridBox	1	{"lid": "Screw", "fibSession": false, "store": false}	f	\N	Grid_Box_2	\N		t	f	\N	2025-01-10 08:54:42.073855+00	\N
784	\N	\N	825	puck	\N	\N	f	\N	Internal_puck	\N	\N	t	f	\N	2025-01-10 08:54:42.073855+00	\N
825	\N	221	\N	cane	\N	\N	f	\N	Internal_cane	\N	\N	t	f	\N	2025-01-10 08:54:42.073855+00	\N
1162	\N	\N	\N	cane	\N	\N	f	\N	Orphan_cane	\N	\N	t	f	\N	2025-01-10 08:54:42.073855+00	\N
1336	204	\N	\N	puck	\N	\N	f	\N	Container_01	\N	\N	f	f	\N	2025-01-10 08:54:42.073855+00	\N
1307	204	\N	1336	gridBox	2	\N	f	\N	Grid_Box_01	\N	\N	f	f	\N	2025-01-10 08:54:42.073855+00	\N
1335	204	\N	1336	gridBox	3	\N	f	\N	Grid_Box_02	\N	\N	f	f	\N	2025-01-10 08:54:42.073855+00	\N
648	97	\N	646	gridBox	1	\N	f	\N	Grid_Box_02	\N	\N	f	f	\N	2025-01-10 08:54:42.073855+00	\N
1904	229	\N	1901	gridBox	1	\N	f	\N	Grid_Box_01	\N	\N	f	f	\N	2025-01-10 08:54:42.073855+00	\N
1901	229	720	\N	puck	\N	\N	f	\N	Puck_01	\N	\N	f	f	\N	2025-01-10 08:54:42.073855+00	\N
2248	\N	988	\N	puck	\N	\N	f	\N	1	\N	\N	t	f	2	2026-03-17 11:11:37.395377+00	\N
2249	\N	988	\N	puck	\N	\N	f	\N	2	\N	\N	t	f	2	2026-03-17 11:11:37.395377+00	\N
2250	\N	988	\N	puck	\N	\N	f	\N	3	\N	\N	t	f	2	2026-03-17 11:11:37.395377+00	\N
2251	\N	988	\N	puck	\N	\N	f	\N	4	\N	\N	t	f	2	2026-03-17 11:11:37.395377+00	\N
2252	\N	988	\N	puck	\N	\N	f	\N	5	\N	\N	t	f	2	2026-03-17 11:11:37.395377+00	\N
2254	\N	\N	2249	gridBox	1	\N	f	\N	Gridbox_1_Puck_2	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2255	\N	\N	2250	gridBox	1	\N	f	\N	Gridbox_1_Puck_3	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2256	\N	\N	2251	gridBox	1	\N	f	\N	Gridbox_1_Puck_4	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2257	\N	\N	2252	gridBox	1	\N	f	\N	Gridbox_1_Puck_5	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2258	\N	\N	2248	gridBox	2	\N	f	\N	Gridbox_2_Puck_1	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2259	\N	\N	2249	gridBox	2	\N	f	\N	Gridbox_2_Puck_2	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2260	\N	\N	2250	gridBox	2	\N	f	\N	Gridbox_2_Puck_3	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2261	\N	\N	2251	gridBox	2	\N	f	\N	Gridbox_2_Puck_4	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2262	\N	\N	2252	gridBox	2	\N	f	\N	Gridbox_2_Puck_5	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2263	\N	\N	2248	gridBox	3	\N	f	\N	Gridbox_3_Puck_1	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2264	\N	\N	2249	gridBox	3	\N	f	\N	Gridbox_3_Puck_2	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2265	\N	\N	2250	gridBox	3	\N	f	\N	Gridbox_3_Puck_3	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2266	\N	\N	2251	gridBox	3	\N	f	\N	Gridbox_3_Puck_4	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2267	\N	\N	2252	gridBox	3	\N	f	\N	Gridbox_3_Puck_5	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2268	\N	\N	2248	gridBox	4	\N	f	\N	Gridbox_4_Puck_1	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2269	\N	\N	2249	gridBox	4	\N	f	\N	Gridbox_4_Puck_2	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2270	\N	\N	2250	gridBox	4	\N	f	\N	Gridbox_4_Puck_3	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2271	\N	\N	2251	gridBox	4	\N	f	\N	Gridbox_4_Puck_4	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2272	\N	\N	2252	gridBox	4	\N	f	\N	Gridbox_4_Puck_5	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2273	\N	\N	2248	gridBox	5	\N	f	\N	Gridbox_5_Puck_1	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2274	\N	\N	2249	gridBox	5	\N	f	\N	Gridbox_5_Puck_2	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2275	\N	\N	2250	gridBox	5	\N	f	\N	Gridbox_5_Puck_3	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2276	\N	\N	2251	gridBox	5	\N	f	\N	Gridbox_5_Puck_4	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2277	\N	\N	2252	gridBox	5	\N	f	\N	Gridbox_5_Puck_5	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2278	\N	\N	2248	gridBox	6	\N	f	\N	Gridbox_6_Puck_1	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2279	\N	\N	2249	gridBox	6	\N	f	\N	Gridbox_6_Puck_2	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2280	\N	\N	2250	gridBox	6	\N	f	\N	Gridbox_6_Puck_3	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2281	\N	\N	2251	gridBox	6	\N	f	\N	Gridbox_6_Puck_4	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2282	\N	\N	2252	gridBox	6	\N	f	\N	Gridbox_6_Puck_5	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2283	\N	\N	2248	gridBox	7	\N	f	\N	Gridbox_7_Puck_1	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2284	\N	\N	2249	gridBox	7	\N	f	\N	Gridbox_7_Puck_2	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2285	\N	\N	2250	gridBox	7	\N	f	\N	Gridbox_7_Puck_3	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2286	\N	\N	2251	gridBox	7	\N	f	\N	Gridbox_7_Puck_4	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2287	\N	\N	2252	gridBox	7	\N	f	\N	Gridbox_7_Puck_5	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2288	\N	\N	2248	gridBox	8	\N	f	\N	Gridbox_8_Puck_1	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2289	\N	\N	2249	gridBox	8	\N	f	\N	Gridbox_8_Puck_2	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2290	\N	\N	2250	gridBox	8	\N	f	\N	Gridbox_8_Puck_3	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2291	\N	\N	2251	gridBox	8	\N	f	\N	Gridbox_8_Puck_4	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2292	\N	\N	2252	gridBox	8	\N	f	\N	Gridbox_8_Puck_5	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2293	\N	\N	2248	gridBox	9	\N	f	\N	Gridbox_9_Puck_1	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2294	\N	\N	2249	gridBox	9	\N	f	\N	Gridbox_9_Puck_2	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2295	\N	\N	2250	gridBox	9	\N	f	\N	Gridbox_9_Puck_3	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2296	\N	\N	2251	gridBox	9	\N	f	\N	Gridbox_9_Puck_4	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2297	\N	\N	2252	gridBox	9	\N	f	\N	Gridbox_9_Puck_5	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2298	\N	\N	2248	gridBox	10	\N	f	\N	Gridbox_10_Puck_1	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2299	\N	\N	2249	gridBox	10	\N	f	\N	Gridbox_10_Puck_2	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2300	\N	\N	2250	gridBox	10	\N	f	\N	Gridbox_10_Puck_3	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2301	\N	\N	2251	gridBox	10	\N	f	\N	Gridbox_10_Puck_4	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2302	\N	\N	2252	gridBox	10	\N	f	\N	Gridbox_10_Puck_5	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2303	\N	\N	2248	gridBox	11	\N	f	\N	Gridbox_11_Puck_1	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2304	\N	\N	2249	gridBox	11	\N	f	\N	Gridbox_11_Puck_2	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2305	\N	\N	2250	gridBox	11	\N	f	\N	Gridbox_11_Puck_3	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2306	\N	\N	2251	gridBox	11	\N	f	\N	Gridbox_11_Puck_4	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2307	\N	\N	2252	gridBox	11	\N	f	\N	Gridbox_11_Puck_5	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2308	\N	\N	2248	gridBox	12	\N	f	\N	Gridbox_12_Puck_1	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2309	\N	\N	2249	gridBox	12	\N	f	\N	Gridbox_12_Puck_2	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2310	\N	\N	2250	gridBox	12	\N	f	\N	Gridbox_12_Puck_3	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2311	\N	\N	2251	gridBox	12	\N	f	\N	Gridbox_12_Puck_4	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2312	\N	\N	2252	gridBox	12	\N	f	\N	Gridbox_12_Puck_5	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2314	309	989	\N	puck	\N	{}	f	\N	test2	372665		f	f	auto	2026-03-17 11:12:31.214055+00	\N
2253	\N	\N	2248	gridBox	1	null	f	\N	Gridbox_1_Puck_1	\N	\N	t	f	auto	2026-03-17 11:11:37.395377+00	\N
2313	309	\N	2314	gridBox	1	{"c-clip": "Anti-Clockwise (facing left with respect to notch)", "store": false}	f	\N	test	372666		f	f	auto	2026-03-17 11:12:17.496318+00	\N
\.


--
-- Data for Name: ContainerSlotOwnership; Type: TABLE DATA; Schema: public; Owner: sample_handling
--

COPY public."ContainerSlotOwnership" ("containerSlotOwnershipId", "containerId", slot, "proposalCode", "proposalNumber") FROM stdin;
\.


--
-- Data for Name: ContainerType; Type: TABLE DATA; Schema: public; Owner: sample_handling
--

COPY public."ContainerType" ("containerTypeId", capacity, "externalId", name, comments, "creationDate") FROM stdin;
genericContainer	\N	\N	Generic Container	\N	2026-12-14 11:19:10.304553+00
gridBox	12	\N	Grid Box	\N	2026-12-14 11:19:10.304553+00
puck	16	12	Puck	\N	2026-12-14 11:19:10.304553+00
cane	10	\N	Cane	\N	2026-12-14 11:19:10.304553+00
falconTube	\N	\N	Falcon Tube	\N	2026-12-14 11:19:10.304553+00
\.


--
-- Data for Name: PreSession; Type: TABLE DATA; Schema: public; Owner: sample_handling
--

COPY public."PreSession" ("preSessionId", "shipmentId", details) FROM stdin;
15	2	{"name": "previous"}
54	117	{"clipped": false, "gridCrossGrating": "No", "pixelSize": "", "totalDose": "", "dosePerFrame": "", "tiltSpan": "", "tiltStep": "", "startAngle": "", "tiltScheme": "", "useTomoEpu": "Tomo", "experimentType": "3D-ED", "comments": ""}
428	309	{"pixelSize": "1", "totalDose": "1", "dosePerFrame": "1", "tiltSpan": ""}
429	310	{"pixelSize": "1", "totalDose": "1", "dosePerFrame": "1", "tiltSpan": ""}
430	311	{"pixelSize": "1", "totalDose": "1", "dosePerFrame": "1", "tiltSpan": ""}
431	312	{"pixelSize": "1", "totalDose": "1", "dosePerFrame": "1", "tiltSpan": ""}
432	313	{"pixelSize": "1", "totalDose": "1", "dosePerFrame": "1", "tiltSpan": ""}
\.


--
-- Data for Name: Sample; Type: TABLE DATA; Schema: public; Owner: sample_handling
--

COPY public."Sample" ("sampleId", "shipmentId", "proteinId", type, location, details, "containerId", name, "externalId", comments, "subLocation", "creationDate") FROM stdin;
2	1	4407	sample	\N	{"foil": "Quantifoil copper", "film": "Holey carbon", "mesh": "200", "hole": "R 0.6/1", "vitrification": "GP2", "buffer": "3", "concentration": "5", "vitrificationConditions": "", "clipped": false}	\N	Sample_02	\N	\N	\N	2025-01-10 08:54:42.073855+00
1	1	4407	sample	1	{"details": null, "shipmentId": 1, "foil": "Quantifoil copper", "film": "Holey carbon", "mesh": "200", "hole": "R 0.6/1", "vitrification": "GP2"}	2	Sample_01	\N	\N	\N	2025-01-10 08:54:42.073855+00
336	89	4407	sample	\N	{"details": null, "shipmentId": 1, "foil": "Quantifoil copper", "film": "Holey carbon", "mesh": "200", "hole": "R 0.6/1", "vitrification": "GP2"}	\N	Sample_04	10	\N	\N	2025-01-10 08:54:42.073855+00
434	97	4407	sample	\N	{"details": null, "shipmentId": 1, "foil": "Quantifoil copper", "film": "Holey carbon", "mesh": "200", "hole": "R 0.6/1", "vitrification": "GP2"}	648	Sample_04	\N	\N	\N	2025-01-10 08:54:42.073855+00
562	118	338108	grid	\N	{"buffer": "", "concentration": "", "foil": "Quantifoil copper", "film": "Holey carbon", "mesh": "200", "hole": "R 0.6/1", "vitrification": "GP2", "vitrificationConditions": ""}	\N	3P_1	\N	\N	\N	2025-01-10 08:54:42.073855+00
612	117	338108	grid	\N	{"buffer": "", "concentration": "", "foil": "Quantifoil copper", "film": "Holey carbon", "mesh": "200", "hole": "R 0.6/1", "vitrification": "GP2", "vitrificationConditions": ""}	788	3P_1	\N	\N	2	2025-01-10 08:54:42.073855+00
3	1	4407	sample	1	{"details": null, "shipmentId": 1, "foil": "Quantifoil copper", "film": "Holey carbon", "mesh": "200", "hole": "R 0.6/1", "vitrification": "GP2"}	4	Sample_02	6186947	\N	1	2025-01-10 08:54:42.073855+00
561	117	338108	grid	1	{"buffer": "", "concentration": "", "foil": "Quantifoil copper", "film": "Holey carbon", "mesh": "200", "hole": "R 0.6/1", "vitrification": "GP2", "vitrificationConditions": ""}	776	3P_1	6212665	\N	1	2025-01-10 08:54:42.073855+00
1877	229	338108	grid	1	{"buffer": "", "concentration": "", "foil": "Quantifoil copper", "film": "Holey carbon", "mesh": "200", "hole": "R 0.6/1", "vitrification": "GP2", "vitrificationConditions": ""}	1904	3P_1	\N	\N	1	2025-01-10 08:54:42.073855+00
2580	309	338108	grid	\N	{"buffer": "", "concentration": "", "supportMaterial": "Quantifoil copper", "foil": "Holey carbon", "mesh": "200", "hole": "R 0.6/1", "vitrificationConditions": ""}	\N	3P_1	7512479	\N	\N	2026-03-17 11:12:08.852985+00
2581	310	338108	grid	1	{"buffer": "", "concentration": "", "supportMaterial": "Quantifoil copper", "foil": "Holey carbon", "mesh": "200", "hole": "R 0.6/1", "vitrificationConditions": ""}	2253	3P_1	7512480	\N	\N	2026-03-17 11:15:27.385417+00
\.


--
-- Data for Name: SampleParentChild; Type: TABLE DATA; Schema: public; Owner: sample_handling
--

COPY public."SampleParentChild" ("parentId", "childId", "creationDate") FROM stdin;
612	1877	2025-03-13 09:49:12.797986+00
2580	2581	2026-03-17 11:15:27.385417+00
\.


--
-- Data for Name: SessionType; Type: TABLE DATA; Schema: public; Owner: sample_handling
--

COPY public."SessionType" ("sessionTypeId", name, "sampleCapacity") FROM stdin;
1	TEM	12
2	Aquilos	2
3	CLEM	2
4	Talos	12
5	CryoSIM	12
6	SXT	12
\.


--
-- Data for Name: Shipment; Type: TABLE DATA; Schema: public; Owner: sample_handling
--

COPY public."Shipment" ("shipmentId", "creationDate", "shipmentRequest", status, name, "externalId", comments, "proposalCode", "proposalNumber", "visitNumber", "lastStatusUpdate", "sessionTypeId") FROM stdin;
1	2024-05-02 13:12:36.528788+00	\N	\N	Shipment_01	\N	\N	cm	1	1	2025-06-09 08:29:07.995804+00	1
2	2024-05-02 13:12:36.528788+00	\N	\N	Shipment_02	123	\N	cm	2	1	2025-06-09 08:29:07.995804+00	1
89	2024-05-02 13:12:36.528788+00	\N	Booked	Shipment_03	256	\N	cm	2	1	2025-06-09 08:29:07.995804+00	1
97	2024-06-26 12:55:39.211687+00	\N	\N	Shipment_04	\N	\N	cm	3	1	2025-06-09 08:29:07.995804+00	1
106	2024-06-26 12:55:39.211687+00	\N	\N	Shipment_05	789	\N	cm	3	1	2025-06-09 08:29:07.995804+00	1
118	2024-06-26 13:40:32.191664+00	\N	\N	2	\N	\N	bi	23047	100	2025-06-09 08:29:07.995804+00	1
126	2024-07-15 15:35:32.472987+00	\N	\N	1	\N	\N	bi	23047	99	2025-06-09 08:29:07.995804+00	1
204	2024-07-15 15:35:32.472987+00	\N	Created	3	\N	\N	bi	23047	99	2025-06-09 08:29:07.995804+00	1
229	2025-01-10 08:54:23.171217+00	\N	Created	100	\N	\N	bi	23047	102	2025-06-09 08:29:07.995804+00	1
117	2025-06-05 14:15:42.285+00	1	at facility	1	63975	\N	bi	23047	100	2025-06-05 14:15:42.285+00	1
309	2026-03-17 11:12:00.592499+00	\N	Submitted	Derived_Session	79331	\N	bi	23047	103	2026-03-17 11:12:00.592499+00	1
310	2026-03-17 11:15:20.507591+00	\N	Created	Imported_samples	\N	\N	bi	23047	104	2026-03-17 11:15:20.507591+00	1
311	2026-04-28 10:54:07.193015+00	1829	Request Created	test	\N	\N	bi	23047	101	2026-04-28 10:54:07.193015+00	1
312	2026-04-28 10:54:49.880798+00	1830	Request Created	test2	\N	\N	bi	23047	101	2026-04-28 10:54:49.880798+00	1
313	2026-04-28 10:55:30.388573+00	\N	Submitted	test3	\N	\N	bi	23047	101	2026-04-28 10:55:30.388573+00	1
\.


--
-- Data for Name: TopLevelContainer; Type: TABLE DATA; Schema: public; Owner: sample_handling
--

COPY public."TopLevelContainer" ("topLevelContainerId", "shipmentId", details, code, type, name, "externalId", comments, "isInternal", "barCode", "creationDate") FROM stdin;
3	2	\N	DLS-3	dewar	Dewar_03	\N	\N	f	\N	2025-01-10 08:54:42.073855+00
61	89	\N	DLS-4	dewar	Dewar_04	10	\N	f	1100af88-2e0b-46a7-93f9-2737a0b23d0c	2025-01-10 08:54:42.073855+00
2	2	\N	DLS-2	dewar	Dewar_02	\N	\N	f	1100af88-2e0b-46a7-93f9-2737a0b23d0c	2025-01-10 08:54:42.073855+00
1	1	\N	DLS-1	dewar	DLS-EM-0000	\N	\N	f	1100af88-2e0b-46a7-93f9-2737a0b23d0c	2025-01-10 08:54:42.073855+00
152	97	\N	DLS-4	dewar	Dewar_05	\N	\N	f	1100af88-2e0b-46a7-93f9-2737a0b23d0c	2025-01-10 08:54:42.073855+00
171	106	\N	DLS-4	dewar	Dewar_06	20	\N	f	1100af88-2e0b-46a7-93f9-2737a0b23d0c	2025-01-10 08:54:42.073855+00
221	\N	{}	DLS-BI-0020	dewar	DLS-BI-0020	\N		t	1100af88-2e0b-46a7-93f9-2737a0b23d0c	2025-01-10 08:54:42.073855+00
720	229	{}	DLS-BI-0020	dewar	DLS-BI-0020	\N		f	1100af88-2e0b-46a7-93f9-2737a0b23d0c	2025-01-10 08:54:42.073855+00
199	117	{}	DLS-BI-0020	dewar	DLS-BI-0020	80365		f	1100af88-2e0b-46a7-93f9-2737a0b23d0c	2025-01-10 08:54:42.073855+00
988	\N	\N	Inventory_Dewar	dewar	Inventory_Dewar	\N	\N	t	\N	2026-03-17 11:11:37.395377+00
989	309	{}	DLS-BI-0022	dewar	DLS-BI-0022	88962		f	bi23047-103-m06-0000989	2026-03-17 11:12:39.677754+00
990	311	{}	DLS-BI-1125	dewar	DLS-BI-1125	89901		f	bi23047-101-m05-0000990	2026-04-28 10:54:13.389735+00
991	312	{}	DLS-BI-0020	dewar	DLS-BI-0020	89902		f	bi23047-101-m05-0000991	2026-04-28 10:54:55.06228+00
992	313	{}	DLS-MX-0735	dewar	DLS-MX-0735	89903		f	bi23047-101-m05-0000992	2026-04-28 10:55:35.915618+00
\.


--
-- Data for Name: alembic_version; Type: TABLE DATA; Schema: public; Owner: sample_handling
--

COPY public.alembic_version (version_num) FROM stdin;
282c0c81f249
\.


--
-- Name: ContainerSlotOwnership_containerSlotOwnershipId_seq; Type: SEQUENCE SET; Schema: public; Owner: sample_handling
--

SELECT pg_catalog.setval('public."ContainerSlotOwnership_containerSlotOwnershipId_seq"', 1, false);


--
-- Name: Container_containerId_seq; Type: SEQUENCE SET; Schema: public; Owner: sample_handling
--

SELECT pg_catalog.setval('public."Container_containerId_seq"', 4141, true);


--
-- Name: PreSession_preSessionId_seq; Type: SEQUENCE SET; Schema: public; Owner: sample_handling
--

SELECT pg_catalog.setval('public."PreSession_preSessionId_seq"', 532, true);


--
-- Name: Sample_sampleId_seq; Type: SEQUENCE SET; Schema: public; Owner: sample_handling
--

SELECT pg_catalog.setval('public."Sample_sampleId_seq"', 3258, true);


--
-- Name: SessionType_sessionTypeId_seq; Type: SEQUENCE SET; Schema: public; Owner: sample_handling
--

SELECT pg_catalog.setval('public."SessionType_sessionTypeId_seq"', 1, false);


--
-- Name: Shipment_shipmentId_seq; Type: SEQUENCE SET; Schema: public; Owner: sample_handling
--

SELECT pg_catalog.setval('public."Shipment_shipmentId_seq"', 338, true);


--
-- Name: TopLevelContainer_topLevelContainerId_seq; Type: SEQUENCE SET; Schema: public; Owner: sample_handling
--

SELECT pg_catalog.setval('public."TopLevelContainer_topLevelContainerId_seq"', 1292, true);


--
-- Name: ContainerSlotOwnership ContainerSlotOwnership_pkey; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."ContainerSlotOwnership"
    ADD CONSTRAINT "ContainerSlotOwnership_pkey" PRIMARY KEY ("containerSlotOwnershipId");


--
-- Name: ContainerType ContainerType_externalId_key; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."ContainerType"
    ADD CONSTRAINT "ContainerType_externalId_key" UNIQUE ("externalId");


--
-- Name: ContainerType ContainerType_pkey; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."ContainerType"
    ADD CONSTRAINT "ContainerType_pkey" PRIMARY KEY ("containerTypeId");


--
-- Name: Container Container_externalId_key; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Container"
    ADD CONSTRAINT "Container_externalId_key" UNIQUE ("externalId");


--
-- Name: Container Container_pkey; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Container"
    ADD CONSTRAINT "Container_pkey" PRIMARY KEY ("containerId");


--
-- Name: ContainerSlotOwnership Container_slot_unique_owner; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."ContainerSlotOwnership"
    ADD CONSTRAINT "Container_slot_unique_owner" UNIQUE ("containerId", slot);


--
-- Name: Container Container_unique_location; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Container"
    ADD CONSTRAINT "Container_unique_location" UNIQUE (location, "parentId");


--
-- Name: Container Container_unique_name; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Container"
    ADD CONSTRAINT "Container_unique_name" UNIQUE (name, "shipmentId");


--
-- Name: Container Container_unique_registered_container; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Container"
    ADD CONSTRAINT "Container_unique_registered_container" UNIQUE ("registeredContainer", "shipmentId");


--
-- Name: PreSession PreSession_pkey; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."PreSession"
    ADD CONSTRAINT "PreSession_pkey" PRIMARY KEY ("preSessionId");


--
-- Name: Sample Sample_externalId_key; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Sample"
    ADD CONSTRAINT "Sample_externalId_key" UNIQUE ("externalId");


--
-- Name: Sample Sample_pkey; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Sample"
    ADD CONSTRAINT "Sample_pkey" PRIMARY KEY ("sampleId");


--
-- Name: Sample Sample_unique_location; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Sample"
    ADD CONSTRAINT "Sample_unique_location" UNIQUE (location, "containerId");


--
-- Name: Sample Sample_unique_sublocation; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Sample"
    ADD CONSTRAINT "Sample_unique_sublocation" UNIQUE ("subLocation", "shipmentId");


--
-- Name: SessionType SessionType_pkey; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."SessionType"
    ADD CONSTRAINT "SessionType_pkey" PRIMARY KEY ("sessionTypeId");


--
-- Name: Shipment Shipment_externalId_key; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Shipment"
    ADD CONSTRAINT "Shipment_externalId_key" UNIQUE ("externalId");


--
-- Name: Shipment Shipment_pkey; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Shipment"
    ADD CONSTRAINT "Shipment_pkey" PRIMARY KEY ("shipmentId");


--
-- Name: TopLevelContainer TopLevelContainer_externalId_key; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."TopLevelContainer"
    ADD CONSTRAINT "TopLevelContainer_externalId_key" UNIQUE ("externalId");


--
-- Name: TopLevelContainer TopLevelContainer_name_shipmentId_key; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."TopLevelContainer"
    ADD CONSTRAINT "TopLevelContainer_name_shipmentId_key" UNIQUE (name, "shipmentId");


--
-- Name: TopLevelContainer TopLevelContainer_pkey; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."TopLevelContainer"
    ADD CONSTRAINT "TopLevelContainer_pkey" PRIMARY KEY ("topLevelContainerId");


--
-- Name: TopLevelContainer TopLevelContainer_unique_barCode; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."TopLevelContainer"
    ADD CONSTRAINT "TopLevelContainer_unique_barCode" UNIQUE ("shipmentId", "barCode");


--
-- Name: TopLevelContainer TopLevelContainer_unique_code; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."TopLevelContainer"
    ADD CONSTRAINT "TopLevelContainer_unique_code" UNIQUE ("shipmentId", code);


--
-- Name: alembic_version alembic_version_pkc; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public.alembic_version
    ADD CONSTRAINT alembic_version_pkc PRIMARY KEY (version_num);


--
-- Name: SampleParentChild parent_child_pk; Type: CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."SampleParentChild"
    ADD CONSTRAINT parent_child_pk PRIMARY KEY ("parentId", "childId");


--
-- Name: ix_ContainerSlotOwnership_containerId; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE INDEX "ix_ContainerSlotOwnership_containerId" ON public."ContainerSlotOwnership" USING btree ("containerId");


--
-- Name: ix_ContainerType_containerTypeId; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE INDEX "ix_ContainerType_containerTypeId" ON public."ContainerType" USING btree ("containerTypeId");


--
-- Name: ix_Container_containerId; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE INDEX "ix_Container_containerId" ON public."Container" USING btree ("containerId");


--
-- Name: ix_Container_shipmentId; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE INDEX "ix_Container_shipmentId" ON public."Container" USING btree ("shipmentId");


--
-- Name: ix_Container_topLevelContainerId; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE INDEX "ix_Container_topLevelContainerId" ON public."Container" USING btree ("topLevelContainerId");


--
-- Name: ix_PreSession_preSessionId; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE INDEX "ix_PreSession_preSessionId" ON public."PreSession" USING btree ("preSessionId");


--
-- Name: ix_PreSession_shipmentId; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE UNIQUE INDEX "ix_PreSession_shipmentId" ON public."PreSession" USING btree ("shipmentId");


--
-- Name: ix_SampleParentChild_childId; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE INDEX "ix_SampleParentChild_childId" ON public."SampleParentChild" USING btree ("childId");


--
-- Name: ix_SampleParentChild_parentId; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE INDEX "ix_SampleParentChild_parentId" ON public."SampleParentChild" USING btree ("parentId");


--
-- Name: ix_Sample_containerId; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE INDEX "ix_Sample_containerId" ON public."Sample" USING btree ("containerId");


--
-- Name: ix_Sample_sampleId; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE INDEX "ix_Sample_sampleId" ON public."Sample" USING btree ("sampleId");


--
-- Name: ix_Sample_shipmentId; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE INDEX "ix_Sample_shipmentId" ON public."Sample" USING btree ("shipmentId");


--
-- Name: ix_SessionType_name; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE UNIQUE INDEX "ix_SessionType_name" ON public."SessionType" USING btree (name);


--
-- Name: ix_SessionType_sessionTypeId; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE INDEX "ix_SessionType_sessionTypeId" ON public."SessionType" USING btree ("sessionTypeId");


--
-- Name: ix_Shipment_proposalCode; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE INDEX "ix_Shipment_proposalCode" ON public."Shipment" USING btree ("proposalCode");


--
-- Name: ix_Shipment_proposalNumber; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE INDEX "ix_Shipment_proposalNumber" ON public."Shipment" USING btree ("proposalNumber");


--
-- Name: ix_Shipment_shipmentId; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE INDEX "ix_Shipment_shipmentId" ON public."Shipment" USING btree ("shipmentId");


--
-- Name: ix_Shipment_visitNumber; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE INDEX "ix_Shipment_visitNumber" ON public."Shipment" USING btree ("visitNumber");


--
-- Name: ix_TopLevelContainer_shipmentId; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE INDEX "ix_TopLevelContainer_shipmentId" ON public."TopLevelContainer" USING btree ("shipmentId");


--
-- Name: ix_TopLevelContainer_topLevelContainerId; Type: INDEX; Schema: public; Owner: sample_handling
--

CREATE INDEX "ix_TopLevelContainer_topLevelContainerId" ON public."TopLevelContainer" USING btree ("topLevelContainerId");


--
-- Name: ContainerSlotOwnership ContainerSlotOwnership_containerId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."ContainerSlotOwnership"
    ADD CONSTRAINT "ContainerSlotOwnership_containerId_fkey" FOREIGN KEY ("containerId") REFERENCES public."Container"("containerId");


--
-- Name: Container Container_parentId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Container"
    ADD CONSTRAINT "Container_parentId_fkey" FOREIGN KEY ("parentId") REFERENCES public."Container"("containerId") ON DELETE SET NULL;


--
-- Name: Container Container_shipmentId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Container"
    ADD CONSTRAINT "Container_shipmentId_fkey" FOREIGN KEY ("shipmentId") REFERENCES public."Shipment"("shipmentId");


--
-- Name: Container Container_topLevelContainerId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Container"
    ADD CONSTRAINT "Container_topLevelContainerId_fkey" FOREIGN KEY ("topLevelContainerId") REFERENCES public."TopLevelContainer"("topLevelContainerId") ON DELETE SET NULL;


--
-- Name: Container Container_type_fkey; Type: FK CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Container"
    ADD CONSTRAINT "Container_type_fkey" FOREIGN KEY (type) REFERENCES public."ContainerType"("containerTypeId");


--
-- Name: PreSession PreSession_shipmentId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."PreSession"
    ADD CONSTRAINT "PreSession_shipmentId_fkey" FOREIGN KEY ("shipmentId") REFERENCES public."Shipment"("shipmentId");


--
-- Name: SampleParentChild SampleParentChild_childId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."SampleParentChild"
    ADD CONSTRAINT "SampleParentChild_childId_fkey" FOREIGN KEY ("childId") REFERENCES public."Sample"("sampleId");


--
-- Name: SampleParentChild SampleParentChild_parentId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."SampleParentChild"
    ADD CONSTRAINT "SampleParentChild_parentId_fkey" FOREIGN KEY ("parentId") REFERENCES public."Sample"("sampleId");


--
-- Name: Sample Sample_containerId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Sample"
    ADD CONSTRAINT "Sample_containerId_fkey" FOREIGN KEY ("containerId") REFERENCES public."Container"("containerId") ON DELETE SET NULL;


--
-- Name: Sample Sample_shipmentId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Sample"
    ADD CONSTRAINT "Sample_shipmentId_fkey" FOREIGN KEY ("shipmentId") REFERENCES public."Shipment"("shipmentId");


--
-- Name: Shipment Shipment_sessionTypeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."Shipment"
    ADD CONSTRAINT "Shipment_sessionTypeId_fkey" FOREIGN KEY ("sessionTypeId") REFERENCES public."SessionType"("sessionTypeId");


--
-- Name: TopLevelContainer TopLevelContainer_shipmentId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: sample_handling
--

ALTER TABLE ONLY public."TopLevelContainer"
    ADD CONSTRAINT "TopLevelContainer_shipmentId_fkey" FOREIGN KEY ("shipmentId") REFERENCES public."Shipment"("shipmentId");


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: sample_handling
--

REVOKE USAGE ON SCHEMA public FROM PUBLIC;
GRANT ALL ON SCHEMA public TO PUBLIC;


--
-- PostgreSQL database dump complete
--

\unrestrict vmDawfFGFUjOWUDnpUE7qGRBQGneccm9uCHUcZdFwyzMOIdx5w6dJVLvXfBgsiD

