-- ==============================================================================
-- NOTAS DE ESTUDO — SQL SERVER (SSMS)
-- Funções de Janela, Datas, Hora, Intervalos e Classificação Temporal (RH/Vendas)
-- ==============================================================================


-- ==============================================================================
-- 01. FUNÇÕES DE RANQUEAMENTO (ROW_NUMBER, RANK, DENSE_RANK, NTILE)
-- ==============================================================================

SELECT
      id_pedido,
      id_produto,
      nome_produto,
      nome_cliente,
      uf_venda,
      SUM(vendas)                                                         AS rs_vendas,
      COUNT(DISTINCT id_pedido)                                           AS qt_vendas,
      RANK() OVER (ORDER BY SUM(vendas) DESC)                             AS rank_geral_vendas,
      DENSE_RANK() OVER (PARTITION BY uf_venda ORDER BY SUM(vendas) DESC) AS rank_uf,
      ROW_NUMBER() OVER (ORDER BY nome_produto ASC)                       AS num_linha_produto,
      NTILE(4) OVER (ORDER BY SUM(vendas) DESC)                           AS quartil_faturamento
FROM
      banco_de_dados.comercial.tabela_vendas
GROUP BY
      id_pedido,
      id_produto,
      nome_produto,
      nome_cliente,
      uf_venda
ORDER BY
      rs_vendas DESC,
      qt_vendas DESC,
      rank_geral_vendas ASC,
      rank_uf ASC,
      num_linha_produto ASC;


-- ==============================================================================
-- 02. FUNÇÕES DE DATA E HORA (EXTRAÇÃO, CONSTRUÇÃO, INTERVALOS E FORMATAÇÃO)
-- ==============================================================================

SELECT
      id_pedido,
      id_produto,
      nome_produto,
      nome_cliente,
      data_compra,
      data_entrega,
      YEAR(data_compra)                                                      AS ano,
      MONTH(data_compra)                                                     AS mes,
      DAY(data_compra)                                                       AS dia,
      DATEFROMPARTS(YEAR(data_compra), MONTH(data_compra), DAY(data_compra)) AS data_reconstruida,
      DATENAME(MONTH, data_compra)                                           AS nome_mes,
      DATEDIFF(DAY, CAST(GETDATE() AS DATE), data_entrega)                   AS dias_para_entrega,
      DATEADD(DAY, 7, data_compra)                                           AS previsao_entrega_7d,
      EOMONTH(data_compra)                                                   AS ultimo_dia_mes,
      CONCAT(
            'Compra em ',
            FORMAT(data_compra, 'dd/MM/yyyy'),
            ' com ',
            DATEDIFF(DAY, CAST(GETDATE() AS DATE), data_entrega),
            ' dias para entrega'
      )                                                                      AS resumo_entrega
FROM
      banco_de_dados.comercial.tabela_vendas
WHERE
      status = 'Pendente'
ORDER BY
      data_entrega ASC,
      id_pedido ASC;


-- ==============================================================================
-- 03. FUNÇÕES DE DESLOCAMENTO TEMPORAL (LAG E LEAD)
-- ==============================================================================

SELECT
      id_cliente,
      id_pedido,
      data_compra,
      LAG(data_compra, 1) OVER (
            PARTITION BY id_cliente
            ORDER BY data_compra ASC
      )                                                                  AS data_compra_anterior,
      LEAD(data_compra, 1) OVER (
            PARTITION BY id_cliente
            ORDER BY data_compra ASC
      )                                                                  AS data_proxima_compra,
      DATEDIFF(
            DAY,
            LAG(data_compra, 1) OVER (PARTITION BY id_cliente ORDER BY data_compra ASC),
            data_compra
      )                                                                  AS dias_entre_compras
FROM
      banco_de_dados.comercial.tabela_vendas
ORDER BY
      id_cliente ASC,
      data_compra ASC;


-- ==============================================================================
-- 04. FUNÇÕES GERAIS DE DATA E HORA DO SISTEMA (T-SQL)
-- ==============================================================================

SELECT
      SYSDATETIME()                AS data_hora_alta_precisao,
      SYSDATETIMEOFFSET()          AS data_hora_com_fuso,
      SYSUTCDATETIME()             AS data_hora_utc_alta_precisao,
      CURRENT_TIMESTAMP            AS timestamp_atual,
      GETDATE()                    AS data_hora_local,
      GETUTCDATETIME()             AS data_hora_utc_local,
      DATENAME(WEEKDAY, GETDATE()) AS dia_semana_atual;


