-- =================================================
-- Projeto SQL - Análise de Vendas e Variáveis
-- =================================================


-- *VENDAS TOTAIS POR REGIÃO NO SEGUNDO SEMESTRE DE 2024.*

-- OBJETIVO:
-- obter informações de venda de região e 2o semestre de 2024;
-- ranquear as compras por ordem do maior ao menor por estado do 2o sem de 2024.
-- visualizar os tipos de cliente, de forma concentrada, pelas vendas e entregas.

-- QUERY:


SELECT
  tf.municipio,
  tf.uf,
  tcl.tipo_cliente,
  COUNT (tv.id_pedido) AS vendas,
  COUNT (tv.id_cliente) AS gerais_client,
  COUNT (tcl.tipo_cliente) AS clusters_client,
  SUM (tv.preco) AS vendas_gerais,
  SUM (tf.frete) AS fretes_gerais,
  SUM (td.desconto_designado) AS descontos_gerais,
  SUM (tv.preco + tf.frete) - SUM(td.desconto_designado) AS valor_final,
  DENSE_RANK() OVER(ORDER BY SUM(tv.preco + tf.frete) - SUM(td.desconto_designado) DESC) AS maior_menor_compra,
  RANK() OVER (PARTITION BY tf.municipio ORDER BY SUM(tv.preco + tf.frete) - SUM(td.desconto_designado) DESC) AS por_uf

FROM tabela_vendas AS tv
INNER JOIN tabela_frete AS tf
  ON tf.id_cliente = tv.id_cliente
INNER JOIN tabela_cliente AS tcl
  ON tcl.id_cliente = tv.id_cliente
INNER JOIN tabela_desconto AS td
  ON td.id_produto = tv.id_produto

WHERE tv.data_de_compra BETWEEN '2024-07-01' AND '2024-12-31'

GROUP BY
  tcl.tipo_cliente,
  tf.municipio,
  tf.uf

ORDER BY maior_menor_compra

-- =================================================