-- =================================================
-- Projeto SQL - Códigos
-- =================================================


-- ============================================================================
-- ÁREA: LOGÍSTICA
-- ROTINA: Monitoramento de entregas, prazos, endereços e divergências de estoque
-- PADRÃO: SQL ANSI / PostgreSQL
-- ============================================================================


-- 1. Identificar casos sem atualização de situação de entrega na tabela de fretes

SELECT
   id_pedidos,
   id_produto,
   produto,
   situacao_entrega
FROM logistica.fretes
WHERE situacao_entrega IS NULL;

-- =================================================

-- 2. Identificar entregas que possuem ponto de referência informado

SELECT
   id_pedidos,
   id_produto,
   produto,
   endereco_entrega,
   municipio_entrega,
   uf_entrega,
   ponto_referencia,
   situacao_entrega
FROM logistica.fretes
WHERE ponto_referencia IS NOT NULL
   AND TRIM(ponto_referencia) <> '';

-- =================================================

-- 3. Identificar pedidos não entregues há mais de 30 dias (data de corte)
-- Calcula os dias decorridos até a entrega ou até a data atual (quando ainda não entregue)

SELECT
   id_pedidos,
   data_pedido,
   data_entrega,
   EXTRACT(YEAR FROM data_pedido)                       AS ano_pedido,
   EXTRACT(MONTH FROM data_pedido)                      AS mes_pedido,
   (COALESCE(data_entrega, CURRENT_DATE) - data_pedido) AS dias_decorridos,
   CAST(CURRENT_DATE - INTERVAL '30 days' AS DATE)      AS data_corte
FROM logistica.fretes
WHERE data_entrega IS NULL
   AND data_pedido < (CURRENT_DATE - INTERVAL '30 days')::DATE;

-- =================================================

-- Fórmula seguindo os dialetos da SQL Server.

SELECT
   id_pedidos,
   YEAR(data_pedido)  AS ano_pedido,
   MONTH(data_pedido) AS mes_pedido,
   DATEDIFF(day, data_pedido, data_entrega) AS dias_entrega
FROM logistica.fretes;

-- =================================================

-- 4. Identificar divergências de estoque e padronizar tipos de dados.

SELECT
   id_item,
   ROUND(valor_unitario * quantidade, 2) AS total_arredondado,
   ABS(estoque_fisico - estoque_sistema) AS divergencia_absoluta,
   CAST(data_hora_venda AS DATE)         AS apenas_data,
   CAST(valor_texto AS DECIMAL(10, 2))   AS numerico
FROM logistica.estoque
WHERE estoque_fisico <> estoque_sistema;

-- =================================================

-- 5. Resumo geral consolidado das entregas no 2º semestre de 2024
-- Retorna totais gerais, quantidade de municípios/UFs distintos atendidos,
-- soma dos fretes e valor médio arredondado em 2 casas decimais.

SELECT
   COUNT(*)                          AS entregas_gerais,
   COUNT(DISTINCT municipio_entrega) AS municipios_unicos,
   COUNT(DISTINCT uf_entrega)        AS ufs_unicas,
   ROUND(SUM(frete), 2)              AS fretes_totais,
   ROUND(AVG(frete), 2)              AS fretes_media
FROM logistica.fretes
WHERE data_entrega BETWEEN '2024-07-01' AND '2024-12-31';

-- =================================================

-- 6. Fretes divergentes no 2º semestre de 2024 por UF e município
-- Considera entregas com status diferente de 'OK' ou sem status preenchido (NULL).

SELECT
   uf_entrega,
   municipio_entrega,
   COUNT(*)                          AS qtd_ocorrencias,
   ROUND(SUM(frete), 2)              AS fretes_totais
FROM logistica.fretes
WHERE data_entrega BETWEEN '2024-07-01' AND '2024-12-31'
   AND (status_entregue <> 'OK' OR status_entregue IS NULL)
GROUP BY
   uf_entrega,
   municipio_entrega
ORDER BY
   fretes_totais DESC,
   uf_entrega ASC,
   municipio_entrega ASC;

-- =================================================

-- 7. Entregas de Hoje Apenas.
-- Obter relação de entregas do dia

WITH entregas_do_dia AS (
   SELECT
      id_frete,
      id_pedido,
      id_cliente,
      valor_frete,
      data_entrega,
      status_entrega
   FROM logistica.fretes
   WHERE data_entrega = CURRENT_DATE
)
SELECT
   edd.id_frete,
   cv.id_pedido,
   cv.id_produto,
   cv.produto,
   cv.id_cliente,
   cv.nome_cliente,
   cv.endereco_entr,
   cv.municipio_entr,
   cv.uf_entr,
   cv.valor_final                AS valor_venda,
   edd.valor_frete,
   edd.data_entrega,
   edd.status_entrega
FROM entregas_do_dia AS edd
INNER JOIN comercial.vendas      AS cv
   ON cv.id_pedido = edd.id_pedido
ORDER BY
   cv.uf_entr,
   cv.municipio_entr,
   edd.id_frete;