-- ==============================================================================
-- 05. EXTRAÇÃO EM FORMATO TEXTO (DATENAME)
-- ==============================================================================

SELECT
      DATENAME(WEEKDAY, GETDATE()) AS dia_semana_texto,
      DATENAME(MONTH, GETDATE())   AS mes_texto,
      DATENAME(YEAR, GETDATE())    AS ano_texto;


-- ==============================================================================
-- 06. RELATÓRIO PRÁTICO COM DATA EM FORMATO TEXTO (DATENAME + GROUP BY)
-- Nota: O GROUP BY é avaliado antes do SELECT, portanto repete-se a expressão
--       DATENAME(...) em vez de usar o apelido criado no SELECT.
-- ==============================================================================

SELECT
      DATENAME(YEAR,  data_compra)  AS ano_texto,
      DATENAME(MONTH, data_compra)  AS mes_texto,
      DATENAME(DAY,   data_compra)  AS dia_texto,
      COUNT(DISTINCT  id_pedido)    AS qt_pedidos
FROM
      banco_de_dados.comercial.tabela_vendas
GROUP BY
      DATENAME(YEAR,  data_compra),
      DATENAME(MONTH, data_compra),
      DATENAME(DAY,   data_compra)
ORDER BY
      ano_texto ASC,
      qt_pedidos DESC;


-- ==============================================================================
-- 07. EXTRAÇÃO EM FORMATO INTEIRO (YEAR, MONTH, DAY)
-- ==============================================================================

SELECT
      YEAR(GETDATE())    AS ano_atual_int,
      MONTH(GETDATE())   AS mes_atual_int,
      DAY(GETDATE())     AS dia_atual_int,
      YEAR(data_compra)  AS ano_compra_int,
      MONTH(data_compra) AS mes_compra_int,
      DAY(data_compra)   AS dia_compra_int
FROM
      banco_de_dados.comercial.tabela_vendas;


-- ==============================================================================
-- 08. PARTES DE DATA E HORA COM DATEPART (RETORNA VALOR INTEIRO)
-- ==============================================================================

SELECT
      DATEPART(YEAR, data_compra)      AS ano_parte,
      DATEPART(MONTH, data_compra)     AS mes_parte,
      DATEPART(DAY, data_compra)       AS dia_parte,
      DATEPART(HOUR, GETDATE())        AS hora_atual,
      DATEPART(MINUTE, GETDATE())      AS minuto_atual,
      DATEPART(SECOND, GETDATE())      AS segundo_atual,
      DATEPART(MILLISECOND, GETDATE()) AS milissegundo_atual;


-- ==============================================================================
-- 09. RELATÓRIO PRÁTICO COM DATA EM FORMATO INTEIRO (DATEPART + SUM)
-- ==============================================================================

SELECT
      id_produto,
      nome_produto,
      DATEPART(YEAR, data_compra)  AS ano,
      DATEPART(MONTH, data_compra) AS mes,
      DATEPART(DAY, data_compra)   AS dia,
      SUM(vendas)                  AS rs_vendas
FROM
      banco_de_dados.comercial.tabela_vendas
GROUP BY
      id_produto,
      nome_produto,
      DATEPART(YEAR, data_compra),
      DATEPART(MONTH, data_compra),
      DATEPART(DAY, data_compra)
ORDER BY
      rs_vendas DESC;


-- ==============================================================================
-- 10. ADIÇÃO, SUBTRAÇÃO, DIFERENÇA E FORMATAÇÃO DE DATAS (DATEADD, DATEDIFF, CONVERT)
-- Nota: O código 103 no CONVERT formata a data no padrão brasileiro (dd/MM/yyyy).
-- ==============================================================================

SELECT
      DATEADD(MONTH, 1, GETDATE())                           AS mais_1_mes,
      CAST(DATEADD(YEAR, 2, GETDATE()) AS DATE)              AS mais_2_anos_sem_hora,
      CONVERT(VARCHAR(10), DATEADD(YEAR, 2, GETDATE()), 103) AS mais_2_anos_formato_br,
      DATEADD(MONTH, -3, GETDATE())                          AS menos_3_meses,
      DATEADD(MONTH, -1, CAST(GETDATE() AS DATE))            AS menos_1_mes_sem_hora,
      DATEADD(DAY, 7, GETDATE())                             AS vencimento_7_dias,
      DATEDIFF(YEAR, '2000-01-01', GETDATE())                AS anos_desde_2000;

