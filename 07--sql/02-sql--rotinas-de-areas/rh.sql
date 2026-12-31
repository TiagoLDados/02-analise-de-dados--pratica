-- =================================================
-- Projeto SQL - Códigos
-- =================================================


-- ============================================================================
-- ÁREA: RH
-- ROTINA: Reajuste sindical, análise salarial por área e tempo de casa
-- PADRÃO: SQL ANSI / PostgreSQL
-- ============================================================================


-- 1. Simular reajuste sindical (7,5%) e exibir o novo salário base.
-- Nota: consulta de conferência; não altera os dados gravados na tabela.

SELECT
   id_funcionario,
   nome_funcionario,
   funcao,
   area,
   diretoria,
   salario                   AS salario_atual,
   ROUND(salario * 0.075, 2) AS valor_reajuste,
   ROUND(salario * 1.075, 2) AS salario_reajustado
FROM rh.funcionarios
WHERE status_funcionario = 'Ativo'
ORDER BY
   area ASC,
   funcao ASC,
   nome_funcionario ASC;

-- =================================================

-- 2. Resumo de headcount, massa salarial e média por área e diretoria.
-- Filtra apenas grupos com ao menos 5 colaboradores ativos para evitar distorções.

SELECT
   diretoria,
   area,
   COUNT(*)               AS qtd_funcionarios,
   ROUND(AVG(salario), 2) AS media_salarial,
   ROUND(SUM(salario), 2) AS folha_base_total
FROM rh.funcionarios
WHERE status_funcionario = 'Ativo'
   AND salario IS NOT NULL
GROUP BY
   diretoria,
   area
HAVING COUNT(*) >= 5
ORDER BY
   folha_base_total DESC;

-- =================================================

-- 3. Calcular tempo de casa (em anos) para identificar colaboradores elegíveis.
-- Exemplo: colaboradores ativos admitidos há pelo menos 2 anos.

SELECT
   id_funcionario,
   nome_funcionario,
   area,
   data_admissao,
   ROUND(
      ((CURRENT_DATE - data_admissao) / 365.25)::NUMERIC,
      1
   )                                       AS anos_de_casa
FROM rh.funcionarios
WHERE status_funcionario = 'Ativo'
   AND data_admissao <= (CURRENT_DATE - INTERVAL '2 years')::DATE
ORDER BY
   anos_de_casa DESC,
   nome_funcionario ASC;

-- =================================================

-- 04. RH: Estudo de Vale-Transporte por Geografia (Ativos e Inativos)
-- Compreender fatores envolvente da geografia e integrantes ativos e inativos no reflexo do Vale Transporte.

WITH contratacoes_por_locais AS (
   SELECT
      id_localidade,
      COUNT(*)                                                                            AS total_contratacoes,
      COUNT(*) FILTER (WHERE status_funcionario =  'Ativo')                               AS qtd_ativos,
      COUNT(*) FILTER (WHERE status_funcionario <> 'Ativo' OR status_funcionario IS NULL) AS qtd_inativos
   FROM rh.funcionarios
   GROUP BY
      id_localidade
)
SELECT
   geo.uf,
   geo.municipio,
   geo.bairro_polo,
   COALESCE(cpl.total_contratacoes, 0)                                                    AS total_contratacoes,
   COALESCE(cpl.qtd_ativos, 0)                                                            AS qtd_ativos,
   COALESCE(cpl.qtd_inativos, 0)                                                          AS qtd_inativos,
   ROUND(
      (
         COALESCE(cpl.total_contratacoes, 0)::NUMERIC
         / NULLIF(SUM(COALESCE(cpl.total_contratacoes, 0)) OVER (), 0)
      ) * 100,
      2
   )                                     AS participacao_pct_vt
FROM contratacoes_por_locais AS cpl
RIGHT JOIN rh.geografia_vt   AS geo
   ON geo.id_localidade = cpl.id_localidade
ORDER BY
   total_contratacoes DESC,
   geo.uf             ASC,
   geo.municipio      ASC;

/*
1. A CTE (contratacoes_por_locais) consolida o histórico total de contratações, ativos e inativos por id_localidade.
2. O RIGHT JOIN mantém todas as regiões cadastradas em rh.geografia_vt (mesmo as que ainda têm 0 contratações).
3. SUM(...) OVER () soma todas as contratações de todas as localidades para calcular a participação percentual (%) de cada polo no total geral.
*/

-- =================================================

-- ============================================================================
-- 05. RH: Resumo geral do Quadro Hierarquico.
-- Obter relacao de integrantes, superiores e subordinados, com seus respectivos salarios e areas.


WITH hierarquia_rh AS (
   SELECT
      sub.area,
      sub.id_funcionario                             AS id_colaborador,
      sub.nome_funcionario                           AS nome_colaborador,
      sub.cargo                                      AS cargo_colaborador,
      sub.salario                                    AS salario_colaborador,
      COALESCE(sup.nome_funcionario, 'Sem Superior') AS nome_superior,
      COALESCE(sup.cargo, '-')                       AS cargo_superior,
      sup.salario                                    AS salario_superior
   FROM rh.funcionarios AS sub
   LEFT JOIN rh.funcionarios AS sup
      ON sup.id_funcionario = sub.id_gestor
   WHERE sub.status_funcionario = 'Ativo'
)
SELECT
   area,
   nome_superior,
   cargo_superior,
   ROUND(COALESCE(MAX(salario_superior) OVER (PARTITION BY area, nome_superior), 0), 2) AS salario_superior,
   nome_colaborador,
   cargo_colaborador,
   ROUND(COALESCE(salario_colaborador, 0), 2)                                          AS salario_colaborador,
   ROUND(
      SUM(COALESCE(salario_colaborador, 0)) OVER (PARTITION BY area),
      2
   )                                                                                   AS massa_salarial_area
FROM hierarquia_rh
ORDER BY
   area ASC,
   nome_superior ASC,
   salario_colaborador DESC,
   cargo_colaborador ASC,
   nome_colaborador ASC;

/*
1o. A CTE hierarquia_rh cruza rh.funcionarios com ela mesma via LEFT JOIN (sub = subordinado, sup = superior), mantendo quem nao tem superior.
2o. O filtro sub.status_funcionario = 'Ativo' restringe a visao ao quadro ativo atual.
3o. COALESCE trata campos nulos (como ausencia de gestor ou salario nulo) para nao quebrar exibicao nem contas.
4o. MAX(...) OVER (PARTITION BY area, nome_superior) obtem o salario do superior por bloco/area, e SUM(...) OVER (PARTITION BY area) calcula a massa salarial total de cada area sem exigir GROUP BY.
*/