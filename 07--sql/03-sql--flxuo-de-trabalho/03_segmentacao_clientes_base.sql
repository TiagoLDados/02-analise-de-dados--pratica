-- =================================================
-- Projeto SQL - Análise de Vendas e Variáveis
-- =================================================


-- *CLASSIFICAÇÃO DE TODOS OS CLIENTES (GARANTINDO BASE BRONZE PARA QUEM NÃO COMPROU)*.

-- OBJETIVO:
-- listar todos os clientes cadastrados da tabela principal;
-- garantir que mesmo quem não comprou no 2o semestre de 2024 receba a classificação 'Cliente Bronze'.

-- QUERY:

SELECT
  tcl.id_cliente,
  tcl.tipo_cliente AS cadastro_original,
  COALESCE(SUM(tv.preco + tf.frete) - SUM(td.desconto_designado), 0) AS valor_final,
  CASE 
    WHEN COALESCE(SUM(tv.preco + tf.frete) - SUM(td.desconto_designado), 0) <= 2500 THEN 'Cliente Bronze'
    WHEN COALESCE(SUM(tv.preco + tf.frete) - SUM(td.desconto_designado), 0) <= 7500 THEN 'Cliente Prata'
    ELSE 'Cliente Ouro'
  END AS classificacao_semestre

FROM tabela_cliente AS tcl
LEFT JOIN tabela_vendas AS tv
  ON tv.id_cliente = tcl.id_cliente
 AND tv.data_da_compra BETWEEN '2024-07-01' AND '2024-12-31'
LEFT JOIN tabela_frete AS tf
  ON tf.id_cliente = tv.id_cliente
LEFT JOIN tabela_desconto AS td
  ON td.id_produto = tv.id_produto

GROUP BY
  tcl.id_cliente,
  tcl.tipo_cliente

ORDER BY
  valor_final DESC;

-- =================================================