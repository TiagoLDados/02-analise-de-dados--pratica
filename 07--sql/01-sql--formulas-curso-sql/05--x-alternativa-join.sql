-- ==============================================================================
-- NOTAS DE ESTUDO — SQL SERVER (SSMS)
-- CTE + FULL OUTER JOIN (Análise Omnichannel por Cliente sem Multiplicação de Linhas)
-- ==============================================================================

WITH
-- 1. Resumo das vendas gerais por cliente:
vendas_gerais AS (
      SELECT
            id_cliente,
            COUNT(DISTINCT id_pedido)        AS qt_vendas_gerais,
            SUM(COALESCE(valor_pago, 0.00))  AS receita_geral
      FROM
            banco_de_dados.comercial.tabela_vendas
      GROUP BY
            id_cliente
),

-- 2. Resumo das compras online por cliente:
compras_online AS (
      SELECT
            id_cliente,
            COUNT(DISTINCT id_pedido)        AS qt_compras_online,
            SUM(COALESCE(valor_pago, 0.00))  AS receita_online
      FROM
            banco_de_dados.comercial.tabela_compra_online
      GROUP BY
            id_cliente
),

-- 3. Resumo das compras físicas por cliente:
compras_fisicas AS (
      SELECT
            id_cliente,
            COUNT(DISTINCT id_pedido)        AS qt_compras_fisicas,
            SUM(COALESCE(valor_pago, 0.00))  AS receita_fisica
      FROM
            banco_de_dados.comercial.tabela_compra_fisica
      GROUP BY
            id_cliente
),

-- 4. Resumo das compras via WhatsApp por cliente:
compras_zap AS (
      SELECT
            id_cliente,
            COUNT(DISTINCT id_pedido)        AS qt_compras_zap,
            SUM(COALESCE(valor_pago, 0.00))  AS receita_zap
      FROM
            banco_de_dados.comercial.tabela_compra_zap
      GROUP BY
            id_cliente
)

-- 5. Consolidação final cruzando todos os canais (1 linha por cliente):
SELECT
      COALESCE(v.id_cliente, co.id_cliente, cf.id_cliente, cz.id_cliente) AS id_cliente,
      COALESCE(v.qt_vendas_gerais, 0)                                     AS qt_vendas_gerais,
      COALESCE(co.qt_compras_online, 0)                                   AS qt_compras_online,
      COALESCE(cf.qt_compras_fisicas, 0)                                  AS qt_compras_fisicas,
      COALESCE(cz.qt_compras_zap, 0)                                      AS qt_compras_zap,
      ROUND(
            (CAST(COALESCE(co.qt_compras_online, 0) AS FLOAT) / NULLIF(v.qt_vendas_gerais, 0)) * 100,
            2
      )                                                                   AS pct_online,
      ROUND(
            (CAST(COALESCE(cf.qt_compras_fisicas, 0) AS FLOAT) / NULLIF(v.qt_vendas_gerais, 0)) * 100,
            2
      )                                                                   AS pct_fisico,
      ROUND(
            (CAST(COALESCE(cz.qt_compras_zap, 0) AS FLOAT) / NULLIF(v.qt_vendas_gerais, 0)) * 100,
            2
      )                                                                   AS pct_zap,
      CASE
          WHEN COALESCE(co.qt_compras_online, 0) > 0
           AND COALESCE(cf.qt_compras_fisicas, 0) > 0
           AND COALESCE(cz.qt_compras_zap, 0) > 0    THEN 'Omnichannel Total (3 Canais)'
          WHEN (
                CASE WHEN COALESCE(co.qt_compras_online, 0) > 0  THEN 1 ELSE 0 END +
                CASE WHEN COALESCE(cf.qt_compras_fisicas, 0) > 0 THEN 1 ELSE 0 END +
                CASE WHEN COALESCE(cz.qt_compras_zap, 0) > 0     THEN 1 ELSE 0 END
               ) = 2                                 THEN 'Híbrido (2 Canais)'
          ELSE 'Canal Único'
      END                                                                 AS perfil_canal_cliente
FROM
      vendas_gerais AS v
FULL OUTER JOIN
      compras_online AS co
      ON v.id_cliente = co.id_cliente
FULL OUTER JOIN
      compras_fisicas AS cf
      ON COALESCE(v.id_cliente, co.id_cliente) = cf.id_cliente
FULL OUTER JOIN
      compras_zap AS cz
      ON COALESCE(v.id_cliente, co.id_cliente, cf.id_cliente) = cz.id_cliente
ORDER BY
      qt_vendas_gerais DESC;

-- Comportamento do cliente: garante exatamente 1 linha por cliente antes do JOIN e classifica o perfil multicanal.