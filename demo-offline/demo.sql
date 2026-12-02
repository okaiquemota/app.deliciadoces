--
-- PostgreSQL database dump
--


-- Dumped from database version 16.15 (Ubuntu 16.15-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.15 (Ubuntu 16.15-0ubuntu0.24.04.1)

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

--
-- Name: FormaPagamento; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."FormaPagamento" AS ENUM (
    'DINHEIRO',
    'PIX',
    'CARTAO_DEBITO',
    'CARTAO_CREDITO'
);


--
-- Name: PapelUsuario; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."PapelUsuario" AS ENUM (
    'ADMIN',
    'OPERADOR'
);


--
-- Name: TipoCategoria; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."TipoCategoria" AS ENUM (
    'CUSTO_OPERACIONAL',
    'RETIRADA_PESSOAL'
);


--
-- Name: TipoMovimentacao; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."TipoMovimentacao" AS ENUM (
    'ENTRADA_COMPRA',
    'ENTRADA_PRODUCAO',
    'SAIDA_PRODUCAO',
    'SAIDA_VENDA',
    'PERDA',
    'AJUSTE'
);


--
-- Name: UnidadeMedida; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."UnidadeMedida" AS ENUM (
    'G',
    'KG',
    'ML',
    'L',
    'UNIDADE',
    'PACOTE',
    'LATA',
    'CAIXA'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: _prisma_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public._prisma_migrations (
    id character varying(36) NOT NULL,
    checksum character varying(64) NOT NULL,
    finished_at timestamp with time zone,
    migration_name character varying(255) NOT NULL,
    logs text,
    rolled_back_at timestamp with time zone,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    applied_steps_count integer DEFAULT 0 NOT NULL
);


--
-- Name: categorias_despesa; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categorias_despesa (
    id text NOT NULL,
    nome text NOT NULL,
    tipo public."TipoCategoria" DEFAULT 'CUSTO_OPERACIONAL'::public."TipoCategoria" NOT NULL,
    ativo boolean DEFAULT true NOT NULL,
    "criadoEm" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: despesas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.despesas (
    id text NOT NULL,
    data timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    descricao text NOT NULL,
    valor numeric(10,2) NOT NULL,
    "categoriaId" text NOT NULL,
    "formaPagamento" public."FormaPagamento",
    recorrente boolean DEFAULT false NOT NULL,
    fornecedor text,
    "usuarioId" text,
    "criadoEm" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "editadoEm" timestamp(3) without time zone NOT NULL
);


--
-- Name: fechamentos_diarios; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.fechamentos_diarios (
    id text NOT NULL,
    data date NOT NULL,
    "saldoInicial" numeric(10,2) DEFAULT 0 NOT NULL,
    "totalEntradas" numeric(10,2) DEFAULT 0 NOT NULL,
    "totalSaidas" numeric(10,2) DEFAULT 0 NOT NULL,
    "saldoCalculado" numeric(10,2) DEFAULT 0 NOT NULL,
    "saldoConferido" numeric(10,2),
    diferenca numeric(10,2),
    observacao text,
    "usuarioId" text,
    "criadoEm" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "editadoEm" timestamp(3) without time zone NOT NULL
);


--
-- Name: ficha_tecnica_itens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ficha_tecnica_itens (
    id text NOT NULL,
    "produtoId" text NOT NULL,
    "insumoId" text NOT NULL,
    quantidade numeric(12,3) NOT NULL
);


--
-- Name: insumos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.insumos (
    id text NOT NULL,
    nome text NOT NULL,
    unidade public."UnidadeMedida" NOT NULL,
    "quantidadeAtual" numeric(12,3) DEFAULT 0 NOT NULL,
    "estoqueMinimo" numeric(12,3) DEFAULT 0 NOT NULL,
    "custoUnitario" numeric(12,4) DEFAULT 0 NOT NULL,
    "controlaValidade" boolean DEFAULT false NOT NULL,
    "fornecedorPadrao" text,
    ativo boolean DEFAULT true NOT NULL,
    "criadoEm" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "editadoEm" timestamp(3) without time zone NOT NULL
);


--
-- Name: itens_venda; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.itens_venda (
    id text NOT NULL,
    "vendaId" text NOT NULL,
    "produtoId" text NOT NULL,
    quantidade numeric(12,3) NOT NULL,
    "precoUnitario" numeric(10,2) NOT NULL,
    subtotal numeric(10,2) NOT NULL
);


--
-- Name: movimentacoes_estoque; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.movimentacoes_estoque (
    id text NOT NULL,
    data timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    tipo public."TipoMovimentacao" NOT NULL,
    "insumoId" text,
    "produtoId" text,
    quantidade numeric(12,3) NOT NULL,
    "custoUnitario" numeric(12,4),
    validade timestamp(3) without time zone,
    motivo text,
    "vendaId" text,
    "producaoId" text,
    "despesaId" text,
    "usuarioId" text,
    "criadoEm" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "loteId" text
);


--
-- Name: producoes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.producoes (
    id text NOT NULL,
    data timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "produtoId" text NOT NULL,
    quantidade numeric(12,3) NOT NULL,
    "custoEstimado" numeric(10,2),
    observacao text,
    "usuarioId" text,
    "criadoEm" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "editadoEm" timestamp(3) without time zone NOT NULL
);


--
-- Name: produtos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.produtos (
    id text NOT NULL,
    nome text NOT NULL,
    "precoVenda" numeric(10,2) NOT NULL,
    unidade public."UnidadeMedida" DEFAULT 'UNIDADE'::public."UnidadeMedida" NOT NULL,
    "quantidadeAtual" numeric(12,3) DEFAULT 0 NOT NULL,
    "estoqueMinimo" numeric(12,3) DEFAULT 0 NOT NULL,
    "rendimentoReceita" integer,
    ativo boolean DEFAULT true NOT NULL,
    "criadoEm" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "editadoEm" timestamp(3) without time zone NOT NULL
);


--
-- Name: usuarios; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuarios (
    id text NOT NULL,
    nome text NOT NULL,
    email text NOT NULL,
    "senhaHash" text NOT NULL,
    papel public."PapelUsuario" DEFAULT 'ADMIN'::public."PapelUsuario" NOT NULL,
    ativo boolean DEFAULT true NOT NULL,
    "criadoEm" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "editadoEm" timestamp(3) without time zone NOT NULL
);


--
-- Name: vendas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.vendas (
    id text NOT NULL,
    data timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    subtotal numeric(10,2) NOT NULL,
    desconto numeric(10,2) DEFAULT 0 NOT NULL,
    total numeric(10,2) NOT NULL,
    "formaPagamento" public."FormaPagamento" NOT NULL,
    "clienteNome" text,
    observacao text,
    cancelada boolean DEFAULT false NOT NULL,
    "usuarioId" text,
    "criadoEm" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "editadoEm" timestamp(3) without time zone NOT NULL
);


--
-- Data for Name: _prisma_migrations; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public._prisma_migrations VALUES
	('c326a57f-b0c9-445f-8f90-692f7e6c6839', '679575f57c515abcb96d05e0cf5ec9b2fdf41b7201f878502d0a93e8a21fc952', '2026-12-02 17:09:46.637998+00', '20260914165532_init', NULL, NULL, '2026-12-02 17:09:46.565425+00', 1),
	('50f519d2-85b0-4a76-9056-282376f2c4f6', 'fbf1c1bbacf48d77e02cdb24a2bc34f7716c7590e8dcf2f3754a99e60935ce04', '2026-12-02 17:09:46.650749+00', '20261108200000_manter_banco_ativo', NULL, NULL, '2026-12-02 17:09:46.638991+00', 1),
	('73e2b53c-565f-4aa6-9fcf-d668b74c585e', '6ebdc286d393cdbe0f01e225fb3d4c46a5eb45a821672891bf2719e0adf8c518', '2026-12-02 17:09:46.65639+00', '20261124000000_descarte_de_lote', NULL, NULL, '2026-12-02 17:09:46.651443+00', 1);


--
-- Data for Name: categorias_despesa; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.categorias_despesa VALUES
	('91de26e7-69f5-4faf-97be-53db36dd3d3c', 'Retirada pessoal', 'RETIRADA_PESSOAL', true, '2026-12-02 17:09:47.111'),
	('0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'Diversos', 'CUSTO_OPERACIONAL', true, '2026-12-02 17:09:47.104');


--
-- Data for Name: despesas; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.despesas VALUES
	('5d16b3a8-eadd-4053-978d-7575c718a8c2', '2026-11-10 13:11:00', 'Compra do mês no Atacadão', 486.90, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'CARTAO_DEBITO', false, 'Atacadão', 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.545', '2026-12-02 17:09:47.545'),
	('9e2a5f31-754c-46ac-a268-b7223d16d8fc', '2026-11-10 11:25:00', 'Fruta na Ceasa', 93.00, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'PIX', false, 'Ceasa', 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.551', '2026-12-02 17:09:47.551'),
	('d10659a9-468f-4bbb-bc13-a53aa7874e9c', '2026-11-10 19:35:00', 'Conta de luz', 238.47, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'PIX', true, 'CPFL', 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.771', '2026-12-02 17:09:47.771'),
	('91d53393-2339-494b-805d-2fab63b69ae3', '2026-11-12 13:10:00', 'Compra de ingredientes', 1001.60, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'CARTAO_DEBITO', false, 'Atacadão', 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.045', '2026-12-02 17:09:48.045'),
	('c647364b-e0bf-45cd-9052-0523366c3289', '2026-11-12 19:05:00', 'Internet', 99.90, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'PIX', true, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.207', '2026-12-02 17:09:48.207'),
	('77ac0c69-4691-413b-bed0-f123ea8bf06e', '2026-11-13 11:29:00', 'Fruta na Ceasa', 36.00, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'PIX', false, 'Ceasa', 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.223', '2026-12-02 17:09:48.223'),
	('4a326e5b-3e79-4a7e-aab9-9544eb09f51f', '2026-11-14 19:43:00', 'Gás de cozinha (P13)', 125.00, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'PIX', false, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.523', '2026-12-02 17:09:48.523'),
	('2488ab6b-145a-4491-9240-5f0bd3c74b6a', '2026-11-14 21:51:00', 'Diária da ajudante', 120.00, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'PIX', false, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.526', '2026-12-02 17:09:48.526'),
	('33efdd4f-9c11-4d1b-b500-6e767e499085', '2026-11-16 13:18:00', 'Compra de ingredientes', 301.70, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'CARTAO_DEBITO', false, 'Atacadão', 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.583', '2026-12-02 17:09:48.583'),
	('d7b8a834-50cb-45af-9e0d-8b9696fb1857', '2026-11-17 11:59:00', 'Fruta na Ceasa', 34.00, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'PIX', false, 'Ceasa', 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.601', '2026-12-02 17:09:48.601'),
	('e6270017-d3de-4278-a814-56087e3fe943', '2026-11-17 15:41:00', 'Mercado de casa', 212.40, '91de26e7-69f5-4faf-97be-53db36dd3d3c', 'PIX', false, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.715', '2026-12-02 17:09:48.715'),
	('801cc4ac-41be-4f1f-8167-aa29594fd93d', '2026-11-19 13:35:00', 'Compra de ingredientes', 370.04, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'CARTAO_DEBITO', false, 'Atacadão', 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.841', '2026-12-02 17:09:48.841'),
	('7a93dd97-13e7-4b4b-887c-bfe5cc7f0f70', '2026-11-20 11:59:00', 'Fruta na Ceasa', 41.00, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'DINHEIRO', false, 'Ceasa', 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.965', '2026-12-02 17:09:48.965'),
	('da3aa331-ca79-4113-a901-9a41045ea40d', '2026-11-20 19:49:00', 'Fitas e etiquetas', 42.50, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'PIX', false, 'Casa do Confeiteiro', 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.101', '2026-12-02 17:09:49.101'),
	('1a6a417f-3f66-4afc-bccf-0bb560062313', '2026-11-21 21:16:00', 'Diária da ajudante', 120.00, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'DINHEIRO', false, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.262', '2026-12-02 17:09:49.262'),
	('e4c5a4fa-def5-4758-ab7c-27a99a78fdd2', '2026-11-23 13:05:00', 'Compra de ingredientes', 324.66, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'CARTAO_DEBITO', false, 'Atacadão', 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.309', '2026-12-02 17:09:49.309'),
	('2fb0e64f-7a28-4083-835c-23f2629af1d6', '2026-11-24 16:43:00', 'Farmácia', 64.90, '91de26e7-69f5-4faf-97be-53db36dd3d3c', 'PIX', false, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.456', '2026-12-02 17:09:49.456'),
	('5bab22da-cb62-4e2a-98e0-1b28d79b0509', '2026-11-27 11:32:00', 'Fruta na Ceasa', 32.00, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'DINHEIRO', false, 'Ceasa', 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.695', '2026-12-02 17:09:49.695'),
	('b9f058b1-8ba9-47b9-b796-f7571a0a517e', '2026-11-28 19:08:00', 'Gás de cozinha (P13)', 125.00, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'DINHEIRO', false, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.944', '2026-12-02 17:09:49.944'),
	('a1c7f0b8-88be-4651-936b-d8cd1f22b4d3', '2026-11-28 21:41:00', 'Diária da ajudante', 120.00, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'DINHEIRO', false, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.947', '2026-12-02 17:09:49.947'),
	('c5ff7236-184e-4039-96b1-c0b5f76c02c9', '2026-11-30 13:29:00', 'Compra de ingredientes', 89.40, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'CARTAO_DEBITO', false, 'Atacadão', 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50', '2026-12-02 17:09:50'),
	('f76db5b5-b8b5-4589-bfc7-ef5fe003b229', '2026-12-01 12:40:00', 'Leite condensado em promoção', 70.80, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'PIX', false, 'Savegnago', 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.014', '2026-12-02 17:09:50.014'),
	('fa07f958-139b-42e5-a564-a9dbeec1bc0b', '2026-12-01 22:36:00', 'Mercado de casa', 150.00, '91de26e7-69f5-4faf-97be-53db36dd3d3c', 'DINHEIRO', false, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.153', '2026-12-02 17:09:50.153'),
	('0d14ebf9-b70c-4377-9085-aaeaaadc6843', '2026-12-02 10:52:00', 'Morango na Ceasa', 36.00, '0319d3e7-7da3-4c41-9a4f-9119dada98fd', 'PIX', false, 'Ceasa', 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.239', '2026-12-02 17:09:50.239');


--
-- Data for Name: fechamentos_diarios; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.fechamentos_diarios VALUES
	('957f16e9-98a1-4827-a82d-0304d6ad2043', '2026-11-10', 0.00, 50.00, 0.00, 50.00, 50.00, 0.00, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.787', '2026-12-02 17:09:47.787'),
	('777fad16-7c6a-4564-8242-f71ee9c78ed5', '2026-11-11', 50.00, 0.00, 0.00, 50.00, 50.00, 0.00, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.969', '2026-12-02 17:09:47.969'),
	('912d3e19-1f48-4a4d-89a2-30e70b85c48e', '2026-11-12', 50.00, 92.00, 0.00, 142.00, 140.00, -2.00, 'Faltou troco, conferir', 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.214', '2026-12-02 17:09:48.214'),
	('462fc1e4-8a0b-48e4-ba98-9980880a4734', '2026-11-13', 140.00, 184.00, 0.00, 324.00, 324.00, 0.00, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.379', '2026-12-02 17:09:48.379'),
	('083651b9-6b91-4cf0-9ebd-443ada3da597', '2026-11-14', 324.00, 105.50, 0.00, 429.50, 429.50, 0.00, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.533', '2026-12-02 17:09:48.533'),
	('d158f632-28b4-4bff-98cb-a55f1460b6aa', '2026-11-15', 429.50, 0.00, 0.00, 429.50, 429.50, 0.00, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.561', '2026-12-02 17:09:48.561'),
	('c3f351a7-fc9e-4fb3-b173-2fb3f3992b46', '2026-11-16', 429.50, 0.00, 0.00, 429.50, 429.50, 0.00, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.587', '2026-12-02 17:09:48.587'),
	('f802052d-321a-432e-a315-a955dddfa507', '2026-11-17', 429.50, 58.00, 0.00, 487.50, 487.50, 0.00, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.721', '2026-12-02 17:09:48.721'),
	('cf8754fd-e1e1-44af-84b1-91b8f83a4240', '2026-11-18', 487.50, 30.00, 0.00, 517.50, 517.50, 0.00, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.81', '2026-12-02 17:09:48.81'),
	('c6e242c9-35c0-4374-b47d-0bcb88265e9c', '2026-11-19', 517.50, 0.00, 0.00, 517.50, 517.50, 0.00, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.948', '2026-12-02 17:09:48.948'),
	('0770e1a7-c576-4297-a1ec-8ac85e919767', '2026-11-20', 517.50, 181.50, 41.00, 658.00, 658.00, 0.00, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.107', '2026-12-02 17:09:49.107'),
	('ed61118a-fa02-4c67-99f7-90200893f32f', '2026-11-21', 658.00, 94.00, 120.00, 632.00, 632.00, 0.00, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.267', '2026-12-02 17:09:49.267'),
	('c02d4202-dc7a-434b-82a9-91c59e547394', '2026-11-22', 632.00, 30.00, 0.00, 662.00, 662.00, 0.00, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.289', '2026-12-02 17:09:49.289'),
	('cad22296-2f7e-4df6-b66e-10c84f9f768b', '2026-11-23', 662.00, 0.00, 0.00, 662.00, 662.00, 0.00, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.314', '2026-12-02 17:09:49.314'),
	('00815dcb-850b-45a9-bb17-930aa360ac10', '2026-11-24', 662.00, 62.00, 0.00, 724.00, 723.50, -0.50, 'Faltou troco, conferir', 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.465', '2026-12-02 17:09:49.465'),
	('4b62ed22-5c27-419f-a991-33b4026689da', '2026-11-25', 723.50, 0.00, 0.00, 723.50, 723.50, 0.00, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.571', '2026-12-02 17:09:49.571'),
	('e36b6610-576a-4f7a-89df-58f8bcd8a519', '2026-11-26', 723.50, 9.00, 0.00, 732.50, 732.00, -0.50, 'Faltou troco, conferir', 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.68', '2026-12-02 17:09:49.68'),
	('5db01ea6-101b-47c5-920a-ed67dbc14f8d', '2026-11-27', 732.00, 9.00, 32.00, 709.00, 709.25, 0.25, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.829', '2026-12-02 17:09:49.829'),
	('e17d45b1-82ea-4eec-9eb4-cb48e81254b5', '2026-11-28', 709.25, 120.00, 245.00, 584.25, 584.25, 0.00, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.953', '2026-12-02 17:09:49.953'),
	('d2c1538b-ef59-4abf-bb69-74b38835f7c7', '2026-11-29', 584.25, 27.00, 0.00, 611.25, 606.25, -5.00, 'Faltou troco, conferir', 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.983', '2026-12-02 17:09:49.983'),
	('78f5ca91-a2fb-4a97-8b58-67862f7aa9b6', '2026-11-30', 606.25, 0.00, 0.00, 606.25, 606.25, 0.00, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.006', '2026-12-02 17:09:50.006'),
	('1aa68a88-90e4-40f6-84f3-10161d277913', '2026-12-01', 606.25, 0.00, 150.00, 456.25, 456.25, 0.00, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.158', '2026-12-02 17:09:50.158');


--
-- Data for Name: ficha_tecnica_itens; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.ficha_tecnica_itens VALUES
	('6dd95ebc-ca26-4e26-9b38-9bf5d20ceeef', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', 1.000),
	('cebd3a61-a063-49a1-b2cf-73c7cbc99b5a', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', '036f2b18-112e-45e1-8aca-26f51072e4f6', 0.050),
	('38bd4cd7-9eec-49fe-9ee9-9475d5d2dd90', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', 0.020),
	('7309b16b-cebe-4f31-a9ed-7c9d91abf2d0', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', '2c18e42a-63af-4e58-8e5c-0a5a5c228cd1', 0.100),
	('730f6697-a529-4d07-b2b3-5530fd8ee264', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', '3457dc7e-910e-43c7-8156-0936102e4593', 0.300),
	('d8e5a1ed-f05f-418a-9887-82b18ebdd775', '0ec82b25-364f-40ff-b87d-6bc40600211e', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', 1.000),
	('b1dabbf3-488c-47a6-8746-272c6c4bc128', '0ec82b25-364f-40ff-b87d-6bc40600211e', '2c6e6888-2b74-4ca0-9418-bc526decd9f2', 0.060),
	('d0da523f-4a39-4f3c-b370-87f00b040543', '0ec82b25-364f-40ff-b87d-6bc40600211e', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', 0.020),
	('7ce633e9-f7f7-412b-999b-1b56fed9e661', '0ec82b25-364f-40ff-b87d-6bc40600211e', '3457dc7e-910e-43c7-8156-0936102e4593', 0.300),
	('4ada5b7e-62b8-4de3-bd9e-47b19beb0695', '8f0541c7-c105-4c81-a7cf-731ec5cede91', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', 1.000),
	('a89603ac-067d-49ab-8be4-a84fa04bab74', '8f0541c7-c105-4c81-a7cf-731ec5cede91', '09a7884f-c7b2-4136-b951-3a6eb116fa19', 0.080),
	('2c9b7e10-0ed8-4766-aac7-b5b4795cef17', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', 0.020),
	('5c6cf561-abd0-42f0-98b3-2151dae5bcc1', '8f0541c7-c105-4c81-a7cf-731ec5cede91', '3457dc7e-910e-43c7-8156-0936102e4593', 0.300),
	('a0a2058d-eef7-4f1f-bb19-b6e2b1110632', '82673d46-1454-4399-ad8a-369818f9a188', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', 0.600),
	('f0809dbf-6f09-480d-9b38-1d149b594a86', '82673d46-1454-4399-ad8a-369818f9a188', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', 1.000),
	('e2f8664a-a243-4ab5-aa64-beead287107f', '82673d46-1454-4399-ad8a-369818f9a188', '930a81b0-3e93-4d6a-843e-f4eb182fe825', 0.500),
	('284c42e5-4395-45b8-a2c1-85759d0dda9e', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', 2.000),
	('f03649db-5a13-4c6b-b4b0-d715ab0dc0cc', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', 2.000),
	('edbb1419-4fa9-4a86-8714-0ad922e71c73', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', 0.400),
	('09a7b459-153a-4c43-ba65-fccad6d348d5', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', 0.200),
	('e6b41554-e664-4e0d-b920-ac8e5043b89a', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', 6.000),
	('ecb08955-e771-4aea-8074-eb5cbe470b4f', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', '9646ddd5-2688-4ada-8289-1af269562d63', 0.600),
	('45238338-0053-4e36-b122-f4e7d203b7ea', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', 0.300),
	('893ec47f-9f8f-4568-b940-2d721d1c0a71', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', 1.000),
	('7b608c72-a82c-4e83-9c86-1e30231ebc2c', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', 6.000),
	('a9d5416f-1ff1-4ace-bfc4-f5a3abb2f284', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', 0.300),
	('425ce823-3f1f-4f76-99c5-4ca78476588c', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', '7138727a-e386-4081-ab97-469e3b12a642', 4.000),
	('37d58872-ed02-4d74-a85b-a636a4ab0736', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', '930a81b0-3e93-4d6a-843e-f4eb182fe825', 0.250),
	('12ff055e-6c30-4a27-9b1a-46f804dc3446', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', 2.000),
	('f5af0011-0673-463d-b1bf-bd79bc5154d4', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', 2.000),
	('2561e489-8270-4415-8147-be0c9f2bea76', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', '036f2b18-112e-45e1-8aca-26f51072e4f6', 0.080),
	('43c9e305-4506-4dca-b508-ac745493d873', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 'f8731655-bf06-4a3e-b2bf-1f07ff49b9e5', 10.000),
	('01eae5f1-cded-4d11-82e3-822306206f2b', 'f6cc591e-1b83-432b-abe3-da5892336968', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', 0.300),
	('b7e19ed9-99fc-4dc4-88ed-1ed7902c847c', 'f6cc591e-1b83-432b-abe3-da5892336968', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', 0.200),
	('5873b2a8-6265-4d67-ac4b-2a94d124904f', 'f6cc591e-1b83-432b-abe3-da5892336968', '7138727a-e386-4081-ab97-469e3b12a642', 4.000),
	('ba626ed4-5f81-4aea-bb4d-3375a6b5f854', 'f6cc591e-1b83-432b-abe3-da5892336968', '930a81b0-3e93-4d6a-843e-f4eb182fe825', 0.300),
	('82596c7f-951b-4e9b-b275-370b233ef46c', 'f6cc591e-1b83-432b-abe3-da5892336968', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', 0.150);


--
-- Data for Name: insumos; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.insumos VALUES
	('5417a595-733a-4196-ab6c-a09f1e5bcdb5', 'Leite condensado', 'LATA', 30.000, 12.000, 6.4900, true, 'Atacadão', true, '2026-12-02 17:09:47.343', '2026-12-02 17:09:50.244'),
	('26c97cb8-a5bf-4de7-ac74-922ff75d92a6', 'Creme de leite', 'LATA', 23.000, 8.000, 3.7900, true, 'Atacadão', true, '2026-12-02 17:09:47.347', '2026-12-02 17:09:50.248'),
	('036f2b18-112e-45e1-8aca-26f51072e4f6', 'Chocolate em pó 50%', 'KG', 2.760, 1.000, 38.0000, true, 'Casa do Confeiteiro', true, '2026-12-02 17:09:47.35', '2026-12-02 17:09:50.251'),
	('0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', 'Chocolate ao leite (barra)', 'KG', 2.900, 2.000, 45.9000, true, 'Casa do Confeiteiro', true, '2026-12-02 17:09:47.353', '2026-12-02 17:09:50.256'),
	('2c6e6888-2b74-4ca0-9418-bc526decd9f2', 'Leite em pó', 'KG', 2.980, 1.000, 52.0000, true, 'Atacadão', true, '2026-12-02 17:09:47.355', '2026-12-02 17:09:50.259'),
	('09a7884f-c7b2-4136-b951-3a6eb116fa19', 'Coco ralado', 'KG', 0.880, 1.500, 36.0000, true, 'Casa do Confeiteiro', true, '2026-12-02 17:09:47.359', '2026-12-02 17:09:50.262'),
	('e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', 'Manteiga', 'KG', 2.280, 1.000, 48.0000, true, 'Atacadão', true, '2026-12-02 17:09:47.362', '2026-12-02 17:09:50.265'),
	('2c18e42a-63af-4e58-8e5c-0a5a5c228cd1', 'Chocolate granulado', 'KG', 2.800, 1.000, 24.0000, false, 'Casa do Confeiteiro', true, '2026-12-02 17:09:47.364', '2026-12-02 17:09:50.267'),
	('b9e4efcc-1c92-495b-93f5-ccceeea166d7', 'Morango', 'KG', 4.000, 2.000, 18.0000, true, 'Ceasa', true, '2026-12-02 17:09:47.366', '2026-12-02 17:09:50.27'),
	('9646ddd5-2688-4ada-8289-1af269562d63', 'Uva verde', 'KG', 0.100, 1.000, 14.0000, true, 'Ceasa', true, '2026-12-02 17:09:47.367', '2026-12-02 17:09:50.273'),
	('930a81b0-3e93-4d6a-843e-f4eb182fe825', 'Açúcar refinado', 'KG', 10.800, 5.000, 4.5900, false, 'Atacadão', true, '2026-12-02 17:09:47.37', '2026-12-02 17:09:50.277'),
	('fc5f5305-06bc-4191-b4b4-a98a91ab4e39', 'Farinha de trigo', 'KG', 5.500, 2.000, 5.2000, true, 'Atacadão', true, '2026-12-02 17:09:47.371', '2026-12-02 17:09:50.28'),
	('7138727a-e386-4081-ab97-469e3b12a642', 'Ovos', 'UNIDADE', 92.000, 24.000, 0.8000, true, 'Granja Santa Cruz', true, '2026-12-02 17:09:47.373', '2026-12-02 17:09:50.282'),
	('3457dc7e-910e-43c7-8156-0936102e4593', 'Forminha nº 4 (pct 100)', 'PACOTE', 10.200, 3.000, 6.9000, false, 'Casa do Confeiteiro', true, '2026-12-02 17:09:47.376', '2026-12-02 17:09:50.285'),
	('4f464fdb-16f9-44c3-86e2-da6179b7ed26', 'Copo com tampa 300 ml', 'UNIDADE', 80.000, 30.000, 1.1000, false, 'Casa do Confeiteiro', true, '2026-12-02 17:09:47.378', '2026-12-02 17:09:50.293'),
	('f8731655-bf06-4a3e-b2bf-1f07ff49b9e5', 'Pote com tampa 250 ml', 'UNIDADE', 120.000, 30.000, 0.9500, false, 'Casa do Confeiteiro', true, '2026-12-02 17:09:47.38', '2026-12-02 17:09:50.296');


--
-- Data for Name: itens_venda; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.itens_venda VALUES
	('e146fdef-7246-4cf6-9bc2-eb0e9ef01f84', '2f519863-db5f-406c-bdcd-9a441c3016b9', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, 14.00, 14.00),
	('21966ce4-abcd-45f8-9bf2-28956e5c2cc2', '2f519863-db5f-406c-bdcd-9a441c3016b9', '82673d46-1454-4399-ad8a-369818f9a188', 3.000, 12.00, 36.00),
	('9b7a7827-f3ae-47d1-80fa-a4c116ea9e51', '71c3b7a5-bf79-4745-ae01-3ca630cae338', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, 14.00, 14.00),
	('e41f6f4a-c488-48ed-82e8-bda1d8519d11', '71c3b7a5-bf79-4745-ae01-3ca630cae338', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 6.000, 3.00, 18.00),
	('2cf8f6c9-e18e-4db8-b102-01c245642dda', 'b03674d5-a823-4b1c-b758-ed7c83b7340b', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 6.000, 3.00, 18.00),
	('a9b4373a-069e-4624-a75d-a4a903ce1e4a', 'b03674d5-a823-4b1c-b758-ed7c83b7340b', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 3.000, 22.00, 66.00),
	('0b36dfed-f56c-4248-8148-69e330b5a708', '39681ce9-cd80-48a2-836c-1e29ae11c05d', '0ec82b25-364f-40ff-b87d-6bc40600211e', 6.000, 3.50, 21.00),
	('ca54459d-4bf2-4208-ad49-02e23cb0a6e4', '39681ce9-cd80-48a2-836c-1e29ae11c05d', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, 22.00, 22.00),
	('b009ae78-47aa-4406-ad4b-174245c9eb1d', '2b7a175f-8100-4a40-b26e-256480d7d3b2', 'f6cc591e-1b83-432b-abe3-da5892336968', 9.000, 8.00, 72.00),
	('e0b9a231-319c-4d2c-aa9a-0d483ba6dec7', '2b7a175f-8100-4a40-b26e-256480d7d3b2', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, 14.00, 14.00),
	('6087e03e-c18e-40f2-bfd0-c52627d7bcb3', 'ba25a378-0c9d-409d-a646-d67ecb952687', '82673d46-1454-4399-ad8a-369818f9a188', 3.000, 12.00, 36.00),
	('d88a02ca-88c5-4de5-8624-75bce361f9b4', 'ba25a378-0c9d-409d-a646-d67ecb952687', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 1.000, 15.00, 15.00),
	('be297257-4ded-46f0-861c-ae4cb33b5db1', '0f30aff5-1e36-45a9-8dab-e9519a49a285', 'f6cc591e-1b83-432b-abe3-da5892336968', 10.000, 8.00, 80.00),
	('1ddb8440-db40-46af-9e24-d3cd8828868a', '0f30aff5-1e36-45a9-8dab-e9519a49a285', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 3.000, 15.00, 45.00),
	('69313259-425a-4190-a899-8d8a02c12cb1', '17d100a9-24ac-4393-a735-45a973ffa52a', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 3.000, 22.00, 66.00),
	('2c348dcf-4979-4258-98e9-e40b1a18798a', '17d100a9-24ac-4393-a735-45a973ffa52a', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 10.000, 3.00, 30.00),
	('a1108804-f4f1-41c5-98bd-5a9e59da7061', '76448859-393b-4969-9870-e2ea9e429df0', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, 14.00, 14.00),
	('126a4a4a-8150-42a6-a9a6-44160be392fe', '76448859-393b-4969-9870-e2ea9e429df0', '82673d46-1454-4399-ad8a-369818f9a188', 3.000, 12.00, 36.00),
	('00b4b02d-9d36-456c-b1fd-bad558b16e6c', '05c3baaa-ca21-4ef6-ad54-71320938f8b3', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, 14.00, 14.00),
	('92b7604d-a185-49da-8c0a-f5f7062dde1a', '05c3baaa-ca21-4ef6-ad54-71320938f8b3', '0ec82b25-364f-40ff-b87d-6bc40600211e', 10.000, 3.50, 35.00),
	('403265f3-e9b9-49a7-9230-6715c85f05cf', '89b9d082-6b7c-4bda-9346-f35f470f4051', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 6.000, 3.00, 18.00),
	('3bbe1ac9-38f1-40b1-b8df-e9084598dd65', '89b9d082-6b7c-4bda-9346-f35f470f4051', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 2.000, 22.00, 44.00),
	('f6ed8521-6ff8-442a-bbe6-b1498f690cb8', '2f1d4581-a151-4cc9-9363-c3de6434d116', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, 22.00, 22.00),
	('c54c62a0-38d4-43c6-ba3b-71814d5fbb99', '2f1d4581-a151-4cc9-9363-c3de6434d116', '0ec82b25-364f-40ff-b87d-6bc40600211e', 20.000, 3.50, 70.00),
	('fc2f8406-2dd4-4bfa-ba7f-ff8ec8fc822b', '3a10ddaa-04fc-4363-936e-c68c8769a474', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 3.000, 22.00, 66.00),
	('be079a9d-0a19-4d7b-9b12-4432fb13901e', '3a10ddaa-04fc-4363-936e-c68c8769a474', '82673d46-1454-4399-ad8a-369818f9a188', 1.000, 12.00, 12.00),
	('6b58597a-d550-4893-9e2e-04b1ff0f5c57', '1418c918-6ba4-4721-829e-ce9a7d9bf4b7', 'f6cc591e-1b83-432b-abe3-da5892336968', 17.000, 8.00, 136.00),
	('29befe1d-6f49-4fbf-8df5-e162be40d7fe', '1418c918-6ba4-4721-829e-ce9a7d9bf4b7', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, 22.00, 22.00),
	('f56e9a4d-e7dc-4c46-ab55-5565a8432ddc', '9f7ee5a7-cc9e-4d1f-b965-dee41385cc18', '82673d46-1454-4399-ad8a-369818f9a188', 2.000, 12.00, 24.00),
	('a06b83b9-e16a-4978-88c6-b1be31d72eaf', '9f7ee5a7-cc9e-4d1f-b965-dee41385cc18', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 2.000, 22.00, 44.00),
	('bf9b4d61-4331-4acc-8b3f-bf2b34a54e2a', 'ee02591e-111a-4e30-bdb5-4ffe4a2a381a', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, 22.00, 22.00),
	('0ac5ae9a-8afe-47ff-b739-86191ba67a52', 'ee02591e-111a-4e30-bdb5-4ffe4a2a381a', '82673d46-1454-4399-ad8a-369818f9a188', 3.000, 12.00, 36.00),
	('a211a645-7ac7-4981-acfd-35db63f14a4d', 'd4a545c6-2a30-4c58-89c5-ee43adb23935', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 20.000, 3.00, 60.00),
	('e8633dde-b936-47a6-8215-8e186a4d4c7e', 'd4a545c6-2a30-4c58-89c5-ee43adb23935', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 3.000, 14.00, 42.00),
	('07e894a3-dd5d-41a4-938a-589176433b36', 'a3032ede-7129-4cc4-ad72-1ac5b38b2092', '82673d46-1454-4399-ad8a-369818f9a188', 2.000, 12.00, 24.00),
	('e7eb7173-a17a-44e0-bb9d-cd6bce2c90e2', 'a3032ede-7129-4cc4-ad72-1ac5b38b2092', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 3.000, 15.00, 45.00),
	('3c7031ef-aceb-4e9a-876c-ea1330e61f47', '1c7d5e44-9aa7-4f6c-b508-85c801aed99a', '0ec82b25-364f-40ff-b87d-6bc40600211e', 6.000, 3.50, 21.00),
	('b067e940-217c-4b78-a2e3-6508ae9d929a', '1c7d5e44-9aa7-4f6c-b508-85c801aed99a', '82673d46-1454-4399-ad8a-369818f9a188', 1.000, 12.00, 12.00),
	('4010c52e-64a5-423b-a0d9-088955852875', 'a6f6893c-3720-405e-ba30-2da014cd0499', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, 14.00, 14.00),
	('bac3f391-d17c-473f-9edd-8246c67c4a92', 'a6f6893c-3720-405e-ba30-2da014cd0499', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 2.000, 22.00, 44.00),
	('5a9d1c96-df3a-415b-818e-7dfbb411b4fb', '3ba3afc3-cbf8-4b2d-9e9a-3eb851cf22e2', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 20.000, 3.00, 60.00),
	('2123302b-45ad-4078-9d19-37c597771298', '3ba3afc3-cbf8-4b2d-9e9a-3eb851cf22e2', '0ec82b25-364f-40ff-b87d-6bc40600211e', 6.000, 3.50, 21.00),
	('baf097c8-508b-4527-a536-b7033868d3d2', 'af09a769-0cb9-4186-bdc9-8bd1feaa98c6', '82673d46-1454-4399-ad8a-369818f9a188', 2.000, 12.00, 24.00),
	('efda85a8-d459-484b-a773-bfbe41d60fe5', 'af09a769-0cb9-4186-bdc9-8bd1feaa98c6', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 10.000, 3.00, 30.00),
	('3aa85ef4-0755-45eb-8c97-b8dec6e534ad', '97ed85dd-0a29-4855-a96c-d380b301cb79', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 1.000, 15.00, 15.00),
	('8a790740-7463-44ad-8bcc-d1158eaf5e5c', '97ed85dd-0a29-4855-a96c-d380b301cb79', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 4.000, 3.00, 12.00),
	('26496190-936c-4c55-aa80-a52f5783b293', '492f6664-ceae-48d0-ae37-44f1044fe397', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 6.000, 3.00, 18.00),
	('a4487544-d8e7-47f4-8427-31dc035d5793', '492f6664-ceae-48d0-ae37-44f1044fe397', 'f6cc591e-1b83-432b-abe3-da5892336968', 4.000, 8.00, 32.00),
	('b9007bec-1637-40df-9fba-9950afad1093', 'bb5fc78f-0815-4ddc-acec-cc9527a40649', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 25.000, 3.00, 75.00),
	('b8fc25a6-f967-4ca7-8f79-fbf321887a16', 'bb5fc78f-0815-4ddc-acec-cc9527a40649', '82673d46-1454-4399-ad8a-369818f9a188', 3.000, 12.00, 36.00),
	('4adfe829-baeb-4a2c-a857-510772db3fde', 'ef26b5de-61cf-4d09-ac41-d78d7ef77d50', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 4.000, 3.00, 12.00),
	('0e83f7d2-4853-421e-b8f3-8f8894bfbfbd', 'ef26b5de-61cf-4d09-ac41-d78d7ef77d50', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 2.000, 22.00, 44.00),
	('e221cd9e-bc62-4e87-87ae-b2dd5597989d', '56bc5d02-22c5-4af6-a76d-e54ad65e8e63', '0ec82b25-364f-40ff-b87d-6bc40600211e', 20.000, 3.50, 70.00),
	('7b75600d-8fb9-490f-b619-829196cd3a85', '401a43c9-dcf3-41b3-841f-89401b6078f2', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, 14.00, 28.00),
	('db589726-b157-49e0-9adf-4f0c806e769f', '401a43c9-dcf3-41b3-841f-89401b6078f2', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 10.000, 3.00, 30.00),
	('7e629bcd-41f0-40ac-bf19-4f2d365a594a', '7fbf2237-9ae1-4ce8-a712-29c131d5d99d', '0ec82b25-364f-40ff-b87d-6bc40600211e', 25.000, 3.50, 87.50),
	('72f89c48-8c5e-4d10-a8ae-1675977438fa', '7fbf2237-9ae1-4ce8-a712-29c131d5d99d', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 6.000, 3.00, 18.00),
	('3624b624-1e10-4417-a3bd-b2efa66b3217', 'b5504f69-164b-4a93-90c5-b9d126be0e17', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, 14.00, 28.00),
	('8b32ec94-9795-4d93-b9bd-07c9876ffc32', 'b5504f69-164b-4a93-90c5-b9d126be0e17', '0ec82b25-364f-40ff-b87d-6bc40600211e', 20.000, 3.50, 70.00),
	('467cc80c-d5b4-44ce-a377-fa0ac5e407c4', 'b01b0f85-ed5f-49da-a2e7-dbbcda588165', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 1.000, 15.00, 15.00),
	('dfbc1cce-3932-477a-8310-4b89c4913d2f', 'b01b0f85-ed5f-49da-a2e7-dbbcda588165', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 3.000, 22.00, 66.00),
	('6cb5bd37-bb6b-4050-8b35-eea788773ffc', '1fe1a3f3-590e-4b60-a67b-4e7f396d8fd8', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, 14.00, 14.00),
	('fb107477-d398-43d0-bfbb-9b94907d6ae3', '1fe1a3f3-590e-4b60-a67b-4e7f396d8fd8', '0ec82b25-364f-40ff-b87d-6bc40600211e', 6.000, 3.50, 21.00),
	('a2ac1d26-2b92-4b42-8a32-4e22c3cef4a1', '71f0508b-ba3e-4fff-8ec3-2d9b89f30dde', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 12.000, 3.00, 36.00),
	('af70e0d0-af25-484a-bdbf-c4b8a163200f', '71f0508b-ba3e-4fff-8ec3-2d9b89f30dde', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 3.000, 22.00, 66.00),
	('0dfdf226-0fab-4f48-9050-304ccdcdcd86', '6d524b75-7a10-495b-b62d-6e65ecb57b4c', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 10.000, 3.00, 30.00),
	('9779fca7-2d8c-4e36-93fa-af1a2a7e4492', '6d524b75-7a10-495b-b62d-6e65ecb57b4c', 'f6cc591e-1b83-432b-abe3-da5892336968', 4.000, 8.00, 32.00),
	('dcc9bf68-421c-4ccf-9798-5c6d0de254db', '2d23e2ae-b3f9-43de-a40f-544c428562e8', 'f6cc591e-1b83-432b-abe3-da5892336968', 12.000, 8.00, 96.00),
	('5c5ee465-75e2-4e83-84b5-a74a93e6bfeb', '2d23e2ae-b3f9-43de-a40f-544c428562e8', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, 22.00, 22.00),
	('4e2b4e65-cb5a-4d05-9087-eb9f345cd771', 'd8fd0b78-2940-4a40-a7c0-a1003994f4ef', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, 14.00, 28.00),
	('a40b16bf-f77a-4fc6-bf76-115e4c7b0c8a', 'd8fd0b78-2940-4a40-a7c0-a1003994f4ef', '0ec82b25-364f-40ff-b87d-6bc40600211e', 20.000, 3.50, 70.00),
	('087ebe65-7594-4dd6-8c6c-5a918bba9e76', 'afb20a9f-bae2-4e50-9e8b-3e3412a9a10b', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 3.000, 14.00, 42.00),
	('914e4d40-0065-4430-ac3b-1efde1826962', 'afb20a9f-bae2-4e50-9e8b-3e3412a9a10b', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 4.000, 3.00, 12.00),
	('27cdf297-d7fe-40a3-a871-00bdab23569d', 'c260604c-1e25-4be6-9238-1331a5384d2d', 'f6cc591e-1b83-432b-abe3-da5892336968', 4.000, 8.00, 32.00),
	('167f3d5f-79ae-4d61-b3ee-33c497a6fbb5', 'c260604c-1e25-4be6-9238-1331a5384d2d', '82673d46-1454-4399-ad8a-369818f9a188', 2.000, 12.00, 24.00),
	('b9423170-2ba0-414f-ac71-bb552902c3a1', 'aa86f5b5-3e47-4b9f-beb3-f7601ada012a', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 2.000, 15.00, 30.00),
	('652dcd31-8a96-4431-8d57-d119e41a5176', 'aa86f5b5-3e47-4b9f-beb3-f7601ada012a', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, 14.00, 28.00),
	('510bc10f-b55b-4758-a32b-d1cb31760807', '6250dcc8-1042-4fc2-9e6c-7884e21ce304', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, 14.00, 28.00),
	('9e11f6b0-06bb-4d61-b56f-5ac60df3f654', '6250dcc8-1042-4fc2-9e6c-7884e21ce304', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 10.000, 3.00, 30.00),
	('99824963-1cb9-4578-84b4-cbb5aa302112', '42e2bb67-3508-488e-92ef-b00c9bf3856f', '82673d46-1454-4399-ad8a-369818f9a188', 3.000, 12.00, 36.00),
	('473ad072-9a1c-4fb9-b1b6-f7b369a17490', '05b14cab-6f36-42a8-9ee1-36f89d662fd2', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 3.000, 22.00, 66.00),
	('2014f830-76e8-409d-a8ab-527b7666c86e', '05b14cab-6f36-42a8-9ee1-36f89d662fd2', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 4.000, 3.00, 12.00),
	('044a3894-df60-4ba5-bbfb-a00dd1756487', 'b2f67b4d-688d-4da4-9b1b-3acb404df830', '82673d46-1454-4399-ad8a-369818f9a188', 1.000, 12.00, 12.00),
	('3978cfb8-6bee-4e8d-91af-3732e4d90eac', 'b2f67b4d-688d-4da4-9b1b-3acb404df830', '0ec82b25-364f-40ff-b87d-6bc40600211e', 12.000, 3.50, 42.00),
	('b8ace555-a8ed-4f9e-86b7-3aff62c2b3de', '7d0c5d8e-3c15-4054-a944-57f0a2e241d5', '82673d46-1454-4399-ad8a-369818f9a188', 2.000, 12.00, 24.00),
	('5ceeab42-0619-4569-b330-3bcb0b40e0d0', '7d0c5d8e-3c15-4054-a944-57f0a2e241d5', '0ec82b25-364f-40ff-b87d-6bc40600211e', 25.000, 3.50, 87.50),
	('2f7df186-a60f-4f96-8931-ed4fb4305e06', 'b638c5f7-2377-4490-befb-177749ec009d', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 20.000, 3.00, 60.00),
	('87a9ab0b-d2a2-4623-8e3c-a96a46cbc416', 'b638c5f7-2377-4490-befb-177749ec009d', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 3.000, 15.00, 45.00),
	('259400b1-099c-407a-95a2-f72140c0873a', '5637a56f-aa1b-4d5f-8c47-558354864a56', '82673d46-1454-4399-ad8a-369818f9a188', 1.000, 12.00, 12.00),
	('e83a669e-bd34-475f-9692-55c3d8f67d18', '304577f6-dad0-4ab6-9861-a2a44a522500', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, 14.00, 28.00),
	('8a8e8398-2143-44af-827b-581e9c3ceabf', '304577f6-dad0-4ab6-9861-a2a44a522500', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 3.000, 15.00, 45.00),
	('35be2c9c-f4bf-4211-ba19-54bec362e395', '57fd8839-b6c0-4a87-8da9-ad112118fa2c', '82673d46-1454-4399-ad8a-369818f9a188', 1.000, 12.00, 12.00),
	('f925d20f-ce3e-4eb0-a79e-28c9e630f459', '57fd8839-b6c0-4a87-8da9-ad112118fa2c', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 2.000, 22.00, 44.00),
	('4361527c-f308-4582-83de-b0455682bb5a', 'a698894a-038a-40c8-8864-8ceff7b247b8', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 6.000, 3.00, 18.00),
	('3b4562de-b8d9-43dd-8d92-bf7be8cd1fc6', 'a698894a-038a-40c8-8864-8ceff7b247b8', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 6.000, 3.00, 18.00),
	('234b2158-2cb4-41f1-a59e-7955eb98fe37', '70a07019-0d10-4836-adc3-c4ec724f04c9', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 6.000, 3.00, 18.00),
	('9df66076-8475-422a-8b38-2ffb246b24c8', '70a07019-0d10-4836-adc3-c4ec724f04c9', 'f6cc591e-1b83-432b-abe3-da5892336968', 12.000, 8.00, 96.00),
	('2817ebad-e924-4786-892a-faa790d9ddde', 'd13389cd-6949-4266-89e2-c315cd6586af', '0ec82b25-364f-40ff-b87d-6bc40600211e', 12.000, 3.50, 42.00),
	('abe885c7-875d-419b-b7aa-2fc80fb9be38', 'd13389cd-6949-4266-89e2-c315cd6586af', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, 22.00, 22.00),
	('d786509a-fcda-4a95-bec4-13a11abc8109', 'e657ce88-4eff-407e-88de-9ee197da3880', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, 14.00, 28.00),
	('9b8d810e-5a33-49f3-8016-638ecf57b955', 'e657ce88-4eff-407e-88de-9ee197da3880', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 10.000, 3.00, 30.00),
	('44994d7c-d190-47f8-8974-5f8a12cda484', '79ceb329-fe70-4601-b9bd-af30def49142', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 3.000, 14.00, 42.00),
	('4e68d5c3-5d63-4a41-b26d-1dfc11cd5246', '79ceb329-fe70-4601-b9bd-af30def49142', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 4.000, 3.00, 12.00),
	('948e7acd-ef7f-4072-b35b-549e807510bc', 'a01f3450-31cb-49a6-865b-3ccb611595c9', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, 14.00, 14.00),
	('540becbb-1ed3-4915-a9b3-9ef725450d5c', 'a01f3450-31cb-49a6-865b-3ccb611595c9', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 20.000, 3.00, 60.00),
	('f330ed34-f841-4472-b623-78943178acf8', 'afe39479-e613-4e4b-8a1d-00a24ef7940e', 'f6cc591e-1b83-432b-abe3-da5892336968', 4.000, 8.00, 32.00),
	('883b2ffb-7a22-4651-8552-2792e7cad087', 'afe39479-e613-4e4b-8a1d-00a24ef7940e', '0ec82b25-364f-40ff-b87d-6bc40600211e', 4.000, 3.50, 14.00),
	('fc7fd022-b113-4d71-bbb8-aea9dffe8e41', '15fb5e40-da1b-4735-a7c4-b2e440336e56', '0ec82b25-364f-40ff-b87d-6bc40600211e', 20.000, 3.50, 70.00),
	('a83f538f-5614-4d99-a88f-0868ca20c4ef', '15fb5e40-da1b-4735-a7c4-b2e440336e56', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 3.000, 14.00, 42.00),
	('7047aac1-799e-4ea9-b982-e9e847be854a', '010b4b83-42a5-48a2-9556-f2948f008111', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 6.000, 3.00, 18.00),
	('9f21aace-8d96-48c8-b773-17a8d3b06a40', '06d27784-358c-4f8e-a32a-cbd7cdba8602', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 2.000, 15.00, 30.00),
	('b3764a91-88d8-489f-9516-059d88bba71d', '06d27784-358c-4f8e-a32a-cbd7cdba8602', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 3.000, 14.00, 42.00),
	('fd0fa9e7-f383-4fbe-bbfe-f33006e89fb8', 'f6e51ed0-2d13-4333-b699-3195a2c5080d', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 12.000, 3.00, 36.00),
	('e45578bd-fb4e-4ec5-b9e3-d48f5a059729', 'f6e51ed0-2d13-4333-b699-3195a2c5080d', '0ec82b25-364f-40ff-b87d-6bc40600211e', 25.000, 3.50, 87.50),
	('01be24ef-b4e1-4486-af96-36575f2fd300', 'f585acc7-0410-4502-9104-97df7e3608e4', '82673d46-1454-4399-ad8a-369818f9a188', 3.000, 12.00, 36.00),
	('31f7ea99-59b7-424a-90d2-f04f277330a6', 'f585acc7-0410-4502-9104-97df7e3608e4', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 10.000, 3.00, 30.00),
	('19e2192d-4599-4cae-813e-28517f3ed2b8', '9fd5b599-97e6-471c-9fcb-6b3c9f734ed2', 'f6cc591e-1b83-432b-abe3-da5892336968', 12.000, 8.00, 96.00),
	('6b0ccc95-690e-474f-a6a9-c8bb51d7c6d3', '9fd5b599-97e6-471c-9fcb-6b3c9f734ed2', '82673d46-1454-4399-ad8a-369818f9a188', 2.000, 12.00, 24.00),
	('7d5e129b-9e4b-4142-9aec-7b2f845be210', '31901fe1-ed56-4d0f-a9c2-95939b41aea8', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 12.000, 3.00, 36.00),
	('17054305-f276-4150-938c-73d2b77af0c0', '31901fe1-ed56-4d0f-a9c2-95939b41aea8', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, 22.00, 22.00),
	('c5a939a8-9d07-430c-a127-e0d2f41dd5a6', 'cd984890-e336-47bc-9ccc-9d9d40f47598', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, 14.00, 28.00),
	('cd68da5c-fb5e-4af7-a283-c582086f8eee', 'cd984890-e336-47bc-9ccc-9d9d40f47598', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 1.000, 15.00, 15.00),
	('b1ce849d-b54d-4906-a020-f9c20b7bb0f3', 'c77cac73-fd96-47c9-b7e8-c422258d18d0', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 25.000, 3.00, 75.00),
	('220c485f-9d49-41c0-9cff-ca5e72f81fcd', 'c77cac73-fd96-47c9-b7e8-c422258d18d0', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, 14.00, 14.00),
	('3e4ea8a3-5f1d-45cb-8b63-5a7030cd9d12', 'da16a3f6-2d22-459d-ad20-384128885cc6', 'f6cc591e-1b83-432b-abe3-da5892336968', 4.000, 8.00, 32.00),
	('370115db-8b65-4b78-b361-9e89e5283e8a', 'da16a3f6-2d22-459d-ad20-384128885cc6', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 25.000, 3.00, 75.00),
	('d63051e5-c681-49c2-9694-d036625fa9c6', 'a937b1a9-4e8d-42fd-99f1-041ccac22517', 'f6cc591e-1b83-432b-abe3-da5892336968', 2.000, 8.00, 16.00),
	('3176b375-6131-4d6e-87c9-ae860f7a95d6', 'c530e5ed-77ec-40d8-b0fb-374ec552e302', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, 14.00, 28.00),
	('359c3bd6-c454-4418-8bba-90bfa4b7f6ce', 'c530e5ed-77ec-40d8-b0fb-374ec552e302', 'f6cc591e-1b83-432b-abe3-da5892336968', 4.000, 8.00, 32.00),
	('7a1bdba1-b832-480c-a36d-ed93c428d295', 'a4447b4c-e517-478f-828c-8cae6fb7b1d9', 'f6cc591e-1b83-432b-abe3-da5892336968', 8.000, 8.00, 64.00),
	('9d2b98be-5e69-4ca4-be01-5b82babfd006', 'a4447b4c-e517-478f-828c-8cae6fb7b1d9', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 10.000, 3.00, 30.00),
	('1a5ec446-8a24-4e1b-abde-38455bee7c45', '77d5e354-bf43-4d83-a400-2b2de31be974', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 3.000, 15.00, 45.00),
	('87e98d1e-728a-4f2a-8ef1-a7cbe009e7b3', '77d5e354-bf43-4d83-a400-2b2de31be974', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, 14.00, 14.00),
	('5e160317-a4b9-4a0f-bb34-1f9916efa237', '8fc0985a-ccc8-4ee0-a526-fdc2147ac5b2', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 20.000, 3.00, 60.00),
	('9d006a3c-aed3-4911-90cc-bd8af8a36810', '8fc0985a-ccc8-4ee0-a526-fdc2147ac5b2', '82673d46-1454-4399-ad8a-369818f9a188', 3.000, 12.00, 36.00),
	('bfac54bf-cbcf-41bc-a804-74da4e51626d', '3315c3f3-dd9f-42d7-9bf2-67d62f9c63f0', '82673d46-1454-4399-ad8a-369818f9a188', 2.000, 12.00, 24.00),
	('9eebaf62-caa7-43a6-8e13-01a9f661f12a', '3315c3f3-dd9f-42d7-9bf2-67d62f9c63f0', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 20.000, 3.00, 60.00),
	('bc374ae2-1081-488f-b76c-d16ada4b26f4', 'f7ac51a9-cd73-42f9-94a3-6003f618e4cf', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, 22.00, 22.00),
	('b11c7157-44e8-43bf-8d2c-3bdec10f1ba0', '55798c20-a8de-406c-8424-94c7ffe26ec6', '0ec82b25-364f-40ff-b87d-6bc40600211e', 25.000, 3.50, 87.50),
	('a464ad7b-1371-43c2-8255-9693cb5827d4', '55798c20-a8de-406c-8424-94c7ffe26ec6', '82673d46-1454-4399-ad8a-369818f9a188', 3.000, 12.00, 36.00),
	('b2664256-8365-4aa5-a550-529905bb374b', '571cacd4-a3c3-4309-ac74-ce63cd2ef46d', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, 14.00, 28.00),
	('7b219ce8-5ff4-4a77-aab9-39e9d77d8d29', '571cacd4-a3c3-4309-ac74-ce63cd2ef46d', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 12.000, 3.00, 36.00),
	('d370f005-ba34-4a7d-aa91-89d246556683', '279d43b4-8e0a-467e-9d93-78abeff0ef0c', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 12.000, 3.00, 36.00),
	('c80d9c0a-b1de-4355-a3e8-77665279b005', '279d43b4-8e0a-467e-9d93-78abeff0ef0c', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 20.000, 3.00, 60.00),
	('7d405c28-e830-4f2e-8aa3-0e7905938f1a', '790e01ad-5350-459b-9ecc-c434f75892c1', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 20.000, 3.00, 60.00),
	('1e643874-50b8-4b4b-b32b-e6a408305b03', '790e01ad-5350-459b-9ecc-c434f75892c1', '0ec82b25-364f-40ff-b87d-6bc40600211e', 25.000, 3.50, 87.50),
	('ae801e34-4afb-425d-a55d-3cdf85702513', 'be45db67-5116-4e85-872e-0427be86f290', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 1.000, 15.00, 15.00),
	('951d7316-c8e6-40f4-a170-28d50dfcd68f', 'be45db67-5116-4e85-872e-0427be86f290', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, 14.00, 28.00),
	('c4236cb4-2f6e-43b5-892d-a4f1e7f763cd', 'cab4c17c-9ad4-4905-bb26-9a6525c49282', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 2.000, 22.00, 44.00),
	('39f4f81d-ad8f-4132-9ba1-3ad46fa2f384', '2f1d1745-a641-4111-b0ba-dfc7ce37618b', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 3.000, 14.00, 42.00),
	('3d89f8e5-3c07-4663-b654-044e144b4b9c', '2f1d1745-a641-4111-b0ba-dfc7ce37618b', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 1.000, 15.00, 15.00),
	('a684e1f6-02d5-4612-addb-5753f4bfe86a', '516dcf6b-18de-4882-ab4e-ca1df10d6ec0', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 20.000, 3.00, 60.00),
	('d4185cca-9fa6-4a5a-b70c-0d6b54c21352', '516dcf6b-18de-4882-ab4e-ca1df10d6ec0', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, 14.00, 14.00),
	('4473bab3-ec56-4f09-8266-d970518b4c68', '407c58b9-ca96-48dd-9696-bb352cdc4073', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 4.000, 3.00, 12.00),
	('e3f52581-d23d-4d94-91a3-3067a19cb058', '407c58b9-ca96-48dd-9696-bb352cdc4073', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 4.000, 3.00, 12.00),
	('2247e966-5a96-45e2-aae6-f28c623a914c', '37005c01-b9f2-452e-9b7d-00540a6984c9', 'f6cc591e-1b83-432b-abe3-da5892336968', 10.000, 8.00, 80.00),
	('9936ea1d-6290-4732-b3d5-8976c55e36b7', '37005c01-b9f2-452e-9b7d-00540a6984c9', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 10.000, 3.00, 30.00),
	('3c7dc121-2736-4b3e-a997-62da45df010f', '723e9c40-d978-45e3-88f0-e199b9d5b63c', '0ec82b25-364f-40ff-b87d-6bc40600211e', 10.000, 3.50, 35.00),
	('3c92e681-67e0-48ac-9743-00e84c38c000', '723e9c40-d978-45e3-88f0-e199b9d5b63c', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 25.000, 3.00, 75.00),
	('51ec6fd7-760d-435e-8c50-f3025f500b85', '7c0db4d0-7c4b-4b26-8656-6faff45568a0', 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, 8.00, 128.00),
	('fe71dad8-8bd7-4ca8-bb2d-aed1b1936394', '7c0db4d0-7c4b-4b26-8656-6faff45568a0', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 3.000, 15.00, 45.00),
	('6594efcc-beb8-4029-ab20-9528c25ff194', '291a01b9-5216-4119-8354-540f22848a96', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, 22.00, 22.00),
	('244256ec-6480-489e-ac6f-461f9f9699e2', '291a01b9-5216-4119-8354-540f22848a96', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 2.000, 15.00, 30.00),
	('edeb4f1d-36a7-4466-89c2-b84cabfb5018', 'b193ef8e-9c71-4b5f-bc7d-c8d2ea169f84', '82673d46-1454-4399-ad8a-369818f9a188', 3.000, 12.00, 36.00),
	('7a262588-85b1-44b7-b27e-c545e5f1376a', 'b193ef8e-9c71-4b5f-bc7d-c8d2ea169f84', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 20.000, 3.00, 60.00),
	('985ef0f0-ee2c-477d-8fa1-340be99faa6a', '86dd818a-a185-46f0-8550-a9db9563696b', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, 14.00, 28.00),
	('46cb01b4-7aae-4446-afeb-e758ab0e0638', '86dd818a-a185-46f0-8550-a9db9563696b', 'f6cc591e-1b83-432b-abe3-da5892336968', 4.000, 8.00, 32.00),
	('adcfdbd3-3cdc-482c-9f52-5c4b3cc00437', '0fc4b711-ac3c-4641-9afc-99512263657c', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 10.000, 3.00, 30.00),
	('2589eacf-8b16-4e2b-90ba-1c90131a201a', '0fc4b711-ac3c-4641-9afc-99512263657c', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, 14.00, 14.00),
	('bd09d6ba-e8bc-44aa-a79c-5549a90f80ba', '115f17ec-1827-44b4-9175-7be81ab9f6ca', '0ec82b25-364f-40ff-b87d-6bc40600211e', 25.000, 3.50, 87.50),
	('f021aebd-aa3e-42fe-91a3-6f73ed09045c', '115f17ec-1827-44b4-9175-7be81ab9f6ca', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 2.000, 22.00, 44.00),
	('b6461ab6-8a60-457e-94a3-2c0afafd93d2', '4c3346f8-83dd-46da-a8df-018e50b24d9c', 'f6cc591e-1b83-432b-abe3-da5892336968', 4.000, 8.00, 32.00),
	('10c0911e-eeac-469b-a36f-52e141897dd9', '4c3346f8-83dd-46da-a8df-018e50b24d9c', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 3.000, 22.00, 66.00),
	('c0fb5ed0-20cf-41f1-99c2-92442eb42a2b', '7519169c-07e0-43aa-b69e-6bd1b687e713', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 1.000, 15.00, 15.00),
	('e11e7d60-514d-47cb-a6c6-e3952a301a13', '7519169c-07e0-43aa-b69e-6bd1b687e713', '82673d46-1454-4399-ad8a-369818f9a188', 1.000, 12.00, 12.00),
	('c82a9971-5326-4ba2-b267-fffb5025c9c2', 'fcd4526b-8021-4231-94f9-63a8d19aa725', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 4.000, 3.00, 12.00),
	('05f41fde-8c15-453b-9af1-fd02ab7ee41c', 'fcd4526b-8021-4231-94f9-63a8d19aa725', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 4.000, 3.00, 12.00),
	('6a03f545-4d9c-4f3a-b611-87c658eff450', '800fd6a2-54c9-4af8-a039-fccdf9641858', 'f6cc591e-1b83-432b-abe3-da5892336968', 19.000, 8.00, 152.00),
	('dd49486a-4b73-4067-9ac8-b2dafff9fcf1', '800fd6a2-54c9-4af8-a039-fccdf9641858', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 20.000, 3.00, 60.00),
	('a8064264-e727-4511-a386-f6307cd8b3c2', '810bd6a6-7137-42d8-929b-34e0ff30565a', '0ec82b25-364f-40ff-b87d-6bc40600211e', 20.000, 3.50, 70.00),
	('258eab41-9d1c-4ba2-99c1-31b79973e9e6', '810bd6a6-7137-42d8-929b-34e0ff30565a', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 1.000, 15.00, 15.00),
	('c8049a36-b0da-48a1-b98e-38762a3b94ad', 'c49f2703-a9b5-4853-bbf5-84c62e1d812e', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 20.000, 3.00, 60.00),
	('181995d0-cdf7-4e81-93bd-e7e09e24f4d6', 'c49f2703-a9b5-4853-bbf5-84c62e1d812e', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, 14.00, 14.00),
	('3ef3af77-efeb-46f3-b43a-0392c3805245', '680b73de-2555-4edc-9ecf-0171ca1be084', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, 14.00, 28.00),
	('5aff2fe5-618b-458b-b96b-83a2f0033d1a', '680b73de-2555-4edc-9ecf-0171ca1be084', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 20.000, 3.00, 60.00),
	('115d717a-0650-48aa-9d8a-148474def1ad', '721230a4-ad7a-4b72-a4d5-4f9b113f3bed', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 4.000, 3.00, 12.00),
	('06ff8a3d-e3cb-4a8d-9684-9d1831f2bb77', '721230a4-ad7a-4b72-a4d5-4f9b113f3bed', '0ec82b25-364f-40ff-b87d-6bc40600211e', 10.000, 3.50, 35.00),
	('cb8d1f68-0a20-4aa9-9f2c-b19d504a1d52', 'cb0635db-c3da-48ff-bc71-ebbfed13f025', 'f6cc591e-1b83-432b-abe3-da5892336968', 8.000, 8.00, 64.00),
	('43e61c7a-b5a8-4e56-8cb8-c2e64f76a57d', 'cb0635db-c3da-48ff-bc71-ebbfed13f025', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 6.000, 3.00, 18.00),
	('a2fc6316-b17b-46d3-ab61-651f5d3a9854', 'f6f6ba75-e67a-4a6b-af7f-f02622855b68', '0ec82b25-364f-40ff-b87d-6bc40600211e', 20.000, 3.50, 70.00),
	('f7b0d340-bb75-4023-b790-e7d3bc623c78', 'f6f6ba75-e67a-4a6b-af7f-f02622855b68', 'f6cc591e-1b83-432b-abe3-da5892336968', 3.000, 8.00, 24.00),
	('b260f5f0-1764-483d-9822-47d5936b6d4b', '35583cff-6206-4e97-bc71-eeb0f3f2395f', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 6.000, 3.00, 18.00),
	('c8822e87-490c-44fc-9efe-c9b131a64181', '35583cff-6206-4e97-bc71-eeb0f3f2395f', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 22.000, 3.00, 66.00),
	('f09a2263-fa47-4866-bcab-615c55a0c747', 'c3a103c4-c5df-4e8b-92f1-7cfb61adc0b9', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 4.000, 3.00, 12.00),
	('370a64de-fb09-4f16-b2cd-8298606fc652', 'c3a103c4-c5df-4e8b-92f1-7cfb61adc0b9', '0ec82b25-364f-40ff-b87d-6bc40600211e', 10.000, 3.50, 35.00),
	('cd2a6136-0da3-4b90-bc68-e2f492216032', 'c06d3958-2829-49cd-a3ec-7163564dc415', 'f6cc591e-1b83-432b-abe3-da5892336968', 6.000, 8.00, 48.00),
	('2081523c-5cd6-43dd-9e45-0369e7e44f4d', 'c06d3958-2829-49cd-a3ec-7163564dc415', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 3.000, 22.00, 66.00),
	('e50614a6-8a92-4757-8ed8-238f54237169', '5dca3aec-65fe-4248-ab47-3efb9df0d697', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 4.000, 3.00, 12.00),
	('b0924d63-7a76-4614-bd26-1946b608f462', '5dca3aec-65fe-4248-ab47-3efb9df0d697', '82673d46-1454-4399-ad8a-369818f9a188', 1.000, 12.00, 12.00),
	('d6d73047-156d-45fa-a1e0-dc52ff2776e7', 'b1f9fe6a-2bc2-4899-bed0-a0a3f14d6a2a', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 2.000, 22.00, 44.00);
INSERT INTO public.itens_venda VALUES
	('bbb068b5-eff6-4f49-8917-034a97566051', 'b1f9fe6a-2bc2-4899-bed0-a0a3f14d6a2a', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 4.000, 3.00, 12.00),
	('e2465be5-0759-41a8-a583-8c2bbddac818', 'ba5ea9a2-76f9-48fd-b136-6d9d04cae720', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 25.000, 3.00, 75.00),
	('e4a7acd1-ed40-427d-acd7-86a77cac8d1a', 'ba5ea9a2-76f9-48fd-b136-6d9d04cae720', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 6.000, 3.00, 18.00),
	('4562dea3-6a8b-4b2d-8d97-ae322ea3d19e', '9666141e-5cbe-4cfb-89d3-c98f36847e58', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 2.000, 15.00, 30.00),
	('8bcb6593-5e1e-4863-9226-749c54d61671', '9666141e-5cbe-4cfb-89d3-c98f36847e58', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 25.000, 3.00, 75.00),
	('ae5c16b1-bd49-4472-aa07-f0a3356b1095', 'dcf79a07-88c0-4ca2-ad4f-3add9fbb47bb', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 12.000, 3.00, 36.00),
	('5771f18e-465b-4b30-b827-73c74b538f8d', 'dcf79a07-88c0-4ca2-ad4f-3add9fbb47bb', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, 14.00, 14.00),
	('4d98e72b-28b9-4cd6-8982-8a019bc830c0', 'bfe70d91-de05-4ee1-aa3a-92f0febff8a6', '0ec82b25-364f-40ff-b87d-6bc40600211e', 12.000, 3.50, 42.00),
	('265ea715-d5fe-46fb-b969-cdbf9c3898b9', 'bfe70d91-de05-4ee1-aa3a-92f0febff8a6', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, 14.00, 28.00),
	('98083514-c9cc-43c3-9d84-8f3a60ab3a6e', 'a6d17c7e-c2e4-4e6f-a752-c541f6d970e1', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 6.000, 3.00, 18.00),
	('a7b6b831-9b4c-4535-8d92-1e85c23ab6b7', 'a6d17c7e-c2e4-4e6f-a752-c541f6d970e1', 'f6cc591e-1b83-432b-abe3-da5892336968', 7.000, 8.00, 56.00),
	('8e4de232-bb19-44d8-8a4a-98ef2851a23d', '62f36f90-958b-4bc1-a79b-f2f7996ea3cd', '0ec82b25-364f-40ff-b87d-6bc40600211e', 4.000, 3.50, 14.00),
	('6ae0b527-5045-471e-a122-6563bd0ec2a1', '62f36f90-958b-4bc1-a79b-f2f7996ea3cd', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 2.000, 22.00, 44.00),
	('df153fa7-2afa-4c48-9b39-f3887b6fb482', '1f3b3bd8-fbd5-4ead-b8a6-55a27e978740', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, 14.00, 14.00),
	('25c342a5-7210-428f-abd8-7350cb27f197', '1f3b3bd8-fbd5-4ead-b8a6-55a27e978740', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 7.000, 3.00, 21.00),
	('4129ff07-d17e-4ad2-a0ba-c9acccb5f6e0', 'caac47d6-6456-43ea-88a6-9da817615f0b', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 3.000, 15.00, 45.00),
	('e9d6e066-1d3a-4f21-ba63-4ff1d44ee7ed', '22e33999-fef1-4006-b4df-96c85fc130a5', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 3.000, 3.00, 9.00),
	('ca7ae0c4-dff3-483c-9879-174f5c657ab1', '22e33999-fef1-4006-b4df-96c85fc130a5', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, 22.00, 22.00),
	('719f37d1-7193-41da-b6c8-5c7aa4b161b2', '9c638242-85ac-4e10-864a-2d94538a3430', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 1.000, 3.00, 3.00),
	('13c5ffbe-5595-41dd-aa44-99db03857485', '9c638242-85ac-4e10-864a-2d94538a3430', 'f6cc591e-1b83-432b-abe3-da5892336968', 3.000, 8.00, 24.00),
	('89d5038a-f483-4fe5-8ddc-ad40e822b43d', '5e06d269-3c5b-479b-9e51-0a766ecd2b62', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 3.000, 14.00, 42.00),
	('818d2dda-683c-46b6-961d-90b95bd2e616', '5e06d269-3c5b-479b-9e51-0a766ecd2b62', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, 22.00, 22.00),
	('1f643b7f-6275-45d2-b48b-7845e59cc6ce', '538887d9-0865-43ae-83d8-ef1883e877d5', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, 14.00, 14.00),
	('a487623a-815f-4ea3-9883-68a33475fe11', '538887d9-0865-43ae-83d8-ef1883e877d5', 'f6cc591e-1b83-432b-abe3-da5892336968', 11.000, 8.00, 88.00),
	('c06fa978-e293-495c-a8b9-6a8fcf2fb942', '4600f6f8-489d-43db-880f-96d75ffe9c3a', '0ec82b25-364f-40ff-b87d-6bc40600211e', 10.000, 3.50, 35.00),
	('852b2be3-d67a-4faa-9463-d90787dbec73', '4600f6f8-489d-43db-880f-96d75ffe9c3a', '82673d46-1454-4399-ad8a-369818f9a188', 2.000, 12.00, 24.00),
	('91386f2a-1ad4-4687-af30-98fbf2d980cc', '0bd3a68d-8e4a-4a63-a1c1-b14239bc0db5', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 2.000, 15.00, 30.00),
	('0b91b755-23aa-4d74-bc59-25576f27d944', '638fff1c-9764-48a7-98bc-e9616815d565', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, 22.00, 22.00),
	('9a03c2cb-67e0-4062-927a-2410a9375825', '638fff1c-9764-48a7-98bc-e9616815d565', '0ec82b25-364f-40ff-b87d-6bc40600211e', 10.000, 3.50, 35.00),
	('06207e86-719d-4611-b0ab-ea3ed1f114d5', '911d68ba-6663-49f7-8ff9-b536d5e53486', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 3.000, 15.00, 45.00),
	('dfc2543d-a840-451f-b75a-a9cd9f6dd21c', '911d68ba-6663-49f7-8ff9-b536d5e53486', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 12.000, 3.00, 36.00),
	('a29e864a-0e14-4991-86b2-c13d3c43338e', 'b1440a02-1561-4da7-8a05-aea3015f01d4', '82673d46-1454-4399-ad8a-369818f9a188', 14.000, 12.00, 168.00),
	('c27c19c4-1baa-4d54-8a4c-e1b290318d4f', '990f2624-f746-4c21-98af-736c9bd55066', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 3.000, 14.00, 42.00),
	('6ca2a52e-cac2-424a-bd99-c09c4565091b', '990f2624-f746-4c21-98af-736c9bd55066', '0ec82b25-364f-40ff-b87d-6bc40600211e', 4.000, 3.50, 14.00),
	('de44aa95-e5bf-40ee-8005-3d935207b34e', '24a1d45c-5b96-4405-8eb9-de7159356f17', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 3.000, 22.00, 66.00),
	('857d1641-d296-45b6-bbb4-40d64dd922e4', '24a1d45c-5b96-4405-8eb9-de7159356f17', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 6.000, 3.00, 18.00),
	('00dddcd7-7d59-49bc-8f0b-cd29a52d3ece', '73ff5a10-132d-4023-83f3-e80d2c0124dd', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 2.000, 15.00, 30.00),
	('c9320730-4f7b-4d2e-bbd0-f5fb4802c5a0', '73ff5a10-132d-4023-83f3-e80d2c0124dd', 'f6cc591e-1b83-432b-abe3-da5892336968', 10.000, 8.00, 80.00);


--
-- Data for Name: movimentacoes_estoque; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.movimentacoes_estoque VALUES
	('e68d8c29-2aac-42e9-806d-0cf98cc7d900', '2026-11-10 11:58:00', 'ENTRADA_COMPRA', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 36.000, 6.4900, '2027-03-10 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.437', NULL),
	('13359c54-1cc9-4574-a057-1c01b3c41e4a', '2026-11-10 11:38:00', 'ENTRADA_COMPRA', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 24.000, 3.7900, '2027-02-08 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.447', NULL),
	('fc898c8c-ab2c-4383-baae-18e58f2f680d', '2026-11-10 11:55:00', 'ENTRADA_COMPRA', '036f2b18-112e-45e1-8aca-26f51072e4f6', NULL, 2.000, 38.0000, '2027-05-09 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.454', NULL),
	('eed8266d-83ce-458f-9e5f-50e264dcfe82', '2026-11-10 11:59:00', 'ENTRADA_COMPRA', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 3.000, 45.9000, '2027-04-09 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.461', NULL),
	('cf504374-e3bd-49a8-82ce-784232eb4253', '2026-11-10 11:42:00', 'ENTRADA_COMPRA', '2c6e6888-2b74-4ca0-9418-bc526decd9f2', NULL, 2.000, 52.0000, '2027-04-09 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.467', NULL),
	('f3217dfc-4c04-4377-8c6a-7b715fcacb42', '2026-11-10 11:00:00', 'ENTRADA_COMPRA', '09a7884f-c7b2-4136-b951-3a6eb116fa19', NULL, 1.500, 36.0000, '2027-01-09 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.473', NULL),
	('9f6cf713-fb51-44c8-a445-e11deb32f8d4', '2026-11-10 11:03:00', 'ENTRADA_COMPRA', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 2.000, 48.0000, '2026-12-25 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.48', NULL),
	('f88c4eca-a96a-4dce-8e8d-e1d2b203bc2b', '2026-11-10 11:03:00', 'ENTRADA_COMPRA', '2c18e42a-63af-4e58-8e5c-0a5a5c228cd1', NULL, 2.000, 24.0000, NULL, NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.485', NULL),
	('a076c1d1-76c1-45dc-83ac-7e7472efb2be', '2026-11-10 11:09:00', 'ENTRADA_COMPRA', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 4.000, 18.0000, '2026-11-14 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.491', NULL),
	('368d38fb-28ab-4779-9c3b-c996b92a284e', '2026-11-10 11:42:00', 'ENTRADA_COMPRA', '9646ddd5-2688-4ada-8289-1af269562d63', NULL, 3.000, 14.0000, '2026-11-16 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.499', NULL),
	('e81d150c-4806-4d21-a8e2-55be4bc31aac', '2026-11-10 11:55:00', 'ENTRADA_COMPRA', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 10.000, 4.5900, NULL, NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.504', NULL),
	('9fb49993-abf9-43db-9e1a-3388a354b332', '2026-11-10 11:22:00', 'ENTRADA_COMPRA', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 5.000, 5.2000, '2027-03-10 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.509', NULL),
	('c583ab1e-74aa-4d7c-bf44-8e25a3bb519d', '2026-11-10 11:06:00', 'ENTRADA_COMPRA', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 60.000, 0.8000, '2026-12-01 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.515', NULL),
	('6f98acf5-bbc1-41e7-b093-16a7977b8beb', '2026-11-10 11:33:00', 'ENTRADA_COMPRA', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 6.000, 6.9000, NULL, NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.521', NULL),
	('ca669147-daa3-4044-88a4-1cf4ac05acdc', '2026-11-10 11:51:00', 'ENTRADA_COMPRA', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 100.000, 1.1000, NULL, NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.528', NULL),
	('595af6ea-f4cf-47c7-818a-4a91d0650753', '2026-11-10 11:47:00', 'ENTRADA_COMPRA', 'f8731655-bf06-4a3e-b2bf-1f07ff49b9e5', NULL, 100.000, 0.9500, NULL, NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.534', NULL),
	('1998f323-7241-4cb7-a722-7dd3b0c8194f', '2026-11-10 11:15:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, 'ddeed58d-503d-49ce-b75e-b0be86a78bf9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.575', NULL),
	('ab1143d2-04f4-44b9-bcb7-83cfe916fd69', '2026-11-10 11:15:00', 'SAIDA_PRODUCAO', '036f2b18-112e-45e1-8aca-26f51072e4f6', NULL, 0.050, NULL, NULL, NULL, NULL, 'ddeed58d-503d-49ce-b75e-b0be86a78bf9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.577', NULL),
	('4fe77a95-10b2-4505-abb2-57c5c473dbd9', '2026-11-10 11:15:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.020, NULL, NULL, NULL, NULL, 'ddeed58d-503d-49ce-b75e-b0be86a78bf9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.582', NULL),
	('881dc227-f3cf-460c-bdf0-f9e0494bdb7b', '2026-11-10 11:15:00', 'SAIDA_PRODUCAO', '2c18e42a-63af-4e58-8e5c-0a5a5c228cd1', NULL, 0.100, NULL, NULL, NULL, NULL, 'ddeed58d-503d-49ce-b75e-b0be86a78bf9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.584', NULL),
	('b4d40a72-ff5a-43bd-b5cd-6c068cef0616', '2026-11-10 11:15:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.300, NULL, NULL, NULL, NULL, 'ddeed58d-503d-49ce-b75e-b0be86a78bf9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.587', NULL),
	('917ce05b-db24-4ecd-b123-b21484ac0150', '2026-11-10 11:15:00', 'ENTRADA_PRODUCAO', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 30.000, NULL, NULL, NULL, NULL, 'ddeed58d-503d-49ce-b75e-b0be86a78bf9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.589', NULL),
	('999c4d35-a92c-4823-83df-e58c921cfbd7', '2026-11-10 11:35:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, '84111e47-6f5e-4dba-9d8d-9935c5c1e9b2', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.597', NULL),
	('539a018f-e6f9-4a76-8aaa-c80cbb64ef88', '2026-11-10 11:35:00', 'SAIDA_PRODUCAO', '2c6e6888-2b74-4ca0-9418-bc526decd9f2', NULL, 0.060, NULL, NULL, NULL, NULL, '84111e47-6f5e-4dba-9d8d-9935c5c1e9b2', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.599', NULL),
	('2fa12d61-c182-4396-9792-fed30a5fd01d', '2026-11-10 11:35:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.020, NULL, NULL, NULL, NULL, '84111e47-6f5e-4dba-9d8d-9935c5c1e9b2', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.601', NULL),
	('597bb35c-38de-454e-a1cf-0c98094a38c8', '2026-11-10 11:35:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.300, NULL, NULL, NULL, NULL, '84111e47-6f5e-4dba-9d8d-9935c5c1e9b2', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.602', NULL),
	('bcc7d126-a949-41ca-bc30-aa7587f8811c', '2026-11-10 11:35:00', 'ENTRADA_PRODUCAO', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 30.000, NULL, NULL, NULL, NULL, '84111e47-6f5e-4dba-9d8d-9935c5c1e9b2', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.603', NULL),
	('f509bf7a-0223-4b49-a102-f2fafb7bf2bd', '2026-11-10 11:31:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, '9fa7ab9b-3c9c-43f7-8db5-e14c449e44e8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.612', NULL),
	('20275cea-4251-44f2-a840-c35d7b0a0b9a', '2026-11-10 11:31:00', 'SAIDA_PRODUCAO', '09a7884f-c7b2-4136-b951-3a6eb116fa19', NULL, 0.080, NULL, NULL, NULL, NULL, '9fa7ab9b-3c9c-43f7-8db5-e14c449e44e8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.613', NULL),
	('16d543f0-9419-4fa6-b0e9-4877ed053745', '2026-11-10 11:31:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.020, NULL, NULL, NULL, NULL, '9fa7ab9b-3c9c-43f7-8db5-e14c449e44e8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.616', NULL),
	('c05047ff-73c9-4a21-b5d9-39e184712489', '2026-11-10 11:31:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.300, NULL, NULL, NULL, NULL, '9fa7ab9b-3c9c-43f7-8db5-e14c449e44e8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.617', NULL),
	('544cb177-ec06-4e85-b1de-a5ab5d10ca4e', '2026-11-10 11:31:00', 'ENTRADA_PRODUCAO', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 30.000, NULL, NULL, NULL, NULL, '9fa7ab9b-3c9c-43f7-8db5-e14c449e44e8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.619', NULL),
	('83f5555b-c93e-4d50-a538-a037c31d77eb', '2026-11-10 11:06:00', 'SAIDA_PRODUCAO', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 0.600, NULL, NULL, NULL, NULL, 'ed14e78e-ba13-4b0c-8130-1bc560e41ca6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.625', NULL),
	('1c56b1f5-5635-4d5a-8b2e-5eb29b172e93', '2026-11-10 11:06:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, 'ed14e78e-ba13-4b0c-8130-1bc560e41ca6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.627', NULL),
	('171d9577-b105-4b47-95c0-5d399e575ec5', '2026-11-10 11:06:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.500, NULL, NULL, NULL, NULL, 'ed14e78e-ba13-4b0c-8130-1bc560e41ca6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.629', NULL),
	('df15d70f-db24-47a8-a49b-421eb69e5ac8', '2026-11-10 11:06:00', 'ENTRADA_PRODUCAO', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 12.000, NULL, NULL, NULL, NULL, 'ed14e78e-ba13-4b0c-8130-1bc560e41ca6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.631', NULL),
	('23f02dd1-8271-41be-8eb2-35eeee247fbf', '2026-11-10 11:46:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, 'a21319cc-284e-4707-ad51-a803a14c8c52', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.639', NULL),
	('b4379173-9573-4897-95d5-9b84c6e75dd6', '2026-11-10 11:46:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, NULL, NULL, 'a21319cc-284e-4707-ad51-a803a14c8c52', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.641', NULL),
	('735077fd-6f10-4a07-8eaa-fcc901f6c567', '2026-11-10 11:46:00', 'SAIDA_PRODUCAO', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 0.400, NULL, NULL, NULL, NULL, 'a21319cc-284e-4707-ad51-a803a14c8c52', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.643', NULL),
	('97bc3622-f995-48a9-823c-c1aab541c71b', '2026-11-10 11:46:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.200, NULL, NULL, NULL, NULL, 'a21319cc-284e-4707-ad51-a803a14c8c52', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.649', NULL),
	('bbc212e9-c48b-4003-8c28-d6af8f8daa69', '2026-11-10 11:46:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, 'a21319cc-284e-4707-ad51-a803a14c8c52', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.651', NULL),
	('2f8dd7b1-1c93-4d97-9320-8295b9603890', '2026-11-10 11:46:00', 'ENTRADA_PRODUCAO', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, NULL, NULL, NULL, NULL, 'a21319cc-284e-4707-ad51-a803a14c8c52', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.654', NULL),
	('e16c69b4-1317-4fe1-8454-cfcbda060089', '2026-11-10 11:58:00', 'SAIDA_PRODUCAO', '9646ddd5-2688-4ada-8289-1af269562d63', NULL, 0.600, NULL, NULL, NULL, NULL, '76c7b38b-1766-4a23-b667-2d1ac58ab98e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.662', NULL),
	('13f87d5e-eab0-4c78-b036-cafbb5e13538', '2026-11-10 11:58:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, '76c7b38b-1766-4a23-b667-2d1ac58ab98e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.663', NULL),
	('9ef1b8e1-fdf3-423a-b584-e447af858c08', '2026-11-10 11:58:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 1.000, NULL, NULL, NULL, NULL, '76c7b38b-1766-4a23-b667-2d1ac58ab98e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.665', NULL),
	('26bcb3ed-bb5b-46e0-8fbf-daa6c59e0059', '2026-11-10 11:58:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, '76c7b38b-1766-4a23-b667-2d1ac58ab98e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.666', NULL),
	('5be8bf6c-3e74-4072-be64-8a75ac84749e', '2026-11-10 11:58:00', 'ENTRADA_PRODUCAO', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 6.000, NULL, NULL, NULL, NULL, '76c7b38b-1766-4a23-b667-2d1ac58ab98e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.668', NULL),
	('e21cf806-04ef-413b-9638-96e3ef8e126c', '2026-11-10 11:27:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.300, NULL, NULL, NULL, NULL, '74a05087-69b9-4110-a067-6dcf27214134', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.675', NULL),
	('65558af0-5677-4eb8-b5ee-2366cd0fad39', '2026-11-10 11:27:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, '74a05087-69b9-4110-a067-6dcf27214134', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.677', NULL),
	('d69ef367-8505-4a83-9368-c8416d2bf619', '2026-11-10 11:27:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.250, NULL, NULL, NULL, NULL, '74a05087-69b9-4110-a067-6dcf27214134', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.681', NULL),
	('fef0810f-7890-438b-9299-5e4b35260a00', '2026-11-10 11:27:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, '74a05087-69b9-4110-a067-6dcf27214134', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.683', NULL),
	('3a5ba9ca-68e4-4459-804b-c477ab3b54f9', '2026-11-10 11:27:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, NULL, NULL, '74a05087-69b9-4110-a067-6dcf27214134', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.684', NULL),
	('3dccbc44-6488-42cb-a0d4-7818837db189', '2026-11-10 11:27:00', 'SAIDA_PRODUCAO', '036f2b18-112e-45e1-8aca-26f51072e4f6', NULL, 0.080, NULL, NULL, NULL, NULL, '74a05087-69b9-4110-a067-6dcf27214134', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.685', NULL),
	('5817d92a-32c3-42c8-b166-3d70457809ea', '2026-11-10 11:27:00', 'SAIDA_PRODUCAO', 'f8731655-bf06-4a3e-b2bf-1f07ff49b9e5', NULL, 10.000, NULL, NULL, NULL, NULL, '74a05087-69b9-4110-a067-6dcf27214134', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.687', NULL),
	('4722b7e1-9c2c-44df-9b18-d10cb68805ef', '2026-11-10 11:27:00', 'ENTRADA_PRODUCAO', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 10.000, NULL, NULL, NULL, NULL, '74a05087-69b9-4110-a067-6dcf27214134', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.689', NULL),
	('1db32af8-4053-4b16-acf2-411dde366d03', '2026-11-10 11:17:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, 'abf256dd-7a8a-46ec-abeb-4bde0a0ed458', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.697', NULL),
	('5eddc692-f30c-4f7f-9dcc-e92699f6630a', '2026-11-10 11:17:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.200, NULL, NULL, NULL, NULL, 'abf256dd-7a8a-46ec-abeb-4bde0a0ed458', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.698', NULL),
	('e6ee639e-b648-4166-8641-da12a5584c9e', '2026-11-10 11:17:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, 'abf256dd-7a8a-46ec-abeb-4bde0a0ed458', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.699', NULL),
	('0d0fc233-a7db-42db-a2d2-a3089b64388d', '2026-11-10 11:17:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.300, NULL, NULL, NULL, NULL, 'abf256dd-7a8a-46ec-abeb-4bde0a0ed458', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.7', NULL),
	('b508cc24-44bb-4eb3-902b-dd268fef250e', '2026-11-10 11:17:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.150, NULL, NULL, NULL, NULL, 'abf256dd-7a8a-46ec-abeb-4bde0a0ed458', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.703', NULL),
	('75377bf7-dc29-4b08-b6c6-15726cedfbbe', '2026-11-10 11:17:00', 'ENTRADA_PRODUCAO', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, NULL, NULL, NULL, NULL, 'abf256dd-7a8a-46ec-abeb-4bde0a0ed458', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.705', NULL),
	('725784e5-4dd1-48e9-bda4-959d0cd36413', '2026-11-10 15:56:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, NULL, NULL, NULL, '2f519863-db5f-406c-bdcd-9a441c3016b9', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.715', NULL),
	('120c7db8-56a4-4210-9ba4-ef9b32118d6c', '2026-11-10 15:56:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 3.000, NULL, NULL, NULL, '2f519863-db5f-406c-bdcd-9a441c3016b9', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.719', NULL),
	('fd220647-10ad-4deb-a4a6-9325fab3a167', '2026-11-10 18:06:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, NULL, NULL, NULL, '71c3b7a5-bf79-4745-ae01-3ca630cae338', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.727', NULL),
	('12a1c113-0b83-4910-b2d1-964ddc5a0e6a', '2026-11-10 18:06:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 6.000, NULL, NULL, NULL, '71c3b7a5-bf79-4745-ae01-3ca630cae338', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.729', NULL),
	('63ccae8d-0a62-4884-9dba-29cb1affdd9b', '2026-11-10 15:17:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 6.000, NULL, NULL, NULL, 'b03674d5-a823-4b1c-b758-ed7c83b7340b', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.735', NULL),
	('80de7fc6-5ab1-4468-8099-f8e9fae34a11', '2026-11-10 15:17:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 3.000, NULL, NULL, NULL, 'b03674d5-a823-4b1c-b758-ed7c83b7340b', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.737', NULL),
	('3de7133a-482e-4b85-861b-77581204445c', '2026-11-10 18:31:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 6.000, NULL, NULL, NULL, '39681ce9-cd80-48a2-836c-1e29ae11c05d', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.744', NULL),
	('d9da48f5-9614-4cfa-819b-017664cb06a3', '2026-11-10 18:31:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, NULL, NULL, NULL, '39681ce9-cd80-48a2-836c-1e29ae11c05d', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.746', NULL),
	('5e93c488-ddf4-4426-903a-4452a9b89cad', '2026-11-10 22:37:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 9.000, NULL, NULL, NULL, '2b7a175f-8100-4a40-b26e-256480d7d3b2', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.755', NULL),
	('77aecb57-06d5-4801-8a25-a3c63e85603a', '2026-11-10 22:37:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, NULL, NULL, NULL, '2b7a175f-8100-4a40-b26e-256480d7d3b2', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.756', NULL),
	('13a108c8-22bb-45ca-b858-bac3a64b57a8', '2026-11-10 13:02:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 3.000, NULL, NULL, NULL, 'ba25a378-0c9d-409d-a646-d67ecb952687', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.765', NULL),
	('33d3297a-b985-4c41-bcca-ec52a02fb1ee', '2026-11-10 13:02:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 1.000, NULL, NULL, NULL, 'ba25a378-0c9d-409d-a646-d67ecb952687', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.766', NULL),
	('3fcaef17-73de-4d64-85f6-50fa19262935', '2026-11-11 11:35:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, '92423412-2964-4508-b5df-092865d6a7fc', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.799', NULL),
	('adc5e6de-05d2-4cb3-a1b4-55dca0b47cf0', '2026-11-11 11:35:00', 'SAIDA_PRODUCAO', '036f2b18-112e-45e1-8aca-26f51072e4f6', NULL, 0.050, NULL, NULL, NULL, NULL, '92423412-2964-4508-b5df-092865d6a7fc', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.8', NULL),
	('201323bb-bde8-437c-9b64-f7a0da6fc018', '2026-11-11 11:35:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.020, NULL, NULL, NULL, NULL, '92423412-2964-4508-b5df-092865d6a7fc', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.802', NULL),
	('c7899ae8-bcac-49cc-aa56-5734e30d0037', '2026-11-11 11:35:00', 'SAIDA_PRODUCAO', '2c18e42a-63af-4e58-8e5c-0a5a5c228cd1', NULL, 0.100, NULL, NULL, NULL, NULL, '92423412-2964-4508-b5df-092865d6a7fc', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.804', NULL),
	('82ea626c-f250-4f0a-a2cc-30620c406367', '2026-11-11 11:35:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.300, NULL, NULL, NULL, NULL, '92423412-2964-4508-b5df-092865d6a7fc', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.805', NULL),
	('cbfa8a4c-c2ef-418f-9ea0-1147813afe60', '2026-11-11 11:35:00', 'ENTRADA_PRODUCAO', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 30.000, NULL, NULL, NULL, NULL, '92423412-2964-4508-b5df-092865d6a7fc', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.806', NULL),
	('8a33415c-2fac-47eb-8846-916f0f2f585a', '2026-11-11 11:20:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, 'a338ddb2-712f-46bd-a541-b243057f9f0f', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.812', NULL),
	('a40eef68-e094-4e49-b96f-dd4cf5ea057f', '2026-11-11 11:20:00', 'SAIDA_PRODUCAO', '2c6e6888-2b74-4ca0-9418-bc526decd9f2', NULL, 0.060, NULL, NULL, NULL, NULL, 'a338ddb2-712f-46bd-a541-b243057f9f0f', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.814', NULL),
	('171f2efa-46fd-4ce4-b68f-c095fd0f226e', '2026-11-11 11:20:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.020, NULL, NULL, NULL, NULL, 'a338ddb2-712f-46bd-a541-b243057f9f0f', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.815', NULL),
	('afe0f3bb-5c4f-4921-9ceb-9227c39dd55a', '2026-11-11 11:20:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.300, NULL, NULL, NULL, NULL, 'a338ddb2-712f-46bd-a541-b243057f9f0f', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.816', NULL),
	('ab19379c-1e72-4c6e-9c42-afcb4e91557c', '2026-11-11 11:20:00', 'ENTRADA_PRODUCAO', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 30.000, NULL, NULL, NULL, NULL, 'a338ddb2-712f-46bd-a541-b243057f9f0f', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.82', NULL),
	('df48d0d5-5fe4-4a5f-98ff-f4107d21a208', '2026-11-11 11:25:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, '4189b6b0-ffcf-4bd0-bc1e-2d5de939c8c4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.826', NULL),
	('0b15e2c9-3e85-4dfd-9647-dd8b7e48a6fc', '2026-11-11 11:25:00', 'SAIDA_PRODUCAO', '09a7884f-c7b2-4136-b951-3a6eb116fa19', NULL, 0.080, NULL, NULL, NULL, NULL, '4189b6b0-ffcf-4bd0-bc1e-2d5de939c8c4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.827', NULL),
	('b0863de1-8bf2-45f3-8086-966ec9f0ad61', '2026-11-11 11:25:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.020, NULL, NULL, NULL, NULL, '4189b6b0-ffcf-4bd0-bc1e-2d5de939c8c4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.829', NULL),
	('e85c81a6-0d5e-4457-bffb-e1407588100a', '2026-11-11 11:25:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.300, NULL, NULL, NULL, NULL, '4189b6b0-ffcf-4bd0-bc1e-2d5de939c8c4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.83', NULL),
	('e20b5162-4ad3-4947-a03f-d705ff5b9542', '2026-11-11 11:25:00', 'ENTRADA_PRODUCAO', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 30.000, NULL, NULL, NULL, NULL, '4189b6b0-ffcf-4bd0-bc1e-2d5de939c8c4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.831', NULL),
	('66fd42a4-5ab9-4956-a284-45a504f22e8e', '2026-11-11 11:05:00', 'SAIDA_PRODUCAO', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 0.600, NULL, NULL, NULL, NULL, '08504d5a-e05a-4142-b8ca-241b47c74a82', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.838', NULL),
	('4949089f-18e7-4dae-bb5b-d4996377d45e', '2026-11-11 11:05:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, '08504d5a-e05a-4142-b8ca-241b47c74a82', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.839', NULL),
	('de82bd18-a73e-4171-9c86-b799b2bf9def', '2026-11-11 11:05:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.500, NULL, NULL, NULL, NULL, '08504d5a-e05a-4142-b8ca-241b47c74a82', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.84', NULL),
	('a6a1dcb2-3738-47c2-a52e-1d9ccfb39509', '2026-11-11 11:05:00', 'ENTRADA_PRODUCAO', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 12.000, NULL, NULL, NULL, NULL, '08504d5a-e05a-4142-b8ca-241b47c74a82', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.841', NULL),
	('c18bfb89-01a9-448a-9ca6-1b6ae063fd2b', '2026-11-11 11:49:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, '13d55aec-1e28-4919-b2da-c86abcdb53c8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.848', NULL),
	('195102c7-d28a-4795-bc57-50e1334b66bd', '2026-11-11 11:49:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, NULL, NULL, '13d55aec-1e28-4919-b2da-c86abcdb53c8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.851', NULL),
	('a73e9330-77d1-4f45-a986-6f5de507013c', '2026-11-11 11:49:00', 'SAIDA_PRODUCAO', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 0.400, NULL, NULL, NULL, NULL, '13d55aec-1e28-4919-b2da-c86abcdb53c8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.854', NULL),
	('61c89d8a-9c48-4381-8753-19ea3518172d', '2026-11-11 11:49:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.200, NULL, NULL, NULL, NULL, '13d55aec-1e28-4919-b2da-c86abcdb53c8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.856', NULL),
	('9e4238af-b6cd-4b1c-8dcd-e2186f46adfe', '2026-11-11 11:49:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, '13d55aec-1e28-4919-b2da-c86abcdb53c8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.858', NULL),
	('c9bc671a-8b67-4bfc-b193-ce204fed58e9', '2026-11-11 11:49:00', 'ENTRADA_PRODUCAO', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, NULL, NULL, NULL, NULL, '13d55aec-1e28-4919-b2da-c86abcdb53c8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.859', NULL),
	('2b7294a3-f384-4841-acf7-4e7f53bb1c45', '2026-11-11 11:14:00', 'SAIDA_PRODUCAO', '9646ddd5-2688-4ada-8289-1af269562d63', NULL, 0.600, NULL, NULL, NULL, NULL, 'c95cb72f-f94b-4641-9682-d97cb834ffbc', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.867', NULL),
	('c12b69b9-f627-43b1-bde3-4aec07b1a690', '2026-11-11 11:14:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, 'c95cb72f-f94b-4641-9682-d97cb834ffbc', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.869', NULL),
	('0e813e40-82ea-4917-9f7b-2783e2cb03ca', '2026-11-11 11:14:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 1.000, NULL, NULL, NULL, NULL, 'c95cb72f-f94b-4641-9682-d97cb834ffbc', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.871', NULL),
	('57641483-370b-4383-aa93-cf1007c9a9da', '2026-11-11 11:14:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, 'c95cb72f-f94b-4641-9682-d97cb834ffbc', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.872', NULL),
	('1691d14b-299a-49df-96b3-7f8227626253', '2026-11-11 11:14:00', 'ENTRADA_PRODUCAO', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 6.000, NULL, NULL, NULL, NULL, 'c95cb72f-f94b-4641-9682-d97cb834ffbc', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.874', NULL),
	('291a9e88-29df-4d90-aa0d-d1bb0648300f', '2026-11-11 11:56:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.300, NULL, NULL, NULL, NULL, '2ec0954e-f7ff-492c-b215-2c6ba3240e82', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.881', NULL),
	('274b8a80-0f8c-4cd6-ba1b-d273f50f1796', '2026-11-11 11:56:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, '2ec0954e-f7ff-492c-b215-2c6ba3240e82', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.883', NULL),
	('f86f2963-b06c-41b3-8e7d-e7706759be17', '2026-11-11 11:56:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.250, NULL, NULL, NULL, NULL, '2ec0954e-f7ff-492c-b215-2c6ba3240e82', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.884', NULL),
	('f0189c22-37b6-4368-b6da-6cf763d3db23', '2026-11-11 11:56:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, '2ec0954e-f7ff-492c-b215-2c6ba3240e82', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.886', NULL),
	('4940dd85-a8c9-421b-9ddd-62a6c380de80', '2026-11-11 11:56:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, NULL, NULL, '2ec0954e-f7ff-492c-b215-2c6ba3240e82', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.887', NULL),
	('bf430749-4e9c-4d3a-a184-05c2ffc8e73c', '2026-11-11 11:56:00', 'SAIDA_PRODUCAO', '036f2b18-112e-45e1-8aca-26f51072e4f6', NULL, 0.080, NULL, NULL, NULL, NULL, '2ec0954e-f7ff-492c-b215-2c6ba3240e82', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.889', NULL),
	('e672d020-e879-48f7-80a7-83f1e2ef93d5', '2026-11-11 11:56:00', 'SAIDA_PRODUCAO', 'f8731655-bf06-4a3e-b2bf-1f07ff49b9e5', NULL, 10.000, NULL, NULL, NULL, NULL, '2ec0954e-f7ff-492c-b215-2c6ba3240e82', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.891', NULL),
	('8a64927e-3f6b-4a79-b988-f59a24b3fcff', '2026-11-11 11:56:00', 'ENTRADA_PRODUCAO', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 10.000, NULL, NULL, NULL, NULL, '2ec0954e-f7ff-492c-b215-2c6ba3240e82', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.892', NULL),
	('dcd26aab-48dd-47e2-b083-86e025c745bf', '2026-11-11 11:41:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, '7e590c0f-c8f9-4cc3-bd0a-e424270c87c6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.9', NULL),
	('06f457c5-8f7d-45db-9fee-f664d8a48a05', '2026-11-11 11:41:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.200, NULL, NULL, NULL, NULL, '7e590c0f-c8f9-4cc3-bd0a-e424270c87c6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.902', NULL),
	('484f3693-067d-40de-88d9-9600526ac59f', '2026-11-11 11:41:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, '7e590c0f-c8f9-4cc3-bd0a-e424270c87c6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.906', NULL),
	('949d6092-b1d7-4b93-a17e-5555579debf1', '2026-11-11 11:41:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.300, NULL, NULL, NULL, NULL, '7e590c0f-c8f9-4cc3-bd0a-e424270c87c6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.909', NULL),
	('0831b68c-cfd9-4f78-8336-5c638f8485fe', '2026-11-11 11:41:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.150, NULL, NULL, NULL, NULL, '7e590c0f-c8f9-4cc3-bd0a-e424270c87c6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.911', NULL),
	('9ea7e71e-7cd9-4f7a-8624-f05f4164739e', '2026-11-11 11:41:00', 'ENTRADA_PRODUCAO', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, NULL, NULL, NULL, NULL, '7e590c0f-c8f9-4cc3-bd0a-e424270c87c6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.913', NULL),
	('ae4d3422-4d03-49b8-a38f-71ab28d3aa00', '2026-11-11 21:11:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 10.000, NULL, NULL, NULL, '0f30aff5-1e36-45a9-8dab-e9519a49a285', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.924', NULL),
	('70aa0c82-8a95-447d-93e6-a70d79c88660', '2026-11-11 21:11:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 3.000, NULL, NULL, NULL, '0f30aff5-1e36-45a9-8dab-e9519a49a285', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.926', NULL),
	('82b17b8f-7a6b-48b2-bfad-6818972feca0', '2026-11-11 22:06:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 3.000, NULL, NULL, NULL, '17d100a9-24ac-4393-a735-45a973ffa52a', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.934', NULL),
	('276af125-ce2b-44b7-b7e8-f2420bad6456', '2026-11-11 22:06:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 10.000, NULL, NULL, NULL, '17d100a9-24ac-4393-a735-45a973ffa52a', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.935', NULL),
	('83dbd1bf-576b-4de6-a5f1-a47839bd1997', '2026-11-11 20:06:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, NULL, NULL, NULL, '76448859-393b-4969-9870-e2ea9e429df0', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.944', NULL),
	('99fa61ac-87bc-40d7-ae21-5296d35afafc', '2026-11-11 20:06:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 3.000, NULL, NULL, NULL, '76448859-393b-4969-9870-e2ea9e429df0', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.945', NULL),
	('27956698-e3ef-45f1-a884-6041628707b8', '2026-11-11 17:24:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, NULL, NULL, NULL, '05c3baaa-ca21-4ef6-ad54-71320938f8b3', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.952', NULL),
	('8d6f01f6-bcf5-40e5-b9b3-0bf29c89455a', '2026-11-11 17:24:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 10.000, NULL, NULL, NULL, '05c3baaa-ca21-4ef6-ad54-71320938f8b3', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.953', NULL),
	('0dc01290-a5aa-449c-807d-41a8b82be719', '2026-11-11 16:13:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 6.000, NULL, NULL, NULL, '89b9d082-6b7c-4bda-9346-f35f470f4051', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.961', NULL),
	('1c431da1-83ad-43eb-ac1d-4ac8350334ed', '2026-11-11 16:13:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 2.000, NULL, NULL, NULL, '89b9d082-6b7c-4bda-9346-f35f470f4051', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.963', NULL),
	('9472cecf-5e6c-441d-b671-18029446f3dd', '2026-11-12 12:07:00', 'ENTRADA_COMPRA', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 36.000, 6.4900, '2027-03-12 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.971', NULL),
	('04fb4276-6b9b-46aa-8060-260aa45ff590', '2026-11-12 12:49:00', 'ENTRADA_COMPRA', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 24.000, 3.7900, '2027-02-10 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.976', NULL),
	('37b5818d-2460-490a-9ad0-7a08827ad913', '2026-11-12 12:19:00', 'ENTRADA_COMPRA', '036f2b18-112e-45e1-8aca-26f51072e4f6', NULL, 2.000, 38.0000, '2027-05-11 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.983', NULL),
	('c4fb48fb-3588-402c-99bd-64f2baa01b8d', '2026-11-12 12:44:00', 'ENTRADA_COMPRA', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 3.000, 45.9000, '2027-04-11 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.988', NULL),
	('02c11b17-482c-4c6e-8380-b208945819ac', '2026-11-12 12:16:00', 'ENTRADA_COMPRA', '2c6e6888-2b74-4ca0-9418-bc526decd9f2', NULL, 2.000, 52.0000, '2027-04-11 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.998', NULL),
	('565768ce-65ce-4eb1-a31e-c8e88898327d', '2026-11-12 12:01:00', 'ENTRADA_COMPRA', '09a7884f-c7b2-4136-b951-3a6eb116fa19', NULL, 1.500, 36.0000, '2027-01-11 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.003', NULL),
	('92d07cf4-42aa-4465-9c17-7f01c3bfd298', '2026-11-12 12:46:00', 'ENTRADA_COMPRA', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 2.000, 48.0000, '2026-12-27 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.007', NULL),
	('7c8910a2-deee-4b84-ada7-329ccf948ab1', '2026-11-12 12:32:00', 'ENTRADA_COMPRA', '2c18e42a-63af-4e58-8e5c-0a5a5c228cd1', NULL, 2.000, 24.0000, NULL, NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.012', NULL),
	('53d0575c-2d7a-493c-9a22-393187eb928b', '2026-11-12 12:04:00', 'ENTRADA_COMPRA', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 10.000, 4.5900, NULL, NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.017', NULL),
	('5cc4cc42-aaee-43b7-a102-e176dfedcdb4', '2026-11-12 12:56:00', 'ENTRADA_COMPRA', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 5.000, 5.2000, '2027-03-12 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.023', NULL),
	('04a46a34-79c4-463e-84fb-b006913ff9f8', '2026-11-12 12:14:00', 'ENTRADA_COMPRA', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 60.000, 0.8000, '2026-12-03 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.028', NULL),
	('556e474c-edfa-4b60-9a3e-3a57cd01f573', '2026-11-12 12:48:00', 'ENTRADA_COMPRA', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 6.000, 6.9000, NULL, NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.037', NULL),
	('3fcd7b57-8524-4778-a94e-f1702b825901', '2026-11-12 11:04:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, 'db49612a-a367-4ab9-9bc6-1b55b5bfc2e3', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.074', NULL),
	('f2fbbe04-a7c0-4805-8ff3-e804b7b3b3b5', '2026-11-12 11:04:00', 'SAIDA_PRODUCAO', '036f2b18-112e-45e1-8aca-26f51072e4f6', NULL, 0.100, NULL, NULL, NULL, NULL, 'db49612a-a367-4ab9-9bc6-1b55b5bfc2e3', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.076', NULL),
	('b8b7acf2-06be-4117-8ef9-b118775250f3', '2026-11-12 11:04:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.040, NULL, NULL, NULL, NULL, 'db49612a-a367-4ab9-9bc6-1b55b5bfc2e3', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.078', NULL),
	('51924d33-5d18-44e4-a6fb-eed84b69dded', '2026-11-12 11:04:00', 'SAIDA_PRODUCAO', '2c18e42a-63af-4e58-8e5c-0a5a5c228cd1', NULL, 0.200, NULL, NULL, NULL, NULL, 'db49612a-a367-4ab9-9bc6-1b55b5bfc2e3', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.081', NULL),
	('a6ed86f3-cb58-46dc-8605-64dea15f9187', '2026-11-12 11:04:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.600, NULL, NULL, NULL, NULL, 'db49612a-a367-4ab9-9bc6-1b55b5bfc2e3', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.082', NULL),
	('334c669a-2d68-4093-b3a4-16ca526874d0', '2026-11-12 11:04:00', 'ENTRADA_PRODUCAO', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 60.000, NULL, NULL, NULL, NULL, 'db49612a-a367-4ab9-9bc6-1b55b5bfc2e3', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.084', NULL),
	('6829d524-a16c-4bc0-a65e-614ef48d9d41', '2026-11-12 11:05:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, '2bf2371b-45c2-4b8f-be24-ca7c5ad1b452', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.092', NULL),
	('fb1d60f6-8799-4ec8-a8ac-3b441ed20db1', '2026-11-12 11:05:00', 'SAIDA_PRODUCAO', '2c6e6888-2b74-4ca0-9418-bc526decd9f2', NULL, 0.060, NULL, NULL, NULL, NULL, '2bf2371b-45c2-4b8f-be24-ca7c5ad1b452', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.094', NULL),
	('51c285a6-6304-42c1-843d-dd68ca32ce5c', '2026-11-12 11:05:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.020, NULL, NULL, NULL, NULL, '2bf2371b-45c2-4b8f-be24-ca7c5ad1b452', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.096', NULL),
	('675f456f-93f1-435f-ae9d-dd18509e7ab7', '2026-11-12 11:05:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.300, NULL, NULL, NULL, NULL, '2bf2371b-45c2-4b8f-be24-ca7c5ad1b452', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.097', NULL),
	('6bb04487-c1ef-49d4-870b-c1b9bc732c55', '2026-11-12 11:05:00', 'ENTRADA_PRODUCAO', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 30.000, NULL, NULL, NULL, NULL, '2bf2371b-45c2-4b8f-be24-ca7c5ad1b452', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.099', NULL),
	('7ad74dff-0427-4032-affb-116c2d019d48', '2026-11-12 11:54:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, '0389b41a-6072-48e4-b8d9-7cbe185bcce9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.107', NULL),
	('dbcd468b-3c71-4552-bd73-70933da94894', '2026-11-12 11:54:00', 'SAIDA_PRODUCAO', '09a7884f-c7b2-4136-b951-3a6eb116fa19', NULL, 0.160, NULL, NULL, NULL, NULL, '0389b41a-6072-48e4-b8d9-7cbe185bcce9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.109', NULL),
	('4ca64039-5d04-4c66-bb49-71771e369147', '2026-11-12 11:54:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.040, NULL, NULL, NULL, NULL, '0389b41a-6072-48e4-b8d9-7cbe185bcce9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.111', NULL),
	('bcbd5e5c-4d02-4221-8d4a-dd7063b13f1f', '2026-11-12 11:54:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.600, NULL, NULL, NULL, NULL, '0389b41a-6072-48e4-b8d9-7cbe185bcce9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.113', NULL),
	('b6353eea-31dc-4c13-a184-c276e4f21e64', '2026-11-12 11:54:00', 'ENTRADA_PRODUCAO', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 60.000, NULL, NULL, NULL, NULL, '0389b41a-6072-48e4-b8d9-7cbe185bcce9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.115', NULL),
	('5af1e4fb-b4dd-4285-8c39-ff8ede633050', '2026-11-12 11:03:00', 'SAIDA_PRODUCAO', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 0.600, NULL, NULL, NULL, NULL, '36d2a97a-8b6f-4c29-91e0-89463176696b', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.124', NULL),
	('9ab7464d-e09f-4919-b84c-4da0c5cd536a', '2026-11-12 11:03:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, '36d2a97a-8b6f-4c29-91e0-89463176696b', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.126', NULL),
	('7d56d33a-1b35-43b8-965d-3bcd6d796746', '2026-11-12 11:03:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.500, NULL, NULL, NULL, NULL, '36d2a97a-8b6f-4c29-91e0-89463176696b', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.127', NULL),
	('fd488ce9-c825-4f73-b3ee-24ba5184f2b8', '2026-11-12 11:03:00', 'ENTRADA_PRODUCAO', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 12.000, NULL, NULL, NULL, NULL, '36d2a97a-8b6f-4c29-91e0-89463176696b', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.128', NULL),
	('3eb98941-7ba1-49b9-8df5-a8a76a496996', '2026-11-12 11:37:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, 'b1a426ca-ad96-4aa8-89f3-6b841c41c799', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.137', NULL),
	('d403877a-80ae-40ff-85e7-6900a74c2b94', '2026-11-12 11:37:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, NULL, NULL, 'b1a426ca-ad96-4aa8-89f3-6b841c41c799', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.139', NULL),
	('3f5305d7-ae6b-44c9-985b-e032209f39c0', '2026-11-12 11:37:00', 'SAIDA_PRODUCAO', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 0.400, NULL, NULL, NULL, NULL, 'b1a426ca-ad96-4aa8-89f3-6b841c41c799', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.14', NULL),
	('bf00df93-3edf-42a7-af20-d44b3b785a72', '2026-11-12 11:37:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.200, NULL, NULL, NULL, NULL, 'b1a426ca-ad96-4aa8-89f3-6b841c41c799', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.142', NULL),
	('4d86eac8-3c77-4b5f-8985-cab7d8087d2b', '2026-11-12 11:37:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, 'b1a426ca-ad96-4aa8-89f3-6b841c41c799', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.143', NULL),
	('bf383159-c7a9-4b13-8788-882c75f22243', '2026-11-12 11:37:00', 'ENTRADA_PRODUCAO', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, NULL, NULL, NULL, NULL, 'b1a426ca-ad96-4aa8-89f3-6b841c41c799', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.145', NULL),
	('4937c08c-1319-4ee5-983e-fec5564d978d', '2026-11-12 11:43:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, 'ea7b60e9-912b-45cb-ac7b-e07087da4005', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.151', NULL),
	('17f37e1c-1df6-4638-949b-dab37fece198', '2026-11-12 11:43:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.200, NULL, NULL, NULL, NULL, 'ea7b60e9-912b-45cb-ac7b-e07087da4005', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.152', NULL),
	('1b066d32-42dd-4456-9a78-b6dea5a5b32f', '2026-11-12 11:43:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, 'ea7b60e9-912b-45cb-ac7b-e07087da4005', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.153', NULL),
	('23bcfbab-99f0-4053-8f12-4822491ecb61', '2026-11-12 11:43:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.300, NULL, NULL, NULL, NULL, 'ea7b60e9-912b-45cb-ac7b-e07087da4005', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.155', NULL),
	('f18afebe-a90e-4980-a330-f1adefb27b8d', '2026-11-12 11:43:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.150, NULL, NULL, NULL, NULL, 'ea7b60e9-912b-45cb-ac7b-e07087da4005', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.157', NULL),
	('10bcc67b-b716-42a7-85bd-44c637edba2f', '2026-11-12 11:43:00', 'ENTRADA_PRODUCAO', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, NULL, NULL, NULL, NULL, 'ea7b60e9-912b-45cb-ac7b-e07087da4005', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.158', NULL),
	('2e6a6758-c90c-40d4-87c7-0f82de9c484b', '2026-11-12 14:20:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, NULL, NULL, NULL, '2f1d4581-a151-4cc9-9363-c3de6434d116', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.165', NULL),
	('1223f593-1c01-4996-b8c5-f47a7c23b420', '2026-11-12 14:20:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 20.000, NULL, NULL, NULL, '2f1d4581-a151-4cc9-9363-c3de6434d116', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.167', NULL),
	('b4ab20f7-a261-4712-b4e8-0f695b2d8c81', '2026-11-12 21:57:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 3.000, NULL, NULL, NULL, '3a10ddaa-04fc-4363-936e-c68c8769a474', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.173', NULL),
	('ce425b60-f6a1-4c17-863b-3bd399d7abb2', '2026-11-12 21:57:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 1.000, NULL, NULL, NULL, '3a10ddaa-04fc-4363-936e-c68c8769a474', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.175', NULL),
	('06bca2be-dd5f-4323-bd11-fc57538cfaf0', '2026-11-12 16:20:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 17.000, NULL, NULL, NULL, '1418c918-6ba4-4721-829e-ce9a7d9bf4b7', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.181', NULL),
	('2f3cc245-2f23-4514-9d56-125fa21dbcc8', '2026-11-12 16:20:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, NULL, NULL, NULL, '1418c918-6ba4-4721-829e-ce9a7d9bf4b7', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.183', NULL),
	('0d0520da-acf8-496b-8af8-ada84cd23baa', '2026-11-12 14:32:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 2.000, NULL, NULL, NULL, '9f7ee5a7-cc9e-4d1f-b965-dee41385cc18', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.19', NULL),
	('2eb07e03-6356-4221-bcf0-237f178e6891', '2026-11-12 14:32:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 2.000, NULL, NULL, NULL, '9f7ee5a7-cc9e-4d1f-b965-dee41385cc18', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.195', NULL),
	('4ebaacc8-bb24-40b8-9020-d287559000d6', '2026-11-12 15:49:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, NULL, NULL, NULL, 'ee02591e-111a-4e30-bdb5-4ffe4a2a381a', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.201', NULL),
	('b853c59f-2af2-4387-a365-2e4f56de1828', '2026-11-12 15:49:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 3.000, NULL, NULL, NULL, 'ee02591e-111a-4e30-bdb5-4ffe4a2a381a', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.202', NULL),
	('3edb65b7-e0c4-48c3-a8f9-b2f57f8c34f0', '2026-11-13 10:52:00', 'ENTRADA_COMPRA', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 2.000, 18.0000, '2026-11-17 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.217', NULL),
	('809a1e38-0987-4f46-a8a9-c88502ddbefb', '2026-11-13 11:46:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, '457aa10e-2128-4b83-92b1-3d45dc948e4d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.233', NULL),
	('1e9b8bb8-ead3-4488-80b4-868fbe56c65e', '2026-11-13 11:46:00', 'SAIDA_PRODUCAO', '2c6e6888-2b74-4ca0-9418-bc526decd9f2', NULL, 0.060, NULL, NULL, NULL, NULL, '457aa10e-2128-4b83-92b1-3d45dc948e4d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.234', NULL),
	('b63cb23c-cc3c-4bc5-a67a-04fcd92961ee', '2026-11-13 11:46:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.020, NULL, NULL, NULL, NULL, '457aa10e-2128-4b83-92b1-3d45dc948e4d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.236', NULL),
	('fcf258bc-f6b0-40bd-8c19-31dd3eb6e18b', '2026-11-13 11:46:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.300, NULL, NULL, NULL, NULL, '457aa10e-2128-4b83-92b1-3d45dc948e4d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.237', NULL),
	('208a30ed-5382-45ff-b0af-1d1a4337faa8', '2026-11-13 11:46:00', 'ENTRADA_PRODUCAO', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 30.000, NULL, NULL, NULL, NULL, '457aa10e-2128-4b83-92b1-3d45dc948e4d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.241', NULL),
	('3b4b1937-3321-46d2-a7eb-3c6987cc7038', '2026-11-13 11:02:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, 'ce8feb70-aa04-4326-91b8-24a5980dd63d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.249', NULL),
	('280e8b6a-689c-4e50-a7af-d3993d2fcc12', '2026-11-13 11:02:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, NULL, NULL, 'ce8feb70-aa04-4326-91b8-24a5980dd63d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.251', NULL),
	('947ef81a-d44c-49bd-b042-915084a53fb9', '2026-11-13 11:02:00', 'SAIDA_PRODUCAO', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 0.400, NULL, NULL, NULL, NULL, 'ce8feb70-aa04-4326-91b8-24a5980dd63d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.252', NULL),
	('f58bd6df-ef7a-4660-bb00-b41d33af7e46', '2026-11-13 11:02:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.200, NULL, NULL, NULL, NULL, 'ce8feb70-aa04-4326-91b8-24a5980dd63d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.254', NULL),
	('eeac4baa-a60f-4bfc-8862-bcb8b9bc50e9', '2026-11-13 11:02:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, 'ce8feb70-aa04-4326-91b8-24a5980dd63d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.255', NULL),
	('091c2288-5463-4e42-bf3e-675ff48889b4', '2026-11-13 11:02:00', 'ENTRADA_PRODUCAO', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, NULL, NULL, NULL, NULL, 'ce8feb70-aa04-4326-91b8-24a5980dd63d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.256', NULL),
	('3dce3fc4-8ab9-472f-9545-62d39fb92d87', '2026-11-13 11:24:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, '7839e382-8690-407d-920b-2db55e1f6ee4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.265', NULL),
	('867985f1-d6cf-47a8-8932-0b04ab64bd1b', '2026-11-13 11:24:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.200, NULL, NULL, NULL, NULL, '7839e382-8690-407d-920b-2db55e1f6ee4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.266', NULL),
	('6f9de598-4eac-41c4-bcba-180610e79414', '2026-11-13 11:24:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, '7839e382-8690-407d-920b-2db55e1f6ee4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.267', NULL),
	('3a605156-e0ce-438f-ae71-1e361647fcf2', '2026-11-13 11:24:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.300, NULL, NULL, NULL, NULL, '7839e382-8690-407d-920b-2db55e1f6ee4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.269', NULL),
	('5f916e19-2fd1-4982-8017-f62cec57acb5', '2026-11-13 11:24:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.150, NULL, NULL, NULL, NULL, '7839e382-8690-407d-920b-2db55e1f6ee4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.27', NULL),
	('c1af6306-aca8-4910-b578-ce60e5c587ec', '2026-11-13 11:24:00', 'ENTRADA_PRODUCAO', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, NULL, NULL, NULL, NULL, '7839e382-8690-407d-920b-2db55e1f6ee4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.271', NULL);
INSERT INTO public.movimentacoes_estoque VALUES
	('b0f70dc2-b8b7-49d8-8ecb-3838ace7be87', '2026-11-13 15:46:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 20.000, NULL, NULL, NULL, 'd4a545c6-2a30-4c58-89c5-ee43adb23935', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.28', NULL),
	('937b5856-cb15-4ea2-a06c-eb0c8ff325f6', '2026-11-13 15:46:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 3.000, NULL, NULL, NULL, 'd4a545c6-2a30-4c58-89c5-ee43adb23935', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.281', NULL),
	('f97f5319-49cf-4446-9d48-5e6a0d71e49a', '2026-11-13 18:25:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 2.000, NULL, NULL, NULL, 'a3032ede-7129-4cc4-ad72-1ac5b38b2092', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.289', NULL),
	('09769bd3-8ade-44c8-b5cb-c5088802d20f', '2026-11-13 18:25:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 3.000, NULL, NULL, NULL, 'a3032ede-7129-4cc4-ad72-1ac5b38b2092', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.29', NULL),
	('ca7a470e-0e18-4c78-b19e-0c059b15c33c', '2026-11-13 19:25:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 6.000, NULL, NULL, NULL, '1c7d5e44-9aa7-4f6c-b508-85c801aed99a', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.296', NULL),
	('65f9f3ed-19e4-4c8b-8b50-072f3050b97b', '2026-11-13 19:25:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 1.000, NULL, NULL, NULL, '1c7d5e44-9aa7-4f6c-b508-85c801aed99a', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.298', NULL),
	('2cd2a92d-8bc4-4080-a255-0a30cb21f2af', '2026-11-13 16:03:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, NULL, NULL, NULL, 'a6f6893c-3720-405e-ba30-2da014cd0499', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.305', NULL),
	('941b13da-8e16-4900-a149-c1211beadba2', '2026-11-13 16:03:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 2.000, NULL, NULL, NULL, 'a6f6893c-3720-405e-ba30-2da014cd0499', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.306', NULL),
	('cee9ca15-f094-407d-a573-12f5d2245ad9', '2026-11-13 19:42:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 20.000, NULL, NULL, NULL, '3ba3afc3-cbf8-4b2d-9e9a-3eb851cf22e2', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.313', NULL),
	('24da3d9a-7160-4954-b60b-6ec5d0587318', '2026-11-13 19:42:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 6.000, NULL, NULL, NULL, '3ba3afc3-cbf8-4b2d-9e9a-3eb851cf22e2', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.315', NULL),
	('bd3d33c5-fbc2-48f7-823f-60a733f349a3', '2026-11-13 18:59:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 2.000, NULL, NULL, NULL, 'af09a769-0cb9-4186-bdc9-8bd1feaa98c6', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.322', NULL),
	('0338978b-f254-44fd-bc00-cd2405a27fd6', '2026-11-13 18:59:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 10.000, NULL, NULL, NULL, 'af09a769-0cb9-4186-bdc9-8bd1feaa98c6', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.324', NULL),
	('65311c7d-aca4-41e4-a841-7fba97039654', '2026-11-13 14:36:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 1.000, NULL, NULL, NULL, '97ed85dd-0a29-4855-a96c-d380b301cb79', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.331', NULL),
	('b0a620d6-f566-48e5-b6b9-3835b0431cfb', '2026-11-13 14:36:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 4.000, NULL, NULL, NULL, '97ed85dd-0a29-4855-a96c-d380b301cb79', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.332', NULL),
	('1efc3b23-c61c-4551-a085-52622f17fe85', '2026-11-13 21:31:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 6.000, NULL, NULL, NULL, '492f6664-ceae-48d0-ae37-44f1044fe397', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.34', NULL),
	('47a0eaf2-8a6e-4c38-90fc-d479ac6c8ba5', '2026-11-13 21:31:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 4.000, NULL, NULL, NULL, '492f6664-ceae-48d0-ae37-44f1044fe397', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.341', NULL),
	('e48aba77-8fd2-4516-beec-796ecb23da10', '2026-11-13 16:40:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 25.000, NULL, NULL, NULL, 'bb5fc78f-0815-4ddc-acec-cc9527a40649', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.348', NULL),
	('51730215-c977-42b2-bdc1-82ed590fe653', '2026-11-13 16:40:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 3.000, NULL, NULL, NULL, 'bb5fc78f-0815-4ddc-acec-cc9527a40649', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.35', NULL),
	('343b298e-80e0-40cc-b614-ae763212cf5d', '2026-11-13 19:06:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 4.000, NULL, NULL, NULL, 'ef26b5de-61cf-4d09-ac41-d78d7ef77d50', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.357', NULL),
	('c56cabf3-b0f9-4b28-8e21-a23951476b6b', '2026-11-13 19:06:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 2.000, NULL, NULL, NULL, 'ef26b5de-61cf-4d09-ac41-d78d7ef77d50', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.358', NULL),
	('06737445-8f43-43ce-9ee0-5cbecdbc824b', '2026-11-13 19:30:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 20.000, NULL, NULL, NULL, '56bc5d02-22c5-4af6-a76d-e54ad65e8e63', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.371', NULL),
	('15f8c581-4dc7-41a1-9bff-4f0acdf7ad0d', '2026-11-14 11:40:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, 'c56dd8af-f4aa-4725-ae97-161cfea36567', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.389', NULL),
	('58a818a7-ece5-4920-b921-9fba37ca5b83', '2026-11-14 11:40:00', 'SAIDA_PRODUCAO', '2c6e6888-2b74-4ca0-9418-bc526decd9f2', NULL, 0.120, NULL, NULL, NULL, NULL, 'c56dd8af-f4aa-4725-ae97-161cfea36567', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.391', NULL),
	('d6b38b7f-8423-46e3-a1c9-f8d2f04c7ef4', '2026-11-14 11:40:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.040, NULL, NULL, NULL, NULL, 'c56dd8af-f4aa-4725-ae97-161cfea36567', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.393', NULL),
	('5ff30c49-f7cb-4fd7-b434-cfe3b16bff6b', '2026-11-14 11:40:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.600, NULL, NULL, NULL, NULL, 'c56dd8af-f4aa-4725-ae97-161cfea36567', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.394', NULL),
	('be62ead6-8385-4be2-9d58-f45e7bf09b74', '2026-11-14 11:40:00', 'ENTRADA_PRODUCAO', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 60.000, NULL, NULL, NULL, NULL, 'c56dd8af-f4aa-4725-ae97-161cfea36567', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.395', NULL),
	('54b869fe-6bd6-4be4-a1e5-5076106cf700', '2026-11-14 11:35:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, '0b20f36e-ccc6-4948-98ec-cc46ed09d04e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.401', NULL),
	('adb79273-391f-40aa-8ec6-84ec3d46545e', '2026-11-14 11:35:00', 'SAIDA_PRODUCAO', '09a7884f-c7b2-4136-b951-3a6eb116fa19', NULL, 0.160, NULL, NULL, NULL, NULL, '0b20f36e-ccc6-4948-98ec-cc46ed09d04e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.402', NULL),
	('dbfd8c99-a27a-4a15-8116-9184dada6432', '2026-11-14 11:35:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.040, NULL, NULL, NULL, NULL, '0b20f36e-ccc6-4948-98ec-cc46ed09d04e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.403', NULL),
	('b8f18980-c67e-4ec8-ae6a-a7e30202ce15', '2026-11-14 11:35:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.600, NULL, NULL, NULL, NULL, '0b20f36e-ccc6-4948-98ec-cc46ed09d04e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.404', NULL),
	('eee01d1c-5cb2-40eb-8e6e-5ddf9b874c6d', '2026-11-14 11:35:00', 'ENTRADA_PRODUCAO', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 60.000, NULL, NULL, NULL, NULL, '0b20f36e-ccc6-4948-98ec-cc46ed09d04e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.406', NULL),
	('9bb18760-1c59-421c-9a41-d91713ac382c', '2026-11-14 11:16:00', 'SAIDA_PRODUCAO', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 0.600, NULL, NULL, NULL, NULL, 'a6058f81-7f81-430a-b756-2b0373975327', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.411', NULL),
	('18e2b4a4-e16e-4b6a-a550-6bb48b700175', '2026-11-14 11:16:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, 'a6058f81-7f81-430a-b756-2b0373975327', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.412', NULL),
	('ef42a246-7a5b-45bb-8eb3-c37f29f14366', '2026-11-14 11:16:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.500, NULL, NULL, NULL, NULL, 'a6058f81-7f81-430a-b756-2b0373975327', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.414', NULL),
	('f8181791-e692-44fd-a7fd-aa997e15b079', '2026-11-14 11:16:00', 'ENTRADA_PRODUCAO', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 12.000, NULL, NULL, NULL, NULL, 'a6058f81-7f81-430a-b756-2b0373975327', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.415', NULL),
	('edb04512-f919-4b2e-93fc-2bfa1484d10f', '2026-11-14 11:22:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, 'a988fea0-7a27-4f2a-928b-ee2cf430239e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.421', NULL),
	('f6d99e33-65fb-4e74-a516-1c7c8e6ee239', '2026-11-14 11:22:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, NULL, NULL, 'a988fea0-7a27-4f2a-928b-ee2cf430239e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.422', NULL),
	('a165b5e1-8ed3-420e-8236-110886165f9a', '2026-11-14 11:22:00', 'SAIDA_PRODUCAO', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 0.400, NULL, NULL, NULL, NULL, 'a988fea0-7a27-4f2a-928b-ee2cf430239e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.424', NULL),
	('fc3aad5e-7e81-4b78-be63-5306b585a124', '2026-11-14 11:22:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.200, NULL, NULL, NULL, NULL, 'a988fea0-7a27-4f2a-928b-ee2cf430239e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.425', NULL),
	('5ea27cc5-25d9-4250-9801-ac935163bcae', '2026-11-14 11:22:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, 'a988fea0-7a27-4f2a-928b-ee2cf430239e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.427', NULL),
	('ca5d1e6e-7a1e-4e29-ab6d-271af4ec9f3f', '2026-11-14 11:22:00', 'ENTRADA_PRODUCAO', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, NULL, NULL, NULL, NULL, 'a988fea0-7a27-4f2a-928b-ee2cf430239e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.433', NULL),
	('47073a2b-4f27-481d-8ee7-5f2a482a01e8', '2026-11-14 11:14:00', 'SAIDA_PRODUCAO', '9646ddd5-2688-4ada-8289-1af269562d63', NULL, 0.600, NULL, NULL, NULL, NULL, 'b5c7556e-4cc4-46bd-b75f-7a2bcb360ee0', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.439', NULL),
	('86d19b1a-1e0d-4e35-9939-fce1a9ac88c6', '2026-11-14 11:14:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, 'b5c7556e-4cc4-46bd-b75f-7a2bcb360ee0', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.441', NULL),
	('1419a8b7-8746-4c7e-853d-442f7ee9e8fe', '2026-11-14 11:14:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 1.000, NULL, NULL, NULL, NULL, 'b5c7556e-4cc4-46bd-b75f-7a2bcb360ee0', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.442', NULL),
	('48e25d04-83c1-4e38-a19a-3bdd30d1def2', '2026-11-14 11:14:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, 'b5c7556e-4cc4-46bd-b75f-7a2bcb360ee0', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.443', NULL),
	('8bda5214-694a-424e-9db9-be6e4223de5b', '2026-11-14 11:14:00', 'ENTRADA_PRODUCAO', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 6.000, NULL, NULL, NULL, NULL, 'b5c7556e-4cc4-46bd-b75f-7a2bcb360ee0', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.444', NULL),
	('3bc5bff8-5425-4ac7-ab2a-f173cc958a05', '2026-11-14 11:37:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.300, NULL, NULL, NULL, NULL, '9e862601-d853-4567-b2bd-0ae3adb6e540', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.449', NULL),
	('75cca1a8-83f9-4fd7-aa17-9ce556c69d9d', '2026-11-14 11:37:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, '9e862601-d853-4567-b2bd-0ae3adb6e540', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.451', NULL),
	('76d3062b-ce73-4cfb-9500-566cfce634b2', '2026-11-14 11:37:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.250, NULL, NULL, NULL, NULL, '9e862601-d853-4567-b2bd-0ae3adb6e540', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.452', NULL),
	('db2c3536-f2fe-450c-a1ee-aeb7e27e7d1a', '2026-11-14 11:37:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, '9e862601-d853-4567-b2bd-0ae3adb6e540', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.453', NULL),
	('236d5d35-e190-41de-84ce-a3dccb481d1a', '2026-11-14 11:37:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, NULL, NULL, '9e862601-d853-4567-b2bd-0ae3adb6e540', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.454', NULL),
	('be5b086b-99a7-4a20-9772-cb2842eb2406', '2026-11-14 11:37:00', 'SAIDA_PRODUCAO', '036f2b18-112e-45e1-8aca-26f51072e4f6', NULL, 0.080, NULL, NULL, NULL, NULL, '9e862601-d853-4567-b2bd-0ae3adb6e540', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.455', NULL),
	('6f3a9571-b84d-43ef-bfe4-d59a45e2a611', '2026-11-14 11:37:00', 'SAIDA_PRODUCAO', 'f8731655-bf06-4a3e-b2bf-1f07ff49b9e5', NULL, 10.000, NULL, NULL, NULL, NULL, '9e862601-d853-4567-b2bd-0ae3adb6e540', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.456', NULL),
	('f58f6554-8fa9-4948-a392-5ac34ed6e33f', '2026-11-14 11:37:00', 'ENTRADA_PRODUCAO', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 10.000, NULL, NULL, NULL, NULL, '9e862601-d853-4567-b2bd-0ae3adb6e540', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.457', NULL),
	('78497765-30d9-4198-8ac5-40e24822bea8', '2026-11-14 19:15:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, NULL, NULL, NULL, '401a43c9-dcf3-41b3-841f-89401b6078f2', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.463', NULL),
	('730179ea-6af1-436c-81c5-6d9c153b1780', '2026-11-14 19:15:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 10.000, NULL, NULL, NULL, '401a43c9-dcf3-41b3-841f-89401b6078f2', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.464', NULL),
	('460b1d1f-303a-48d5-8f48-76a8d65ec539', '2026-11-14 21:32:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 25.000, NULL, NULL, NULL, '7fbf2237-9ae1-4ce8-a712-29c131d5d99d', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.471', NULL),
	('34f3e90c-fbb4-4e12-9970-7655e4717627', '2026-11-14 21:32:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 6.000, NULL, NULL, NULL, '7fbf2237-9ae1-4ce8-a712-29c131d5d99d', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.472', NULL),
	('a891a159-92f7-4dff-992a-cabcfef2c190', '2026-11-14 13:01:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, NULL, NULL, NULL, 'b5504f69-164b-4a93-90c5-b9d126be0e17', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.48', NULL),
	('7e4afa52-b0a3-4588-9e56-367ee4c2a4c8', '2026-11-14 13:01:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 20.000, NULL, NULL, NULL, 'b5504f69-164b-4a93-90c5-b9d126be0e17', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.481', NULL),
	('0f0a4fcb-a6e0-4e27-bb6d-99e864d4faad', '2026-11-14 13:13:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 1.000, NULL, NULL, NULL, 'b01b0f85-ed5f-49da-a2e7-dbbcda588165', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.486', NULL),
	('73e52a68-bf89-45c9-b832-6f963421ead3', '2026-11-14 13:13:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 3.000, NULL, NULL, NULL, 'b01b0f85-ed5f-49da-a2e7-dbbcda588165', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.487', NULL),
	('aca5f4e4-a90b-4e85-988b-2ae6a70974c3', '2026-11-14 14:03:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, NULL, NULL, NULL, '1fe1a3f3-590e-4b60-a67b-4e7f396d8fd8', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.494', NULL),
	('bf14abc5-f4b3-4f9a-a4d9-0f7c97b77d91', '2026-11-14 14:03:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 6.000, NULL, NULL, NULL, '1fe1a3f3-590e-4b60-a67b-4e7f396d8fd8', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.495', NULL),
	('ef2b7dea-777c-4c30-898e-7be34f16223e', '2026-11-14 14:04:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 12.000, NULL, NULL, NULL, '71f0508b-ba3e-4fff-8ec3-2d9b89f30dde', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.504', NULL),
	('b66260ab-a0fa-4ead-81df-17142a7e27e3', '2026-11-14 14:04:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 3.000, NULL, NULL, NULL, '71f0508b-ba3e-4fff-8ec3-2d9b89f30dde', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.505', NULL),
	('1df5abee-6207-4eda-baeb-52c1b449ef98', '2026-11-14 18:29:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 10.000, NULL, NULL, NULL, '6d524b75-7a10-495b-b62d-6e65ecb57b4c', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.511', NULL),
	('0fa5f10b-04c5-4cfc-964e-430610b812e4', '2026-11-14 18:29:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 4.000, NULL, NULL, NULL, '6d524b75-7a10-495b-b62d-6e65ecb57b4c', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.512', NULL),
	('46e45c77-a136-48a7-b90b-70bb85cbfaf2', '2026-11-14 18:26:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 12.000, NULL, NULL, NULL, '2d23e2ae-b3f9-43de-a40f-544c428562e8', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.518', NULL),
	('e77476cc-fd0f-46b1-ac63-5305ca45bdf7', '2026-11-14 18:26:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, NULL, NULL, NULL, '2d23e2ae-b3f9-43de-a40f-544c428562e8', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.519', NULL),
	('598b4b78-a06b-449a-83a7-c70f463ff386', '2026-11-15 20:53:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, NULL, NULL, NULL, 'd8fd0b78-2940-4a40-a7c0-a1003994f4ef', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.538', NULL),
	('f818e298-bbf5-4ab2-82f0-6f685c701b85', '2026-11-15 20:53:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 20.000, NULL, NULL, NULL, 'd8fd0b78-2940-4a40-a7c0-a1003994f4ef', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.539', NULL),
	('fd78feb3-961f-48c4-b1ad-85bd45105776', '2026-11-15 21:23:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 3.000, NULL, NULL, NULL, 'afb20a9f-bae2-4e50-9e8b-3e3412a9a10b', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.546', NULL),
	('0f54bbad-52cc-4710-aefd-fa5cb2dd5e22', '2026-11-15 21:23:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 4.000, NULL, NULL, NULL, 'afb20a9f-bae2-4e50-9e8b-3e3412a9a10b', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.547', NULL),
	('4dd45989-d786-474f-bf03-fc253cee667f', '2026-11-15 14:01:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 4.000, NULL, NULL, NULL, 'c260604c-1e25-4be6-9238-1331a5384d2d', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.552', NULL),
	('ee697f3d-b42e-47f5-ae49-12c1443d8c3d', '2026-11-15 14:01:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 2.000, NULL, NULL, NULL, 'c260604c-1e25-4be6-9238-1331a5384d2d', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.553', NULL),
	('c6e553f9-5276-47da-b6bd-76a5104e257e', '2026-11-16 12:02:00', 'ENTRADA_COMPRA', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 3.000, 45.9000, '2027-04-15 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.565', NULL),
	('381dae79-42a1-484a-8f4e-63570e6b9e7d', '2026-11-16 12:54:00', 'ENTRADA_COMPRA', '09a7884f-c7b2-4136-b951-3a6eb116fa19', NULL, 1.500, 36.0000, '2027-01-15 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.569', NULL),
	('e3935b5f-b1fd-4079-b829-b23ced4eb3cb', '2026-11-16 12:19:00', 'ENTRADA_COMPRA', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 100.000, 1.1000, NULL, NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.577', NULL),
	('ad75cb77-d5b6-46e1-acb9-b304005410c7', '2026-11-17 10:18:00', 'ENTRADA_COMPRA', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 1.500, 18.0000, '2026-11-21 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.589', NULL),
	('15be9ac2-571e-4179-8018-60a50ef54408', '2026-11-17 10:50:00', 'ENTRADA_COMPRA', '9646ddd5-2688-4ada-8289-1af269562d63', NULL, 0.500, 14.0000, '2026-11-23 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.594', NULL),
	('b7de5e6c-fe49-4944-9a1e-372a1850ee25', '2026-11-17 11:57:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, '95a5bff8-328a-46ea-a5df-88935d7a9ec8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.609', NULL),
	('15a41c23-ca35-4d80-bbb3-cee2b2d59382', '2026-11-17 11:57:00', 'SAIDA_PRODUCAO', '036f2b18-112e-45e1-8aca-26f51072e4f6', NULL, 0.100, NULL, NULL, NULL, NULL, '95a5bff8-328a-46ea-a5df-88935d7a9ec8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.611', NULL),
	('2364fa91-101e-4de9-a7df-17388f0241a0', '2026-11-17 11:57:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.040, NULL, NULL, NULL, NULL, '95a5bff8-328a-46ea-a5df-88935d7a9ec8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.612', NULL),
	('904b0fea-21c7-4dd0-b915-5c8513e32b21', '2026-11-17 11:57:00', 'SAIDA_PRODUCAO', '2c18e42a-63af-4e58-8e5c-0a5a5c228cd1', NULL, 0.200, NULL, NULL, NULL, NULL, '95a5bff8-328a-46ea-a5df-88935d7a9ec8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.614', NULL),
	('adc51130-20fc-44c5-9d62-ba78544945ea', '2026-11-17 11:57:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.600, NULL, NULL, NULL, NULL, '95a5bff8-328a-46ea-a5df-88935d7a9ec8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.616', NULL),
	('dc8a3f26-4ec0-4531-99d6-de4c4dbbd3de', '2026-11-17 11:57:00', 'ENTRADA_PRODUCAO', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 60.000, NULL, NULL, NULL, NULL, '95a5bff8-328a-46ea-a5df-88935d7a9ec8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.617', NULL),
	('f783dc1a-6efa-4705-ad96-fdd67eb5f0a8', '2026-11-17 11:39:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, 'c16e8054-d86d-4aba-95a0-0ca5d78c892b', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.624', NULL),
	('405c73eb-2fd1-4dd1-a197-f1792ddfa266', '2026-11-17 11:39:00', 'SAIDA_PRODUCAO', '2c6e6888-2b74-4ca0-9418-bc526decd9f2', NULL, 0.060, NULL, NULL, NULL, NULL, 'c16e8054-d86d-4aba-95a0-0ca5d78c892b', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.625', NULL),
	('8c916e26-7e6c-4844-bbec-a5767f596c04', '2026-11-17 11:39:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.020, NULL, NULL, NULL, NULL, 'c16e8054-d86d-4aba-95a0-0ca5d78c892b', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.626', NULL),
	('84c92e1a-f941-4e66-95de-8d5c69c4979a', '2026-11-17 11:39:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.300, NULL, NULL, NULL, NULL, 'c16e8054-d86d-4aba-95a0-0ca5d78c892b', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.628', NULL),
	('92a8daad-5092-4398-ae77-18440d1f15b7', '2026-11-17 11:39:00', 'ENTRADA_PRODUCAO', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 30.000, NULL, NULL, NULL, NULL, 'c16e8054-d86d-4aba-95a0-0ca5d78c892b', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.629', NULL),
	('7f651c32-1539-40b3-80dc-8e2f19205425', '2026-11-17 11:09:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, '5b0f3366-1f76-4b37-b4e5-2c76eec3d2a9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.635', NULL),
	('88eebb59-4c04-49e2-877e-9f0a690676f7', '2026-11-17 11:09:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, NULL, NULL, '5b0f3366-1f76-4b37-b4e5-2c76eec3d2a9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.636', NULL),
	('77076b16-7acb-4878-af6f-d89d40d1788d', '2026-11-17 11:09:00', 'SAIDA_PRODUCAO', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 0.400, NULL, NULL, NULL, NULL, '5b0f3366-1f76-4b37-b4e5-2c76eec3d2a9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.637', NULL),
	('f4fdd30a-201a-4a18-9401-32cea8d2bfa5', '2026-11-17 11:09:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.200, NULL, NULL, NULL, NULL, '5b0f3366-1f76-4b37-b4e5-2c76eec3d2a9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.638', NULL),
	('ae4c0a73-4820-4e1f-b7af-c5ca7c6996ec', '2026-11-17 11:09:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, '5b0f3366-1f76-4b37-b4e5-2c76eec3d2a9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.639', NULL),
	('73d3bcb4-451f-4bd2-90af-4c1b12d9e76e', '2026-11-17 11:09:00', 'ENTRADA_PRODUCAO', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, NULL, NULL, NULL, NULL, '5b0f3366-1f76-4b37-b4e5-2c76eec3d2a9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.64', NULL),
	('7cd157b1-97d5-4527-b03f-014bb9678cee', '2026-11-17 11:59:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.300, NULL, NULL, NULL, NULL, '4b521a31-2da2-4494-bce5-1d169e86d5e8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.646', NULL),
	('4ed22cdd-797c-4cd3-9431-9671064e5f51', '2026-11-17 11:59:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, '4b521a31-2da2-4494-bce5-1d169e86d5e8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.647', NULL),
	('7526728f-5ac7-4aed-b306-367fb23a9653', '2026-11-17 11:59:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.250, NULL, NULL, NULL, NULL, '4b521a31-2da2-4494-bce5-1d169e86d5e8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.648', NULL),
	('15bc56bd-b0e4-47b2-90ea-82298ff48e11', '2026-11-17 11:59:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, '4b521a31-2da2-4494-bce5-1d169e86d5e8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.65', NULL),
	('9b31b79a-d245-48da-baa9-08d6042de759', '2026-11-17 11:59:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, NULL, NULL, '4b521a31-2da2-4494-bce5-1d169e86d5e8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.651', NULL),
	('daa9da66-be23-4d06-a390-a720f1712ce0', '2026-11-17 11:59:00', 'SAIDA_PRODUCAO', '036f2b18-112e-45e1-8aca-26f51072e4f6', NULL, 0.080, NULL, NULL, NULL, NULL, '4b521a31-2da2-4494-bce5-1d169e86d5e8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.652', NULL),
	('5b460eda-ed73-4f8f-b926-5072b36c5a2c', '2026-11-17 11:59:00', 'SAIDA_PRODUCAO', 'f8731655-bf06-4a3e-b2bf-1f07ff49b9e5', NULL, 10.000, NULL, NULL, NULL, NULL, '4b521a31-2da2-4494-bce5-1d169e86d5e8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.654', NULL),
	('74c3f291-020f-48f6-945d-bfa552596635', '2026-11-17 11:59:00', 'ENTRADA_PRODUCAO', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 10.000, NULL, NULL, NULL, NULL, '4b521a31-2da2-4494-bce5-1d169e86d5e8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.655', NULL),
	('1f2f9c52-d4f2-46ea-b0b2-85f0a5e02456', '2026-11-17 11:36:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, 'e49d859b-cfeb-4b46-894b-18ee6f04c583', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.661', NULL),
	('6a41dfe5-eee3-469c-b201-1270fc0d9b1f', '2026-11-30 12:12:00', 'ENTRADA_COMPRA', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 60.000, 0.8000, '2026-12-21 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.989', NULL),
	('fd4af0a8-a876-495e-9abd-9d1bac23c394', '2026-11-17 11:36:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.200, NULL, NULL, NULL, NULL, 'e49d859b-cfeb-4b46-894b-18ee6f04c583', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.662', NULL),
	('3b3c617e-2b6b-43fb-b6d0-521c0b56734a', '2026-11-17 11:36:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, 'e49d859b-cfeb-4b46-894b-18ee6f04c583', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.663', NULL),
	('f164eddb-e462-4a36-8a2b-9b5e507c9736', '2026-11-17 11:36:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.300, NULL, NULL, NULL, NULL, 'e49d859b-cfeb-4b46-894b-18ee6f04c583', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.664', NULL),
	('23f4b26f-9b54-4cc1-8914-fbde76d282a8', '2026-11-17 11:36:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.150, NULL, NULL, NULL, NULL, 'e49d859b-cfeb-4b46-894b-18ee6f04c583', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.666', NULL),
	('2c46db9b-d248-40a3-90a2-0e0e7a265571', '2026-11-17 11:36:00', 'ENTRADA_PRODUCAO', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, NULL, NULL, NULL, NULL, 'e49d859b-cfeb-4b46-894b-18ee6f04c583', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.667', NULL),
	('76979e97-3df4-4d02-b13a-f73b484bb240', '2026-11-17 15:51:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 2.000, NULL, NULL, NULL, 'aa86f5b5-3e47-4b9f-beb3-f7601ada012a', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.673', NULL),
	('01480412-f13e-4125-b20c-f55dd8f2c34d', '2026-11-17 15:51:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, NULL, NULL, NULL, 'aa86f5b5-3e47-4b9f-beb3-f7601ada012a', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.674', NULL),
	('3fa60309-f936-42d8-8341-aa2ce79b4849', '2026-11-17 22:29:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, NULL, NULL, NULL, '6250dcc8-1042-4fc2-9e6c-7884e21ce304', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.68', NULL),
	('2ec2f3ba-5b1b-444c-8153-044ac24c3aa3', '2026-11-17 22:29:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 10.000, NULL, NULL, NULL, '6250dcc8-1042-4fc2-9e6c-7884e21ce304', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.681', NULL),
	('7246de45-ec7f-434d-a6f3-20f0108164b5', '2026-11-17 18:41:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 3.000, NULL, NULL, NULL, '42e2bb67-3508-488e-92ef-b00c9bf3856f', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.687', NULL),
	('a75142ec-328f-40e9-8ea4-2e5744982479', '2026-11-17 18:28:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 3.000, NULL, NULL, NULL, '05b14cab-6f36-42a8-9ee1-36f89d662fd2', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.694', NULL),
	('9e93eca9-f896-479d-8ec7-6c1cc5e2a584', '2026-11-17 18:28:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 4.000, NULL, NULL, NULL, '05b14cab-6f36-42a8-9ee1-36f89d662fd2', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.695', NULL),
	('8c2713f2-0516-403a-a01c-46eef94dd211', '2026-11-17 14:27:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 1.000, NULL, NULL, NULL, 'b2f67b4d-688d-4da4-9b1b-3acb404df830', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.701', NULL),
	('aa44d04f-f0b5-4d57-b10d-09e07a2b1ab8', '2026-11-17 14:27:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 12.000, NULL, NULL, NULL, 'b2f67b4d-688d-4da4-9b1b-3acb404df830', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.704', NULL),
	('9cc366fc-a3e4-4fc1-a657-00a49010d403', '2026-11-17 19:31:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 2.000, NULL, NULL, NULL, '7d0c5d8e-3c15-4054-a944-57f0a2e241d5', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.71', NULL),
	('43b4de4c-f78b-4543-ab46-b924f1978b9d', '2026-11-17 19:31:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 25.000, NULL, NULL, NULL, '7d0c5d8e-3c15-4054-a944-57f0a2e241d5', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.711', NULL),
	('4335eaa8-1756-4715-a2a2-820b8f88f2a1', '2026-11-18 11:42:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, '143188ab-11cd-4020-a5ff-419d246b143c', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.733', NULL),
	('e4d0cd48-f087-43b4-a86c-f5fc562140ae', '2026-11-18 11:42:00', 'SAIDA_PRODUCAO', '2c6e6888-2b74-4ca0-9418-bc526decd9f2', NULL, 0.120, NULL, NULL, NULL, NULL, '143188ab-11cd-4020-a5ff-419d246b143c', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.734', NULL),
	('72b7cebe-3a98-4f05-b0f6-46e8b008cb54', '2026-11-18 11:42:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.040, NULL, NULL, NULL, NULL, '143188ab-11cd-4020-a5ff-419d246b143c', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.736', NULL),
	('16207c0b-c2ab-4106-a579-a58fcf81d8b0', '2026-11-18 11:42:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.600, NULL, NULL, NULL, NULL, '143188ab-11cd-4020-a5ff-419d246b143c', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.738', NULL),
	('152a3f4c-a77e-48ef-9459-28783f6deac2', '2026-11-18 11:42:00', 'ENTRADA_PRODUCAO', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 60.000, NULL, NULL, NULL, NULL, '143188ab-11cd-4020-a5ff-419d246b143c', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.739', NULL),
	('9d9445ec-fde2-4051-9eb4-2fed4e726896', '2026-11-18 11:03:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, 'c594dc2c-a279-4690-a4f8-62bc4c84bced', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.746', NULL),
	('926c9412-32f4-4121-a618-9e5325684e1c', '2026-11-18 11:03:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, NULL, NULL, 'c594dc2c-a279-4690-a4f8-62bc4c84bced', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.747', NULL),
	('c09ccb37-a24a-42ee-9d28-c427cfbe0a74', '2026-11-18 11:03:00', 'SAIDA_PRODUCAO', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 0.400, NULL, NULL, NULL, NULL, 'c594dc2c-a279-4690-a4f8-62bc4c84bced', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.748', NULL),
	('c0e7a4bd-e982-44a9-ac6d-0ba65c1cbfda', '2026-11-18 11:03:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.200, NULL, NULL, NULL, NULL, 'c594dc2c-a279-4690-a4f8-62bc4c84bced', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.75', NULL),
	('7b2114e7-845c-4eaa-9bf2-64eb049ad058', '2026-11-18 11:03:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, 'c594dc2c-a279-4690-a4f8-62bc4c84bced', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.751', NULL),
	('cf6b6c6a-7824-451a-a065-89f0e82e937d', '2026-11-18 11:03:00', 'ENTRADA_PRODUCAO', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, NULL, NULL, NULL, NULL, 'c594dc2c-a279-4690-a4f8-62bc4c84bced', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.752', NULL),
	('03965a18-ddc3-4a92-9905-2ff580237c25', '2026-11-18 11:11:00', 'SAIDA_PRODUCAO', '9646ddd5-2688-4ada-8289-1af269562d63', NULL, 0.600, NULL, NULL, NULL, NULL, '666eae57-c273-432e-b03f-ccf2d2d52109', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.758', NULL),
	('ff9a32b8-9372-4550-8509-fb1bd252ffea', '2026-11-18 11:11:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, '666eae57-c273-432e-b03f-ccf2d2d52109', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.76', NULL),
	('5911af0d-9cdd-4333-a450-f954f76eb1f4', '2026-11-18 11:11:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 1.000, NULL, NULL, NULL, NULL, '666eae57-c273-432e-b03f-ccf2d2d52109', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.761', NULL),
	('dc139def-4afb-491e-9cac-6e31598957a0', '2026-11-18 11:11:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, '666eae57-c273-432e-b03f-ccf2d2d52109', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.762', NULL),
	('2e4934cb-e793-4e78-ab68-cb79800382b9', '2026-11-18 11:11:00', 'ENTRADA_PRODUCAO', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 6.000, NULL, NULL, NULL, NULL, '666eae57-c273-432e-b03f-ccf2d2d52109', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.764', NULL),
	('110951a8-e744-468a-9dc9-55c7b0b443d2', '2026-11-18 21:59:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 20.000, NULL, NULL, NULL, 'b638c5f7-2377-4490-befb-177749ec009d', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.771', NULL),
	('59998ff1-a320-4060-bd31-f91806ac91aa', '2026-11-18 21:59:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 3.000, NULL, NULL, NULL, 'b638c5f7-2377-4490-befb-177749ec009d', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.772', NULL),
	('3a9510f8-fe21-4825-97f8-b01aa64f60fc', '2026-11-18 14:41:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 1.000, NULL, NULL, NULL, '5637a56f-aa1b-4d5f-8c47-558354864a56', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.778', NULL),
	('1372452b-300b-414c-a0b8-d6d86c6fca1f', '2026-11-18 19:12:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, NULL, NULL, NULL, '304577f6-dad0-4ab6-9861-a2a44a522500', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.784', NULL),
	('a888c4b3-abb2-4ea3-8fa9-4615b2d2914e', '2026-11-18 19:12:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 3.000, NULL, NULL, NULL, '304577f6-dad0-4ab6-9861-a2a44a522500', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.787', NULL),
	('c32d5e3c-7dfb-4573-95e2-a1cd5439f34f', '2026-11-18 17:39:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 1.000, NULL, NULL, NULL, '57fd8839-b6c0-4a87-8da9-ad112118fa2c', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.794', NULL),
	('c1f29ae1-1205-4907-9dfa-80feed35b9d0', '2026-11-18 17:39:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 2.000, NULL, NULL, NULL, '57fd8839-b6c0-4a87-8da9-ad112118fa2c', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.796', NULL),
	('cea6d855-124b-4835-86af-2a8995533a2a', '2026-11-18 20:40:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 6.000, NULL, NULL, NULL, 'a698894a-038a-40c8-8864-8ceff7b247b8', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.801', NULL),
	('f167c56d-26a9-45bf-b22e-5e21c111d4ed', '2026-11-18 20:40:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 6.000, NULL, NULL, NULL, 'a698894a-038a-40c8-8864-8ceff7b247b8', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.802', NULL),
	('2a730d30-8c6e-4741-9158-60882eb65f32', '2026-11-19 12:31:00', 'ENTRADA_COMPRA', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 36.000, 6.4900, '2027-03-19 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.814', NULL),
	('4f4c5098-46e5-4ef6-8412-e0a5017d21a5', '2026-11-19 12:48:00', 'ENTRADA_COMPRA', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 6.000, 6.9000, NULL, NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.828', NULL),
	('3c07881f-3fdd-4528-b89d-a60b77c1fd7c', '2026-11-19 12:53:00', 'ENTRADA_COMPRA', 'f8731655-bf06-4a3e-b2bf-1f07ff49b9e5', NULL, 100.000, 0.9500, NULL, NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.834', NULL),
	('4386f6b0-bb8f-4522-bd8c-4bbfe1ec86be', '2026-11-19 11:10:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, '5c40653c-32c9-4b40-b189-8628171f440a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.852', NULL),
	('0ba0c78e-1753-458e-bc8b-6419facd6780', '2026-11-19 11:10:00', 'SAIDA_PRODUCAO', '09a7884f-c7b2-4136-b951-3a6eb116fa19', NULL, 0.080, NULL, NULL, NULL, NULL, '5c40653c-32c9-4b40-b189-8628171f440a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.854', NULL),
	('7399c49f-f7ae-4ee0-83fe-b3b80819f7b5', '2026-11-19 11:10:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.020, NULL, NULL, NULL, NULL, '5c40653c-32c9-4b40-b189-8628171f440a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.855', NULL),
	('8dda846c-9fa1-4fe9-aa09-53aae276e8ef', '2026-11-19 11:10:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.300, NULL, NULL, NULL, NULL, '5c40653c-32c9-4b40-b189-8628171f440a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.857', NULL),
	('68726e19-6dcb-4be3-9fef-33301025bb72', '2026-11-19 11:10:00', 'ENTRADA_PRODUCAO', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 30.000, NULL, NULL, NULL, NULL, '5c40653c-32c9-4b40-b189-8628171f440a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.858', NULL),
	('92e8baec-ca29-4f47-b73b-0e302e0877a5', '2026-11-19 11:37:00', 'SAIDA_PRODUCAO', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 0.600, NULL, NULL, NULL, NULL, '30c54f77-6f0c-45eb-95ff-40a179ea7c20', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.865', NULL),
	('40bc2c7d-de40-4830-9867-9183bf25a138', '2026-11-19 11:37:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, '30c54f77-6f0c-45eb-95ff-40a179ea7c20', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.867', NULL),
	('a980f63d-e590-4073-a081-7e4a7d00cab0', '2026-11-19 11:37:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.500, NULL, NULL, NULL, NULL, '30c54f77-6f0c-45eb-95ff-40a179ea7c20', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.868', NULL),
	('7c4d05be-aeab-4c67-84be-eccc93bc1e3e', '2026-11-19 11:37:00', 'ENTRADA_PRODUCAO', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 12.000, NULL, NULL, NULL, NULL, '30c54f77-6f0c-45eb-95ff-40a179ea7c20', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.87', NULL),
	('0a8cdbf2-0411-4bb1-bf70-fa395a34667d', '2026-11-19 11:43:00', 'SAIDA_PRODUCAO', '9646ddd5-2688-4ada-8289-1af269562d63', NULL, 0.600, NULL, NULL, NULL, NULL, 'cdd500ed-0e7e-4091-b018-c41bc8a1e266', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.877', NULL),
	('a98e7956-c467-4bd3-8543-96e0d0942a20', '2026-11-19 11:43:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, 'cdd500ed-0e7e-4091-b018-c41bc8a1e266', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.879', NULL),
	('47debe1b-80ba-41df-a2ed-38f1d72de3c2', '2026-11-19 11:43:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 1.000, NULL, NULL, NULL, NULL, 'cdd500ed-0e7e-4091-b018-c41bc8a1e266', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.88', NULL),
	('ba869010-7c1f-409a-a1ae-f339c4b7e6f2', '2026-11-19 11:43:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, 'cdd500ed-0e7e-4091-b018-c41bc8a1e266', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.882', NULL),
	('8bc0b769-83a2-4450-9b55-55e2e2a8ed0a', '2026-11-19 11:43:00', 'ENTRADA_PRODUCAO', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 6.000, NULL, NULL, NULL, NULL, 'cdd500ed-0e7e-4091-b018-c41bc8a1e266', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.883', NULL),
	('efaa4c89-3a1c-45c5-81ac-58db4b4b3893', '2026-11-19 14:33:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 6.000, NULL, NULL, NULL, '70a07019-0d10-4836-adc3-c4ec724f04c9', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.89', NULL),
	('620f8495-c6a0-4d52-9306-b331c6025f6b', '2026-11-19 14:33:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 12.000, NULL, NULL, NULL, '70a07019-0d10-4836-adc3-c4ec724f04c9', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.892', NULL),
	('8e4a87e7-44fb-421d-989b-8043c70e1867', '2026-11-19 15:57:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 12.000, NULL, NULL, NULL, 'd13389cd-6949-4266-89e2-c315cd6586af', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.901', NULL),
	('49673f3d-ed9a-48d7-8310-9a5c3231ff5c', '2026-11-19 15:57:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, NULL, NULL, NULL, 'd13389cd-6949-4266-89e2-c315cd6586af', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.903', NULL),
	('39d4dffe-acc5-4ca0-a76f-cbfc62d2421d', '2026-11-19 16:34:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, NULL, NULL, NULL, 'e657ce88-4eff-407e-88de-9ee197da3880', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.911', NULL),
	('81e4caee-7a65-4ecc-a5f7-c4694dc9e9f7', '2026-11-19 16:34:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 10.000, NULL, NULL, NULL, 'e657ce88-4eff-407e-88de-9ee197da3880', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.912', NULL),
	('658c4dd2-6af8-4881-a1be-4b59df4b7473', '2026-11-19 13:12:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 3.000, NULL, NULL, NULL, '79ceb329-fe70-4601-b9bd-af30def49142', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.92', NULL),
	('a5b64897-733f-40dd-8f59-edbea4aca10e', '2026-11-19 13:12:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 4.000, NULL, NULL, NULL, '79ceb329-fe70-4601-b9bd-af30def49142', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.922', NULL),
	('c6eef0b0-597f-4b0b-aeef-90b2d1f9ca74', '2026-11-19 18:56:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, NULL, NULL, NULL, 'a01f3450-31cb-49a6-865b-3ccb611595c9', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.929', NULL),
	('64d7f56a-a29b-4b1c-9718-17c22410a208', '2026-11-19 18:56:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 20.000, NULL, NULL, NULL, 'a01f3450-31cb-49a6-865b-3ccb611595c9', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.931', NULL),
	('70ec1144-09ed-4432-89a3-2389c51dab02', '2026-11-19 14:53:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 4.000, NULL, NULL, NULL, 'afe39479-e613-4e4b-8a1d-00a24ef7940e', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.937', NULL),
	('5831f875-d70f-405f-8568-fd6e68e30a4b', '2026-11-19 14:53:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 4.000, NULL, NULL, NULL, 'afe39479-e613-4e4b-8a1d-00a24ef7940e', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.938', NULL),
	('8bffadea-4da2-4247-ac16-c8702c909f70', '2026-11-19 18:07:00', 'PERDA', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, 'Lata estufada', NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.941', NULL),
	('74bd5302-aa93-41ca-ac64-43c2bf292ea0', '2026-11-20 10:52:00', 'ENTRADA_COMPRA', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 1.500, 18.0000, '2026-11-24 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.951', NULL),
	('46a4ee45-1b5f-4e01-94ce-2b8cccf44ebb', '2026-11-20 10:59:00', 'ENTRADA_COMPRA', '9646ddd5-2688-4ada-8289-1af269562d63', NULL, 1.000, 14.0000, '2026-11-26 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.957', NULL),
	('d1d51c14-6db9-48c6-9845-3f11801b9ef9', '2026-11-20 11:10:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.300, NULL, NULL, NULL, NULL, 'baaa05d9-bf59-4bdb-9b95-1c20351aa116', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.975', NULL),
	('252a593f-cca4-4d23-8a9d-951b88d7e76a', '2026-11-20 11:10:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, 'baaa05d9-bf59-4bdb-9b95-1c20351aa116', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.977', NULL),
	('413aa913-0669-42b5-8a11-b4677596cf4b', '2026-11-20 11:10:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.250, NULL, NULL, NULL, NULL, 'baaa05d9-bf59-4bdb-9b95-1c20351aa116', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.978', NULL),
	('83f5eeb5-7eb3-4545-943d-837b346d3980', '2026-11-20 11:10:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, 'baaa05d9-bf59-4bdb-9b95-1c20351aa116', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.979', NULL),
	('9e7ddc45-e22c-4657-8793-c94a713e5296', '2026-11-20 11:10:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, NULL, NULL, 'baaa05d9-bf59-4bdb-9b95-1c20351aa116', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.981', NULL),
	('5423a5db-2b8e-489f-ac7f-3460adc31352', '2026-11-20 11:10:00', 'SAIDA_PRODUCAO', '036f2b18-112e-45e1-8aca-26f51072e4f6', NULL, 0.080, NULL, NULL, NULL, NULL, 'baaa05d9-bf59-4bdb-9b95-1c20351aa116', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.982', NULL),
	('2a41355d-51e4-4074-b2d3-f5707b096573', '2026-11-20 11:10:00', 'SAIDA_PRODUCAO', 'f8731655-bf06-4a3e-b2bf-1f07ff49b9e5', NULL, 10.000, NULL, NULL, NULL, NULL, 'baaa05d9-bf59-4bdb-9b95-1c20351aa116', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.983', NULL),
	('f5a1deb3-b45c-496d-909f-db65a02269fb', '2026-11-20 11:10:00', 'ENTRADA_PRODUCAO', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 10.000, NULL, NULL, NULL, NULL, 'baaa05d9-bf59-4bdb-9b95-1c20351aa116', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.985', NULL),
	('e8c4e104-efc6-493a-a359-a665c50083a8', '2026-11-20 11:53:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, '56c234d9-fcd3-4337-9095-fce1e1ed150a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.991', NULL),
	('4bf59c6d-af05-491e-81de-ef5ff80113b6', '2026-11-20 11:53:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.200, NULL, NULL, NULL, NULL, '56c234d9-fcd3-4337-9095-fce1e1ed150a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.992', NULL),
	('78d95b78-c556-4a6a-802f-2dd1ccdc6178', '2026-11-20 11:53:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, '56c234d9-fcd3-4337-9095-fce1e1ed150a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.994', NULL),
	('eed14310-fb2d-44e7-9e90-a4e450899ae2', '2026-11-20 11:53:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.300, NULL, NULL, NULL, NULL, '56c234d9-fcd3-4337-9095-fce1e1ed150a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.996', NULL),
	('957e326e-1c25-4c79-a907-397d97caeba1', '2026-11-20 11:53:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.150, NULL, NULL, NULL, NULL, '56c234d9-fcd3-4337-9095-fce1e1ed150a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.997', NULL),
	('e3276d0d-96c6-405a-a7af-7263c7caab91', '2026-11-20 11:53:00', 'ENTRADA_PRODUCAO', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, NULL, NULL, NULL, NULL, '56c234d9-fcd3-4337-9095-fce1e1ed150a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.998', NULL),
	('0eeb5a21-c28f-4ad0-8c2b-c9fbd3437b54', '2026-11-20 20:51:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 20.000, NULL, NULL, NULL, '15fb5e40-da1b-4735-a7c4-b2e440336e56', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.005', NULL),
	('ef6ff377-9f5e-4a26-89c0-45a01cedc89c', '2026-11-20 20:51:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 3.000, NULL, NULL, NULL, '15fb5e40-da1b-4735-a7c4-b2e440336e56', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.007', NULL),
	('9915e355-e1c5-4391-b02b-120835ef52c5', '2026-11-20 16:56:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 6.000, NULL, NULL, NULL, '010b4b83-42a5-48a2-9556-f2948f008111', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.012', NULL),
	('b9088655-e730-4f4a-bf1f-ef4907105bdf', '2026-11-20 19:13:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 2.000, NULL, NULL, NULL, '06d27784-358c-4f8e-a32a-cbd7cdba8602', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.018', NULL),
	('b80fe5ad-1b18-4714-bfdd-928e5cc75698', '2026-11-20 19:13:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 3.000, NULL, NULL, NULL, '06d27784-358c-4f8e-a32a-cbd7cdba8602', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.02', NULL);
INSERT INTO public.movimentacoes_estoque VALUES
	('36a3537c-9aea-4977-a82b-259add26ee87', '2026-11-20 22:44:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 12.000, NULL, NULL, NULL, 'f6e51ed0-2d13-4333-b699-3195a2c5080d', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.027', NULL),
	('38eb7acd-e89e-4d1e-89e7-25c69765c74a', '2026-11-20 22:44:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 25.000, NULL, NULL, NULL, 'f6e51ed0-2d13-4333-b699-3195a2c5080d', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.028', NULL),
	('145fea9c-11a8-4e04-bcfc-54a0ed78a262', '2026-11-20 18:42:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 3.000, NULL, NULL, NULL, 'f585acc7-0410-4502-9104-97df7e3608e4', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.036', NULL),
	('dcb7fe7e-67ab-49fd-be1e-cdecc4591a6c', '2026-11-20 18:42:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 10.000, NULL, NULL, NULL, 'f585acc7-0410-4502-9104-97df7e3608e4', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.037', NULL),
	('7bfdf813-10dc-498e-a229-2f84261d8265', '2026-11-20 14:50:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 12.000, NULL, NULL, NULL, '9fd5b599-97e6-471c-9fcb-6b3c9f734ed2', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.05', NULL),
	('dfb796dc-2449-4696-a661-adb96ff453a3', '2026-11-20 14:50:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 2.000, NULL, NULL, NULL, '9fd5b599-97e6-471c-9fcb-6b3c9f734ed2', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.051', NULL),
	('b7881ca0-a7e9-43c6-9331-e9af9f7e7aa1', '2026-11-20 21:53:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 12.000, NULL, NULL, NULL, '31901fe1-ed56-4d0f-a9c2-95939b41aea8', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.061', NULL),
	('00bff6fc-3428-4373-89ee-7c07ecaad241', '2026-11-20 21:53:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, NULL, NULL, NULL, '31901fe1-ed56-4d0f-a9c2-95939b41aea8', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.062', NULL),
	('f66fbdae-2094-4705-b658-222b7d6d5c38', '2026-11-20 17:58:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, NULL, NULL, NULL, 'cd984890-e336-47bc-9ccc-9d9d40f47598', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.069', NULL),
	('61ea05ec-4d18-49c1-b742-403eeddd5590', '2026-11-20 17:58:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 1.000, NULL, NULL, NULL, 'cd984890-e336-47bc-9ccc-9d9d40f47598', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.071', NULL),
	('37b3b9d8-1947-4e6d-84d0-5a83b6569f57', '2026-11-20 20:44:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 25.000, NULL, NULL, NULL, 'c77cac73-fd96-47c9-b7e8-c422258d18d0', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.077', NULL),
	('466e6522-e525-4056-8a60-6843aa125b13', '2026-11-20 20:44:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, NULL, NULL, NULL, 'c77cac73-fd96-47c9-b7e8-c422258d18d0', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.078', NULL),
	('05acb32b-396f-4844-88fd-75069ba58c66', '2026-11-20 16:14:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 4.000, NULL, NULL, NULL, 'da16a3f6-2d22-459d-ad20-384128885cc6', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.087', NULL),
	('4761a0ff-6c03-470e-be0e-3dfe31d04f8e', '2026-11-20 16:14:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 25.000, NULL, NULL, NULL, 'da16a3f6-2d22-459d-ad20-384128885cc6', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.088', NULL),
	('0b770820-b7c0-4be7-9dd4-abc9a2b8a9a0', '2026-11-20 21:38:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 2.000, NULL, NULL, NULL, 'a937b1a9-4e8d-42fd-99f1-041ccac22517', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.097', NULL),
	('88ab138d-47c7-4ae0-bf5e-22ef3c1406d3', '2026-11-21 11:17:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, 'fa0ca6f5-ba6c-47d0-ab03-74c0f1a8e5d8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.116', NULL),
	('0d8c48d9-cb11-4040-8ca0-646572d5f2fb', '2026-11-21 11:17:00', 'SAIDA_PRODUCAO', '036f2b18-112e-45e1-8aca-26f51072e4f6', NULL, 0.100, NULL, NULL, NULL, NULL, 'fa0ca6f5-ba6c-47d0-ab03-74c0f1a8e5d8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.117', NULL),
	('86497a79-be3f-48ad-90e6-321fd5653f50', '2026-11-21 11:17:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.040, NULL, NULL, NULL, NULL, 'fa0ca6f5-ba6c-47d0-ab03-74c0f1a8e5d8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.119', NULL),
	('bdbd2767-c5ef-4f4b-b37c-a5f697111af1', '2026-11-21 11:17:00', 'SAIDA_PRODUCAO', '2c18e42a-63af-4e58-8e5c-0a5a5c228cd1', NULL, 0.200, NULL, NULL, NULL, NULL, 'fa0ca6f5-ba6c-47d0-ab03-74c0f1a8e5d8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.12', NULL),
	('6bd2a917-5bcc-472d-9aeb-66f2f62fbaf1', '2026-11-21 11:17:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.600, NULL, NULL, NULL, NULL, 'fa0ca6f5-ba6c-47d0-ab03-74c0f1a8e5d8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.122', NULL),
	('781afd2b-e379-450f-a631-37bc21bf185e', '2026-11-21 11:17:00', 'ENTRADA_PRODUCAO', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 60.000, NULL, NULL, NULL, NULL, 'fa0ca6f5-ba6c-47d0-ab03-74c0f1a8e5d8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.123', NULL),
	('9d69484a-b1c3-4dd4-9eda-13e7c2c6b412', '2026-11-21 11:36:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, '0ff3f336-01e2-4646-9eaf-b78376059d7a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.131', NULL),
	('b12d07d5-f7aa-4c6f-8e03-8b66894d5d63', '2026-11-21 11:36:00', 'SAIDA_PRODUCAO', '2c6e6888-2b74-4ca0-9418-bc526decd9f2', NULL, 0.120, NULL, NULL, NULL, NULL, '0ff3f336-01e2-4646-9eaf-b78376059d7a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.133', NULL),
	('a215d029-0486-4210-91cd-da8997739d0b', '2026-11-21 11:36:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.040, NULL, NULL, NULL, NULL, '0ff3f336-01e2-4646-9eaf-b78376059d7a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.134', NULL),
	('c2f7da56-81b7-4a60-85f1-0c3a3bae6fda', '2026-11-21 11:36:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.600, NULL, NULL, NULL, NULL, '0ff3f336-01e2-4646-9eaf-b78376059d7a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.136', NULL),
	('6ae95365-f9e8-4ef2-b9c4-ee6c059830f1', '2026-11-21 11:36:00', 'ENTRADA_PRODUCAO', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 60.000, NULL, NULL, NULL, NULL, '0ff3f336-01e2-4646-9eaf-b78376059d7a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.137', NULL),
	('737606cb-f799-4086-9c1f-1389d3d57cd6', '2026-11-21 11:16:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, '17ecd59e-cffe-43d4-bc53-7d041812f144', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.145', NULL),
	('2d030b9b-f36f-4d32-bc43-800e39c3c101', '2026-11-21 11:16:00', 'SAIDA_PRODUCAO', '09a7884f-c7b2-4136-b951-3a6eb116fa19', NULL, 0.160, NULL, NULL, NULL, NULL, '17ecd59e-cffe-43d4-bc53-7d041812f144', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.147', NULL),
	('04c21684-205a-4ff6-8ef6-36ae50d9566f', '2026-11-21 11:16:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.040, NULL, NULL, NULL, NULL, '17ecd59e-cffe-43d4-bc53-7d041812f144', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.148', NULL),
	('944e6a2f-5286-4c63-8c32-da11b4c5d571', '2026-11-21 11:16:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.600, NULL, NULL, NULL, NULL, '17ecd59e-cffe-43d4-bc53-7d041812f144', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.15', NULL),
	('69d8a175-144b-4d0f-93ba-c2464400c216', '2026-11-21 11:16:00', 'ENTRADA_PRODUCAO', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 60.000, NULL, NULL, NULL, NULL, '17ecd59e-cffe-43d4-bc53-7d041812f144', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.151', NULL),
	('ddf239b0-5cdf-4c4d-8284-b805bdf087c2', '2026-11-21 11:00:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, 'b1fcd69e-7c4c-4cdc-bbb6-e721b595774d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.161', NULL),
	('46f5bb7a-f8ca-47d8-bc66-dec987a1497b', '2026-11-21 11:00:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, NULL, NULL, 'b1fcd69e-7c4c-4cdc-bbb6-e721b595774d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.162', NULL),
	('86e1c42e-0ac8-4cb4-9007-1aa46a2fee9c', '2026-11-21 11:00:00', 'SAIDA_PRODUCAO', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 0.400, NULL, NULL, NULL, NULL, 'b1fcd69e-7c4c-4cdc-bbb6-e721b595774d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.163', NULL),
	('e0cd8294-8f2f-4d35-a2aa-c0a3ee55bb2d', '2026-11-21 11:00:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.200, NULL, NULL, NULL, NULL, 'b1fcd69e-7c4c-4cdc-bbb6-e721b595774d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.165', NULL),
	('9690080a-d08f-4e9c-9bbb-f628ac6f33b3', '2026-11-21 11:00:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, 'b1fcd69e-7c4c-4cdc-bbb6-e721b595774d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.166', NULL),
	('c43dd5ed-1a1b-4300-b6c6-a07d977a7622', '2026-11-21 11:00:00', 'ENTRADA_PRODUCAO', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, NULL, NULL, NULL, NULL, 'b1fcd69e-7c4c-4cdc-bbb6-e721b595774d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.167', NULL),
	('01ba4109-7666-43bf-bf9c-de11d292499b', '2026-11-21 11:44:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.300, NULL, NULL, NULL, NULL, 'dfff37d6-63b6-4afc-a177-040927268941', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.175', NULL),
	('1dd3974f-547f-49a4-99be-6f867cf98421', '2026-11-21 11:44:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, 'dfff37d6-63b6-4afc-a177-040927268941', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.176', NULL),
	('85a044c9-847d-4ea4-a1da-d6fccb335e3a', '2026-11-21 11:44:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.250, NULL, NULL, NULL, NULL, 'dfff37d6-63b6-4afc-a177-040927268941', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.178', NULL),
	('484e22d3-9484-4696-9d57-3f0960c74af8', '2026-11-21 11:44:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, 'dfff37d6-63b6-4afc-a177-040927268941', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.179', NULL),
	('0150349a-8dd8-49da-98f2-fa17bdf45602', '2026-11-21 11:44:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, NULL, NULL, 'dfff37d6-63b6-4afc-a177-040927268941', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.18', NULL),
	('0ac6431c-e754-4f99-8bc2-c55cd6b40416', '2026-11-21 11:44:00', 'SAIDA_PRODUCAO', '036f2b18-112e-45e1-8aca-26f51072e4f6', NULL, 0.080, NULL, NULL, NULL, NULL, 'dfff37d6-63b6-4afc-a177-040927268941', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.182', NULL),
	('0e187ed8-e5c0-43ba-acb6-5b5015a70384', '2026-11-21 11:44:00', 'SAIDA_PRODUCAO', 'f8731655-bf06-4a3e-b2bf-1f07ff49b9e5', NULL, 10.000, NULL, NULL, NULL, NULL, 'dfff37d6-63b6-4afc-a177-040927268941', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.183', NULL),
	('14af8453-ed30-4c2d-a0b0-a99901d33034', '2026-11-21 11:44:00', 'ENTRADA_PRODUCAO', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 10.000, NULL, NULL, NULL, NULL, 'dfff37d6-63b6-4afc-a177-040927268941', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.184', NULL),
	('29605eb1-4c0c-4280-943e-6ed2bc807dcb', '2026-11-21 11:33:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, 'c16d8b1e-7ed6-4677-a3b4-daa56c20262d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.19', NULL),
	('804ac6cd-2ff4-4e76-9c73-ef73bc95a2e5', '2026-11-21 11:33:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.200, NULL, NULL, NULL, NULL, 'c16d8b1e-7ed6-4677-a3b4-daa56c20262d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.191', NULL),
	('5fdf9039-5eb2-4a93-923a-eccab0d1b1f7', '2026-11-21 11:33:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, 'c16d8b1e-7ed6-4677-a3b4-daa56c20262d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.192', NULL),
	('3614f608-8c15-4d4d-8838-27cafcb89e05', '2026-11-21 11:33:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.300, NULL, NULL, NULL, NULL, 'c16d8b1e-7ed6-4677-a3b4-daa56c20262d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.193', NULL),
	('af41c65d-9b7c-4057-b5a4-6f641f0f5670', '2026-11-21 11:33:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.150, NULL, NULL, NULL, NULL, 'c16d8b1e-7ed6-4677-a3b4-daa56c20262d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.194', NULL),
	('20da5233-6b6b-4c0e-9307-5c26e7fb1252', '2026-11-21 11:33:00', 'ENTRADA_PRODUCAO', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, NULL, NULL, NULL, NULL, 'c16d8b1e-7ed6-4677-a3b4-daa56c20262d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.195', NULL),
	('9a4856cb-900e-4d48-ad13-3f16fb295558', '2026-11-21 13:13:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, NULL, NULL, NULL, 'c530e5ed-77ec-40d8-b0fb-374ec552e302', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.202', NULL),
	('46989beb-715d-45f3-9a73-39a07b32e4bd', '2026-11-21 13:13:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 4.000, NULL, NULL, NULL, 'c530e5ed-77ec-40d8-b0fb-374ec552e302', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.203', NULL),
	('c2aa938e-8fde-48bc-92e9-91a44c9f0fc9', '2026-11-21 16:43:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 8.000, NULL, NULL, NULL, 'a4447b4c-e517-478f-828c-8cae6fb7b1d9', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.209', NULL),
	('cef36842-6aee-4db8-bc3a-60eac6fd8c6d', '2026-11-21 16:43:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 10.000, NULL, NULL, NULL, 'a4447b4c-e517-478f-828c-8cae6fb7b1d9', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.211', NULL),
	('6c81f332-9c6d-486e-bc70-cb5cd17f62af', '2026-11-21 19:20:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 3.000, NULL, NULL, NULL, '77d5e354-bf43-4d83-a400-2b2de31be974', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.219', NULL),
	('0fc8dc19-022a-414c-b7f6-4533eb23cd3f', '2026-11-21 19:20:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, NULL, NULL, NULL, '77d5e354-bf43-4d83-a400-2b2de31be974', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.22', NULL),
	('6cd98fdf-05b5-48dc-a861-1bbd011fef76', '2026-11-21 15:07:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 20.000, NULL, NULL, NULL, '8fc0985a-ccc8-4ee0-a526-fdc2147ac5b2', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.226', NULL),
	('fe2d76d4-05df-41d9-bf0b-d7f576619497', '2026-11-21 15:07:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 3.000, NULL, NULL, NULL, '8fc0985a-ccc8-4ee0-a526-fdc2147ac5b2', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.227', NULL),
	('c7fe2d35-fd13-4d15-a6e5-5ebe28207f21', '2026-11-21 15:00:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 2.000, NULL, NULL, NULL, '3315c3f3-dd9f-42d7-9bf2-67d62f9c63f0', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.233', NULL),
	('4e9af65c-4929-4ceb-85ef-340031221efa', '2026-11-21 15:00:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 20.000, NULL, NULL, NULL, '3315c3f3-dd9f-42d7-9bf2-67d62f9c63f0', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.234', NULL),
	('6b4f792f-714d-46e5-8dc3-5950364a2731', '2026-11-21 18:07:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, NULL, NULL, NULL, 'f7ac51a9-cd73-42f9-94a3-6003f618e4cf', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.242', NULL),
	('069b925d-e7d6-4aff-ab48-b24c6f606ca6', '2026-11-21 17:30:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 25.000, NULL, NULL, NULL, '55798c20-a8de-406c-8424-94c7ffe26ec6', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.249', NULL),
	('78a96c1d-1644-4d8e-bfa8-7503c85b5899', '2026-11-21 17:30:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 3.000, NULL, NULL, NULL, '55798c20-a8de-406c-8424-94c7ffe26ec6', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.25', NULL),
	('bbce64a4-bcbf-4231-91df-3a654319bc4b', '2026-11-21 13:04:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, NULL, NULL, NULL, '571cacd4-a3c3-4309-ac74-ce63cd2ef46d', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.257', NULL),
	('01835b6a-8ca5-4686-95fb-56001bce64c6', '2026-11-21 13:04:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 12.000, NULL, NULL, NULL, '571cacd4-a3c3-4309-ac74-ce63cd2ef46d', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.258', NULL),
	('35fc8dbc-c539-4660-b455-4f6159eca810', '2026-11-22 21:11:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 12.000, NULL, NULL, NULL, '279d43b4-8e0a-467e-9d93-78abeff0ef0c', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.273', NULL),
	('8f932ba0-f5db-4c7d-bbb4-4ffee9b949be', '2026-11-22 21:11:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 20.000, NULL, NULL, NULL, '279d43b4-8e0a-467e-9d93-78abeff0ef0c', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.274', NULL),
	('d5f13b38-e5eb-4653-869f-228b973dc01f', '2026-11-22 13:18:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 20.000, NULL, NULL, NULL, '790e01ad-5350-459b-9ecc-c434f75892c1', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.28', NULL),
	('fab77ebc-392e-4505-b509-d61cb962b8ef', '2026-11-22 13:18:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 25.000, NULL, NULL, NULL, '790e01ad-5350-459b-9ecc-c434f75892c1', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.282', NULL),
	('12f334d0-1d69-4b97-b890-6472576b7122', '2026-11-23 12:54:00', 'ENTRADA_COMPRA', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 24.000, 3.7900, '2027-02-21 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.292', NULL),
	('5e51c62b-738f-45f2-a92b-4a271cfbaa37', '2026-11-23 12:25:00', 'ENTRADA_COMPRA', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 3.000, 45.9000, '2027-04-22 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.296', NULL),
	('781caa29-5e61-4c21-ae7a-19eb435b117d', '2026-11-23 12:36:00', 'ENTRADA_COMPRA', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 2.000, 48.0000, '2027-01-07 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.301', NULL),
	('28c1e24a-805e-47b5-86d2-dd65ef8c71ad', '2026-11-24 11:48:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, '2c98bc56-f84d-4ec0-80e8-34d8435cc0af', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.322', NULL),
	('262ac999-ec1d-4e9d-a2f0-cdd79b9a120c', '2026-11-24 11:48:00', 'SAIDA_PRODUCAO', '036f2b18-112e-45e1-8aca-26f51072e4f6', NULL, 0.100, NULL, NULL, NULL, NULL, '2c98bc56-f84d-4ec0-80e8-34d8435cc0af', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.323', NULL),
	('91829a23-4b23-46d9-b5b5-c4993d3a8ee9', '2026-11-24 11:48:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.040, NULL, NULL, NULL, NULL, '2c98bc56-f84d-4ec0-80e8-34d8435cc0af', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.324', NULL),
	('05a63938-7128-4aea-8916-9317eb9a92e5', '2026-11-24 11:48:00', 'SAIDA_PRODUCAO', '2c18e42a-63af-4e58-8e5c-0a5a5c228cd1', NULL, 0.200, NULL, NULL, NULL, NULL, '2c98bc56-f84d-4ec0-80e8-34d8435cc0af', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.327', NULL),
	('ab643313-8425-4a40-88cc-19275b203648', '2026-11-24 11:48:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.600, NULL, NULL, NULL, NULL, '2c98bc56-f84d-4ec0-80e8-34d8435cc0af', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.328', NULL),
	('63a2c12f-3636-4b27-b1cc-de57ef0ae664', '2026-11-24 11:48:00', 'ENTRADA_PRODUCAO', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 60.000, NULL, NULL, NULL, NULL, '2c98bc56-f84d-4ec0-80e8-34d8435cc0af', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.33', NULL),
	('ddafc59e-b419-42aa-a43c-906bca5becf8', '2026-11-24 11:19:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, '1efe3de3-8ec1-4b99-aa54-a3648cc81a5d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.338', NULL),
	('34fb4047-d150-426d-b372-222046e461f3', '2026-11-24 11:19:00', 'SAIDA_PRODUCAO', '2c6e6888-2b74-4ca0-9418-bc526decd9f2', NULL, 0.060, NULL, NULL, NULL, NULL, '1efe3de3-8ec1-4b99-aa54-a3648cc81a5d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.339', NULL),
	('260f9552-4e15-4b56-b8dc-f488b1cbfaab', '2026-11-24 11:19:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.020, NULL, NULL, NULL, NULL, '1efe3de3-8ec1-4b99-aa54-a3648cc81a5d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.34', NULL),
	('d8c417bc-e51d-4101-953b-68327c9ee672', '2026-11-24 11:19:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.300, NULL, NULL, NULL, NULL, '1efe3de3-8ec1-4b99-aa54-a3648cc81a5d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.342', NULL),
	('4c04aec9-6912-403e-a048-42dd02e01ba3', '2026-11-24 11:19:00', 'ENTRADA_PRODUCAO', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 30.000, NULL, NULL, NULL, NULL, '1efe3de3-8ec1-4b99-aa54-a3648cc81a5d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.343', NULL),
	('0b27067b-29ed-4f4e-948a-a00d9aa957db', '2026-11-24 11:16:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, '90fed40d-4314-48ae-8019-a6f8dd9bb9c9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.35', NULL),
	('e964d6eb-21ee-4080-9dc5-de9fb5bcd21a', '2026-11-24 11:16:00', 'SAIDA_PRODUCAO', '09a7884f-c7b2-4136-b951-3a6eb116fa19', NULL, 0.160, NULL, NULL, NULL, NULL, '90fed40d-4314-48ae-8019-a6f8dd9bb9c9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.351', NULL),
	('95e4b60e-c557-44d4-9ba5-711ad210f97f', '2026-11-24 11:16:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.040, NULL, NULL, NULL, NULL, '90fed40d-4314-48ae-8019-a6f8dd9bb9c9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.352', NULL),
	('4aed640b-979f-4f34-beb8-156496b27940', '2026-11-24 11:16:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.600, NULL, NULL, NULL, NULL, '90fed40d-4314-48ae-8019-a6f8dd9bb9c9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.354', NULL),
	('10abb031-b4b8-446f-a39a-005984702c54', '2026-11-24 11:16:00', 'ENTRADA_PRODUCAO', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 60.000, NULL, NULL, NULL, NULL, '90fed40d-4314-48ae-8019-a6f8dd9bb9c9', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.355', NULL),
	('ca3ade5f-be49-4421-9b6c-f5e2ebae0dd9', '2026-11-24 11:40:00', 'SAIDA_PRODUCAO', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 0.600, NULL, NULL, NULL, NULL, '6c1d8b67-baeb-4ad9-9d33-eefa3e3ff4f4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.362', NULL),
	('dc1f8b1d-1f90-4960-be8d-ec7b20f42d6c', '2026-11-24 11:40:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, '6c1d8b67-baeb-4ad9-9d33-eefa3e3ff4f4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.363', NULL),
	('7fa367f6-2500-4251-93f5-3392bd3e0266', '2026-11-24 11:40:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.500, NULL, NULL, NULL, NULL, '6c1d8b67-baeb-4ad9-9d33-eefa3e3ff4f4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.364', NULL),
	('6e03771f-4c05-441f-926c-766424cdfb69', '2026-11-24 11:40:00', 'ENTRADA_PRODUCAO', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 12.000, NULL, NULL, NULL, NULL, '6c1d8b67-baeb-4ad9-9d33-eefa3e3ff4f4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.365', NULL),
	('3120df21-f13c-44a7-af45-8b98c53554c6', '2026-11-24 11:31:00', 'SAIDA_PRODUCAO', '9646ddd5-2688-4ada-8289-1af269562d63', NULL, 0.600, NULL, NULL, NULL, NULL, '5f45f7ed-a2b7-4b1f-a9c0-0ad7cd43ac68', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.371', NULL),
	('da4332c9-0bb7-4471-9c29-4dd2c6b82144', '2026-11-24 11:31:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, '5f45f7ed-a2b7-4b1f-a9c0-0ad7cd43ac68', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.372', NULL),
	('da6d4fb8-335a-4229-bc02-6c629dde2413', '2026-11-24 11:31:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 1.000, NULL, NULL, NULL, NULL, '5f45f7ed-a2b7-4b1f-a9c0-0ad7cd43ac68', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.373', NULL),
	('1b3cf08b-f234-4091-8bbe-bf99cd100b4a', '2026-11-24 11:31:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, '5f45f7ed-a2b7-4b1f-a9c0-0ad7cd43ac68', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.375', NULL),
	('8b5dcfd1-536f-43f5-b8fa-80e527d908fc', '2026-11-24 11:31:00', 'ENTRADA_PRODUCAO', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 6.000, NULL, NULL, NULL, NULL, '5f45f7ed-a2b7-4b1f-a9c0-0ad7cd43ac68', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.376', NULL),
	('3750dc11-f0cc-43b0-8653-d9e7bca424c1', '2026-11-24 11:07:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, '720670c2-dcfd-4160-8ab7-f5194d242bb4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.383', NULL),
	('6611a7c2-8626-4f02-a844-e626bca21a2d', '2026-11-24 11:07:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.200, NULL, NULL, NULL, NULL, '720670c2-dcfd-4160-8ab7-f5194d242bb4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.385', NULL),
	('94d30a25-67a5-4e3e-bd2b-9db35517898d', '2026-11-24 11:07:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, '720670c2-dcfd-4160-8ab7-f5194d242bb4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.386', NULL),
	('13045ea2-35f5-46a7-8acf-276aa9d002f8', '2026-11-24 11:07:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.300, NULL, NULL, NULL, NULL, '720670c2-dcfd-4160-8ab7-f5194d242bb4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.388', NULL),
	('fabdc734-26f8-4323-a414-8aba98527558', '2026-11-24 11:07:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.150, NULL, NULL, NULL, NULL, '720670c2-dcfd-4160-8ab7-f5194d242bb4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.389', NULL),
	('9873c55e-9be4-4188-8402-3589363d2b0c', '2026-11-24 11:07:00', 'ENTRADA_PRODUCAO', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, NULL, NULL, NULL, NULL, '720670c2-dcfd-4160-8ab7-f5194d242bb4', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.391', NULL),
	('010922b7-ffd3-4a7a-b7f1-b519c52d27dc', '2026-11-24 14:33:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 1.000, NULL, NULL, NULL, 'be45db67-5116-4e85-872e-0427be86f290', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.399', NULL),
	('08d8b7ba-b225-4c27-8692-80634349ed3f', '2026-11-24 14:33:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, NULL, NULL, NULL, 'be45db67-5116-4e85-872e-0427be86f290', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.4', NULL),
	('e78f24c4-9715-43ab-ac54-8a9b6b82c920', '2026-11-24 14:28:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 2.000, NULL, NULL, NULL, 'cab4c17c-9ad4-4905-bb26-9a6525c49282', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.408', NULL),
	('6b2a3499-fe51-4123-ade0-91d8d53cc7f2', '2026-11-24 17:02:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 3.000, NULL, NULL, NULL, '2f1d1745-a641-4111-b0ba-dfc7ce37618b', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.416', NULL),
	('7661c1a2-12e4-48e1-a27f-c006e1ae50e8', '2026-11-24 17:02:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 1.000, NULL, NULL, NULL, '2f1d1745-a641-4111-b0ba-dfc7ce37618b', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.417', NULL),
	('4765aecf-996a-413d-bb61-4421274ebc3a', '2026-11-24 21:30:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 20.000, NULL, NULL, NULL, '516dcf6b-18de-4882-ab4e-ca1df10d6ec0', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.425', NULL),
	('a89b7d7a-9f86-48d6-948f-406129645903', '2026-11-24 21:30:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, NULL, NULL, NULL, '516dcf6b-18de-4882-ab4e-ca1df10d6ec0', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.427', NULL),
	('bb11134c-3625-4e6b-a459-a8782e7fd48b', '2026-11-24 13:50:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 4.000, NULL, NULL, NULL, '407c58b9-ca96-48dd-9696-bb352cdc4073', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.435', NULL),
	('a78f6c11-e96c-4b6d-93f1-03a8d3bf5dfc', '2026-11-24 13:50:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 4.000, NULL, NULL, NULL, '407c58b9-ca96-48dd-9696-bb352cdc4073', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.437', NULL),
	('c7bfde7f-6e7c-4e6c-bae8-b3bcbc539739', '2026-11-24 20:18:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 10.000, NULL, NULL, NULL, '37005c01-b9f2-452e-9b7d-00540a6984c9', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.445', NULL),
	('0bfebe1b-7a14-4f55-aa05-7d9c7aa0dc72', '2026-11-24 20:18:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 10.000, NULL, NULL, NULL, '37005c01-b9f2-452e-9b7d-00540a6984c9', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.447', NULL),
	('c4b86502-648b-4c46-bb35-19662cf1b986', '2026-11-25 11:28:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.300, NULL, NULL, NULL, NULL, '9c7acb44-6fe3-4f99-a79d-e4d76ab8d4f0', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.475', NULL),
	('63d1c29d-71ac-4614-9915-9d92647a4fcd', '2026-11-25 11:28:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, '9c7acb44-6fe3-4f99-a79d-e4d76ab8d4f0', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.477', NULL),
	('8ab5fa65-118c-4760-ab52-9a2cd9ccd80c', '2026-11-25 11:28:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.250, NULL, NULL, NULL, NULL, '9c7acb44-6fe3-4f99-a79d-e4d76ab8d4f0', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.478', NULL),
	('310e6a46-1a22-43dd-9bf4-4398018f7e93', '2026-11-25 11:28:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, '9c7acb44-6fe3-4f99-a79d-e4d76ab8d4f0', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.48', NULL),
	('f5894504-eb6e-47c4-bcca-7aefde0ba4ad', '2026-11-25 11:28:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, NULL, NULL, '9c7acb44-6fe3-4f99-a79d-e4d76ab8d4f0', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.481', NULL),
	('38c1687f-7c8b-4d58-8528-2a70dafd8198', '2026-11-25 11:28:00', 'SAIDA_PRODUCAO', '036f2b18-112e-45e1-8aca-26f51072e4f6', NULL, 0.080, NULL, NULL, NULL, NULL, '9c7acb44-6fe3-4f99-a79d-e4d76ab8d4f0', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.483', NULL),
	('44a8a3c5-4fd4-4592-a05f-e731611860a9', '2026-11-25 11:28:00', 'SAIDA_PRODUCAO', 'f8731655-bf06-4a3e-b2bf-1f07ff49b9e5', NULL, 10.000, NULL, NULL, NULL, NULL, '9c7acb44-6fe3-4f99-a79d-e4d76ab8d4f0', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.484', NULL),
	('80b363cf-94d7-4098-82d7-847d3451bb86', '2026-11-25 11:28:00', 'ENTRADA_PRODUCAO', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 10.000, NULL, NULL, NULL, NULL, '9c7acb44-6fe3-4f99-a79d-e4d76ab8d4f0', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.486', NULL),
	('c1cbf7be-3172-492b-9b66-a7c7ecaa2fe1', '2026-11-25 11:00:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, '787f6674-5219-44ee-ad53-b6f731d78b7f', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.494', NULL),
	('a54e6d0d-0791-4568-b6c5-52e167c74df5', '2026-11-25 11:00:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.200, NULL, NULL, NULL, NULL, '787f6674-5219-44ee-ad53-b6f731d78b7f', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.495', NULL),
	('1639e285-b5fa-4b00-b2ae-1a5b4992ff9b', '2026-11-25 11:00:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, '787f6674-5219-44ee-ad53-b6f731d78b7f', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.497', NULL),
	('79bb2d4a-5dc1-4dc7-9728-383f355b7ac3', '2026-11-25 11:00:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.300, NULL, NULL, NULL, NULL, '787f6674-5219-44ee-ad53-b6f731d78b7f', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.499', NULL),
	('d3da2122-4b47-4b59-9759-194c96eaa2cc', '2026-11-25 11:00:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.150, NULL, NULL, NULL, NULL, '787f6674-5219-44ee-ad53-b6f731d78b7f', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.5', NULL),
	('d831b356-56d6-490a-9e0f-cd881c444a0d', '2026-11-25 11:00:00', 'ENTRADA_PRODUCAO', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, NULL, NULL, NULL, NULL, '787f6674-5219-44ee-ad53-b6f731d78b7f', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.502', NULL),
	('77f489e0-092d-4d00-b573-2c65ee3a5034', '2026-11-25 21:21:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 10.000, NULL, NULL, NULL, '723e9c40-d978-45e3-88f0-e199b9d5b63c', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.51', NULL),
	('11319247-6e5a-4163-8b78-e52b4dd11e07', '2026-11-25 21:21:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 25.000, NULL, NULL, NULL, '723e9c40-d978-45e3-88f0-e199b9d5b63c', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.511', NULL),
	('749499ca-1535-4ac6-8fd0-e8e08dd71e18', '2026-11-25 16:10:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, NULL, NULL, NULL, '7c0db4d0-7c4b-4b26-8656-6faff45568a0', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.52', NULL),
	('20ba3314-9699-46bc-b758-b36b50e1d896', '2026-11-25 16:10:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 3.000, NULL, NULL, NULL, '7c0db4d0-7c4b-4b26-8656-6faff45568a0', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.522', NULL),
	('71fa4c20-6f96-4a2d-9244-1d60f4fa5107', '2026-11-25 14:18:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, NULL, NULL, NULL, '291a01b9-5216-4119-8354-540f22848a96', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.533', NULL),
	('1894e0d0-6a9a-4daf-9f72-a384b89ba325', '2026-11-25 14:18:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 2.000, NULL, NULL, NULL, '291a01b9-5216-4119-8354-540f22848a96', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.537', NULL),
	('2bcb9a03-0691-4392-82a5-cf3b047c3836', '2026-11-25 19:55:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 3.000, NULL, NULL, NULL, 'b193ef8e-9c71-4b5f-bc7d-c8d2ea169f84', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.55', NULL),
	('af835a82-6af8-4f08-b961-d29d2dd0ffc3', '2026-11-25 19:55:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 20.000, NULL, NULL, NULL, 'b193ef8e-9c71-4b5f-bc7d-c8d2ea169f84', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.551', NULL),
	('eb216f23-18a6-4a90-ba50-c48b141d6b1a', '2026-11-25 13:10:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, NULL, NULL, NULL, '86dd818a-a185-46f0-8550-a9db9563696b', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.56', NULL),
	('e7944a83-1130-4e12-88f2-4f3b61e29487', '2026-11-25 13:10:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 4.000, NULL, NULL, NULL, '86dd818a-a185-46f0-8550-a9db9563696b', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.562', NULL),
	('bddf68fe-a63d-4c59-afd0-62c1577b7ed1', '2026-11-25 19:17:00', 'PERDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 3.000, NULL, NULL, 'Queimou a borda da forma', NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.565', NULL),
	('299c83e2-cba1-412a-9481-dc11e7ab5e6c', '2026-11-26 11:58:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, 'd641d320-d6e4-4093-947f-676c0a996aa0', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.588', NULL),
	('7e2a5767-188b-46cc-9abd-5b20f9259bbc', '2026-11-26 11:58:00', 'SAIDA_PRODUCAO', '09a7884f-c7b2-4136-b951-3a6eb116fa19', NULL, 0.160, NULL, NULL, NULL, NULL, 'd641d320-d6e4-4093-947f-676c0a996aa0', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.589', NULL),
	('793ec2d3-5218-445b-9fc1-90f33322688d', '2026-11-26 11:58:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.040, NULL, NULL, NULL, NULL, 'd641d320-d6e4-4093-947f-676c0a996aa0', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.591', NULL),
	('6284bc60-8256-4d83-a3d6-52b7434a4aff', '2026-11-26 11:58:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.600, NULL, NULL, NULL, NULL, 'd641d320-d6e4-4093-947f-676c0a996aa0', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.593', NULL),
	('61dbf0aa-462d-44d5-96a0-7f827604dd33', '2026-11-26 11:58:00', 'ENTRADA_PRODUCAO', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 60.000, NULL, NULL, NULL, NULL, 'd641d320-d6e4-4093-947f-676c0a996aa0', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.595', NULL),
	('f743d169-7eeb-4be3-a6ff-bfe8cb07f68b', '2026-11-26 11:13:00', 'SAIDA_PRODUCAO', '9646ddd5-2688-4ada-8289-1af269562d63', NULL, 0.600, NULL, NULL, NULL, NULL, '78c1c9ec-66fe-481d-ad68-6f4f6e1f792e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.604', NULL),
	('0919505a-fd98-4590-a67b-7366532354fc', '2026-11-26 11:13:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, '78c1c9ec-66fe-481d-ad68-6f4f6e1f792e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.605', NULL),
	('a6b0571c-52a0-495c-9a91-54dc19ddc302', '2026-11-26 11:13:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 1.000, NULL, NULL, NULL, NULL, '78c1c9ec-66fe-481d-ad68-6f4f6e1f792e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.607', NULL),
	('007393a0-c511-4947-b1fc-47ccd3b92ef4', '2026-11-26 11:13:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, '78c1c9ec-66fe-481d-ad68-6f4f6e1f792e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.608', NULL),
	('b1b35f08-c4a9-402f-bbfd-fbe543663984', '2026-11-26 11:13:00', 'ENTRADA_PRODUCAO', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 6.000, NULL, NULL, NULL, NULL, '78c1c9ec-66fe-481d-ad68-6f4f6e1f792e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.609', NULL),
	('c042ac00-0a34-44ec-9332-ab19b3dff87f', '2026-11-26 11:01:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, '3824b220-9136-4c2d-8133-34e3228ca8c6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.616', NULL),
	('f001b279-819e-41bc-a4b2-258bd2992573', '2026-11-26 11:01:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.200, NULL, NULL, NULL, NULL, '3824b220-9136-4c2d-8133-34e3228ca8c6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.617', NULL),
	('30639f79-e780-4f12-a613-5677548ce9a6', '2026-11-26 11:01:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, '3824b220-9136-4c2d-8133-34e3228ca8c6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.619', NULL),
	('ddb1463c-f2bc-4835-b881-24857d9311ae', '2026-11-26 11:01:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.300, NULL, NULL, NULL, NULL, '3824b220-9136-4c2d-8133-34e3228ca8c6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.62', NULL),
	('286b3cba-910e-46f0-97cd-ce3db32520af', '2026-11-26 11:01:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.150, NULL, NULL, NULL, NULL, '3824b220-9136-4c2d-8133-34e3228ca8c6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.621', NULL),
	('3ad85015-459c-4bba-8564-15e56fb9a82c', '2026-11-26 11:01:00', 'ENTRADA_PRODUCAO', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, NULL, NULL, NULL, NULL, '3824b220-9136-4c2d-8133-34e3228ca8c6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.623', NULL),
	('c6bb7f2e-0952-4721-a949-11a5ce33b01a', '2026-11-26 16:02:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 10.000, NULL, NULL, NULL, '0fc4b711-ac3c-4641-9afc-99512263657c', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.632', NULL),
	('27f5c299-dc73-433e-8717-38395015b7e4', '2026-11-26 16:02:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, NULL, NULL, NULL, '0fc4b711-ac3c-4641-9afc-99512263657c', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.633', NULL),
	('b8182241-3f5d-4c73-888c-e260c7370b52', '2026-11-26 13:42:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 25.000, NULL, NULL, NULL, '115f17ec-1827-44b4-9175-7be81ab9f6ca', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.641', NULL),
	('2bc74ad7-604d-42c5-b9fc-342beb6d719e', '2026-11-26 13:42:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 2.000, NULL, NULL, NULL, '115f17ec-1827-44b4-9175-7be81ab9f6ca', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.643', NULL),
	('a7062c9e-c4ce-44cc-812c-41ab336886c5', '2026-11-26 14:53:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 4.000, NULL, NULL, NULL, '4c3346f8-83dd-46da-a8df-018e50b24d9c', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.651', NULL),
	('f5a51640-a3e6-47af-a042-1a1150673ad1', '2026-11-26 14:53:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 3.000, NULL, NULL, NULL, '4c3346f8-83dd-46da-a8df-018e50b24d9c', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.653', NULL),
	('4f524058-0821-4622-b911-7993c24565cb', '2026-11-26 16:42:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 1.000, NULL, NULL, NULL, '7519169c-07e0-43aa-b69e-6bd1b687e713', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.661', NULL),
	('4267eebb-373e-4a2c-a889-9114da4868a1', '2026-11-26 16:42:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 1.000, NULL, NULL, NULL, '7519169c-07e0-43aa-b69e-6bd1b687e713', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.663', NULL),
	('fa6d715c-25f0-407e-a766-2b956908bdb9', '2026-11-26 22:25:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 4.000, NULL, NULL, NULL, 'fcd4526b-8021-4231-94f9-63a8d19aa725', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.669', NULL),
	('86dd884a-932d-4ecf-9761-5b9263387172', '2026-11-26 22:25:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 4.000, NULL, NULL, NULL, 'fcd4526b-8021-4231-94f9-63a8d19aa725', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.671', NULL),
	('d170dd61-f9ab-4857-b024-d8af38ddde55', '2026-11-27 10:17:00', 'ENTRADA_COMPRA', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 1.000, 18.0000, '2026-12-01 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.684', NULL),
	('d6d2c8da-41cb-49ed-ab8c-72aa9315e831', '2026-11-27 10:27:00', 'ENTRADA_COMPRA', '9646ddd5-2688-4ada-8289-1af269562d63', NULL, 1.000, 14.0000, '2026-12-03 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.688', NULL),
	('81a409cd-f0ad-4140-aa70-e0f462d23d79', '2026-11-27 11:47:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, 'd2d47708-f37a-4cf1-a97a-64228b595551', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.705', NULL),
	('be64a712-250f-4fd4-aa34-33b53a8fe555', '2026-11-27 11:47:00', 'SAIDA_PRODUCAO', '036f2b18-112e-45e1-8aca-26f51072e4f6', NULL, 0.100, NULL, NULL, NULL, NULL, 'd2d47708-f37a-4cf1-a97a-64228b595551', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.707', NULL),
	('8b1f0dd1-853c-446e-bee5-892c7a4b5483', '2026-11-27 11:47:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.040, NULL, NULL, NULL, NULL, 'd2d47708-f37a-4cf1-a97a-64228b595551', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.708', NULL),
	('31ac6848-ffc6-4c8e-9aa4-90860b407ab9', '2026-11-27 11:47:00', 'SAIDA_PRODUCAO', '2c18e42a-63af-4e58-8e5c-0a5a5c228cd1', NULL, 0.200, NULL, NULL, NULL, NULL, 'd2d47708-f37a-4cf1-a97a-64228b595551', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.709', NULL),
	('ebb87d2e-56f4-45d3-92d8-07a0d8b84e55', '2026-11-27 11:47:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.600, NULL, NULL, NULL, NULL, 'd2d47708-f37a-4cf1-a97a-64228b595551', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.711', NULL),
	('d21d28bf-67fb-420b-bdf0-1aed85ec47c9', '2026-11-27 11:47:00', 'ENTRADA_PRODUCAO', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 60.000, NULL, NULL, NULL, NULL, 'd2d47708-f37a-4cf1-a97a-64228b595551', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.712', NULL),
	('3f2ef8c8-74f4-4874-8553-001e23441dc1', '2026-11-27 11:55:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, 'ade5beb0-6732-45de-9a41-d017df7f3ca6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.719', NULL),
	('edd0edd6-3c2d-49e2-95a9-2abbc1ebf96c', '2026-11-27 11:55:00', 'SAIDA_PRODUCAO', '2c6e6888-2b74-4ca0-9418-bc526decd9f2', NULL, 0.120, NULL, NULL, NULL, NULL, 'ade5beb0-6732-45de-9a41-d017df7f3ca6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.721', NULL),
	('07a57901-c0f3-469b-ac64-c2f57350b920', '2026-11-27 11:55:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.040, NULL, NULL, NULL, NULL, 'ade5beb0-6732-45de-9a41-d017df7f3ca6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.722', NULL),
	('99f0471f-fff6-4f7c-9f64-c2ee57c5f444', '2026-11-27 11:55:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.600, NULL, NULL, NULL, NULL, 'ade5beb0-6732-45de-9a41-d017df7f3ca6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.723', NULL),
	('a469b80a-e691-4f15-8f26-4bc7831e91eb', '2026-11-27 11:55:00', 'ENTRADA_PRODUCAO', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 60.000, NULL, NULL, NULL, NULL, 'ade5beb0-6732-45de-9a41-d017df7f3ca6', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.724', NULL),
	('c2f1d8fe-d703-4180-955e-bd60c2a57b40', '2026-11-27 11:29:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, 'c0eac898-7442-4031-b41e-26f9260f7e50', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.73', NULL),
	('d34dca49-170f-443a-bff6-f769aefb22fa', '2026-11-27 11:29:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, NULL, NULL, 'c0eac898-7442-4031-b41e-26f9260f7e50', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.732', NULL),
	('b6f0847a-16e8-4cc6-924c-80a954485e29', '2026-11-27 11:29:00', 'SAIDA_PRODUCAO', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 0.400, NULL, NULL, NULL, NULL, 'c0eac898-7442-4031-b41e-26f9260f7e50', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.735', NULL),
	('f4880e4b-e449-4542-8505-ca7811c34168', '2026-11-27 11:29:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.200, NULL, NULL, NULL, NULL, 'c0eac898-7442-4031-b41e-26f9260f7e50', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.737', NULL),
	('2536a185-6898-4d29-ac1b-0f07d6a7d86a', '2026-11-27 11:29:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, 'c0eac898-7442-4031-b41e-26f9260f7e50', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.738', NULL),
	('90ca1856-d6f0-42e8-8e46-14a59bee65d0', '2026-11-27 11:29:00', 'ENTRADA_PRODUCAO', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, NULL, NULL, NULL, NULL, 'c0eac898-7442-4031-b41e-26f9260f7e50', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.739', NULL),
	('2015b682-865d-41f9-9435-834e88e4d1e7', '2026-11-27 11:51:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, '7ab2e7fe-d092-40d5-80cc-2f252e4b17a7', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.746', NULL),
	('318e2cbd-2c32-42af-a182-1c969220af3c', '2026-11-27 11:51:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.200, NULL, NULL, NULL, NULL, '7ab2e7fe-d092-40d5-80cc-2f252e4b17a7', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.747', NULL),
	('8599a570-471a-46c9-98f1-c8526d9f2c0f', '2026-11-27 11:51:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, '7ab2e7fe-d092-40d5-80cc-2f252e4b17a7', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.748', NULL),
	('c1e9931d-456a-4b01-af51-a0780137a859', '2026-11-27 11:51:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.300, NULL, NULL, NULL, NULL, '7ab2e7fe-d092-40d5-80cc-2f252e4b17a7', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.75', NULL),
	('1997d51a-3ca0-4f85-9302-29b7ccc787b9', '2026-11-27 11:51:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.150, NULL, NULL, NULL, NULL, '7ab2e7fe-d092-40d5-80cc-2f252e4b17a7', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.751', NULL),
	('450bb7c0-7f3b-4362-a941-318b3182ba8c', '2026-11-27 11:51:00', 'ENTRADA_PRODUCAO', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, NULL, NULL, NULL, NULL, '7ab2e7fe-d092-40d5-80cc-2f252e4b17a7', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.753', NULL),
	('a02fec8b-46fe-4e7a-81c5-9ffc599c2ef9', '2026-11-27 20:40:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 19.000, NULL, NULL, NULL, '800fd6a2-54c9-4af8-a039-fccdf9641858', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.761', NULL),
	('70d3a964-1f68-4522-aff5-824dea17d02d', '2026-11-27 20:40:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 20.000, NULL, NULL, NULL, '800fd6a2-54c9-4af8-a039-fccdf9641858', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.763', NULL),
	('df2527c3-f35a-41c5-97d0-69ad6e0dd55b', '2026-11-27 20:35:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 20.000, NULL, NULL, NULL, '810bd6a6-7137-42d8-929b-34e0ff30565a', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.771', NULL),
	('2d838414-328a-4969-b859-83ad64cdc054', '2026-11-27 20:35:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 1.000, NULL, NULL, NULL, '810bd6a6-7137-42d8-929b-34e0ff30565a', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.772', NULL),
	('9f65f4c1-d617-4494-af1c-1acb30738ba2', '2026-11-27 16:18:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 20.000, NULL, NULL, NULL, 'c49f2703-a9b5-4853-bbf5-84c62e1d812e', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.781', NULL),
	('0c80607a-afd0-4d95-91bf-b7bad7f5c413', '2026-11-27 16:18:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, NULL, NULL, NULL, 'c49f2703-a9b5-4853-bbf5-84c62e1d812e', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.783', NULL),
	('4de0c31b-b3a4-4a63-93e7-9c1199bc8fb7', '2026-11-27 16:18:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, NULL, NULL, NULL, '680b73de-2555-4edc-9ecf-0171ca1be084', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.789', NULL),
	('aa5568e9-de07-42f0-b16d-338b827810b7', '2026-11-27 16:18:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 20.000, NULL, NULL, NULL, '680b73de-2555-4edc-9ecf-0171ca1be084', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.79', NULL),
	('a42c830a-3dc7-4f0f-9955-ae2790970c98', '2026-11-27 19:25:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 4.000, NULL, NULL, NULL, '721230a4-ad7a-4b72-a4d5-4f9b113f3bed', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.797', NULL);
INSERT INTO public.movimentacoes_estoque VALUES
	('8fe645fb-5dfb-4350-af8b-8cc01ed57fb3', '2026-11-27 19:25:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 10.000, NULL, NULL, NULL, '721230a4-ad7a-4b72-a4d5-4f9b113f3bed', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.798', NULL),
	('111b9a7a-8f69-49e1-88b1-a18ca598572d', '2026-11-27 18:38:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 8.000, NULL, NULL, NULL, 'cb0635db-c3da-48ff-bc71-ebbfed13f025', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.803', NULL),
	('5d1b36b4-a94a-4ac9-9e55-8f98c2453589', '2026-11-27 18:38:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 6.000, NULL, NULL, NULL, 'cb0635db-c3da-48ff-bc71-ebbfed13f025', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.804', NULL),
	('e5bed873-bc17-4821-98fa-abd52006577b', '2026-11-27 14:31:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 20.000, NULL, NULL, NULL, 'f6f6ba75-e67a-4a6b-af7f-f02622855b68', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.81', NULL),
	('b9e0be9d-eb9f-49be-bde1-e237e5eb6467', '2026-11-27 14:31:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 3.000, NULL, NULL, NULL, 'f6f6ba75-e67a-4a6b-af7f-f02622855b68', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.811', NULL),
	('4335668e-d888-46db-9f65-f9ee0207566a', '2026-11-27 14:28:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 6.000, NULL, NULL, NULL, '35583cff-6206-4e97-bc71-eeb0f3f2395f', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.816', NULL),
	('bc3d6183-41db-442c-80a2-c6feaccda02a', '2026-11-27 14:28:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 22.000, NULL, NULL, NULL, '35583cff-6206-4e97-bc71-eeb0f3f2395f', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.818', NULL),
	('2deca447-0a89-47e6-b44c-6d6e9f9dcc55', '2026-11-27 18:04:00', 'PERDA', '09a7884f-c7b2-4136-b951-3a6eb116fa19', NULL, 2.260, NULL, NULL, 'Pegou umidade, joguei fora', NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.824', NULL),
	('3314864a-b80b-41ed-b388-7ca058e33e9c', '2026-11-28 11:52:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, 'e677b7b6-65b6-462b-836b-fd908e92b8b1', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.838', NULL),
	('6efc35cb-886e-4ddf-b612-059054648e31', '2026-11-28 11:52:00', 'SAIDA_PRODUCAO', '2c6e6888-2b74-4ca0-9418-bc526decd9f2', NULL, 0.060, NULL, NULL, NULL, NULL, 'e677b7b6-65b6-462b-836b-fd908e92b8b1', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.839', NULL),
	('38819b44-823c-48c1-b062-ee00ad698b96', '2026-11-28 11:52:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.020, NULL, NULL, NULL, NULL, 'e677b7b6-65b6-462b-836b-fd908e92b8b1', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.839', NULL),
	('03e629dd-4800-477c-8356-ce43ba2ceaa2', '2026-11-28 11:52:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.300, NULL, NULL, NULL, NULL, 'e677b7b6-65b6-462b-836b-fd908e92b8b1', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.841', NULL),
	('60b5e5b7-375c-4750-83a8-2637aaff27b9', '2026-11-28 11:52:00', 'ENTRADA_PRODUCAO', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 30.000, NULL, NULL, NULL, NULL, 'e677b7b6-65b6-462b-836b-fd908e92b8b1', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.843', NULL),
	('a52c0b1e-66fe-4ef3-8ebf-45138e5f88d2', '2026-11-28 11:48:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, '10b39a56-32f3-42e6-b926-79dad62d1b98', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.848', NULL),
	('ab9a4840-aab5-44d3-b9f1-8514e78c503c', '2026-11-28 11:48:00', 'SAIDA_PRODUCAO', '09a7884f-c7b2-4136-b951-3a6eb116fa19', NULL, 0.160, NULL, NULL, NULL, NULL, '10b39a56-32f3-42e6-b926-79dad62d1b98', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.849', NULL),
	('7b518f28-fab1-43d9-9fd1-c8454964c197', '2026-11-28 11:48:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.040, NULL, NULL, NULL, NULL, '10b39a56-32f3-42e6-b926-79dad62d1b98', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.85', NULL),
	('3c3444a5-4ebd-48ec-a111-869d56a45742', '2026-11-28 11:48:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.600, NULL, NULL, NULL, NULL, '10b39a56-32f3-42e6-b926-79dad62d1b98', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.851', NULL),
	('bddb6720-42fc-45b0-99b5-4951397adca6', '2026-11-28 11:48:00', 'ENTRADA_PRODUCAO', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 60.000, NULL, NULL, NULL, NULL, '10b39a56-32f3-42e6-b926-79dad62d1b98', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.854', NULL),
	('31212b28-762c-4216-8e25-83c89127555e', '2026-11-28 11:16:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, '74931a05-96c7-4901-bedb-7e7a9babe43c', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.86', NULL),
	('053ba0f8-b176-4c29-87d1-677333385862', '2026-11-28 11:16:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.200, NULL, NULL, NULL, NULL, '74931a05-96c7-4901-bedb-7e7a9babe43c', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.861', NULL),
	('7169a062-2f82-401f-b579-1a659b3a7805', '2026-11-28 11:16:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, '74931a05-96c7-4901-bedb-7e7a9babe43c', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.862', NULL),
	('4a535c21-0624-4d9c-ba69-e75a41552eba', '2026-11-28 11:16:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.300, NULL, NULL, NULL, NULL, '74931a05-96c7-4901-bedb-7e7a9babe43c', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.863', NULL),
	('18ed6883-9008-438b-a705-8c6592e69f0c', '2026-11-28 11:16:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.150, NULL, NULL, NULL, NULL, '74931a05-96c7-4901-bedb-7e7a9babe43c', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.865', NULL),
	('ff21f37c-2d9a-4b10-861f-f5a535aefe22', '2026-11-28 11:16:00', 'ENTRADA_PRODUCAO', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, NULL, NULL, NULL, NULL, '74931a05-96c7-4901-bedb-7e7a9babe43c', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.87', NULL),
	('c3ad933f-b372-4ae7-b5c9-88498deba747', '2026-11-28 13:15:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 4.000, NULL, NULL, NULL, 'c3a103c4-c5df-4e8b-92f1-7cfb61adc0b9', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.875', NULL),
	('9e0f3d53-a128-4080-bfbb-425695ab25f1', '2026-11-28 13:15:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 10.000, NULL, NULL, NULL, 'c3a103c4-c5df-4e8b-92f1-7cfb61adc0b9', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.876', NULL),
	('f43b9de2-79ed-4ce5-a213-f7b4ffe8eaf1', '2026-11-28 13:35:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 6.000, NULL, NULL, NULL, 'c06d3958-2829-49cd-a3ec-7163564dc415', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.881', NULL),
	('c6106bcb-8cba-4c19-8d96-923dd30da05b', '2026-11-28 13:35:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 3.000, NULL, NULL, NULL, 'c06d3958-2829-49cd-a3ec-7163564dc415', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.882', NULL),
	('da42d1d5-5ce6-4b21-9fed-cc7c9ef8ddfa', '2026-11-28 13:36:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 4.000, NULL, NULL, NULL, '5dca3aec-65fe-4248-ab47-3efb9df0d697', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.893', NULL),
	('ad3dcf8e-ee51-4586-ada7-66d63ebe69f1', '2026-11-28 13:36:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 1.000, NULL, NULL, NULL, '5dca3aec-65fe-4248-ab47-3efb9df0d697', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.893', NULL),
	('fcebcdf4-cdd2-4cd8-ab89-263ed1dae37c', '2026-11-28 17:57:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 2.000, NULL, NULL, NULL, 'b1f9fe6a-2bc2-4899-bed0-a0a3f14d6a2a', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.899', NULL),
	('20678584-d753-4127-832d-5edd7feebefb', '2026-11-28 17:57:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 4.000, NULL, NULL, NULL, 'b1f9fe6a-2bc2-4899-bed0-a0a3f14d6a2a', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.899', NULL),
	('5bc3cd8e-5c3a-4cda-93b3-3c6c48ee1214', '2026-11-28 20:48:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 25.000, NULL, NULL, NULL, 'ba5ea9a2-76f9-48fd-b136-6d9d04cae720', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.905', NULL),
	('d0c21f77-3786-481a-9414-e3368172d9ce', '2026-11-28 20:48:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 6.000, NULL, NULL, NULL, 'ba5ea9a2-76f9-48fd-b136-6d9d04cae720', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.906', NULL),
	('908571a7-4baa-4461-9714-ea7d268cd6f2', '2026-11-28 21:12:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 2.000, NULL, NULL, NULL, '9666141e-5cbe-4cfb-89d3-c98f36847e58', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.912', NULL),
	('19235806-2f15-40f4-9d41-1167a4b7a5b6', '2026-11-28 21:12:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 25.000, NULL, NULL, NULL, '9666141e-5cbe-4cfb-89d3-c98f36847e58', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.913', NULL),
	('7bbe2be8-383d-4aaf-84ed-6be5c0c1b4e8', '2026-11-28 19:05:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 12.000, NULL, NULL, NULL, 'dcf79a07-88c0-4ca2-ad4f-3add9fbb47bb', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.918', NULL),
	('cf3ee537-6196-4006-8b4d-d6c525560e81', '2026-11-28 19:05:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, NULL, NULL, NULL, 'dcf79a07-88c0-4ca2-ad4f-3add9fbb47bb', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.919', NULL),
	('d12a5503-d6aa-4f5f-b509-b148924dd0bd', '2026-11-28 20:34:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 12.000, NULL, NULL, NULL, 'bfe70d91-de05-4ee1-aa3a-92f0febff8a6', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.924', NULL),
	('2df50f37-72e0-40e1-9109-aad55843946e', '2026-11-28 20:34:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 2.000, NULL, NULL, NULL, 'bfe70d91-de05-4ee1-aa3a-92f0febff8a6', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.924', NULL),
	('0ac82454-18b9-47e9-ace0-9979333740d7', '2026-11-28 14:54:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 6.000, NULL, NULL, NULL, 'a6d17c7e-c2e4-4e6f-a752-c541f6d970e1', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.929', NULL),
	('687a61b7-e18c-4b7c-bca0-37a6affb8a85', '2026-11-28 14:54:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 7.000, NULL, NULL, NULL, 'a6d17c7e-c2e4-4e6f-a752-c541f6d970e1', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.931', NULL),
	('c793c02f-d4f5-4a61-a137-8c0d660a9530', '2026-11-28 18:19:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 4.000, NULL, NULL, NULL, '62f36f90-958b-4bc1-a79b-f2f7996ea3cd', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.937', NULL),
	('9e88a6b5-7247-4683-8fa8-036382911e26', '2026-11-28 18:19:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 2.000, NULL, NULL, NULL, '62f36f90-958b-4bc1-a79b-f2f7996ea3cd', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.937', NULL),
	('9ef5a93f-ede3-44b9-83d0-aa8fc1ade2e8', '2026-11-29 18:49:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, NULL, NULL, NULL, '1f3b3bd8-fbd5-4ead-b8a6-55a27e978740', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.958', NULL),
	('91e1614e-0cdd-44e9-b900-ea038069c64a', '2026-11-29 18:49:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 7.000, NULL, NULL, NULL, '1f3b3bd8-fbd5-4ead-b8a6-55a27e978740', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.959', NULL),
	('6debc228-7995-454f-b5d7-316a613e996e', '2026-11-29 20:37:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 3.000, NULL, NULL, NULL, 'caac47d6-6456-43ea-88a6-9da817615f0b', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.964', NULL),
	('9c7b5669-55f0-4961-8fda-ac25483aa647', '2026-11-29 21:46:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 3.000, NULL, NULL, NULL, '22e33999-fef1-4006-b4df-96c85fc130a5', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.972', NULL),
	('9d18355f-2e92-44f5-988f-15fb7bf2f6db', '2026-11-29 21:46:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, NULL, NULL, NULL, '22e33999-fef1-4006-b4df-96c85fc130a5', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.973', NULL),
	('5c059372-113f-4de8-be2b-1c00ba9b305a', '2026-11-29 19:02:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 1.000, NULL, NULL, NULL, '9c638242-85ac-4e10-864a-2d94538a3430', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.978', NULL),
	('26500687-08b6-4174-8e8e-f563e63fad0e', '2026-11-29 19:02:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 3.000, NULL, NULL, NULL, '9c638242-85ac-4e10-864a-2d94538a3430', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.979', NULL),
	('3c0b0931-7509-4899-bfa1-9869563a426e', '2026-11-30 12:46:00', 'ENTRADA_COMPRA', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 6.000, 6.9000, NULL, NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.993', NULL),
	('c80b3064-5530-4657-b27f-256932f4a8b5', '2026-12-01 12:15:00', 'ENTRADA_COMPRA', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 12.000, 6.4900, '2026-12-05 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.009', NULL),
	('940c1e29-a3e0-4744-bbe6-e2c8fb6a5c21', '2026-12-01 11:07:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, 'e877af63-7678-495a-a33b-95ad4037c6c8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.024', NULL),
	('8eef239a-bb9f-4b4d-b8fb-5e1ec05b7eba', '2026-12-01 11:07:00', 'SAIDA_PRODUCAO', '2c6e6888-2b74-4ca0-9418-bc526decd9f2', NULL, 0.120, NULL, NULL, NULL, NULL, 'e877af63-7678-495a-a33b-95ad4037c6c8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.026', NULL),
	('5816a5b5-545f-47fa-b6af-0af05d24f617', '2026-12-01 11:07:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.040, NULL, NULL, NULL, NULL, 'e877af63-7678-495a-a33b-95ad4037c6c8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.027', NULL),
	('0ee7e575-7442-4c59-833c-c5fa1f40b142', '2026-12-01 11:07:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.600, NULL, NULL, NULL, NULL, 'e877af63-7678-495a-a33b-95ad4037c6c8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.028', NULL),
	('cb0d56b0-d403-48b5-9d97-89480f673406', '2026-12-01 11:07:00', 'ENTRADA_PRODUCAO', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 60.000, NULL, NULL, NULL, NULL, 'e877af63-7678-495a-a33b-95ad4037c6c8', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.029', NULL),
	('0a4712f4-a5c7-4c67-a597-dc3daa77b5f9', '2026-12-01 11:37:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, 'b0db0ca8-75a2-4f83-b49f-196e84417187', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.036', NULL),
	('f23bd286-e16a-4b04-af8a-459eb78b8352', '2026-12-01 11:37:00', 'SAIDA_PRODUCAO', '09a7884f-c7b2-4136-b951-3a6eb116fa19', NULL, 0.080, NULL, NULL, NULL, NULL, 'b0db0ca8-75a2-4f83-b49f-196e84417187', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.037', NULL),
	('8a65b395-ca2e-47b2-a599-ed3df375d0b5', '2026-12-01 11:37:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.020, NULL, NULL, NULL, NULL, 'b0db0ca8-75a2-4f83-b49f-196e84417187', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.038', NULL),
	('19f038c2-1ad5-4de5-a6f4-2c3e6a22866e', '2026-12-01 11:37:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.300, NULL, NULL, NULL, NULL, 'b0db0ca8-75a2-4f83-b49f-196e84417187', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.039', NULL),
	('701d76ba-44c3-450c-adeb-2764ad17b8d7', '2026-12-01 11:37:00', 'ENTRADA_PRODUCAO', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 30.000, NULL, NULL, NULL, NULL, 'b0db0ca8-75a2-4f83-b49f-196e84417187', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.041', NULL),
	('882e87b9-4021-45cd-92c4-8a96f62276f3', '2026-12-01 11:18:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, 'e79207ee-0e20-4c62-bb19-3bc66fb86e0b', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.047', NULL),
	('177f713c-23cd-48ba-9d89-7e868558169d', '2026-12-01 11:18:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, NULL, NULL, 'e79207ee-0e20-4c62-bb19-3bc66fb86e0b', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.048', NULL),
	('31d7e9b9-b5ab-462e-b72e-ac3488b5eb65', '2026-12-01 11:18:00', 'SAIDA_PRODUCAO', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 0.400, NULL, NULL, NULL, NULL, 'e79207ee-0e20-4c62-bb19-3bc66fb86e0b', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.05', NULL),
	('51cd8a76-94c4-4762-bb8c-b29f511394a0', '2026-12-01 11:18:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.200, NULL, NULL, NULL, NULL, 'e79207ee-0e20-4c62-bb19-3bc66fb86e0b', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.051', NULL),
	('5b48cb8c-57b6-4081-9f06-5a3570ff82f0', '2026-12-01 11:18:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, 'e79207ee-0e20-4c62-bb19-3bc66fb86e0b', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.052', NULL),
	('6a9b77bd-d13f-413f-9881-7afdb374f6b2', '2026-12-01 11:18:00', 'ENTRADA_PRODUCAO', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, NULL, NULL, NULL, NULL, 'e79207ee-0e20-4c62-bb19-3bc66fb86e0b', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.054', NULL),
	('700fc13a-af7a-4042-9044-b5b6db7accdd', '2026-12-01 11:50:00', 'SAIDA_PRODUCAO', '9646ddd5-2688-4ada-8289-1af269562d63', NULL, 0.600, NULL, NULL, NULL, NULL, '02816983-1733-47d6-83cb-5558bbc0925e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.059', NULL),
	('79f16414-7147-42bc-a332-1b441c57b75b', '2026-12-01 11:50:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, '02816983-1733-47d6-83cb-5558bbc0925e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.06', NULL),
	('ef8b5982-33c1-43f6-a07c-fa431d8c3a5f', '2026-12-01 11:50:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 1.000, NULL, NULL, NULL, NULL, '02816983-1733-47d6-83cb-5558bbc0925e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.061', NULL),
	('2215f2bf-7d0d-4dba-9625-be79cae34344', '2026-12-01 11:50:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, '02816983-1733-47d6-83cb-5558bbc0925e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.063', NULL),
	('fd194707-40df-4096-bbdd-5199f4bd371e', '2026-12-01 11:50:00', 'ENTRADA_PRODUCAO', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 6.000, NULL, NULL, NULL, NULL, '02816983-1733-47d6-83cb-5558bbc0925e', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.065', NULL),
	('0422af62-a367-4db3-af4b-bd15a01d919f', '2026-12-01 11:01:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.300, NULL, NULL, NULL, NULL, 'a49b6298-ab0d-4502-b2bf-4c1565ed397a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.071', NULL),
	('7d540b44-a149-4e55-b72c-8706aa89002f', '2026-12-01 11:01:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, 'a49b6298-ab0d-4502-b2bf-4c1565ed397a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.072', NULL),
	('246c6e34-213c-4981-8c58-0288e7cbaca8', '2026-12-01 11:01:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.250, NULL, NULL, NULL, NULL, 'a49b6298-ab0d-4502-b2bf-4c1565ed397a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.074', NULL),
	('5ca67915-b1ac-45b8-88e4-1ce610877bbf', '2026-12-01 11:01:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, 'a49b6298-ab0d-4502-b2bf-4c1565ed397a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.075', NULL),
	('290d8391-f69d-405f-b4b4-78cf76968fc2', '2026-12-01 11:01:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, NULL, NULL, 'a49b6298-ab0d-4502-b2bf-4c1565ed397a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.076', NULL),
	('53cafacf-983f-46ea-91b1-d5120f083bd5', '2026-12-01 11:01:00', 'SAIDA_PRODUCAO', '036f2b18-112e-45e1-8aca-26f51072e4f6', NULL, 0.080, NULL, NULL, NULL, NULL, 'a49b6298-ab0d-4502-b2bf-4c1565ed397a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.077', NULL),
	('0aad0db1-fe91-4204-906e-7f529c0499a4', '2026-12-01 11:01:00', 'SAIDA_PRODUCAO', 'f8731655-bf06-4a3e-b2bf-1f07ff49b9e5', NULL, 10.000, NULL, NULL, NULL, NULL, 'a49b6298-ab0d-4502-b2bf-4c1565ed397a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.078', NULL),
	('bb64fe87-d12c-4fd7-8a7a-e2a967086eb9', '2026-12-01 11:01:00', 'ENTRADA_PRODUCAO', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 10.000, NULL, NULL, NULL, NULL, 'a49b6298-ab0d-4502-b2bf-4c1565ed397a', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.082', NULL),
	('467ab09c-859a-49dc-8d2d-ab5e45cc17d9', '2026-12-01 11:29:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, '000c5c05-35e9-4a38-9bb9-b7da4694529c', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.089', NULL),
	('f4555f74-4e44-495e-8b94-6fb7e78c362e', '2026-12-01 11:29:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.200, NULL, NULL, NULL, NULL, '000c5c05-35e9-4a38-9bb9-b7da4694529c', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.09', NULL),
	('d8be503f-e248-4cfc-b49e-8291bbaf12bf', '2026-12-01 11:29:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, '000c5c05-35e9-4a38-9bb9-b7da4694529c', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.092', NULL),
	('77fe8cc2-3636-4b2c-b4c9-2792c46484a1', '2026-12-01 11:29:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.300, NULL, NULL, NULL, NULL, '000c5c05-35e9-4a38-9bb9-b7da4694529c', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.093', NULL),
	('2068fd6c-71ff-40ee-9f6d-8477276e9816', '2026-12-01 11:29:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.150, NULL, NULL, NULL, NULL, '000c5c05-35e9-4a38-9bb9-b7da4694529c', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.095', NULL),
	('004b55ad-8a66-484c-96fa-2af2439d7712', '2026-12-01 11:29:00', 'ENTRADA_PRODUCAO', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, NULL, NULL, NULL, NULL, '000c5c05-35e9-4a38-9bb9-b7da4694529c', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.096', NULL),
	('e74733e0-db6d-487d-9228-c40df6ef7117', '2026-12-01 18:17:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 3.000, NULL, NULL, NULL, '5e06d269-3c5b-479b-9e51-0a766ecd2b62', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.104', NULL),
	('4d70f693-956f-408c-84d2-17d4694f6553', '2026-12-01 18:17:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, NULL, NULL, NULL, '5e06d269-3c5b-479b-9e51-0a766ecd2b62', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.105', NULL),
	('82e44ad6-ac1f-40e4-a37e-8d08b8baaff7', '2026-12-01 13:04:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 1.000, NULL, NULL, NULL, '538887d9-0865-43ae-83d8-ef1883e877d5', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.112', NULL),
	('4f19a8b3-28f5-497f-bf0e-a2e826bdf21d', '2026-12-01 13:04:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 11.000, NULL, NULL, NULL, '538887d9-0865-43ae-83d8-ef1883e877d5', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.113', NULL),
	('af2b4996-40f4-47af-b7ce-e499b32189ab', '2026-12-01 15:41:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 10.000, NULL, NULL, NULL, '4600f6f8-489d-43db-880f-96d75ffe9c3a', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.12', NULL),
	('9f75d4d0-5779-429a-8273-b44ab3128352', '2026-12-01 15:41:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 2.000, NULL, NULL, NULL, '4600f6f8-489d-43db-880f-96d75ffe9c3a', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.121', NULL),
	('610c6f45-7cbe-464e-b350-373daf5dacbb', '2026-12-01 14:41:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 2.000, NULL, NULL, NULL, '0bd3a68d-8e4a-4a63-a1c1-b14239bc0db5', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.127', NULL),
	('9d5b7d60-7fe8-452d-a106-c2a78450561d', '2026-12-01 13:07:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 1.000, NULL, NULL, NULL, '638fff1c-9764-48a7-98bc-e9616815d565', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.134', NULL),
	('cdab4afc-26a9-4290-8d13-8d5031d271b7', '2026-12-01 13:07:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 10.000, NULL, NULL, NULL, '638fff1c-9764-48a7-98bc-e9616815d565', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.135', NULL),
	('cde7d0de-12dc-4564-a6ea-64775a9441de', '2026-12-01 16:14:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 3.000, NULL, NULL, NULL, '911d68ba-6663-49f7-8ff9-b536d5e53486', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.14', NULL),
	('8609dde8-5193-44ba-b0ac-d368a29eabf9', '2026-12-01 16:14:00', 'SAIDA_VENDA', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 12.000, NULL, NULL, NULL, '911d68ba-6663-49f7-8ff9-b536d5e53486', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.141', NULL),
	('6dcf7c86-736e-4b7c-acd8-dd4ec8307a26', '2026-12-01 20:40:00', 'SAIDA_VENDA', NULL, '82673d46-1454-4399-ad8a-369818f9a188', 14.000, NULL, NULL, NULL, 'b1440a02-1561-4da7-8a05-aea3015f01d4', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.149', NULL),
	('0cc29b80-04b3-4649-9b6b-23d8dba48848', '2026-12-02 10:26:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 1.000, NULL, NULL, NULL, NULL, 'fe493ddf-c845-44e7-8520-71b722c6df29', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.166', NULL),
	('72462799-d75b-45aa-b91d-84c521cbd80f', '2026-12-02 10:26:00', 'SAIDA_PRODUCAO', '09a7884f-c7b2-4136-b951-3a6eb116fa19', NULL, 0.080, NULL, NULL, NULL, NULL, 'fe493ddf-c845-44e7-8520-71b722c6df29', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.167', NULL),
	('87c0d418-725f-4ad4-8436-ab6920bc2f34', '2026-12-02 10:26:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.020, NULL, NULL, NULL, NULL, 'fe493ddf-c845-44e7-8520-71b722c6df29', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.168', NULL),
	('5230b0da-6343-43a1-88ea-8958924b0caa', '2026-12-02 10:26:00', 'SAIDA_PRODUCAO', '3457dc7e-910e-43c7-8156-0936102e4593', NULL, 0.300, NULL, NULL, NULL, NULL, 'fe493ddf-c845-44e7-8520-71b722c6df29', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.169', NULL),
	('7f285e79-ad79-4e93-a65b-3ffd34a4a072', '2026-12-02 10:26:00', 'ENTRADA_PRODUCAO', NULL, '8f0541c7-c105-4c81-a7cf-731ec5cede91', 30.000, NULL, NULL, NULL, NULL, 'fe493ddf-c845-44e7-8520-71b722c6df29', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.17', NULL),
	('d2438e1d-6a42-4df7-8134-85a19456fbbc', '2026-12-02 10:30:00', 'SAIDA_PRODUCAO', '5417a595-733a-4196-ab6c-a09f1e5bcdb5', NULL, 2.000, NULL, NULL, NULL, NULL, 'f73855f3-0c0d-42c8-97ff-318b80b4c271', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.175', NULL),
	('53fda06e-b32d-49fe-a039-6e864354a3c8', '2026-12-02 10:30:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 2.000, NULL, NULL, NULL, NULL, 'f73855f3-0c0d-42c8-97ff-318b80b4c271', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.176', NULL),
	('5c563e8a-7e45-4a44-95fd-8569e60c4859', '2026-12-02 10:30:00', 'SAIDA_PRODUCAO', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 0.400, NULL, NULL, NULL, NULL, 'f73855f3-0c0d-42c8-97ff-318b80b4c271', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.176', NULL),
	('35422e0f-2c3f-494f-92ac-3bf0ab9fe0fc', '2026-12-02 10:30:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.200, NULL, NULL, NULL, NULL, 'f73855f3-0c0d-42c8-97ff-318b80b4c271', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.177', NULL),
	('add0ad18-1db8-4c55-ab0f-052cd5663439', '2026-12-02 10:30:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, 'f73855f3-0c0d-42c8-97ff-318b80b4c271', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.178', NULL),
	('7783cdfc-10e7-4ac2-8063-06ef8b61c026', '2026-12-02 10:30:00', 'ENTRADA_PRODUCAO', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, NULL, NULL, NULL, NULL, 'f73855f3-0c0d-42c8-97ff-318b80b4c271', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.179', NULL),
	('d07f9d40-d053-432c-b25d-338e29de9a00', '2026-12-02 10:05:00', 'SAIDA_PRODUCAO', '9646ddd5-2688-4ada-8289-1af269562d63', NULL, 0.600, NULL, NULL, NULL, NULL, '22edf12e-b76f-487e-8b1d-dfd25b6d0350', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.184', NULL),
	('c446a777-12f9-42f4-bf8c-0510e9d63cf4', '2026-12-02 10:05:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, '22edf12e-b76f-487e-8b1d-dfd25b6d0350', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.184', NULL),
	('7b25fc72-05e7-4d69-95f8-a66cb3d06798', '2026-12-02 10:05:00', 'SAIDA_PRODUCAO', '26c97cb8-a5bf-4de7-ac74-922ff75d92a6', NULL, 1.000, NULL, NULL, NULL, NULL, '22edf12e-b76f-487e-8b1d-dfd25b6d0350', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.185', NULL),
	('29c1cb32-33c4-4b39-8fd2-3ca0e91e32d0', '2026-12-02 10:05:00', 'SAIDA_PRODUCAO', '4f464fdb-16f9-44c3-86e2-da6179b7ed26', NULL, 6.000, NULL, NULL, NULL, NULL, '22edf12e-b76f-487e-8b1d-dfd25b6d0350', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.186', NULL),
	('0153fb3e-8a9c-4fe1-8529-ae6ab8626d00', '2026-12-02 10:05:00', 'ENTRADA_PRODUCAO', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 6.000, NULL, NULL, NULL, NULL, '22edf12e-b76f-487e-8b1d-dfd25b6d0350', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.187', NULL),
	('3cdc3ae6-cbd2-4f84-bf0e-a082351658cf', '2026-12-02 10:39:00', 'SAIDA_PRODUCAO', '0c48d20e-bf18-4f99-99f7-b6d7f6bf48af', NULL, 0.300, NULL, NULL, NULL, NULL, '8c35a8b0-fa79-4d99-8777-296b01ea906d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.196', NULL),
	('7d168a88-85ac-4909-8af8-f02b134c87b7', '2026-12-02 10:39:00', 'SAIDA_PRODUCAO', 'e1baabd7-e96a-4a3f-803f-5a9af31ac1cc', NULL, 0.200, NULL, NULL, NULL, NULL, '8c35a8b0-fa79-4d99-8777-296b01ea906d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.198', NULL),
	('8d09ff51-0702-42c2-8b73-bdcac14edd3f', '2026-12-02 10:39:00', 'SAIDA_PRODUCAO', '7138727a-e386-4081-ab97-469e3b12a642', NULL, 4.000, NULL, NULL, NULL, NULL, '8c35a8b0-fa79-4d99-8777-296b01ea906d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.199', NULL),
	('c1e68ae2-e7bb-4cac-93a2-5e492f7f7bef', '2026-12-02 10:39:00', 'SAIDA_PRODUCAO', '930a81b0-3e93-4d6a-843e-f4eb182fe825', NULL, 0.300, NULL, NULL, NULL, NULL, '8c35a8b0-fa79-4d99-8777-296b01ea906d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.2', NULL),
	('a3b7914a-aab2-40d9-84c4-183b59231e54', '2026-12-02 10:39:00', 'SAIDA_PRODUCAO', 'fc5f5305-06bc-4191-b4b4-a98a91ab4e39', NULL, 0.150, NULL, NULL, NULL, NULL, '8c35a8b0-fa79-4d99-8777-296b01ea906d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.201', NULL),
	('7eac783f-22e6-493f-961e-933ab05037df', '2026-12-02 10:39:00', 'ENTRADA_PRODUCAO', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, NULL, NULL, NULL, NULL, '8c35a8b0-fa79-4d99-8777-296b01ea906d', NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.202', NULL),
	('86e38ee4-465b-40be-a938-0c30aeff49cd', '2026-12-02 12:06:00', 'SAIDA_VENDA', NULL, '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 3.000, NULL, NULL, NULL, '990f2624-f746-4c21-98af-736c9bd55066', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.211', NULL),
	('02b4db2f-b511-41b9-ae4b-2044dbd383db', '2026-12-02 12:06:00', 'SAIDA_VENDA', NULL, '0ec82b25-364f-40ff-b87d-6bc40600211e', 4.000, NULL, NULL, NULL, '990f2624-f746-4c21-98af-736c9bd55066', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.212', NULL),
	('91a5b05b-14c6-4607-b0a9-0610cfb68be3', '2026-12-02 13:07:00', 'SAIDA_VENDA', NULL, '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 3.000, NULL, NULL, NULL, '24a1d45c-5b96-4405-8eb9-de7159356f17', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.221', NULL),
	('d756eeff-00e3-43c0-ad85-b01ba0c437f7', '2026-12-02 13:07:00', 'SAIDA_VENDA', NULL, 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 6.000, NULL, NULL, NULL, '24a1d45c-5b96-4405-8eb9-de7159356f17', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.222', NULL),
	('565d1fb0-87a9-435a-ab48-d0738b513c26', '2026-12-02 14:31:00', 'SAIDA_VENDA', NULL, 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 2.000, NULL, NULL, NULL, '73ff5a10-132d-4023-83f3-e80d2c0124dd', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.23', NULL),
	('896f1845-7792-4d0b-a1a1-f7d38cc71254', '2026-12-02 14:31:00', 'SAIDA_VENDA', NULL, 'f6cc591e-1b83-432b-abe3-da5892336968', 10.000, NULL, NULL, NULL, '73ff5a10-132d-4023-83f3-e80d2c0124dd', NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.231', NULL),
	('432035ba-12b3-4866-85c7-d82b03affe2d', '2026-12-02 10:16:00', 'ENTRADA_COMPRA', 'b9e4efcc-1c92-495b-93f5-ccceeea166d7', NULL, 2.000, 18.0000, '2026-12-06 00:00:00', NULL, NULL, NULL, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.233', NULL);


--
-- Data for Name: producoes; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.producoes VALUES
	('ddeed58d-503d-49ce-b75e-b0be86a78bf9', '2026-11-10 11:15:00', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 30.000, 13.82, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.569', '2026-12-02 17:09:47.569'),
	('84111e47-6f5e-4dba-9d8d-9935c5c1e9b2', '2026-11-10 11:35:00', '0ec82b25-364f-40ff-b87d-6bc40600211e', 30.000, 12.64, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.596', '2026-12-02 17:09:47.596'),
	('9fa7ab9b-3c9c-43f7-8db5-e14c449e44e8', '2026-11-10 11:31:00', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 30.000, 12.40, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.61', '2026-12-02 17:09:47.61'),
	('ed14e78e-ba13-4b0c-8130-1bc560e41ca6', '2026-11-10 11:06:00', '82673d46-1454-4399-ad8a-369818f9a188', 12.000, 19.59, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.624', '2026-12-02 17:09:47.624'),
	('a21319cc-284e-4707-ad51-a803a14c8c52', '2026-11-10 11:46:00', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, 43.54, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.638', '2026-12-02 17:09:47.638'),
	('76c7b38b-1766-4a23-b667-2d1ac58ab98e', '2026-11-10 11:58:00', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 6.000, 32.56, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.66', '2026-12-02 17:09:47.66'),
	('74a05087-69b9-4110-a067-6dcf27214134', '2026-11-10 11:27:00', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 10.000, 39.01, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.674', '2026-12-02 17:09:47.674'),
	('abf256dd-7a8a-46ec-abeb-4bde0a0ed458', '2026-11-10 11:17:00', 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, 28.73, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.696', '2026-12-02 17:09:47.696'),
	('92423412-2964-4508-b5df-092865d6a7fc', '2026-11-11 11:35:00', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 30.000, 13.82, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.798', '2026-12-02 17:09:47.798'),
	('a338ddb2-712f-46bd-a541-b243057f9f0f', '2026-11-11 11:20:00', '0ec82b25-364f-40ff-b87d-6bc40600211e', 30.000, 12.64, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.812', '2026-12-02 17:09:47.812'),
	('4189b6b0-ffcf-4bd0-bc1e-2d5de939c8c4', '2026-11-11 11:25:00', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 30.000, 12.40, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.825', '2026-12-02 17:09:47.825'),
	('08504d5a-e05a-4142-b8ca-241b47c74a82', '2026-11-11 11:05:00', '82673d46-1454-4399-ad8a-369818f9a188', 12.000, 19.59, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.837', '2026-12-02 17:09:47.837'),
	('13d55aec-1e28-4919-b2da-c86abcdb53c8', '2026-11-11 11:49:00', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, 43.54, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.847', '2026-12-02 17:09:47.847'),
	('c95cb72f-f94b-4641-9682-d97cb834ffbc', '2026-11-11 11:14:00', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 6.000, 32.56, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.866', '2026-12-02 17:09:47.866'),
	('2ec0954e-f7ff-492c-b215-2c6ba3240e82', '2026-11-11 11:56:00', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 10.000, 39.01, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.88', '2026-12-02 17:09:47.88'),
	('7e590c0f-c8f9-4cc3-bd0a-e424270c87c6', '2026-11-11 11:41:00', 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, 28.73, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.899', '2026-12-02 17:09:47.899'),
	('db49612a-a367-4ab9-9bc6-1b55b5bfc2e3', '2026-11-12 11:04:00', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 60.000, 27.64, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.073', '2026-12-02 17:09:48.073'),
	('2bf2371b-45c2-4b8f-be24-ca7c5ad1b452', '2026-11-12 11:05:00', '0ec82b25-364f-40ff-b87d-6bc40600211e', 30.000, 12.64, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.091', '2026-12-02 17:09:48.091'),
	('0389b41a-6072-48e4-b8d9-7cbe185bcce9', '2026-11-12 11:54:00', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 60.000, 24.80, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.106', '2026-12-02 17:09:48.106'),
	('36d2a97a-8b6f-4c29-91e0-89463176696b', '2026-11-12 11:03:00', '82673d46-1454-4399-ad8a-369818f9a188', 12.000, 19.59, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.123', '2026-12-02 17:09:48.123'),
	('b1a426ca-ad96-4aa8-89f3-6b841c41c799', '2026-11-12 11:37:00', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, 43.54, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.137', '2026-12-02 17:09:48.137'),
	('ea7b60e9-912b-45cb-ac7b-e07087da4005', '2026-11-12 11:43:00', 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, 28.73, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.15', '2026-12-02 17:09:48.15'),
	('457aa10e-2128-4b83-92b1-3d45dc948e4d', '2026-11-13 11:46:00', '0ec82b25-364f-40ff-b87d-6bc40600211e', 30.000, 12.64, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.232', '2026-12-02 17:09:48.232'),
	('ce8feb70-aa04-4326-91b8-24a5980dd63d', '2026-11-13 11:02:00', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, 43.54, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.248', '2026-12-02 17:09:48.248'),
	('7839e382-8690-407d-920b-2db55e1f6ee4', '2026-11-13 11:24:00', 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, 28.73, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.265', '2026-12-02 17:09:48.265'),
	('c56dd8af-f4aa-4725-ae97-161cfea36567', '2026-11-14 11:40:00', '0ec82b25-364f-40ff-b87d-6bc40600211e', 60.000, 25.28, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.388', '2026-12-02 17:09:48.388'),
	('0b20f36e-ccc6-4948-98ec-cc46ed09d04e', '2026-11-14 11:35:00', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 60.000, 24.80, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.4', '2026-12-02 17:09:48.4'),
	('a6058f81-7f81-430a-b756-2b0373975327', '2026-11-14 11:16:00', '82673d46-1454-4399-ad8a-369818f9a188', 12.000, 19.59, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.411', '2026-12-02 17:09:48.411'),
	('a988fea0-7a27-4f2a-928b-ee2cf430239e', '2026-11-14 11:22:00', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, 43.54, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.42', '2026-12-02 17:09:48.42'),
	('b5c7556e-4cc4-46bd-b75f-7a2bcb360ee0', '2026-11-14 11:14:00', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 6.000, 32.56, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.439', '2026-12-02 17:09:48.439'),
	('9e862601-d853-4567-b2bd-0ae3adb6e540', '2026-11-14 11:37:00', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 10.000, 39.01, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.449', '2026-12-02 17:09:48.449'),
	('95a5bff8-328a-46ea-a5df-88935d7a9ec8', '2026-11-17 11:57:00', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 60.000, 27.64, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.609', '2026-12-02 17:09:48.609'),
	('c16e8054-d86d-4aba-95a0-0ca5d78c892b', '2026-11-17 11:39:00', '0ec82b25-364f-40ff-b87d-6bc40600211e', 30.000, 12.64, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.623', '2026-12-02 17:09:48.623'),
	('5b0f3366-1f76-4b37-b4e5-2c76eec3d2a9', '2026-11-17 11:09:00', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, 43.54, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.634', '2026-12-02 17:09:48.634'),
	('4b521a31-2da2-4494-bce5-1d169e86d5e8', '2026-11-17 11:59:00', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 10.000, 39.01, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.645', '2026-12-02 17:09:48.645'),
	('e49d859b-cfeb-4b46-894b-18ee6f04c583', '2026-11-17 11:36:00', 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, 28.73, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.66', '2026-12-02 17:09:48.66'),
	('143188ab-11cd-4020-a5ff-419d246b143c', '2026-11-18 11:42:00', '0ec82b25-364f-40ff-b87d-6bc40600211e', 60.000, 25.28, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.732', '2026-12-02 17:09:48.732'),
	('c594dc2c-a279-4690-a4f8-62bc4c84bced', '2026-11-18 11:03:00', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, 43.54, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.745', '2026-12-02 17:09:48.745'),
	('666eae57-c273-432e-b03f-ccf2d2d52109', '2026-11-18 11:11:00', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 6.000, 32.56, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.757', '2026-12-02 17:09:48.757'),
	('5c40653c-32c9-4b40-b189-8628171f440a', '2026-11-19 11:10:00', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 30.000, 12.40, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.852', '2026-12-02 17:09:48.852'),
	('30c54f77-6f0c-45eb-95ff-40a179ea7c20', '2026-11-19 11:37:00', '82673d46-1454-4399-ad8a-369818f9a188', 12.000, 19.59, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.865', '2026-12-02 17:09:48.865'),
	('cdd500ed-0e7e-4091-b018-c41bc8a1e266', '2026-11-19 11:43:00', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 6.000, 32.56, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.876', '2026-12-02 17:09:48.876'),
	('baaa05d9-bf59-4bdb-9b95-1c20351aa116', '2026-11-20 11:10:00', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 10.000, 39.01, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.975', '2026-12-02 17:09:48.975'),
	('56c234d9-fcd3-4337-9095-fce1e1ed150a', '2026-11-20 11:53:00', 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, 28.73, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.99', '2026-12-02 17:09:48.99'),
	('fa0ca6f5-ba6c-47d0-ab03-74c0f1a8e5d8', '2026-11-21 11:17:00', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 60.000, 27.64, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.115', '2026-12-02 17:09:49.115'),
	('0ff3f336-01e2-4646-9eaf-b78376059d7a', '2026-11-21 11:36:00', '0ec82b25-364f-40ff-b87d-6bc40600211e', 60.000, 25.28, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.13', '2026-12-02 17:09:49.13'),
	('17ecd59e-cffe-43d4-bc53-7d041812f144', '2026-11-21 11:16:00', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 60.000, 24.80, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.144', '2026-12-02 17:09:49.144'),
	('b1fcd69e-7c4c-4cdc-bbb6-e721b595774d', '2026-11-21 11:00:00', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, 43.54, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.16', '2026-12-02 17:09:49.16'),
	('dfff37d6-63b6-4afc-a177-040927268941', '2026-11-21 11:44:00', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 10.000, 39.01, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.174', '2026-12-02 17:09:49.174'),
	('c16d8b1e-7ed6-4677-a3b4-daa56c20262d', '2026-11-21 11:33:00', 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, 28.73, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.189', '2026-12-02 17:09:49.189'),
	('2c98bc56-f84d-4ec0-80e8-34d8435cc0af', '2026-11-24 11:48:00', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 60.000, 27.64, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.321', '2026-12-02 17:09:49.321'),
	('1efe3de3-8ec1-4b99-aa54-a3648cc81a5d', '2026-11-24 11:19:00', '0ec82b25-364f-40ff-b87d-6bc40600211e', 30.000, 12.64, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.337', '2026-12-02 17:09:49.337'),
	('90fed40d-4314-48ae-8019-a6f8dd9bb9c9', '2026-11-24 11:16:00', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 60.000, 24.80, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.349', '2026-12-02 17:09:49.349'),
	('6c1d8b67-baeb-4ad9-9d33-eefa3e3ff4f4', '2026-11-24 11:40:00', '82673d46-1454-4399-ad8a-369818f9a188', 12.000, 19.59, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.361', '2026-12-02 17:09:49.361'),
	('5f45f7ed-a2b7-4b1f-a9c0-0ad7cd43ac68', '2026-11-24 11:31:00', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 6.000, 32.56, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.37', '2026-12-02 17:09:49.37'),
	('720670c2-dcfd-4160-8ab7-f5194d242bb4', '2026-11-24 11:07:00', 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, 28.73, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.382', '2026-12-02 17:09:49.382'),
	('9c7acb44-6fe3-4f99-a79d-e4d76ab8d4f0', '2026-11-25 11:28:00', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 10.000, 39.01, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.474', '2026-12-02 17:09:49.474'),
	('787f6674-5219-44ee-ad53-b6f731d78b7f', '2026-11-25 11:00:00', 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, 28.73, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.493', '2026-12-02 17:09:49.493'),
	('d641d320-d6e4-4093-947f-676c0a996aa0', '2026-11-26 11:58:00', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 60.000, 24.80, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.587', '2026-12-02 17:09:49.587'),
	('78c1c9ec-66fe-481d-ad68-6f4f6e1f792e', '2026-11-26 11:13:00', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 6.000, 32.56, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.603', '2026-12-02 17:09:49.603'),
	('3824b220-9136-4c2d-8133-34e3228ca8c6', '2026-11-26 11:01:00', 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, 28.73, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.615', '2026-12-02 17:09:49.615'),
	('d2d47708-f37a-4cf1-a97a-64228b595551', '2026-11-27 11:47:00', 'e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 60.000, 27.64, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.704', '2026-12-02 17:09:49.704'),
	('ade5beb0-6732-45de-9a41-d017df7f3ca6', '2026-11-27 11:55:00', '0ec82b25-364f-40ff-b87d-6bc40600211e', 60.000, 25.28, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.718', '2026-12-02 17:09:49.718'),
	('c0eac898-7442-4031-b41e-26f9260f7e50', '2026-11-27 11:29:00', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, 43.54, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.729', '2026-12-02 17:09:49.729'),
	('7ab2e7fe-d092-40d5-80cc-2f252e4b17a7', '2026-11-27 11:51:00', 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, 28.73, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.745', '2026-12-02 17:09:49.745'),
	('e677b7b6-65b6-462b-836b-fd908e92b8b1', '2026-11-28 11:52:00', '0ec82b25-364f-40ff-b87d-6bc40600211e', 30.000, 12.64, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.837', '2026-12-02 17:09:49.837'),
	('10b39a56-32f3-42e6-b926-79dad62d1b98', '2026-11-28 11:48:00', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 60.000, 24.80, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.848', '2026-12-02 17:09:49.848'),
	('74931a05-96c7-4901-bedb-7e7a9babe43c', '2026-11-28 11:16:00', 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, 28.73, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.859', '2026-12-02 17:09:49.859'),
	('e877af63-7678-495a-a33b-95ad4037c6c8', '2026-12-01 11:07:00', '0ec82b25-364f-40ff-b87d-6bc40600211e', 60.000, 25.28, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.024', '2026-12-02 17:09:50.024'),
	('b0db0ca8-75a2-4f83-b49f-196e84417187', '2026-12-01 11:37:00', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 30.000, 12.40, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.035', '2026-12-02 17:09:50.035'),
	('e79207ee-0e20-4c62-bb19-3bc66fb86e0b', '2026-12-01 11:18:00', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, 43.54, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.046', '2026-12-02 17:09:50.046'),
	('02816983-1733-47d6-83cb-5558bbc0925e', '2026-12-01 11:50:00', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 6.000, 32.56, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.058', '2026-12-02 17:09:50.058'),
	('a49b6298-ab0d-4502-b2bf-4c1565ed397a', '2026-12-01 11:01:00', '5fadc65f-c4ac-40c9-95cd-caa948c89b45', 10.000, 39.01, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.07', '2026-12-02 17:09:50.07'),
	('000c5c05-35e9-4a38-9bb9-b7da4694529c', '2026-12-01 11:29:00', 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, 28.73, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.088', '2026-12-02 17:09:50.088'),
	('fe493ddf-c845-44e7-8520-71b722c6df29', '2026-12-02 10:26:00', '8f0541c7-c105-4c81-a7cf-731ec5cede91', 30.000, 12.40, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.166', '2026-12-02 17:09:50.166'),
	('f73855f3-0c0d-42c8-97ff-318b80b4c271', '2026-12-02 10:30:00', '49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 6.000, 43.54, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.174', '2026-12-02 17:09:50.174'),
	('22edf12e-b76f-487e-8b1d-dfd25b6d0350', '2026-12-02 10:05:00', 'bbbdaa3e-79a9-4308-b045-cefc547ab011', 6.000, 32.56, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.183', '2026-12-02 17:09:50.183'),
	('8c35a8b0-fa79-4d99-8777-296b01ea906d', '2026-12-02 10:39:00', 'f6cc591e-1b83-432b-abe3-da5892336968', 16.000, 28.73, NULL, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.196', '2026-12-02 17:09:50.196');


--
-- Data for Name: produtos; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.produtos VALUES
	('82673d46-1454-4399-ad8a-369818f9a188', 'Morango do amor', 12.00, 'UNIDADE', 5.000, 8.000, 12, true, '2026-12-02 17:09:47.415', '2026-12-02 17:09:50.15'),
	('8f0541c7-c105-4c81-a7cf-731ec5cede91', 'Beijinho', 3.00, 'UNIDADE', 49.000, 30.000, 30, true, '2026-12-02 17:09:47.41', '2026-12-02 17:09:50.171'),
	('5fadc65f-c4ac-40c9-95cd-caa948c89b45', 'Bolo de pote', 14.00, 'UNIDADE', 12.000, 6.000, 10, true, '2026-12-02 17:09:47.427', '2026-12-02 17:09:50.212'),
	('0ec82b25-364f-40ff-b87d-6bc40600211e', 'Brigadeiro de leite Ninho', 3.50, 'UNIDADE', 88.000, 30.000, 30, true, '2026-12-02 17:09:47.406', '2026-12-02 17:09:50.213'),
	('49c0cf91-2a16-4aa4-9fbc-4fb03eaeef6a', 'Copo da felicidade', 22.00, 'UNIDADE', 9.000, 4.000, 6, true, '2026-12-02 17:09:47.419', '2026-12-02 17:09:50.221'),
	('e8d3f4ca-b7ba-485c-b6f9-eb5d3bc3e059', 'Brigadeiro tradicional', 3.00, 'UNIDADE', 58.000, 30.000, 30, true, '2026-12-02 17:09:47.396', '2026-12-02 17:09:50.223'),
	('bbbdaa3e-79a9-4308-b045-cefc547ab011', 'Uva com chocolate (copo)', 15.00, 'UNIDADE', 10.000, 4.000, 6, true, '2026-12-02 17:09:47.423', '2026-12-02 17:09:50.23'),
	('f6cc591e-1b83-432b-abe3-da5892336968', 'Brownie', 8.00, 'UNIDADE', 14.000, 10.000, 16, true, '2026-12-02 17:09:47.431', '2026-12-02 17:09:50.231');


--
-- Data for Name: usuarios; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.usuarios VALUES
	('d66720f4-1f4e-4007-a415-eca037f5679c', 'Dalila', 'dalila@deliciadoces.com.br', '$2b$10$.dMe6Htj9P7T/WDtBGkekeiMglCEbGDA0wrDEag3Rx9PLgffPBW66', 'ADMIN', true, '2026-12-02 17:09:47.096', '2026-12-02 17:09:47.096'),
	('daf645ee-d11c-4bf6-b1fa-4b1363be88dc', 'Ana Paula', 'ana', '$2b$10$nohJzRQJR8GEHiFH1KwbFu828sd/tH9DN74lUj68qHTXwLgTcz9au', 'OPERADOR', true, '2026-12-02 17:09:50.706', '2026-12-02 17:09:50.706');


--
-- Data for Name: vendas; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.vendas VALUES
	('2f519863-db5f-406c-bdcd-9a441c3016b9', '2026-11-10 15:56:00', 50.00, 0.00, 50.00, 'DINHEIRO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.713', '2026-12-02 17:09:47.713'),
	('71c3b7a5-bf79-4745-ae01-3ca630cae338', '2026-11-10 18:06:00', 32.00, 0.00, 32.00, 'CARTAO_DEBITO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.725', '2026-12-02 17:09:47.725'),
	('b03674d5-a823-4b1c-b758-ed7c83b7340b', '2026-11-10 15:17:00', 84.00, 0.00, 84.00, 'PIX', 'Pedido do Sr. Antônio', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.734', '2026-12-02 17:09:47.734'),
	('39681ce9-cd80-48a2-836c-1e29ae11c05d', '2026-11-10 18:31:00', 43.00, 0.00, 43.00, 'PIX', 'Pedido do Sr. Antônio', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.743', '2026-12-02 17:09:47.743'),
	('2b7a175f-8100-4a40-b26e-256480d7d3b2', '2026-11-10 22:37:00', 86.00, 0.00, 86.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.751', '2026-12-02 17:09:47.751'),
	('ba25a378-0c9d-409d-a646-d67ecb952687', '2026-11-10 13:02:00', 51.00, 0.00, 51.00, 'CARTAO_CREDITO', 'Encomenda da Márcia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.762', '2026-12-02 17:09:47.762'),
	('0f30aff5-1e36-45a9-8dab-e9519a49a285', '2026-11-11 21:11:00', 125.00, 0.00, 125.00, 'CARTAO_CREDITO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.921', '2026-12-02 17:09:47.921'),
	('17d100a9-24ac-4393-a735-45a973ffa52a', '2026-11-11 22:06:00', 96.00, 0.00, 96.00, 'CARTAO_CREDITO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.932', '2026-12-02 17:09:47.932'),
	('76448859-393b-4969-9870-e2ea9e429df0', '2026-11-11 20:06:00', 50.00, 0.00, 50.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.942', '2026-12-02 17:09:47.942'),
	('05c3baaa-ca21-4ef6-ad54-71320938f8b3', '2026-11-11 17:24:00', 49.00, 0.00, 49.00, 'CARTAO_DEBITO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.95', '2026-12-02 17:09:47.95'),
	('89b9d082-6b7c-4bda-9346-f35f470f4051', '2026-11-11 16:13:00', 62.00, 0.00, 62.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:47.959', '2026-12-02 17:09:47.959'),
	('2f1d4581-a151-4cc9-9363-c3de6434d116', '2026-11-12 14:20:00', 92.00, 0.00, 92.00, 'DINHEIRO', 'Igreja (bazar)', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.164', '2026-12-02 17:09:48.164'),
	('3a10ddaa-04fc-4363-936e-c68c8769a474', '2026-11-12 21:57:00', 78.00, 0.00, 78.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.172', '2026-12-02 17:09:48.172'),
	('1418c918-6ba4-4721-829e-ce9a7d9bf4b7', '2026-11-12 16:20:00', 158.00, 0.00, 158.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.179', '2026-12-02 17:09:48.179'),
	('9f7ee5a7-cc9e-4d1f-b965-dee41385cc18', '2026-11-12 14:32:00', 68.00, 0.00, 68.00, 'PIX', 'Pedido do Sr. Antônio', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.188', '2026-12-02 17:09:48.188'),
	('ee02591e-111a-4e30-bdb5-4ffe4a2a381a', '2026-11-12 15:49:00', 58.00, 0.00, 58.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.2', '2026-12-02 17:09:48.2'),
	('d4a545c6-2a30-4c58-89c5-ee43adb23935', '2026-11-13 15:46:00', 102.00, 0.00, 102.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.278', '2026-12-02 17:09:48.278'),
	('a3032ede-7129-4cc4-ad72-1ac5b38b2092', '2026-11-13 18:25:00', 69.00, 0.00, 69.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.287', '2026-12-02 17:09:48.287'),
	('1c7d5e44-9aa7-4f6c-b508-85c801aed99a', '2026-11-13 19:25:00', 33.00, 0.00, 33.00, 'CARTAO_CREDITO', 'Pedido do Sr. Antônio', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.295', '2026-12-02 17:09:48.295'),
	('a6f6893c-3720-405e-ba30-2da014cd0499', '2026-11-13 16:03:00', 58.00, 0.00, 58.00, 'DINHEIRO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.303', '2026-12-02 17:09:48.303'),
	('3ba3afc3-cbf8-4b2d-9e9a-3eb851cf22e2', '2026-11-13 19:42:00', 81.00, 0.00, 81.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.311', '2026-12-02 17:09:48.311'),
	('af09a769-0cb9-4186-bdc9-8bd1feaa98c6', '2026-11-13 18:59:00', 54.00, 0.00, 54.00, 'CARTAO_CREDITO', 'Festa da Júlia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.321', '2026-12-02 17:09:48.321'),
	('97ed85dd-0a29-4855-a96c-d380b301cb79', '2026-11-13 14:36:00', 27.00, 0.00, 27.00, 'CARTAO_CREDITO', 'Igreja (bazar)', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.329', '2026-12-02 17:09:48.329'),
	('492f6664-ceae-48d0-ae37-44f1044fe397', '2026-11-13 21:31:00', 50.00, 0.00, 50.00, 'CARTAO_CREDITO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.338', '2026-12-02 17:09:48.338'),
	('bb5fc78f-0815-4ddc-acec-cc9527a40649', '2026-11-13 16:40:00', 111.00, 0.00, 111.00, 'DINHEIRO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.346', '2026-12-02 17:09:48.346'),
	('ef26b5de-61cf-4d09-ac41-d78d7ef77d50', '2026-11-13 19:06:00', 56.00, 0.00, 56.00, 'PIX', 'Pedido do Sr. Antônio', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.355', '2026-12-02 17:09:48.355'),
	('56bc5d02-22c5-4af6-a76d-e54ad65e8e63', '2026-11-13 19:30:00', 70.00, 0.00, 70.00, 'PIX', 'Igreja (bazar)', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.363', '2026-12-02 17:09:48.363'),
	('2f5287c2-38b9-489e-866c-fdd2d9487d9d', '2026-11-13 20:25:00', 15.00, 0.00, 15.00, 'DINHEIRO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.374', '2026-12-02 17:09:48.374'),
	('401a43c9-dcf3-41b3-841f-89401b6078f2', '2026-11-14 19:15:00', 58.00, 0.00, 58.00, 'CARTAO_DEBITO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.462', '2026-12-02 17:09:48.462'),
	('7fbf2237-9ae1-4ce8-a712-29c131d5d99d', '2026-11-14 21:32:00', 105.50, 0.00, 105.50, 'DINHEIRO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.469', '2026-12-02 17:09:48.469'),
	('b5504f69-164b-4a93-90c5-b9d126be0e17', '2026-11-14 13:01:00', 98.00, 0.00, 98.00, 'PIX', 'Pedido do Sr. Antônio', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.477', '2026-12-02 17:09:48.477'),
	('b01b0f85-ed5f-49da-a2e7-dbbcda588165', '2026-11-14 13:13:00', 81.00, 0.00, 81.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.485', '2026-12-02 17:09:48.485'),
	('1fe1a3f3-590e-4b60-a67b-4e7f396d8fd8', '2026-11-14 14:03:00', 35.00, 0.00, 35.00, 'PIX', 'Festa da Júlia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.492', '2026-12-02 17:09:48.492'),
	('71f0508b-ba3e-4fff-8ec3-2d9b89f30dde', '2026-11-14 14:04:00', 102.00, 0.00, 102.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.502', '2026-12-02 17:09:48.502'),
	('6d524b75-7a10-495b-b62d-6e65ecb57b4c', '2026-11-14 18:29:00', 62.00, 0.00, 62.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.509', '2026-12-02 17:09:48.509'),
	('2d23e2ae-b3f9-43de-a40f-544c428562e8', '2026-11-14 18:26:00', 118.00, 0.00, 118.00, 'CARTAO_DEBITO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.517', '2026-12-02 17:09:48.517'),
	('d8fd0b78-2940-4a40-a7c0-a1003994f4ef', '2026-11-15 20:53:00', 98.00, 0.00, 98.00, 'PIX', 'Pedido do Sr. Antônio', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.536', '2026-12-02 17:09:48.536'),
	('afb20a9f-bae2-4e50-9e8b-3e3412a9a10b', '2026-11-15 21:23:00', 54.00, 0.00, 54.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.544', '2026-12-02 17:09:48.544'),
	('c260604c-1e25-4be6-9238-1331a5384d2d', '2026-11-15 14:01:00', 56.00, 0.00, 56.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.551', '2026-12-02 17:09:48.551'),
	('aa86f5b5-3e47-4b9f-beb3-f7601ada012a', '2026-11-17 15:51:00', 58.00, 0.00, 58.00, 'DINHEIRO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.672', '2026-12-02 17:09:48.672'),
	('6250dcc8-1042-4fc2-9e6c-7884e21ce304', '2026-11-17 22:29:00', 58.00, 0.00, 58.00, 'CARTAO_DEBITO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.678', '2026-12-02 17:09:48.678'),
	('42e2bb67-3508-488e-92ef-b00c9bf3856f', '2026-11-17 18:41:00', 36.00, 0.00, 36.00, 'CARTAO_DEBITO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.685', '2026-12-02 17:09:48.685'),
	('05b14cab-6f36-42a8-9ee1-36f89d662fd2', '2026-11-17 18:28:00', 78.00, 0.00, 78.00, 'CARTAO_DEBITO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.693', '2026-12-02 17:09:48.693'),
	('b2f67b4d-688d-4da4-9b1b-3acb404df830', '2026-11-17 14:27:00', 54.00, 0.00, 54.00, 'PIX', 'Encomenda da Márcia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.7', '2026-12-02 17:09:48.7'),
	('7d0c5d8e-3c15-4054-a944-57f0a2e241d5', '2026-11-17 19:31:00', 111.50, 0.00, 111.50, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.709', '2026-12-02 17:09:48.709'),
	('b638c5f7-2377-4490-befb-177749ec009d', '2026-11-18 21:59:00', 105.00, 0.00, 105.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.77', '2026-12-02 17:09:48.77'),
	('5637a56f-aa1b-4d5f-8c47-558354864a56', '2026-11-18 14:41:00', 12.00, 0.00, 12.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.776', '2026-12-02 17:09:48.776'),
	('304577f6-dad0-4ab6-9861-a2a44a522500', '2026-11-18 19:12:00', 73.00, 0.00, 73.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.783', '2026-12-02 17:09:48.783'),
	('57fd8839-b6c0-4a87-8da9-ad112118fa2c', '2026-11-18 17:39:00', 56.00, 0.00, 56.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.793', '2026-12-02 17:09:48.793'),
	('a698894a-038a-40c8-8864-8ceff7b247b8', '2026-11-18 20:40:00', 36.00, 0.00, 36.00, 'PIX', 'Igreja (bazar)', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.8', '2026-12-02 17:09:48.8'),
	('6eb4510e-bb27-47db-9b75-a68bf11d04db', '2026-11-18 16:57:00', 30.00, 0.00, 30.00, 'DINHEIRO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.805', '2026-12-02 17:09:48.805'),
	('70a07019-0d10-4836-adc3-c4ec724f04c9', '2026-11-19 14:33:00', 114.00, 0.00, 114.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.888', '2026-12-02 17:09:48.888'),
	('d13389cd-6949-4266-89e2-c315cd6586af', '2026-11-19 15:57:00', 64.00, 0.00, 64.00, 'PIX', 'Igreja (bazar)', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.899', '2026-12-02 17:09:48.899'),
	('e657ce88-4eff-407e-88de-9ee197da3880', '2026-11-19 16:34:00', 58.00, 0.00, 58.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.909', '2026-12-02 17:09:48.909'),
	('79ceb329-fe70-4601-b9bd-af30def49142', '2026-11-19 13:12:00', 54.00, 0.00, 54.00, 'CARTAO_CREDITO', 'Igreja (bazar)', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.918', '2026-12-02 17:09:48.918'),
	('a01f3450-31cb-49a6-865b-3ccb611595c9', '2026-11-19 18:56:00', 74.00, 0.00, 74.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.927', '2026-12-02 17:09:48.927'),
	('afe39479-e613-4e4b-8a1d-00a24ef7940e', '2026-11-19 14:53:00', 46.00, 0.00, 46.00, 'PIX', 'Festa da Júlia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:48.936', '2026-12-02 17:09:48.936'),
	('15fb5e40-da1b-4735-a7c4-b2e440336e56', '2026-11-20 20:51:00', 112.00, 0.00, 112.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.004', '2026-12-02 17:09:49.004'),
	('010b4b83-42a5-48a2-9556-f2948f008111', '2026-11-20 16:56:00', 18.00, 0.00, 18.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.011', '2026-12-02 17:09:49.011'),
	('06d27784-358c-4f8e-a32a-cbd7cdba8602', '2026-11-20 19:13:00', 72.00, 0.00, 72.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.017', '2026-12-02 17:09:49.017'),
	('f6e51ed0-2d13-4333-b699-3195a2c5080d', '2026-11-20 22:44:00', 123.50, 0.00, 123.50, 'DINHEIRO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.025', '2026-12-02 17:09:49.025'),
	('f585acc7-0410-4502-9104-97df7e3608e4', '2026-11-20 18:42:00', 66.00, 0.00, 66.00, 'PIX', 'Igreja (bazar)', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.034', '2026-12-02 17:09:49.034'),
	('9fd5b599-97e6-471c-9fcb-6b3c9f734ed2', '2026-11-20 14:50:00', 120.00, 0.00, 120.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.045', '2026-12-02 17:09:49.045'),
	('31901fe1-ed56-4d0f-a9c2-95939b41aea8', '2026-11-20 21:53:00', 58.00, 0.00, 58.00, 'DINHEIRO', 'Encomenda da Márcia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.059', '2026-12-02 17:09:49.059'),
	('cd984890-e336-47bc-9ccc-9d9d40f47598', '2026-11-20 17:58:00', 43.00, 0.00, 43.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.068', '2026-12-02 17:09:49.068'),
	('c77cac73-fd96-47c9-b7e8-c422258d18d0', '2026-11-20 20:44:00', 89.00, 0.00, 89.00, 'PIX', 'Festa da Júlia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.076', '2026-12-02 17:09:49.076'),
	('da16a3f6-2d22-459d-ad20-384128885cc6', '2026-11-20 16:14:00', 107.00, 0.00, 107.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.085', '2026-12-02 17:09:49.085'),
	('a937b1a9-4e8d-42fd-99f1-041ccac22517', '2026-11-20 21:38:00', 16.00, 0.00, 16.00, 'PIX', 'Encomenda da Márcia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.093', '2026-12-02 17:09:49.093'),
	('c530e5ed-77ec-40d8-b0fb-374ec552e302', '2026-11-21 13:13:00', 60.00, 0.00, 60.00, 'CARTAO_DEBITO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.2', '2026-12-02 17:09:49.2'),
	('a4447b4c-e517-478f-828c-8cae6fb7b1d9', '2026-11-21 16:43:00', 94.00, 0.00, 94.00, 'DINHEIRO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.207', '2026-12-02 17:09:49.207'),
	('77d5e354-bf43-4d83-a400-2b2de31be974', '2026-11-21 19:20:00', 59.00, 0.00, 59.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.217', '2026-12-02 17:09:49.217'),
	('8fc0985a-ccc8-4ee0-a526-fdc2147ac5b2', '2026-11-21 15:07:00', 96.00, 0.00, 96.00, 'PIX', 'Encomenda da Márcia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.225', '2026-12-02 17:09:49.225'),
	('3315c3f3-dd9f-42d7-9bf2-67d62f9c63f0', '2026-11-21 15:00:00', 84.00, 0.00, 84.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.232', '2026-12-02 17:09:49.232'),
	('f7ac51a9-cd73-42f9-94a3-6003f618e4cf', '2026-11-21 18:07:00', 22.00, 0.00, 22.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.238', '2026-12-02 17:09:49.238'),
	('55798c20-a8de-406c-8424-94c7ffe26ec6', '2026-11-21 17:30:00', 123.50, 0.00, 123.50, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.248', '2026-12-02 17:09:49.248'),
	('571cacd4-a3c3-4309-ac74-ce63cd2ef46d', '2026-11-21 13:04:00', 64.00, 0.00, 64.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.255', '2026-12-02 17:09:49.255'),
	('279d43b4-8e0a-467e-9d93-78abeff0ef0c', '2026-11-22 21:11:00', 96.00, 0.00, 96.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.271', '2026-12-02 17:09:49.271'),
	('790e01ad-5350-459b-9ecc-c434f75892c1', '2026-11-22 13:18:00', 147.50, 0.00, 147.50, 'CARTAO_CREDITO', 'Festa da Júlia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.279', '2026-12-02 17:09:49.279'),
	('709d9a19-88f8-42d0-9227-00e13c56b378', '2026-11-22 18:33:00', 30.00, 0.00, 30.00, 'DINHEIRO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.284', '2026-12-02 17:09:49.284'),
	('be45db67-5116-4e85-872e-0427be86f290', '2026-11-24 14:33:00', 43.00, 0.00, 43.00, 'CARTAO_DEBITO', 'Pedido do Sr. Antônio', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.397', '2026-12-02 17:09:49.397'),
	('cab4c17c-9ad4-4905-bb26-9a6525c49282', '2026-11-24 14:28:00', 44.00, 0.00, 44.00, 'DINHEIRO', 'Festa da Júlia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.406', '2026-12-02 17:09:49.406'),
	('2f1d1745-a641-4111-b0ba-dfc7ce37618b', '2026-11-24 17:02:00', 57.00, 0.00, 57.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.414', '2026-12-02 17:09:49.414'),
	('516dcf6b-18de-4882-ab4e-ca1df10d6ec0', '2026-11-24 21:30:00', 74.00, 0.00, 74.00, 'CARTAO_CREDITO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.423', '2026-12-02 17:09:49.423'),
	('407c58b9-ca96-48dd-9696-bb352cdc4073', '2026-11-24 13:50:00', 24.00, 0.00, 24.00, 'PIX', 'Igreja (bazar)', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.433', '2026-12-02 17:09:49.433'),
	('37005c01-b9f2-452e-9b7d-00540a6984c9', '2026-11-24 20:18:00', 110.00, 0.00, 110.00, 'PIX', 'Encomenda da Márcia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.443', '2026-12-02 17:09:49.443'),
	('b47392dd-5006-43fa-8e35-5b49c1272f6e', '2026-11-24 20:31:00', 18.00, 0.00, 18.00, 'DINHEIRO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.451', '2026-12-02 17:09:49.451'),
	('723e9c40-d978-45e3-88f0-e199b9d5b63c', '2026-11-25 21:21:00', 110.00, 0.00, 110.00, 'CARTAO_DEBITO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.508', '2026-12-02 17:09:49.508'),
	('7c0db4d0-7c4b-4b26-8656-6faff45568a0', '2026-11-25 16:10:00', 173.00, 0.00, 173.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.517', '2026-12-02 17:09:49.517'),
	('291a01b9-5216-4119-8354-540f22848a96', '2026-11-25 14:18:00', 52.00, 0.00, 52.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.531', '2026-12-02 17:09:49.531'),
	('b193ef8e-9c71-4b5f-bc7d-c8d2ea169f84', '2026-11-25 19:55:00', 96.00, 0.00, 96.00, 'PIX', 'Festa da Júlia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.546', '2026-12-02 17:09:49.546'),
	('86dd818a-a185-46f0-8550-a9db9563696b', '2026-11-25 13:10:00', 60.00, 0.00, 60.00, 'PIX', 'Pedido do Sr. Antônio', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.558', '2026-12-02 17:09:49.558'),
	('0fc4b711-ac3c-4641-9afc-99512263657c', '2026-11-26 16:02:00', 44.00, 0.00, 44.00, 'PIX', 'Encomenda da Márcia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.63', '2026-12-02 17:09:49.63'),
	('115f17ec-1827-44b4-9175-7be81ab9f6ca', '2026-11-26 13:42:00', 131.50, 0.00, 131.50, 'CARTAO_DEBITO', 'Encomenda da Márcia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.639', '2026-12-02 17:09:49.639'),
	('4c3346f8-83dd-46da-a8df-018e50b24d9c', '2026-11-26 14:53:00', 98.00, 0.00, 98.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.649', '2026-12-02 17:09:49.649'),
	('7519169c-07e0-43aa-b69e-6bd1b687e713', '2026-11-26 16:42:00', 27.00, 0.00, 27.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.659', '2026-12-02 17:09:49.659'),
	('fcd4526b-8021-4231-94f9-63a8d19aa725', '2026-11-26 22:25:00', 24.00, 0.00, 24.00, 'PIX', 'Igreja (bazar)', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.667', '2026-12-02 17:09:49.667'),
	('b6151a6f-8bcb-4057-b833-d13858c74fc8', '2026-11-26 14:28:00', 9.00, 0.00, 9.00, 'DINHEIRO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.674', '2026-12-02 17:09:49.674'),
	('800fd6a2-54c9-4af8-a039-fccdf9641858', '2026-11-27 20:40:00', 212.00, 0.00, 212.00, 'CARTAO_DEBITO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.759', '2026-12-02 17:09:49.759'),
	('810bd6a6-7137-42d8-929b-34e0ff30565a', '2026-11-27 20:35:00', 85.00, 0.00, 85.00, 'PIX', 'Pedido do Sr. Antônio', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.769', '2026-12-02 17:09:49.769'),
	('c49f2703-a9b5-4853-bbf5-84c62e1d812e', '2026-11-27 16:18:00', 74.00, 0.00, 74.00, 'PIX', 'Encomenda da Márcia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.779', '2026-12-02 17:09:49.779'),
	('680b73de-2555-4edc-9ecf-0171ca1be084', '2026-11-27 16:18:00', 88.00, 0.00, 88.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.788', '2026-12-02 17:09:49.788'),
	('721230a4-ad7a-4b72-a4d5-4f9b113f3bed', '2026-11-27 19:25:00', 47.00, 0.00, 47.00, 'CARTAO_CREDITO', 'Igreja (bazar)', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.795', '2026-12-02 17:09:49.795'),
	('cb0635db-c3da-48ff-bc71-ebbfed13f025', '2026-11-27 18:38:00', 82.00, 0.00, 82.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.802', '2026-12-02 17:09:49.802'),
	('f6f6ba75-e67a-4a6b-af7f-f02622855b68', '2026-11-27 14:31:00', 94.00, 0.00, 94.00, 'CARTAO_DEBITO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.809', '2026-12-02 17:09:49.809'),
	('35583cff-6206-4e97-bc71-eeb0f3f2395f', '2026-11-27 14:28:00', 84.00, 0.00, 84.00, 'CARTAO_DEBITO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.815', '2026-12-02 17:09:49.815'),
	('427a1e9e-155a-4733-8406-d2d0c0d0d9f3', '2026-11-27 16:30:00', 9.00, 0.00, 9.00, 'DINHEIRO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.82', '2026-12-02 17:09:49.82'),
	('c3a103c4-c5df-4e8b-92f1-7cfb61adc0b9', '2026-11-28 13:15:00', 47.00, 0.00, 47.00, 'CARTAO_CREDITO', 'Festa da Júlia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.874', '2026-12-02 17:09:49.874'),
	('c06d3958-2829-49cd-a3ec-7163564dc415', '2026-11-28 13:35:00', 114.00, 0.00, 114.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.88', '2026-12-02 17:09:49.88'),
	('5dca3aec-65fe-4248-ab47-3efb9df0d697', '2026-11-28 13:36:00', 24.00, 0.00, 24.00, 'CARTAO_DEBITO', 'Igreja (bazar)', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.888', '2026-12-02 17:09:49.888'),
	('b1f9fe6a-2bc2-4899-bed0-a0a3f14d6a2a', '2026-11-28 17:57:00', 56.00, 0.00, 56.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.897', '2026-12-02 17:09:49.897'),
	('ba5ea9a2-76f9-48fd-b136-6d9d04cae720', '2026-11-28 20:48:00', 93.00, 0.00, 93.00, 'CARTAO_DEBITO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.903', '2026-12-02 17:09:49.903'),
	('9666141e-5cbe-4cfb-89d3-c98f36847e58', '2026-11-28 21:12:00', 105.00, 0.00, 105.00, 'DINHEIRO', 'Festa da Júlia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.91', '2026-12-02 17:09:49.91'),
	('dcf79a07-88c0-4ca2-ad4f-3add9fbb47bb', '2026-11-28 19:05:00', 50.00, 0.00, 50.00, 'PIX', 'Igreja (bazar)', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.917', '2026-12-02 17:09:49.917'),
	('bfe70d91-de05-4ee1-aa3a-92f0febff8a6', '2026-11-28 20:34:00', 70.00, 0.00, 70.00, 'PIX', 'Encomenda da Márcia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.923', '2026-12-02 17:09:49.923'),
	('a6d17c7e-c2e4-4e6f-a752-c541f6d970e1', '2026-11-28 14:54:00', 74.00, 0.00, 74.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.928', '2026-12-02 17:09:49.928'),
	('62f36f90-958b-4bc1-a79b-f2f7996ea3cd', '2026-11-28 18:19:00', 58.00, 0.00, 58.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.935', '2026-12-02 17:09:49.935'),
	('c27c2435-5a02-4480-8680-45a9ddd74273', '2026-11-28 15:01:00', 15.00, 0.00, 15.00, 'DINHEIRO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.939', '2026-12-02 17:09:49.939'),
	('1f3b3bd8-fbd5-4ead-b8a6-55a27e978740', '2026-11-29 18:49:00', 35.00, 0.00, 35.00, 'PIX', 'Festa da Júlia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.957', '2026-12-02 17:09:49.957'),
	('caac47d6-6456-43ea-88a6-9da817615f0b', '2026-11-29 20:37:00', 45.00, 0.00, 45.00, 'PIX', 'Encomenda da Márcia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.963', '2026-12-02 17:09:49.963'),
	('22e33999-fef1-4006-b4df-96c85fc130a5', '2026-11-29 21:46:00', 31.00, 0.00, 31.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.97', '2026-12-02 17:09:49.97'),
	('9c638242-85ac-4e10-864a-2d94538a3430', '2026-11-29 19:02:00', 27.00, 0.00, 27.00, 'DINHEIRO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:49.977', '2026-12-02 17:09:49.977'),
	('5e06d269-3c5b-479b-9e51-0a766ecd2b62', '2026-12-01 18:17:00', 64.00, 0.00, 64.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.102', '2026-12-02 17:09:50.102'),
	('538887d9-0865-43ae-83d8-ef1883e877d5', '2026-12-01 13:04:00', 102.00, 0.00, 102.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.11', '2026-12-02 17:09:50.11'),
	('4600f6f8-489d-43db-880f-96d75ffe9c3a', '2026-12-01 15:41:00', 59.00, 0.00, 59.00, 'PIX', 'Igreja (bazar)', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.119', '2026-12-02 17:09:50.119'),
	('0bd3a68d-8e4a-4a63-a1c1-b14239bc0db5', '2026-12-01 14:41:00', 30.00, 0.00, 30.00, 'PIX', 'Pedido do Sr. Antônio', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.126', '2026-12-02 17:09:50.126'),
	('638fff1c-9764-48a7-98bc-e9616815d565', '2026-12-01 13:07:00', 57.00, 0.00, 57.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.132', '2026-12-02 17:09:50.132'),
	('911d68ba-6663-49f7-8ff9-b536d5e53486', '2026-12-01 16:14:00', 81.00, 0.00, 81.00, 'PIX', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.139', '2026-12-02 17:09:50.139'),
	('b1440a02-1561-4da7-8a05-aea3015f01d4', '2026-12-01 20:40:00', 168.00, 0.00, 168.00, 'PIX', 'Encomenda da Márcia (aniversário)', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.146', '2026-12-02 17:09:50.146'),
	('990f2624-f746-4c21-98af-736c9bd55066', '2026-12-02 12:06:00', 56.00, 0.00, 56.00, 'CARTAO_CREDITO', NULL, NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.209', '2026-12-02 17:09:50.209'),
	('24a1d45c-5b96-4405-8eb9-de7159356f17', '2026-12-02 13:07:00', 84.00, 0.00, 84.00, 'PIX', 'Pedido do Sr. Antônio', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.219', '2026-12-02 17:09:50.219'),
	('73ff5a10-132d-4023-83f3-e80d2c0124dd', '2026-12-02 14:31:00', 110.00, 0.00, 110.00, 'PIX', 'Festa da Júlia', NULL, false, 'd66720f4-1f4e-4007-a415-eca037f5679c', '2026-12-02 17:09:50.228', '2026-12-02 17:09:50.228');


--
-- Name: _prisma_migrations _prisma_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public._prisma_migrations
    ADD CONSTRAINT _prisma_migrations_pkey PRIMARY KEY (id);


--
-- Name: categorias_despesa categorias_despesa_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categorias_despesa
    ADD CONSTRAINT categorias_despesa_pkey PRIMARY KEY (id);


--
-- Name: despesas despesas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.despesas
    ADD CONSTRAINT despesas_pkey PRIMARY KEY (id);


--
-- Name: fechamentos_diarios fechamentos_diarios_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fechamentos_diarios
    ADD CONSTRAINT fechamentos_diarios_pkey PRIMARY KEY (id);


--
-- Name: ficha_tecnica_itens ficha_tecnica_itens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ficha_tecnica_itens
    ADD CONSTRAINT ficha_tecnica_itens_pkey PRIMARY KEY (id);


--
-- Name: insumos insumos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.insumos
    ADD CONSTRAINT insumos_pkey PRIMARY KEY (id);


--
-- Name: itens_venda itens_venda_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.itens_venda
    ADD CONSTRAINT itens_venda_pkey PRIMARY KEY (id);


--
-- Name: movimentacoes_estoque movimentacoes_estoque_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimentacoes_estoque
    ADD CONSTRAINT movimentacoes_estoque_pkey PRIMARY KEY (id);


--
-- Name: producoes producoes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.producoes
    ADD CONSTRAINT producoes_pkey PRIMARY KEY (id);


--
-- Name: produtos produtos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.produtos
    ADD CONSTRAINT produtos_pkey PRIMARY KEY (id);


--
-- Name: usuarios usuarios_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_pkey PRIMARY KEY (id);


--
-- Name: vendas vendas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vendas
    ADD CONSTRAINT vendas_pkey PRIMARY KEY (id);


--
-- Name: categorias_despesa_nome_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX categorias_despesa_nome_key ON public.categorias_despesa USING btree (nome);


--
-- Name: despesas_data_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX despesas_data_idx ON public.despesas USING btree (data);


--
-- Name: fechamentos_diarios_data_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX fechamentos_diarios_data_key ON public.fechamentos_diarios USING btree (data);


--
-- Name: ficha_tecnica_itens_produtoId_insumoId_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "ficha_tecnica_itens_produtoId_insumoId_key" ON public.ficha_tecnica_itens USING btree ("produtoId", "insumoId");


--
-- Name: insumos_ativo_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX insumos_ativo_idx ON public.insumos USING btree (ativo);


--
-- Name: insumos_nome_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX insumos_nome_key ON public.insumos USING btree (nome);


--
-- Name: movimentacoes_estoque_data_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX movimentacoes_estoque_data_idx ON public.movimentacoes_estoque USING btree (data);


--
-- Name: movimentacoes_estoque_insumoId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "movimentacoes_estoque_insumoId_idx" ON public.movimentacoes_estoque USING btree ("insumoId");


--
-- Name: movimentacoes_estoque_loteId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "movimentacoes_estoque_loteId_idx" ON public.movimentacoes_estoque USING btree ("loteId");


--
-- Name: movimentacoes_estoque_produtoId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "movimentacoes_estoque_produtoId_idx" ON public.movimentacoes_estoque USING btree ("produtoId");


--
-- Name: movimentacoes_estoque_tipo_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX movimentacoes_estoque_tipo_idx ON public.movimentacoes_estoque USING btree (tipo);


--
-- Name: producoes_data_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX producoes_data_idx ON public.producoes USING btree (data);


--
-- Name: produtos_ativo_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX produtos_ativo_idx ON public.produtos USING btree (ativo);


--
-- Name: produtos_nome_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX produtos_nome_key ON public.produtos USING btree (nome);


--
-- Name: usuarios_email_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX usuarios_email_key ON public.usuarios USING btree (email);


--
-- Name: vendas_cancelada_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX vendas_cancelada_idx ON public.vendas USING btree (cancelada);


--
-- Name: vendas_data_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX vendas_data_idx ON public.vendas USING btree (data);


--
-- Name: despesas despesas_categoriaId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.despesas
    ADD CONSTRAINT "despesas_categoriaId_fkey" FOREIGN KEY ("categoriaId") REFERENCES public.categorias_despesa(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: despesas despesas_usuarioId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.despesas
    ADD CONSTRAINT "despesas_usuarioId_fkey" FOREIGN KEY ("usuarioId") REFERENCES public.usuarios(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: fechamentos_diarios fechamentos_diarios_usuarioId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fechamentos_diarios
    ADD CONSTRAINT "fechamentos_diarios_usuarioId_fkey" FOREIGN KEY ("usuarioId") REFERENCES public.usuarios(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: ficha_tecnica_itens ficha_tecnica_itens_insumoId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ficha_tecnica_itens
    ADD CONSTRAINT "ficha_tecnica_itens_insumoId_fkey" FOREIGN KEY ("insumoId") REFERENCES public.insumos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: ficha_tecnica_itens ficha_tecnica_itens_produtoId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ficha_tecnica_itens
    ADD CONSTRAINT "ficha_tecnica_itens_produtoId_fkey" FOREIGN KEY ("produtoId") REFERENCES public.produtos(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: itens_venda itens_venda_produtoId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.itens_venda
    ADD CONSTRAINT "itens_venda_produtoId_fkey" FOREIGN KEY ("produtoId") REFERENCES public.produtos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: itens_venda itens_venda_vendaId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.itens_venda
    ADD CONSTRAINT "itens_venda_vendaId_fkey" FOREIGN KEY ("vendaId") REFERENCES public.vendas(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: movimentacoes_estoque movimentacoes_estoque_despesaId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimentacoes_estoque
    ADD CONSTRAINT "movimentacoes_estoque_despesaId_fkey" FOREIGN KEY ("despesaId") REFERENCES public.despesas(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: movimentacoes_estoque movimentacoes_estoque_insumoId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimentacoes_estoque
    ADD CONSTRAINT "movimentacoes_estoque_insumoId_fkey" FOREIGN KEY ("insumoId") REFERENCES public.insumos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: movimentacoes_estoque movimentacoes_estoque_loteId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimentacoes_estoque
    ADD CONSTRAINT "movimentacoes_estoque_loteId_fkey" FOREIGN KEY ("loteId") REFERENCES public.movimentacoes_estoque(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: movimentacoes_estoque movimentacoes_estoque_producaoId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimentacoes_estoque
    ADD CONSTRAINT "movimentacoes_estoque_producaoId_fkey" FOREIGN KEY ("producaoId") REFERENCES public.producoes(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: movimentacoes_estoque movimentacoes_estoque_produtoId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimentacoes_estoque
    ADD CONSTRAINT "movimentacoes_estoque_produtoId_fkey" FOREIGN KEY ("produtoId") REFERENCES public.produtos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: movimentacoes_estoque movimentacoes_estoque_usuarioId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimentacoes_estoque
    ADD CONSTRAINT "movimentacoes_estoque_usuarioId_fkey" FOREIGN KEY ("usuarioId") REFERENCES public.usuarios(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: movimentacoes_estoque movimentacoes_estoque_vendaId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimentacoes_estoque
    ADD CONSTRAINT "movimentacoes_estoque_vendaId_fkey" FOREIGN KEY ("vendaId") REFERENCES public.vendas(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: producoes producoes_produtoId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.producoes
    ADD CONSTRAINT "producoes_produtoId_fkey" FOREIGN KEY ("produtoId") REFERENCES public.produtos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: producoes producoes_usuarioId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.producoes
    ADD CONSTRAINT "producoes_usuarioId_fkey" FOREIGN KEY ("usuarioId") REFERENCES public.usuarios(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: vendas vendas_usuarioId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vendas
    ADD CONSTRAINT "vendas_usuarioId_fkey" FOREIGN KEY ("usuarioId") REFERENCES public.usuarios(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--


