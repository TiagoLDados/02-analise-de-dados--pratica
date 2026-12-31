-- ==============================================================================
-- NOTAS DE ESTUDO — SQL SERVER (SSMS)
-- Operadores Aritméticos, Funções de Agregação, GROUP BY e HAVING
-- ==============================================================================


-- 01. RESULTADO ÚNICO POR COLUNA (AGREGAÇÃO SIMPLES):

SELECT
      SUM(valor_final) AS rs_receber
FROM
      banco_de_dados.comercial.tabela_vendas_online;

-- Resultado: retorna apenas uma linha com o valor total somado da coluna.


-- ------------------------------------------------------------------------------
-- 02. GROUP BY (AGRUPAMENTO SEM FUNÇÃO DE AGREGAÇÃO):

-- 1º Exemplo — Clientes distintos:
SELECT
      nome_cliente
FROM
      banco_de_dados.comercial.tabela_vendas
GROUP BY
      nome_cliente;

-- Resultado: seleção distinta dos clientes, com efeito equivalente ao SELECT DISTINCT.


-- 2º Exemplo — Produtos distintos:
SELECT
      produto
FROM
      banco_de_dados.comercial.tabela_vendas
GROUP BY
      produto;

-- Resultado: seleção distinta dos produtos, com efeito equivalente ao SELECT DISTINCT.


-- ------------------------------------------------------------------------------
-- 03. COUNT COM GROUP BY:

SELECT
      departamento,
      cargo,
      COUNT(*)            AS qt_funcionarios,
      COUNT(DISTINCT cpf) AS qt_funcionarios_unicos
FROM
      banco_de_dados.rh.tabela_funcionarios
GROUP BY
      departamento,
      cargo
ORDER BY
      departamento,
      cargo;

-- Resultado: quantidade de funcionários agrupada por departamento e cargo.


-- ------------------------------------------------------------------------------
-- 04. COUNT + SUM COM GROUP BY:

SELECT
      id_produto,
      COUNT(id_produto) AS rel_itens,
      SUM(valor_final)  AS rs_receber
FROM
      banco_de_dados.comercial.tabela_vendas_online
GROUP BY
      id_produto
ORDER BY
      rs_receber DESC;

-- Resultado: quantidade de registros e somatória de valores por produto.


-- ------------------------------------------------------------------------------
-- 05. VISÃO PANORÂMICA (CONSULTAS INDIVIDUAIS):

-- 1ª Parte: Visão Geral
SELECT *
FROM   banco_de_dados.comercial.tabela_ven_leiloes_24;

-- 2ª Parte: Total
SELECT SUM(rs_aquisicao) AS total_geral
FROM   banco_de_dados.comercial.tabela_ven_leiloes_24;

-- 3ª Parte: Média
SELECT AVG(rs_aquisicao) AS media_aquisicao
FROM   banco_de_dados.comercial.tabela_ven_leiloes_24;

-- 4ª Parte: Máximo
SELECT MAX(rs_aquisicao) AS max_aquisicao
FROM   banco_de_dados.comercial.tabela_ven_leiloes_24;

-- 5ª Parte: Mínimo
SELECT MIN(rs_aquisicao) AS min_aquisicao
FROM   banco_de_dados.comercial.tabela_ven_leiloes_24;

-- Resultado: indicadores gerais da tabela (total, média, maior e menor valor de aquisição).


-- ------------------------------------------------------------------------------
-- 06. VISÃO PANORÂMICA CONSOLIDADA (SELEÇÃO ÚNICA):

SELECT
      SUM(rs_aquisicao) AS soma_total,
      AVG(rs_aquisicao) AS media_geral,
      MAX(rs_aquisicao) AS max_aquis,
      MIN(rs_aquisicao) AS min_aquis
FROM
      banco_de_dados.comercial.tabela_ven_leiloes_24;

-- Resultado: consolida todas as métricas gerais em uma única linha de retorno.


-- ------------------------------------------------------------------------------
-- 07. VISÃO PANORÂMICA POR CLIENTE (GROUP BY):

