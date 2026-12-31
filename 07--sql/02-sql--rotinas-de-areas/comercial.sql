-- =================================================
-- Projeto SQL - Códigos
-- =================================================

-- ============================================================================
-- ÁREA:   comercial
-- ROTINA: Consultas exploratórias e dimensionamento inicial de vendas
-- PADRÃO: SQL ANSI / PostgreSQL (para SQL Server, trocar LIMIT por SELECT TOP)
-- ============================================================================


-- 1. Exibir toda a tabela para ter um primeiro contato com os dados

SELECT *
FROM comercial.vendas;

-- =================================================

-- 2. Exibir algumas colunas selecionadas com as primeiras 10 linhas
-- (Em SQL Server, utiliza-se: SELECT TOP 10 id_pedidos, ...)

SELECT
   id_pedidos,
   id_produto,
   produto,
   id_cliente,
   nome_cliente,
   valor_venda
FROM comercial.vendas
LIMIT 10;

-- =================================================

-- 3. Retornar combinações únicas sem repetição (SELECT DISTINCT)
-- Objetivo: identificar quais produtos saíram e para quais destinos (município e UF)

SELECT DISTINCT
   nome_produto,
   municipio_entrega,
   uf_entrega
FROM comercial.vendas
ORDER BY
   uf_entrega,
   municipio_entrega,
   nome_produto;

-- =================================================

-- 4. Dimensionar vendas de Celular e Notebook no 2º semestre de 2024
-- Regras: categorias específicas, período de jul a dez/2024, marca iniciando
-- com 'Sh' e exclusão de registros com cupom de demonstração.

SELECT
   id_pedidos,
   id_produto,
   produto,
   categoria,
   marca,
   id_cliente,
   nome_cliente,
   data_compra,
   valor_venda
FROM comercial.vendas
WHERE categoria IN ('Celular', 'Notebook')
   AND data_compra BETWEEN '2024-07-01' AND '2024-12-31'
   AND marca LIKE 'Sh%'
   AND cupom_desconto NOT LIKE '%Demonstração%'
ORDER BY
   data_compra ASC;

-- =================================================

-- 5. Tratamentos básicos em campos cadastrais para padronização de leitura e filtros

SELECT
   CONCAT(primeiro_nome, ' ', sobrenome_cliente) AS nome_completo,
   LENGTH(cpf)                                   AS qtd_caracteres,
   REPLACE(REPLACE(cpf, '.', ''), '-', '')       AS cpf_numeros,
   TRIM(UPPER(estado))                           AS uf_ok,
   LOWER(TRIM(email))                            AS email_ok,
   SUBSTRING(codigo_conta FROM 1 FOR 3)          AS prefixo_categoria
FROM comercial.clientes;

-- =================================================

-- 6. Resumo geral das vendas no 2º semestre de 2024
-- Consolida volume de registros, entregas registradas, clientes distintos,
-- faturamento total, ticket médio e menor/maior valor de venda.

SELECT
   COUNT(*)                       AS registros_totais,
   COUNT(data_entrega)            AS entregas_totais,
   COUNT(DISTINCT id_cliente)     AS clientes_unicos,
   ROUND(SUM(valor_total), 2)     AS comercial_total,
   ROUND(AVG(valor_total), 2)     AS ticket_medio,
   ROUND(MIN(valor_total), 2)     AS menor_venda,
   ROUND(MAX(valor_total), 2)     AS maior_venda
FROM comercial.vendas
WHERE data_compra BETWEEN '2024-07-01' AND '2024-12-31';

-- =================================================

-- 7. Visão de grandes compras por cliente e localidade
-- Filtra clientes com valor acumulado >= 10.000 e ao menos 5 compras.
-- Nota: confira se a coluna de valor da tabela se chama valor_final ou valor_total.

SELECT
   id_clientes,
   nome_clientes,
   municipio_entrega,
   uf_entrega,
   COUNT(*)                       AS qtd_compras,
   ROUND(SUM(valor_final), 2)     AS valor_acumulado
FROM comercial.vendas
GROUP BY
   id_clientes,
   nome_clientes,
   municipio_entrega,
   uf_entrega
HAVING SUM(valor_final) >= 10000.00
   AND COUNT(*)         >= 5
ORDER BY
   valor_acumulado DESC,
   qtd_compras DESC;

-- =================================================

-- 8. Classificação de clientes por compras.
-- Classifica em 'Bronze' (menor), 'Prata' (médio), 'Ouro' (maior).

