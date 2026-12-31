-- ==============================================================================
-- NOTAS DE ESTUDO — SQL SERVER (SSMS)
-- Funções de Texto / String (Limpeza, Padronização e Substituição)
-- ==============================================================================


-- 01. LIMPEZA, FORMATAÇÃO E TRATAMENTO DE TEXTOS:

SELECT
      CONCAT(TRIM(nome), ' ', TRIM(sobrenome)) AS nome_completo,
      TRIM(endereco_casa)                      AS endereco,
      TRIM(municipio_casa)                     AS municipio,
      UPPER(TRIM(uf_entrega))                  AS uf,
      LOWER(TRIM(email))                       AS email,
      REVERSE(CONCAT(nome, sobrenome))         AS nome_invertido,
      REPLICATE(nome, 3)                       AS nome_repetido_3x
FROM
      banco_de_dados.comercial.tabela_clientes;

-- Padroniza espaços, caixa alta/baixa e demonstra funções de manipulação de strings no T-SQL.


-- ------------------------------------------------------------------------------
-- 02. ALTERAÇÕES DE CARACTERES E SUBSTRINGS:

SELECT
      id_cliente,
      nome                                     AS nome_original,
      REPLACE(nome, 'Thi', 'Ti')               AS nome_ajustado
FROM
      banco_de_dados.comercial.tabela_clientes
WHERE
      nome = 'Thiago';

-- Substitui a sequência 'Thi' por 'Ti' (em 'Thiago' -> 'Tiago').


SELECT
      id_cliente,
      nome                                     AS nome_original,
      REPLACE(REPLACE(nome, 'i', 'y'), 'ra', 'rah') AS nome_ajustado
FROM
      banco_de_dados.comercial.tabela_clientes
WHERE
      nome = 'Maiarah';

-- Encadeia chamadas de REPLACE para aplicar mais de uma regra de substituição em sequência.


SELECT
      id_cliente,
      nome,
      TRANSLATE(nome, 'i', 'e') AS nome_convertido
FROM
      banco_de_dados.comercial.tabela_clientes
WHERE
      TRANSLATE(nome, 'i', 'e') = 'maera';