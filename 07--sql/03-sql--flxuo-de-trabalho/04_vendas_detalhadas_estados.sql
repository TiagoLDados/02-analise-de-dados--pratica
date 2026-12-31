-- =================================================
-- Projeto SQL - Análise de Vendas e Variáveis
-- =================================================


-- *VENDAS DETALHADAS POR REGIÃO NO SEGUNDO SEMESTRE DE 2024.*

-- OBJETIVO:
-- obter o valor final da venda com frete e desconto;
-- visualizar as informações por pedido de compra do maior ao menor no 2o sem de 2024;
-- ranquear as compras por pedido do maior ao menor por estado do 2o sem de 2024.
-- visualizar os tipos de cliente por compra pelas compras e entregas.

-- QUERY:

SELECT
  tv.id_pedido,
  tv.id_produto,
  tv.id_cliente,
  tcl.tipo_cliente,
  tf.endereco,
  tf.municipio,
  tf.uf,
  tv.data_da_compra,
  tv.data_de_entrega,
  tv.preco,
  tf.frete,
  td.desconto_designado,
  SUM (tv.preco + tf.frete) - td.desconto_designado AS valor_final,
  DENSE_RANK() OVER(ORDER BY SUM(tv.preco + tf.frete) - td.desconto_designado DESC) AS maior_menor_compra,
  RANK() OVER (PARTITION BY tf.uf ORDER BY SUM(tv.preco + tf.frete) - td.desconto_designado DESC) AS por_uf

FROM tabela_vendas AS tv
INNER JOIN tabela_frete AS tf
  ON tf.id_cliente = tv.id_cliente
INNER JOIN tabela_cliente AS tcl
  ON tcl.id_cliente = tv.id_cliente
INNER JOIN tabela_desconto AS td
  ON td.id_produto = tv.id_produto

WHERE tv.data_da_compra BETWEEN '2024-07-01' AND '2024-12-31'

GROUP BY
  tv.id_pedido,
  tv.id_produto,
  tv.id_cliente,
  tcl.tipo_cliente,
  tf.endereco,
  tf.municipio,
  tf.uf,
  tv.data_da_compra,
  tv.data_de_entrega,
  tv.preco,
  tf.frete,
  td.desconto_designado

ORDER BY maior_menor_compra;
 
-- =================================================