SELECT
   id_cliente,
   nome_cliente,
   municipio_cliente,
   uf_cliente,
   COALESCE(vendas_consolidadas, 0)          AS total_compras,
   COALESCE(qtd_itens_consolidada, 0)        AS total_itens,
   CASE
      WHEN vendas_consolidadas IS NULL       THEN 'Sem Avaliação'
      WHEN vendas_consolidadas < 5000.00     THEN 'Bronze'
      WHEN vendas_consolidadas <= 10000.00   THEN 'Prata'
      ELSE 'Ouro'
   END AS classificacao_cliente
FROM (
   SELECT
      ccc.id_cliente,
      ccc.nome_cliente,
      ccc.municipio_cliente,
      ccc.uf_cliente,
      SUM(cv.vendas)                         AS vendas_consolidadas,
      SUM(cv.qt_itens)                       AS qtd_itens_consolidada
   FROM      comercial.clientes_cadastro     AS ccc
   LEFT JOIN comercial.vendas                AS cv
      ON     cv.id_cliente = ccc.id_cliente
   GROUP BY
      ccc.id_cliente,
      ccc.nome_cliente,
      ccc.municipio_cliente,
      ccc.uf_cliente
) AS faixa_compras
ORDER BY
   total_compras DESC,
   nome_cliente ASC;

-- =================================================

-- 09. COMERCIAL: Bons e Maus Pagadores.
-- Objetivo: desenvolver planos de acao para fidelizar os bons clientes e
-- estimular os maus clientes a pagarem mais e melhor.



WITH resumo_vendas AS ( -- (A) Consolida compras por cliente para evitar multiplicacao no JOIN
   SELECT
      id_cliente,
      MAX(nome_cliente)                        AS nome_cliente,
      COUNT(*)                                 AS qtd_compras,
      COALESCE(SUM(valor_final), 0.00)         AS total_comprado
   FROM comercial.vendas
   GROUP BY
      id_cliente
),
resumo_debitos AS ( -- (B) Consolida titulos em aberto/atraso por cliente
   SELECT
      id_cliente,
      MAX(nome_cliente)                        AS nome_cliente_deb,
      COUNT(*)                                 AS qtd_titulos_aberto,
      COALESCE(SUM(ABS(valor_debito)), 0.00)   AS total_debitos
   FROM financeiro.debitos
   WHERE COALESCE(UPPER(status), '') <> 'PAGO'
   GROUP BY
      id_cliente
),
base_unificada AS ( -- (C) FULL JOIN mantem clientes de ambos os lados; COALESCE escolhe o 1o valor nao nulo
   SELECT
      COALESCE(v.id_cliente, d.id_cliente)                                     AS id_cliente,
      COALESCE(v.nome_cliente, d.nome_cliente_deb, 'Cliente Não Identificado') AS nome_cliente,
      COALESCE(v.qtd_compras, 0)                                               AS qtd_compras,
      COALESCE(v.total_comprado, 0.00)                                         AS total_comprado,
      COALESCE(d.qtd_titulos_aberto, 0)                                        AS qtd_titulos_aberto,
      COALESCE(d.total_debitos, 0.00)                                          AS total_debitos
   FROM resumo_vendas AS v
   FULL JOIN resumo_debitos AS d
      ON d.id_cliente = v.id_cliente
)
SELECT
   id_cliente,
   nome_cliente,
   qtd_compras,
   ROUND(total_comprado, 2)                                                    AS total_comprado,
   qtd_titulos_aberto,
   ROUND(total_debitos, 2)                                                     AS total_debitos,
   CASE
      WHEN total_debitos = 0 AND total_comprado >= 5000.00
         THEN 'Bom Pagador VIP'
      WHEN total_debitos = 0 AND total_comprado > 0
         THEN 'Bom Pagador Regular'
      WHEN total_debitos > 0 AND total_debitos <= (total_comprado * 0.25)
         THEN 'Atenção (Débito Leve)'
      WHEN total_debitos > (total_comprado * 0.25) OR total_comprado = 0
         THEN 'Mau Pagador / Risco Alto'
      ELSE 'Sem Histórico'
   END                                                                         AS perfil_pagamento,
   CASE
      WHEN total_debitos = 0 AND total_comprado >= 5000.00
         THEN 'Cupom exclusivo + frete grátis + acesso antecipado a lançamentos'
      WHEN total_debitos = 0 AND total_comprado > 0
         THEN 'Desconto progressivo na próxima compra à vista'
      WHEN total_debitos > 0
         THEN 'Condição especial de quitação/parcelamento (bloquear nova venda até acordo)'
      ELSE 'Campanha de reativação inicial'
   END                                                                         AS acao_comercial_sugerida
FROM base_unificada
ORDER BY
   total_debitos DESC,
   total_comprado DESC,
   nome_cliente ASC;