-- ==============================================================================
-- NOTAS DE ESTUDO — SQL SERVER (SSMS)
-- Estrutura Condicional CASE WHEN (Classificação, Regras de Negócio e Agregação)
-- ==============================================================================


-- 01. CASE WHEN SIMPLES:

SELECT
      id_produto,
      produto,
      CASE
          WHEN produto = 'AIphone' THEN 'Celular'
          WHEN produto = 'AIpad'   THEN 'Tablet'
          WHEN produto = 'MAIc'    THEN 'Notebook'
          ELSE 'Outros'
      END AS categoria
FROM
      banco_de_dados.logistica.tabela_estoque;

-- Classifica produtos específicos em categorias; o ELSE evita retorno NULL para itens fora da lista.


-- ------------------------------------------------------------------------------
-- 02. CASE WHEN + IN + ELSE:

SELECT
      id_produto,
      produto,
      CASE
          WHEN produto IN ('AIphone', 'AIpad', 'MAIc') THEN 'AI Marca'
          ELSE 'Não AI Marca'
      END AS marca
FROM
      banco_de_dados.logistica.tabela_estoque;

-- Agrupa múltiplos valores em uma única condição utilizando o operador IN.


-- ------------------------------------------------------------------------------
-- 03. MÚLTIPLOS WHEN COM IN + ELSE:

SELECT
      id_produto,
      produto,
      CASE
          WHEN produto IN ('AIphone', 'AIpad', 'MAIc') THEN 'AI Marca'
          WHEN produto IN ('SCell', 'Spad', 'SNote')   THEN 'Sang'
          WHEN produto IN ('Dpad', 'Dnote')            THEN 'Delly'
          ELSE 'Verificar Marca'
      END AS marca
FROM
      banco_de_dados.logistica.tabela_estoque;

-- Avalia sequencialmente múltiplos grupos de produtos e sinaliza exceções para conferência.


-- ------------------------------------------------------------------------------
-- 04. CASE WHEN COM FUNÇÃO DE AGREGAÇÃO (SUM + GROUP BY):

SELECT
      id_vendedor,
      nome_vendedor,
      SUM(vendas) AS total_vendas,
      CASE
          WHEN SUM(vendas) > 10000 THEN 'Bateu a Meta'
          ELSE 'Não Bateu a Meta'
      END AS meta
FROM
      banco_de_dados.comercial.tabela_vendedores
GROUP BY
      id_vendedor,
      nome_vendedor
ORDER BY
      total_vendas DESC;

-- Aplica regra condicional diretamente sobre o valor total agregado por vendedor.


-- ------------------------------------------------------------------------------
-- 05. FAIXAS NUMÉRICAS COM CASE WHEN (POTENCIAL DE COMPRA):

SELECT
      id_cliente,
      nome_cliente,
      renda_cliente,
      CASE
          WHEN renda_cliente IS NULL   THEN 'Não Informado'
          WHEN renda_cliente < 5000    THEN 'Baixo'
          WHEN renda_cliente < 10000   THEN 'Médio'
          ELSE 'Alto'
      END AS potencial_compra
FROM
      banco_de_dados.comercial.tabela_clientes;

-- Avalia faixas em ordem crescente; o primeiro WHEN verdadeiro encerra a verificação da linha.


-- ------------------------------------------------------------------------------
-- 06. SEGMENTAÇÃO POR VOLUME DE COMPRAS (COUNT + GROUP BY):

SELECT
      id_cliente,
      nome_cliente,
      COUNT(DISTINCT id_pedido) AS total_compras,
      CASE
          WHEN COUNT(DISTINCT id_pedido) <= 25 THEN 'Fomentar por Estímulo'
          WHEN COUNT(DISTINCT id_pedido) <= 50 THEN 'Fidelizar por Estímulo'
          ELSE 'Premiar por Estímulo'
      END AS estimulo
FROM
      banco_de_dados.comercial.tabela_vendas
GROUP BY
      id_cliente,
      nome_cliente
ORDER BY
      total_compras DESC;

-- Segmenta clientes conforme a frequência de pedidos distintos realizados.


-- ------------------------------------------------------------------------------
-- 07. PRIORIZAÇÃO DE PENDÊNCIAS COM MÚLTIPLAS CONDIÇÕES (AND + ORDEM LÓGICA):

SELECT
      id_cliente,
      nome_cliente,
      data_entrega,
      status_entrega,
      uf_entrega,
      municipio_entrega,
      CASE
          WHEN status_entrega = 'Pendente' AND data_entrega <= '2024-02-28' THEN '1 - Crítica'
          WHEN status_entrega = 'Pendente' AND data_entrega <= '2024-04-30' THEN '2 - Alta'
          WHEN status_entrega = 'Pendente' AND data_entrega <= '2024-06-30' THEN '3 - Média'
          WHEN status_entrega = 'Pendente'                                  THEN '4 - Normal'
          ELSE 'Verificar / Concluído'
      END AS prioridade_resolucao
