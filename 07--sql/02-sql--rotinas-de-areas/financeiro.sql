-- =================================================
-- Projeto SQL - Códigos
-- =================================================


-- ============================================================================
-- ÁREA: FINANCEIRO / COBRANÇA
-- ROTINA: Resumo de inadimplência, detalhamento, arredondamento e cobranças
-- PADRÃO: SQL ANSI / PostgreSQL
-- ============================================================================


-- 1. Contato inicial: resumo quantitativo e financeiro de títulos em aberto ('NOK')

SELECT
   COUNT(DISTINCT id_clientes)              AS qt_clientes,
   COUNT(DISTINCT id_produto)               AS produtos_unicos,
   COUNT(qt_item)                           AS volume_itens,
   ABS(SUM(valor_final))                    AS a_receber,
   ROUND(AVG(valor_final)::NUMERIC, 2)      AS media_divida
FROM financeiro.vendas
WHERE data_vencimento >= '2024-07-01'
   AND status = 'NOK';

-- =================================================

-- 2. Contato inicial: detalhamento dos registros em aberto ('NOK') para cobrança

SELECT
   id_clientes,
   nome_clientes,
   id_produto,
   produto,
   municipio_entrega,
   uf_entrega,
   valor_final,
   data_vencimento,
   status
FROM financeiro.vendas
WHERE data_vencimento >= '2024-07-01'
   AND status = 'NOK';

-- =================================================

-- 3. Primeiras identificações de clientes devedores e tratamentos numéricos/data

SELECT
   id_cliente,
   nome_cliente,
   id_produto,
   produto,
   ABS(valor)                               AS valor_absoluto,
   CEILING(dolar_produto)                   AS arred_cima,
   FLOOR(euro_produto)                      AS arred_baixo,
   CAST(data_vencimento AS VARCHAR(10))     AS data_texto,
   COALESCE(contato, 'Verificar')           AS obs_contato
FROM financeiro.tabela_debitos;

-- =================================================

-- 4. Maiores cobranças por cliente em aberto ('NOK') a partir de 2024-07-01

SELECT
   id_clientes,
   nome_clientes,
   ROUND(SUM(valor_final), 2) AS total_a_receber
FROM financeiro.vendas
WHERE data_vencimento >= '2024-07-01'
   AND status = 'NOK'
GROUP BY
   id_clientes,
   nome_clientes
HAVING SUM(valor_final) >= 10000.00
ORDER BY
   total_a_receber DESC;

-- =================================================

-- 5. Vendas nos Meses de 2024 por UF.

WITH ufs_ativas AS ( --(A)
   SELECT DISTINCT
      uf_entrega AS uf
   FROM financeiro.vendas
   WHERE uf_entrega IS NOT NULL -- Garante apenas UFs válidas/preenchidas
),
meses_2024 AS ( --(B)
   SELECT
      gs::INT                                          AS mes_num,
      TO_CHAR(MAKE_DATE(2024, gs::INT, 1), 'YYYY-MM')  AS ano_mes --(C)
   FROM GENERATE_SERIES(1, 12) AS gs --(D) Função nativa do PostgreSQL que gera sequência de 1 a 12
),
grade_uf_mes AS ( --(E)
   SELECT
      u.uf,
      m.mes_num,
      m.ano_mes
   FROM ufs_ativas       AS u
   CROSS JOIN meses_2024 AS m
) --(F)
SELECT
   g.uf,
   g.mes_num,
   g.ano_mes,
   COUNT(fv.id_venda)                              AS qtd_vendas,       --(G)
   COALESCE(ROUND(SUM(fv.valor_final), 2), 0.00)   AS total_vendas_2024 --(H)
FROM grade_uf_mes           AS g
LEFT JOIN financeiro.vendas AS fv --(I)
   ON fv.uf_entrega = g.uf
  AND EXTRACT(YEAR  FROM fv.data_venda) = 2024
  AND EXTRACT(MONTH FROM fv.data_venda) = g.mes_num
GROUP BY
   g.uf,
   g.mes_num,
   g.ano_mes
ORDER BY
   g.uf      ASC,
   g.mes_num ASC;

/*
--(A) 1ª CTE: identifica as UFs onde ocorreram vendas (serão a base das linhas)
--(B) 2ª CTE: gera os 12 meses de 2024 em número inteiro e texto 'YYYY-MM'
--(C) '1' representa o dia 1º de cada mês
--(D) Função nativa do PostgreSQL que gera sequência de 1 a 12
--(E) 3ª CTE: cruza UFs x Meses (CROSS JOIN) formando a matriz completa sem buracos
--(F) Última CTE antes do SELECT principal não leva vírgula
--(G) Conta registros/ações de venda
--(H) Converte NULL (sem venda no mês) em 0.00
--(I) Mantém todas as combinações da grade e traz vendas quando existirem
*/

