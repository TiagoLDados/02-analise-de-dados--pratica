-- ==============================================================================
-- NOTAS DE ESTUDO — SQL SERVER (SSMS)
-- Junção de Tabelas: INNER JOIN, LEFT JOIN, RIGHT JOIN e FULL OUTER JOIN
-- ==============================================================================

-- Tabelas de referência do esquema comercial:
-- banco_de_dados.comercial.tabela_vendas
-- banco_de_dados.comercial.tabela_clientes
-- banco_de_dados.comercial.tabela_acessos
-- banco_de_dados.comercial.tabela_compra_online
-- banco_de_dados.comercial.tabela_compra_fisica
-- banco_de_dados.comercial.tabela_compra_zap


-- ------------------------------------------------------------------------------
-- 01. INNER JOIN — CONVERSÃO EM COMPRA ONLINE:

SELECT
      a.id_produto                                                                                          AS id_produto,
      a.produto                                                                                             AS produto,
      COUNT(DISTINCT a.id_acesso)                                                                           AS qt_acessos,
      COUNT(DISTINCT co.id_pedido)                                                                          AS qt_compras_online,
      ROUND((CAST(COUNT(DISTINCT co.id_pedido) AS FLOAT) / NULLIF(COUNT(DISTINCT a.id_acesso), 0)) * 100, 2) AS taxa_conversao_pct,
      SUM(COALESCE(co.valor_pago, 0.00))                                                                    AS receita_online
FROM
      banco_de_dados.comercial.tabela_acessos AS a
INNER JOIN
      banco_de_dados.comercial.tabela_compra_online AS co
      ON co.id_cliente = a.id_cliente
      AND co.id_produto = a.id_produto
WHERE
      co.status_compra = 'Concluída'
GROUP BY
      a.id_produto,
      a.produto
ORDER BY
      qt_acessos DESC;

-- Comportamento do cliente: analisa apenas clientes e produtos que tiveram tanto acesso quanto compra online concluída.


-- ------------------------------------------------------------------------------
-- 02. LEFT JOIN — PARTICIPAÇÃO DAS VENDAS ONLINE SOBRE O TOTAL GERAL:

SELECT
      v.id_produto                                                                                           AS id_produto,
      v.produto                                                                                              AS produto,
      COUNT(DISTINCT v.id_pedido)                                                                            AS qt_vendas_gerais,
      COUNT(DISTINCT co.id_pedido)                                                                           AS qt_vendas_online,
      ROUND((CAST(COUNT(DISTINCT co.id_pedido) AS FLOAT) / NULLIF(COUNT(DISTINCT v.id_pedido), 0)) * 100, 2) AS participacao_online_pct,
      SUM(COALESCE(co.valor_pago, 0.00))                                                                     AS receita_online
FROM
      banco_de_dados.comercial.tabela_vendas AS v
LEFT JOIN
      banco_de_dados.comercial.tabela_compra_online AS co
      ON co.id_cliente = v.id_cliente
      AND co.id_produto = v.id_produto
GROUP BY
      v.id_produto,
      v.produto
ORDER BY
      qt_vendas_gerais DESC;

-- Comportamento do cliente: mantém todas as vendas gerais à esquerda e mede o peso das compras online no total.


-- ------------------------------------------------------------------------------
-- 03. RIGHT JOIN — JORNADA DE ACESSO PARA COMPRA NA LOJA FÍSICA:

SELECT
      cf.id_produto                                                                                          AS id_produto,
      cf.produto                                                                                             AS produto_comprado_fisico,
      COUNT(DISTINCT cf.id_pedido)                                                                           AS qt_compras_fisicas,
      COUNT(DISTINCT a.id_acesso)                                                                            AS qt_acessos_previos,
      ROUND((CAST(COUNT(DISTINCT a.id_acesso) AS FLOAT) / NULLIF(COUNT(DISTINCT cf.id_pedido), 0)) * 100, 2) AS indice_acesso_previo_pct,
      SUM(COALESCE(cf.valor_pago, 0.00))                                                                     AS receita_fisica
FROM
      banco_de_dados.comercial.tabela_acessos AS a
RIGHT JOIN
      banco_de_dados.comercial.tabela_compra_fisica AS cf
      ON cf.id_cliente = a.id_cliente
      AND cf.id_produto = a.id_produto
GROUP BY
      cf.id_produto,
      cf.produto
ORDER BY
      qt_compras_fisicas DESC;

-- Comportamento do cliente: preserva todas as compras físicas à direita e verifica quantas tiveram consulta/acesso prévio.


-- ------------------------------------------------------------------------------

-- 04. FULL OUTER JOIN por Número de Série com COUNT, Produto Visível e Sem CTEs

-- /!\ Atenção /!\: a chave de união foi o Numero de Série do produto.
-- Quando há a união de muitas tabelas, pode haver a inflação de granularidade pela repetição do dado.
-- Nesse caso, é necessário usar um dado unico, mesmo unindo várias tabelas.
-- Por isso, há um arquivo alternativo para outro modelo de calculo.

SELECT
      COALESCE(v.numero_serie, co.numero_serie, cf.numero_serie, cz.numero_serie) AS numero_serie,
      COALESCE(v.produto, co.produto, cf.produto, cz.produto)                   AS produto,
      COUNT(DISTINCT v.id_pedido)                                               AS qt_vendas_gerais,
      COUNT(DISTINCT co.id_pedido)                                              AS qt_compras_online,
      COUNT(DISTINCT cf.id_pedido)                                              AS qt_compras_fisicas,
      COUNT(DISTINCT cz.id_pedido)                                              AS qt_compras_zap,
      ROUND(
            (CAST(COUNT(DISTINCT co.id_pedido) AS FLOAT) / NULLIF(COUNT(DISTINCT v.id_pedido), 0)) * 100,
            2
      )                                                                         AS pct_online,
      ROUND(
            (CAST(COUNT(DISTINCT cf.id_pedido) AS FLOAT) / NULLIF(COUNT(DISTINCT v.id_pedido), 0)) * 100,
            2
      )                                                                         AS pct_fisico,
      ROUND(
            (CAST(COUNT(DISTINCT cz.id_pedido) AS FLOAT) / NULLIF(COUNT(DISTINCT v.id_pedido), 0)) * 100,
            2
      )                                                                         AS pct_zap
FROM
      banco_de_dados.comercial.tabela_vendas AS v
FULL OUTER JOIN
      banco_de_dados.comercial.tabela_compra_online AS co
      ON v.numero_serie = co.numero_serie
FULL OUTER JOIN
      banco_de_dados.comercial.tabela_compra_fisica AS cf
      ON COALESCE(v.numero_serie, co.numero_serie) = cf.numero_serie
FULL OUTER JOIN
      banco_de_dados.comercial.tabela_compra_zap AS cz
      ON COALESCE(v.numero_serie, co.numero_serie, cf.numero_serie) = cz.numero_serie
GROUP BY
      COALESCE(v.numero_serie, co.numero_serie, cf.numero_serie, cz.numero_serie),
      COALESCE(v.produto, co.produto, cf.produto, cz.produto)
ORDER BY
      qt_vendas_gerais DESC,
      numero_serie ASC;