-- Exemplo aplicado em tabela de RH:
SELECT
      id_funcionario,
      nome_funcionario,
      data_contratacao,
      DATEDIFF(MONTH, data_contratacao, GETDATE())           AS meses_de_empresa
FROM
      banco_de_dados.rh.tabela_funcionarios;


-- ==============================================================================
-- 11. FAIXA DE TEMPO DE CASA — CONSULTA ANALÍTICA (CASE WHEN + DATEDIFF)
-- ==============================================================================

SELECT
      id_funcionario,
      nome_funcionario,
      funcao,
      area,
      salario,
      DATEDIFF(YEAR, data_contratacao, GETDATE()) AS anos_empresa,
      CASE
            WHEN DATEDIFF(YEAR, data_contratacao, GETDATE()) BETWEEN 0 AND 2 THEN 'Considerável'
            WHEN DATEDIFF(YEAR, data_contratacao, GETDATE()) BETWEEN 3 AND 5 THEN 'Bom'
            WHEN DATEDIFF(YEAR, data_contratacao, GETDATE()) BETWEEN 6 AND 7 THEN 'Grande'
            ELSE 'Muito Grande'
      END                                         AS tempo_casa
FROM
      banco_de_dados.rh.tabela_funcionarios
ORDER BY
      salario DESC;


-- ==============================================================================
-- 12. FAIXA DE TEMPO DE CASA — AGRUPAMENTO COM SUBQUERY (CASE WHEN + COUNT)
-- ==============================================================================

SELECT
      classe_funcionario.tempo_casa,
      COUNT(classe_funcionario.id_funcionario) AS qt_funcionarios
FROM (
      SELECT
            id_funcionario,
            CASE
                  WHEN DATEDIFF(YEAR, data_contratacao, GETDATE()) BETWEEN 0 AND 2 THEN 'Considerável'
                  WHEN DATEDIFF(YEAR, data_contratacao, GETDATE()) BETWEEN 3 AND 5 THEN 'Bom'
                  WHEN DATEDIFF(YEAR, data_contratacao, GETDATE()) BETWEEN 6 AND 7 THEN 'Grande'
                  ELSE 'Muito Grande'
            END AS tempo_casa
      FROM
            banco_de_dados.rh.tabela_funcionarios
) AS classe_funcionario
GROUP BY
      classe_funcionario.tempo_casa
ORDER BY
      qt_funcionarios DESC;


-- ==============================================================================
-- 13. FAIXA DE TEMPO DE CASA — AGRUPAMENTO COM TABELA TEMPORÁRIA LOCAL (#)
-- Nota: '#' cria uma tabela temporária local (sessão atual); '##' cria global.
-- ==============================================================================

-- Passo 1: Salvar o resultado consolidado na tabela temporária local
SELECT
      CASE
            WHEN DATEDIFF(YEAR, data_contratacao, GETDATE()) BETWEEN 0 AND 2 THEN 'Considerável'
            WHEN DATEDIFF(YEAR, data_contratacao, GETDATE()) BETWEEN 3 AND 5 THEN 'Bom'
            WHEN DATEDIFF(YEAR, data_contratacao, GETDATE()) BETWEEN 6 AND 7 THEN 'Grande'
            ELSE 'Muito Grande'
      END                   AS tempo_casa,
      COUNT(id_funcionario) AS qt_funcionarios
INTO
      #classe_funcionario
FROM
      banco_de_dados.rh.tabela_funcionarios
GROUP BY
      CASE
            WHEN DATEDIFF(YEAR, data_contratacao, GETDATE()) BETWEEN 0 AND 2 THEN 'Considerável'
            WHEN DATEDIFF(YEAR, data_contratacao, GETDATE()) BETWEEN 3 AND 5 THEN 'Bom'
            WHEN DATEDIFF(YEAR, data_contratacao, GETDATE()) BETWEEN 6 AND 7 THEN 'Grande'
            ELSE 'Muito Grande'
      END;

-- Passo 2: Consultar a tabela temporária ordenada
SELECT
      tempo_casa,
      qt_funcionarios
FROM
      #classe_funcionario
ORDER BY
      qt_funcionarios DESC;

-- Passo 3: Limpar a tabela temporária ao final do uso
DROP TABLE IF EXISTS #classe_funcionario;