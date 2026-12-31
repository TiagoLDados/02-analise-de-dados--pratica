-- ==============================================================================
-- NOTAS DE ESTUDO — SQL SERVER (SSMS)
-- ==============================================================================


-- 01. SELECT DISTINCT:

SELECT DISTINCT
      coluna_01,
      coluna_02,
      coluna_03,
      coluna_111,
      coluna_88,
      coluna_99
FROM
      meu_banco_dados.meu_esquema.tabela_01;


SELECT DISTINCT
      id_clientes,
      nome_clientes,
      casa_municipio,
      casa_uf
FROM
      banco_de_dados.vendas.clientes_cadastro;


-- ------------------------------------------------------------------------------
-- 02. WHERE:

SELECT
      id_frete,
      endereco_entrega,
      municipio_entrega,
      uf_entrega,
      status_entrega
FROM
      banco_de_dados.logistica.tabela_entregas
WHERE
      uf_entrega = 'DF'; -- (*)

-- (*) Filtro simples por igualdade em coluna de texto.


-- ------------------------------------------------------------------------------
-- 03. WHERE IS NULL:

SELECT
      id_frete,
      endereco_entrega,
      municipio_entrega,
      uf_entrega,
      status_entrega
FROM
      banco_de_dados.logistica.tabela_entregas
WHERE
      status_entrega IS NULL; -- (A) / (B)

-- (A) IS NULL verifica ausência de valor (dado não preenchido).
-- (B) NULL é diferente de zero (0) ou texto vazio ('').


-- ------------------------------------------------------------------------------
-- 04. WHERE IS NOT NULL:

SELECT
      id_frete,
      endereco_entrega,
      municipio_entrega,
      uf_entrega,
      status_entrega
FROM
      banco_de_dados.logistica.tabela_entregas
WHERE
      pagto_frete IS NOT NULL; -- (A) / (B)

-- (A) IS NOT NULL retorna apenas linhas que possuem valor preenchido na coluna.
-- (B) Uma coluna usada no WHERE não precisa constar na lista do SELECT.


-- ------------------------------------------------------------------------------
-- 05. WHERE + AND:

SELECT
      id_frete,
      endereco_entrega,
      municipio_entrega,
      uf_entrega
FROM
      banco_de_dados.logistica.tabela_entregas
WHERE
      uf_entrega = 'SP'
      AND municipio_entrega = 'São Paulo'; -- (*)

-- (*) Valores literais de texto e datas usam aspas simples (').


-- ------------------------------------------------------------------------------
-- 06. WHERE + OR:

SELECT
      id_frete,
      endereco_entrega,
      municipio_entrega,
      uf_entrega
FROM
      banco_de_dados.logistica.tabela_entregas
WHERE
      municipio_entrega = 'Brasília'
      OR municipio_entrega = 'São Paulo';


-- ------------------------------------------------------------------------------
-- 07. WHERE + IN:

SELECT
      id_frete,
      endereco_entrega,
      municipio_entrega,
      uf_entrega
FROM
      banco_de_dados.logistica.tabela_entregas
WHERE
      uf_entrega IN ('SP', 'RJ', 'ES', 'MG');


-- ------------------------------------------------------------------------------
-- 08. WHERE + NOT IN:

SELECT
      id_frete,
      endereco_entrega,
      municipio_entrega,
      uf_entrega
FROM
      banco_de_dados.logistica.tabela_entregas
WHERE
      uf_entrega IN ('SP', 'RJ', 'ES', 'MG')
      AND municipio_entrega NOT IN ('São Paulo', 'Rio de Janeiro', 'Belo Horizonte', 'Vitória'); -- (*)

-- (*) Filtra municípios das UFs indicadas que não sejam as capitais listadas.


-- ------------------------------------------------------------------------------
-- 09. WHERE + OPERADORES DE COMPARAÇÃO:

SELECT
      id_frete,
      endereco_entrega,
      municipio_entrega,
      uf_entrega,
      status_entrega,
      taxa_embalagem,
      valor_frete,
      pagto_frete
FROM
      banco_de_dados.logistica.tabela_entregas
WHERE
      taxa_embalagem >= 1.00
      AND valor_frete <= 100.00
      AND pagto_frete <> 'OK';

-- Operadores de comparação comuns: <, <=, >, >=, =, <> (diferente).


-- ------------------------------------------------------------------------------
-- 10. WHERE + BETWEEN (NUMÉRICO):

SELECT
      id_frete,
      endereco_entrega,
      municipio_entrega,
      uf_entrega,
      status_entrega,
      taxa_embalagem,
      valor_frete,
      pagto_frete
FROM
      banco_de_dados.logistica.tabela_entregas
WHERE
      valor_frete BETWEEN 100.00 AND 200.00;

-- BETWEEN filtra um intervalo fechado (inclui os limites inicial e final).


-- ------------------------------------------------------------------------------
-- 11. WHERE + BETWEEN (DATA):

SELECT
      id_frete,
      endereco_entrega,
      municipio_entrega,
      uf_entrega,
      status_entrega,
      taxa_embalagem,
      valor_frete,
      pagto_frete,
      data_entrega
FROM
      banco_de_dados.logistica.tabela_entregas
WHERE
      data_entrega BETWEEN '2024-07-01' AND '2024-12-31';

-- BETWEEN em datas também inclui as datas de borda do intervalo informado.


-- ------------------------------------------------------------------------------
-- 12. ORDER BY:

SELECT
      id_frete,
      endereco_entrega,
      municipio_entrega,
      uf_entrega,
      status_entrega,
      taxa_embalagem,
      valor_frete,
      pagto_frete
FROM
      banco_de_dados.logistica.tabela_entregas
ORDER BY
      valor_frete DESC; -- (A) / (B)

-- (A) Ordena o conjunto de linhas resultante da consulta.
-- (B) O padrão é ASC (crescente); para decrescente, utiliza-se DESC.


-- ------------------------------------------------------------------------------
-- 13. LIKE:

SELECT
      id_cliente,
      nome_cliente
FROM
      banco_de_dados.comercial.cadastro_cliente
WHERE
      nome_cliente LIKE '%a'
      OR nome_cliente LIKE '%a%'
      OR nome_cliente LIKE 'a%'
      OR nome_cliente LIKE '%_a_%'; -- (A) / (B) / (C)

-- (A) % representa zero, um ou vários caracteres em qualquer posição.
-- (B) _ representa exatamente um caractere naquela posição.
-- (C) Padrões de busca com LIKE vão entre aspas simples (').