SELECT
      nome_cliente,
      SUM(rs_aquisicao) AS soma_total,
      AVG(rs_aquisicao) AS media_geral,
      MAX(rs_aquisicao) AS max_aquis,
      MIN(rs_aquisicao) AS min_aquis
FROM
      banco_de_dados.comercial.tabela_ven_leiloes_24
GROUP BY
      nome_cliente
ORDER BY
      soma_total DESC;

-- Resultado: métricas consolidadas (soma, média, máximo e mínimo) para cada cliente.


-- ------------------------------------------------------------------------------
-- 08. WHERE VERSUS HAVING:

-- Filtro de linha antes do agrupamento (WHERE) e filtro pós-agregação (HAVING).
SELECT
      nome_vendedor,
      SUM(vendas_totais) AS soma_total,
      AVG(vendas_totais) AS media_geral,
      MAX(vendas_totais) AS max_venda,
      MIN(vendas_totais) AS min_venda
FROM
      banco_de_dados.comercial.tab_vendas_zap24
WHERE
      turno = 'A'
GROUP BY
      nome_vendedor
HAVING
      SUM(vendas_totais) >= 1000.00
ORDER BY
      soma_total DESC;

-- Resultado: vendedores do turno 'A' cuja soma de vendas atingiu pelo menos R$ 1.000,00.


-- ------------------------------------------------------------------------------
-- 09. CÁLCULOS COM ADIÇÃO (+) E SUBTRAÇÃO (-):

SELECT
      id_frete,
      endereco_entrega,
      municipio_entrega,
      uf_entrega,
      status_entrega,
      taxa_embalagem,
      valor_frete,
      pagto_frete,
      COALESCE(valor_frete, 0.00) + COALESCE(taxa_embalagem, 0.00) - COALESCE(valor_desconto, 0.00) AS a_cobrar -- (A) / (B)
FROM
      banco_de_dados.logistica.tabela_entregas
ORDER BY
      a_cobrar DESC;

-- (A) COALESCE não é uma função de cálculo: ela substitui valores NULL pelo valor padrão informado (0.00).
-- (B) AS define um alias (apelido) para renomear a coluna no resultado da consulta.


-- ------------------------------------------------------------------------------
-- 10. CÁLCULOS COM MULTIPLICAÇÃO (*) E DIVISÃO (/):

SELECT
      sub.id_pedido,
      sub.id_produto,
      sub.produto,
      sub.qt_item,
      sub.valor_uni,
      sub.valor_final,
      ROUND((sub.valor_final / NULLIF(1000.00, 0)) * 100, 2) AS meta_compra_cliente -- (A) / (B)
FROM (
      SELECT
            id_pedido,
            id_produto,
            produto,
            qt_item,
            valor_uni,
            COALESCE(qt_item * valor_uni, 0.00) AS valor_final
      FROM
            banco_de_dados.comercial.tabela_vendas
) AS sub;

-- (A) A subquery calcula primeiro o valor_final (quantidade * valor unitário).
-- (B) A consulta externa calcula o percentual atingido da meta de R$ 1.000,00 com 2 casas decimais.


-- ------------------------------------------------------------------------------
-- 11. FUNÇÕES DE AGREGAÇÃO (COUNT, SUM, AVG, MAX, MIN):

SELECT
      sub.id_cliente,
      sub.nome_cliente,
      sub.casa_uf,
      COUNT(DISTINCT sub.id_pedido) AS qt_compra,
      SUM(sub.valor_final)          AS total_cliente,
      AVG(sub.valor_final)          AS media_cliente,
      MAX(sub.valor_final)          AS max_compra,
      MIN(sub.valor_final)          AS min_cliente
FROM (
      SELECT
            id_cliente,
            nome_cliente,
            casa_uf,
            id_pedido,
            COALESCE(qt_item * valor_uni, 0.00) AS valor_final
      FROM
            banco_de_dados.comercial.tabela_vendas
) AS sub
GROUP BY
      sub.id_cliente,
      sub.nome_cliente,
      sub.casa_uf
HAVING
      SUM(sub.valor_final) >= 1000.00
ORDER BY
      total_cliente DESC;