-- =================================================
-- Projeto SQL - Análise de Vendas e Variáveis
-- =================================================


-- *VARIÁVEIS POR MESES NO SEGUNDO SEMESTRE DE 2024.*

-- OBJETIVO:
-- identificar vaiáveis de vendas no 2o semestre de 2024;

-- QUERY:

SELECT
  tv.id_pedido,
  tv.id_produto,
  tv.id_cliente,
  tcl.tipo_cliente,
  tf.endereco,
  tf.municipio,
  tf.uf,
  YEAR (tv.data_de_compra) AS ano,
  MONTH (tv.data_de_compra) AS mes,
  COUNT (tv.id_cliente) AS clientes_mes,
  COUNT (tcl.tipo_cliente) AS tipo_mes,
  AVG (tv.preco) AS vendas_avg,
  AVG (tf.frete) AS fretes_avg,
  AVG (td.desconto_designado) AS descontos_avg,
  MIN (tv.preco) AS vendas_min,
  MIN (tf.frete) AS fretes_min,
  MIN (td.desconto_designado) AS descontos_min,
  MAX (tv.preco) AS vendas_max,
  MAX (tf.frete) AS fretes_max,
  MAX (td.desconto_designado) AS descontos_max

FROM tabela_vendas AS tv
INNER JOIN tabela_frete AS tf
  ON tf.id_cliente = tv.id_cliente
INNER JOIN tabela_cliente AS tcl
  ON tcl.id_cliente = tv.id_cliente
INNER JOIN tabela_desconto AS td
  ON td.id_produto = tv.id_produto

WHERE tv.data_de_compra BETWEEN '2024-07-01' AND '2024-12-31'

GROUP BY
  tv.id_pedido,
  tv.id_produto,
  tv.id_cliente,
  tcl.tipo_cliente,
  tf.endereco,
  tf.municipio,
  tf.uf

ORDER BY mes

-- ==========================================