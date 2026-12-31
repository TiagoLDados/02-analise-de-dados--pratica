-- ==============================================================================
-- NOTAS DE ESTUDO — SQL SERVER (SSMS)
-- Exploração inicial de tabelas, colunas e primeiras consultas
-- Observação: linhas iniciadas com '--' são comentários (não são executadas).
-- ==============================================================================


-- 01. Seleção TRADICIONAL (explorando tabela nova com segurança):
-- Boa prática: ao abrir uma tabela desconhecida, limite as linhas para evitar
-- lentidão ou sobrecarga em tabelas grandes.
-- No SQL Server usa-se TOP (em vez de LIMIT).

SELECT TOP 10 *
FROM nome_banco.nome_schema.nome_tabela;
-- Ex.: SELECT TOP 10 * FROM LojaDB.dbo.Vendas;


-- Selecionando colunas específicas (na ordem desejada):
SELECT
    coluna_01,
    coluna_02,
    coluna_03,
    coluna_12,
    coluna_100, -- * (A) É possível reordenar e escolher apenas as colunas necessárias.
    coluna_44,
    coluna_77,
    coluna_33   -- * (B) Nunca colocar vírgula ',' na última coluna antes do FROM.
FROM nome_banco.nome_schema.nome_tabela;


-- 02. Atalho Alt + F1 (inspecionar estrutura da tabela):
-- 1. Selecione/destaque o nome da tabela no editor de consulta.
-- 2. Pressione Alt + F1.
-- 3. O SSMS exibe a estrutura da tabela (colunas, tipos de dados, tamanhos,
--    nulidade e chaves) na janela de resultados.
-- 4. Use a lista como referência para montar o SELECT exato que você precisa.

SELECT
    coluna_01,
    coluna_12,
    coluna_100,
    coluna_44,
    coluna_77,
    coluna_33
FROM nome_banco.nome_schema.nome_tabela;


-- 03. Explorando pelo Pesquisador de Objetos (menu lateral esquerdo):
-- 1. Expanda o Banco de Dados desejado.
-- 2. Expanda a pasta Tabelas (Tables).
-- 3. Expanda a tabela específica e a subpasta Colunas (Columns) para ver os
--    nomes e tipos de cada campo antes de escrever a query.

SELECT
    coluna_01,
    coluna_02,
    coluna_03,
    coluna_12,
    coluna_100,
    coluna_44,
    coluna_77,
    coluna_33
FROM nome_banco.nome_schema.nome_tabela;


-- 04. Clique direito na tabela -> "Selecionar as 1000 Linhas Superiores":
-- 1. No menu lateral esquerdo, vá em Banco de Dados -> Tabelas.
-- 2. Clique com o botão direito sobre a tabela desejada.
-- 3. Selecione "Selecionar as 1000 Linhas Superiores" (Select Top 1000 Rows).
-- 4. O SSMS gera automaticamente um SELECT com as colunas e já executa
--    uma amostra rápida para você inspecionar os dados.


-- 05. Procedures do sistema: EXEC / EXECUTE com sp_columns (e sp_help):
-- EXEC e EXECUTE são equivalentes para rodar procedures no SQL Server.
-- sp_columns lista os metadados das colunas da tabela informada.

EXEC sp_columns 'nome_tabela';
EXECUTE sp_columns 'nome_tabela';

-- Dica extra: EXEC sp_help 'nome_tabela'; mostra visão geral da tabela,
-- colunas, identidades, restrições e índices.


-- 06. Designer de Consulta Visual no Editor (Query Designer):
-- 1. Em uma janela de consulta em branco, clique com o botão direito na área do editor.
-- 2. Escolha "Projetar Consulta no Editor..." (Design Query in Editor...).
-- 3. Na janela "Adicionar Tabela" (Add Table), selecione a(s) tabela(s) e clique
--    em Adicionar / Fechar.
-- 4. Marque as caixas das colunas desejadas no painel visual.
-- 5. Confira o SQL gerado na caixa inferior e clique em OK para trazer o código
--    ao editor, então execute (F5 ou Executar).