FROM
      banco_de_dados.logistica.tabela_fretes
ORDER BY
      prioridade_resolucao ASC,
      data_entrega ASC;

-- Ordena as datas da mais antiga para a mais recente para garantir que a prioridade máxima seja capturada primeiro.



-- ------------------------------------------------------------------------------

-- 08. QUANTIFICAÇÃO DE VENDAS POR VENDEDOR (COM COUNT):

SELECT
      id_vendedor,
      nome_vendedor,
      COUNT(CASE WHEN vendas IS NULL                     THEN 1 END) AS sem_venda,
      COUNT(CASE WHEN vendas <= 5000                     THEN 1 END) AS baixa,
      COUNT(CASE WHEN vendas > 5000 AND vendas <= 10000  THEN 1 END) AS media,
      COUNT(CASE WHEN vendas > 10000                     THEN 1 END) AS alta
FROM
      banco_de_dados.comercial.tabela_vendedores
GROUP BY
      id_vendedor,
      nome_vendedor
ORDER BY
      id_vendedor,
      nome_vendedor;

-- O COUNT conta apenas os retornos diferentes de NULL (por isso não se usa ELSE 0 aqui).


-- ------------------------------------------------------------------------------
-- 09. QUANTIFICAÇÃO DE VENDAS POR ANO (COM COUNT):

SELECT
      YEAR(data_venda)                                              AS ano,
      COUNT(CASE WHEN vendas IS NULL                     THEN 1 END) AS sem_venda,
      COUNT(CASE WHEN vendas <= 5000                     THEN 1 END) AS baixa,
      COUNT(CASE WHEN vendas > 5000 AND vendas <= 10000  THEN 1 END) AS media,
      COUNT(CASE WHEN vendas > 10000                     THEN 1 END) AS alta
FROM
      banco_de_dados.comercial.tabela_vendedores
GROUP BY
      YEAR(data_venda)
ORDER BY
      ano DESC;


-- ------------------------------------------------------------------------------
-- 10. QUANTIFICAÇÃO DE VENDAS POR MÊS E DIA EM 2024 (COM COUNT):

SELECT
      YEAR(data_venda)                                              AS ano,
      MONTH(data_venda)                                             AS mes,
      DAY(data_venda)                                               AS dia,
      COUNT(CASE WHEN vendas IS NULL                     THEN 1 END) AS sem_venda,
      COUNT(CASE WHEN vendas <= 5000                     THEN 1 END) AS baixa,
      COUNT(CASE WHEN vendas > 5000 AND vendas <= 10000  THEN 1 END) AS media,
      COUNT(CASE WHEN vendas > 10000                     THEN 1 END) AS alta
FROM
      banco_de_dados.comercial.tabela_vendedores
WHERE
      YEAR(data_venda) = 2024
GROUP BY
      YEAR(data_venda),
      MONTH(data_venda),
      DAY(data_venda)
ORDER BY
      ano DESC,
      mes DESC,
      dia DESC;



-- ------------------------------------------------------------------------------
-- 11. QUANTIFICAÇÃO DE VENDAS POR ANO:

SELECT
      YEAR(data_venda)                                                    AS ano,
      SUM(CASE WHEN vendas IS NULL                     THEN 1 ELSE 0 END) AS sem_venda,
      SUM(CASE WHEN vendas <= 5000                     THEN 1 ELSE 0 END) AS baixa,
      SUM(CASE WHEN vendas > 5000 AND vendas <= 10000  THEN 1 ELSE 0 END) AS media,
      SUM(CASE WHEN vendas > 10000                     THEN 1 ELSE 0 END) AS alta
FROM
      banco_de_dados.comercial.tabela_vendedores
GROUP BY
      YEAR(data_venda)
ORDER BY
      ano DESC;

-- Agrupa a quantidade de vendas por faixa ao longo dos anos, do mais recente para o mais antigo.


-- ------------------------------------------------------------------------------
-- 12. QUANTIFICAÇÃO DE VENDAS POR MÊS E DIA EM 2024:

SELECT
      YEAR(data_venda)                                                    AS ano,
      MONTH(data_venda)                                                   AS mes,
      DAY(data_venda)                                                     AS dia,
      SUM(CASE WHEN vendas IS NULL                     THEN 1 ELSE 0 END) AS sem_venda,
      SUM(CASE WHEN vendas <= 5000                     THEN 1 ELSE 0 END) AS baixa,
      SUM(CASE WHEN vendas > 5000 AND vendas <= 10000  THEN 1 ELSE 0 END) AS media,
      SUM(CASE WHEN vendas > 10000                     THEN 1 ELSE 0 END) AS alta
FROM
      banco_de_dados.comercial.tabela_vendedores
WHERE
      YEAR(data_venda) = 2024
GROUP BY
      YEAR(data_venda),
      MONTH(data_venda),
      DAY(data_venda)
ORDER BY
      ano DESC,
      mes DESC,
      dia DESC;

-- Filtra as vendas de 2024 e totaliza por faixa em cada data (ano, mês e dia).