-- =================================================
-- Projeto SQL - Análise de Vendas e Variáveis
-- =================================================


-- *CONSULTAS INICIAIS E TRATAMENTO*

-- OBJETIVO:
-- Obter um contato e entendimento inicial das tabelas;
-- Fornecer dados para as áreas envolvidas;
-- Tratar algumas informações para análises mais detalhadas.

-- QUERY:


-- OBSERVAR OS PRIMEIROS REGISTROS NAS PRIMEIRAS 10 LINHAS.

SELECT TOP (10)
  id_pedido,
  id_produto,
  quantidade,
  id_cliente,
  nome_cliente,
  data_da_compra,
  data_de_entrega,
  preco,
  forma_de_pagamento
FROM tabela_vendas;


-- ==========================================


-- CONTRASTAR INFORMAÇÕES DAS PRIMEIRAS 100 LINHAS.

SELECT TOP (100)
  id_pedido,
  id_produto,
  quantidade,
  id_cliente,
  nome_cliente,
  data_da_compra,
  data_de_entrega,
  preco,
  forma_de_pagamento
FROM tabela_vendas;


-- ==========================================


-- VERIFICAR SE A CONFIGURAÇÃO NOT NULL ESTÁ ATENDENDO (REGISTROS NULOS).

SELECT 
  id_pedido,
  id_produto,
  quantidade,
  id_cliente,
  nome_cliente,
  data_da_compra,
  data_de_entrega,
  preco,
  forma_de_pagamento
FROM tabela_vendas
WHERE id_pedido IS NULL 
   OR id_produto IS NULL 
   OR id_cliente IS NULL 
   OR preco IS NULL;


-- ==========================================


-- OBTER UMA BASE DE DADOS CONSISTENTE PARA LOGÍSTICA (UNINDO ATUAL E ANTIGA).

SELECT 
  id_ordem_remessa,
  id_cliente,
  nome_cliente,
  endereco,
  municipio,
  uf,
  modalidade,
  transportadora,
  frete,
  concluido
FROM tabela_frete
UNION
SELECT 
  id_ordem_remessa,
  id_cliente,
  nome_cliente,
  endereco,
  municipio,
  uf,
  modalidade,
  transportadora,
  frete,
  concluido
FROM tabela_frete_antiga;


-- ==========================================


-- OBTER UMA CONSULTA RECORRENTE PARA LOGÍSTICA (SAÍDAS DE ESTOQUE E TRANSPORTE).

CREATE VIEW vw_logistica_vendas_recentes AS
SELECT DISTINCT
  tv.id_produto,
  tv.quantidade,
  tf.municipio,
  tv.preco,
  tf.uf,
  tf.modalidade,
  tf.transportadora,
  tf.frete,
  tf.concluido
FROM tabela_vendas AS tv
LEFT JOIN tabela_fretes AS tf ON tf.id_produto = tv.id_produto
WHERE tv.data_da_compra >= '2024-07-01';


-- ==========================================


-- OBTER UMA CONSULTA RECORRENTE PARA LOGÍSTICA (RELAÇÃO COM PRAZOS DE ENTREGA).

CREATE VIEW vw_logistica_prazos AS
SELECT DISTINCT
  tv.id_produto,
  tv.quantidade,
  tf.municipio,
  tv.preco,
  tf.uf,
  tf.modalidade,
  tf.transportadora,
  tf.frete,
  tf.concluido,
  DATEDIFF(day, tv.data_da_compra, tv.data_de_entrega) AS tempo_espera
FROM tabela_vendas AS tv
LEFT JOIN tabela_fretes AS tf ON tf.id_produto = tv.id_produto
WHERE tv.data_da_compra >= '2024-07-01';


-- ==========================================


-- OBTER UMA CONSULTA RECORRENTE PARA LOGÍSTICA (EXCLUINDO A REGIÃO SUDESTE).

CREATE VIEW vw_logistica_fora_sudeste AS
SELECT DISTINCT
  tv.id_produto,
  tv.quantidade,
  tf.municipio,
  tv.preco,
  tf.uf,
  tf.modalidade,
  tf.transportadora,
  tf.frete,
  tf.concluido
FROM tabela_vendas AS tv
LEFT JOIN tabela_fretes AS tf ON tf.id_produto = tv.id_produto
WHERE tv.data_da_compra >= '2024-07-01'
  AND tf.uf NOT IN ('SP', 'RJ', 'MG', 'ES');


-- ==========================================


-- ATUALIZAR A BASE DE DADOS DOS CLIENTES PARA MARKETING (INCLUINDO HISTÓRICO).

SELECT * FROM tabela_cliente
UNION ALL
SELECT * FROM tabela_cliente_antiga;


-- ==========================================


-- OBTER UMA CONSULTA RECORRENTE PARA MARKETING (CLIENTES COM E-MAIL PARA PROPAGANDA).

CREATE VIEW vw_marketing_clientes_email AS
SELECT 
  id_cliente,
  nome_cliente,
  cpf,
  data_nascto,
  idade,
  endereco,
  municipio,
  uf,
  estado_civil,
  filhos,
  profissao,
  pet,
  qual_pet,
  obs,
  tipo_cliente,
  CONCAT('Prezado(a) ', nome_cliente) AS saudacao_email
FROM tabela_cliente
WHERE obs LIKE '%@%' OR obs LIKE '%.com%';


-- ==========================================


-- DEMONSTRAÇÃO DE FUNÇÕES DE TRATAMENTO DE TEXTO E DADOS.

SELECT
  LTRIM(data_da_compra) AS dt_compra_limpa,
  RTRIM(data_de_entrega) AS dt_entrega_limpa,
  ROUND(preco, 2) AS preco_arredondado,
  UPPER(uf) AS uf_maiuscula,
  LOWER(qual_pet) AS qual_pet_minusculo,
  CONCAT(endereco, ' - ', municipio, ' - ', uf) AS carta,
  REVERSE(CAST(data_da_compra AS VARCHAR)) AS data_invertida
FROM tabela_cliente;

-- ==========================================