-- =================================================

-- 06. FINANCEIRO: Comparativo de recebimentos de 2024 a 2026

-- 1a parte. Série anual (2024 - 2026) com comparativo anterior (LAG) e posterior (LEAD)


WITH recebimento_anuais AS ( -- (A) Consolida os totais de cada ano em uma tabela temporária via UNION ALL
   SELECT
      2024                                 AS ano_ref,
      COALESCE(SUM(valor_recebido), 0.00)  AS total_recebido -- (B) Evita NULL quando não há recebimento
   FROM financeiro.recebimentos
   WHERE EXTRACT(YEAR FROM data_pagamento) = 2024

   UNION ALL

   SELECT
      2025                                 AS ano_ref,
      COALESCE(SUM(valor_recebido), 0.00)  AS total_recebido
   FROM financeiro.recebimentos
   WHERE EXTRACT(YEAR FROM data_pagamento) = 2025

   UNION ALL

   SELECT
      2026                                 AS ano_ref,
      COALESCE(SUM(valor_recebido), 0.00)  AS total_recebido
   FROM financeiro.recebimentos
   WHERE EXTRACT(YEAR FROM data_pagamento) = 2026
)
SELECT
   ano_ref,
   ROUND(total_recebido, 2)                                    AS total_recebido,
   ROUND(LAG(total_recebido, 1)  OVER (ORDER BY ano_ref), 2)   AS total_ano_anterior,   -- (C) 1 linha atrás (ex.: 2025 olha 2024)
   ROUND(LEAD(total_recebido, 1) OVER (ORDER BY ano_ref), 2)   AS recebido_proximo_ano, -- 1 linha à frente (ex.: 2024 olha 2025)
   ROUND(
      (
         (total_recebido - LAG(total_recebido, 1) OVER (ORDER BY ano_ref))
         / NULLIF(LAG(total_recebido, 1) OVER (ORDER BY ano_ref), 0)
      ) * 100,
      2
   )                                                           AS var_pct_vs_anterior   -- (D) Variação % vs. ano anterior
FROM recebimento_anuais
ORDER BY
   ano_ref ASC;


-- 2a parte. Clientes contínuos (INTERSECT) vs. Clientes que deixaram de aparecer (EXCEPT)

-- (E) Clientes presentes em ambos os anos (base para fidelização)

SELECT id_clientes
FROM financeiro.recebimentos
WHERE EXTRACT(YEAR FROM data_pagamento) = 2024
INTERSECT
SELECT id_clientes
FROM financeiro.recebimentos
WHERE EXTRACT(YEAR FROM data_pagamento) = 2025;

SELECT id_clientes
FROM financeiro.recebimentos
WHERE EXTRACT(YEAR FROM data_pagamento) = 2025
INTERSECT
SELECT id_clientes
FROM financeiro.recebimentos
WHERE EXTRACT(YEAR FROM data_pagamento) = 2026;

-- (F) Clientes presentes no primeiro ano e ausentes no segundo (base para resgate/reativação)

SELECT id_clientes
FROM financeiro.recebimentos
WHERE EXTRACT(YEAR FROM data_pagamento) = 2024
EXCEPT
SELECT id_clientes
FROM financeiro.recebimentos
WHERE EXTRACT(YEAR FROM data_pagamento) = 2025;

SELECT id_clientes
FROM financeiro.recebimentos
WHERE EXTRACT(YEAR FROM data_pagamento) = 2025
EXCEPT
SELECT id_clientes
FROM financeiro.recebimentos
WHERE EXTRACT(YEAR FROM data_pagamento) = 2026;

/*
-- (A) CTE com UNION ALL empilha os três anos (2024, 2025 e 2026) em uma única visão anual.
-- (B) COALESCE(..., 0.00) garante valor numérico zero em vez de NULL caso algum ano não tenha lançamentos.
-- (C) O segundo argumento de LAG/LEAD indica quantas linhas andar para trás ou para frente na ordem de ano_ref (1 = ano vizinho; 2 = dois anos).
-- (D) NULLIF(..., 0) impede divisão por zero quando o valor do ano anterior for 0.
-- (E) INTERSECT retorna apenas id_clientes que aparecem nos dois recortes (recorrência/fidelização).
-- (F) EXCEPT retorna id_clientes que aparecem no primeiro recorte mas não no segundo (oportunidade de resgate).
*/