-- ==============================================================================
-- NOTAS DE ESTUDO — SQL SERVER (SSMS)
-- DDL (Estruturas), DML (Manipulação de Dados), Views e Controle de Transações
-- ==============================================================================


-- ==============================================================================
-- 01. CRIAR BANCO DE DADOS E SCHEMA (DDL)
-- Nota: CREATE DATABASE não pode ser executado dentro de um bloco BEGIN TRAN.
-- ==============================================================================

CREATE DATABASE banco_de_dados;
GO

USE banco_de_dados;
GO

CREATE SCHEMA nova_area;
GO


-- ==============================================================================
-- 02. CRIAR TABELA COM RESTRIÇÕES (PRIMARY KEY, FOREIGN KEY, CHECK, DEFAULT)
-- Notas sobre tipos de texto:
--   - CHAR(n): tamanho fixo (ex: UF com 2 caracteres).
--   - VARCHAR(n): tamanho variável (ocupa apenas o espaço do texto digitado).
-- ==============================================================================

BEGIN TRANSACTION;

CREATE TABLE nova_area.cliente_premium (
      id_cadastro    INT           IDENTITY(1, 1)                NOT NULL,
      nome           VARCHAR(150)                                NOT NULL,
      sobrenome      VARCHAR(150)                                NOT NULL,
      data_nascto    DATE                                        NOT NULL,
      endereco_casa  VARCHAR(150)                                NOT NULL,
      municipio_casa VARCHAR(150)                                NOT NULL,
      uf_casa        CHAR   (2)                                  NOT NULL,
      celular        VARCHAR(20)                                 NOT NULL,
      tipo_cliente   VARCHAR(50)                                 NOT NULL,
      renda          DECIMAL(10, 2)                              NOT NULL,
      data_cadastro  DATETIME2     DEFAULT GETDATE()             NOT NULL,

      CONSTRAINT pk_cliente_premium PRIMARY KEY (id_cadastro),
      CONSTRAINT ck_cliente_premium_renda CHECK (renda >= 0),
      CONSTRAINT fk_cliente_premium_tipo FOREIGN KEY (tipo_cliente)
            REFERENCES comercial.tabela_tipos_cliente (tipo_cliente)
);

-- COMMIT TRANSACTION;   -- Salva definitivamente a criação da tabela
-- ROLLBACK TRANSACTION; -- Desfaz a criação da tabela


-- ==============================================================================
-- 03. RENOMEAR TABELA E COLUNA (sp_rename)
-- Nota: No T-SQL, o novo nome (segundo parâmetro) não leva o prefixo do schema.
-- ==============================================================================

BEGIN TRANSACTION;

EXEC sp_rename 'nova_area.cliente_premium', 'premium_client';

-- Exemplo complementar — renomear coluna:
-- EXEC sp_rename 'nova_area.premium_client.celular', 'telefone_celular', 'COLUMN';

-- COMMIT TRANSACTION;
-- ROLLBACK TRANSACTION;


-- ==============================================================================
-- 04. ALTERAR RESTRIÇÕES (FOREIGN KEY E PRIMARY KEY)
-- Nota: No SQL Server não existe "ALTER CONSTRAINT"; usa-se DROP + ADD.
-- ==============================================================================

BEGIN TRANSACTION;

ALTER TABLE nova_area.premium_client
      DROP CONSTRAINT fk_cliente_premium_tipo;

ALTER TABLE nova_area.premium_client
      ADD CONSTRAINT fk_premium_client_tipo
      FOREIGN KEY (tipo_cliente)
      REFERENCES comercial.tabela_tipos_cliente (tipo_cliente);

-- Exemplo para apagar e adicionar PRIMARY KEY em tabela existente:
-- ALTER TABLE nova_area.premium_client DROP CONSTRAINT pk_premium_client;
-- ALTER TABLE nova_area.premium_client ALTER COLUMN id_cadastro INT NOT NULL;
-- ALTER TABLE nova_area.premium_client ADD CONSTRAINT pk_premium_client PRIMARY KEY (id_cadastro);

-- COMMIT TRANSACTION;
-- ROLLBACK TRANSACTION;


-- ==============================================================================
-- 05. ADICIONAR, ALTERAR E REMOVER COLUNAS (ALTER TABLE)
-- ==============================================================================

BEGIN TRANSACTION;

ALTER TABLE nova_area.premium_client
      ADD observacao VARCHAR(255) NULL;

ALTER TABLE nova_area.premium_client
      ALTER COLUMN observacao VARCHAR(500) NULL;

-- ALTER TABLE nova_area.premium_client DROP COLUMN observacao;

-- COMMIT TRANSACTION;
-- ROLLBACK TRANSACTION;


-- ==============================================================================
-- 06. INSERIR REGISTROS (INSERT INTO — EM LOTE E INDIVIDUAL)
-- Nota: O SQL Server permite inserir até 1.000 linhas em um único VALUES.
-- ==============================================================================

BEGIN TRANSACTION;

INSERT INTO nova_area.premium_client (
      nome,
      sobrenome,
      data_nascto,
      endereco_casa,
      municipio_casa,
      uf_casa,
      celular,
      tipo_cliente,
      renda,
      observacao
)
VALUES
      ('João',  'Silva', '1990-01-01', 'Rua Endereco, Bairro Endereco, N 1', 'São Paulo', 'SP', '(11) 91234-5678', 'Ouro',   8500.00, 'Cliente VIP sem observações pendentes'),
      ('Pedro', 'Souza', '1992-02-02', 'Rua da Rua, Bairro do Bairro, N 20', 'São Paulo', 'SP', '(11) 98765-4321', 'Bronze', 1500.00, 'Cliente Bronze sem observações pendentes');

-- Alternativa com comandos INSERT individuais separados por ponto e vírgula:
/*
INSERT INTO nova_area.premium_client (
      nome, sobrenome, data_nascto, endereco_casa, municipio_casa,
      uf_casa, celular, tipo_cliente, renda, observacao
)
VALUES (
      'Maria', 'Oliveira', '1988-05-15', 'Av. Paulista, Bela Vista, N 1000', 'São Paulo',
      'SP', '(11) 99999-0000', 'Prata', 4200.00, 'Cadastro revisado'
);
*/

-- COMMIT TRANSACTION;
-- ROLLBACK TRANSACTION;


-- ==============================================================================
-- 07. ATUALIZAR DADOS E LIMPAR CAMPO ESPECÍFICO (UPDATE + WHERE / NULL)
-- Nota: DELETE remove a linha inteira; UPDATE com NULL (ou '', 0) limpa
--       apenas o valor da coluna selecionada mantendo a linha na tabela.
-- ==============================================================================

BEGIN TRANSACTION;

UPDATE nova_area.premium_client
SET
      sobrenome  = 'da Silva',
      observacao = 'Sobrenome atualizado após conferência cadastral'
WHERE
      id_cadastro = 1;

-- Limpar apenas o valor de um campo mantendo a linha:
-- UPDATE nova_area.premium_client
-- SET observacao = NULL
-- WHERE id_cadastro = 1;

-- COMMIT TRANSACTION;
-- ROLLBACK TRANSACTION;


-- ==============================================================================
-- 08. ATUALIZAR COM SUBSTITUIÇÃO PARCIAL DE TEXTO (UPDATE + REPLACE)
-- ==============================================================================

BEGIN TRANSACTION;

UPDATE nova_area.premium_client
SET
      sobrenome = REPLACE(sobrenome, 'Silva', 'da Silva')
WHERE
      id_cadastro = 1
      AND sobrenome = 'Silva';

-- COMMIT TRANSACTION;
-- ROLLBACK TRANSACTION;


-- ==============================================================================
-- 09. APAGAR LINHA ESPECÍFICA (DELETE) VS. ESVAZIAR TABELA (TRUNCATE)
-- Nota: DELETE com WHERE apaga apenas as linhas filtradas e permite ROLLBACK.
--       TRUNCATE TABLE apaga todas as linhas, não aceita WHERE e zera IDENTITY.
-- ==============================================================================

BEGIN TRANSACTION;

DELETE FROM nova_area.premium_client
WHERE
      id_cadastro = 2;

-- TRUNCATE TABLE nova_area.premium_client; -- Apaga a tabela inteira (sem WHERE)

-- COMMIT TRANSACTION;
-- ROLLBACK TRANSACTION;


-- ==============================================================================
-- 10. CRIAR TABELA TEMPORÁRIA LOCAL (#) A PARTIR DE CONSULTA (SELECT INTO)
-- ==============================================================================

SELECT
      id_cadastro,
      nome,
      sobrenome,
      tipo_cliente,
      renda
INTO
      #premium_client_temp
FROM
      nova_area.premium_client
WHERE
      renda >= 5000.00;


-- ==============================================================================
-- 11. APAGAR TABELA TEMPORÁRIA OU PERMANENTE (DROP TABLE)
-- ==============================================================================

DROP TABLE IF EXISTS #premium_client_temp;

-- DROP TABLE IF EXISTS nova_area.premium_client;


-- ==============================================================================
-- 12. CRIAR E CONSULTAR VIEW (CREATE OR ALTER VIEW)
-- ==============================================================================

CREATE OR ALTER VIEW nova_area.vw_clientes_premium AS
SELECT
      id_cadastro,
      CONCAT(nome, ' ', sobrenome) AS nome_completo,
      tipo_cliente,
      renda
FROM
      nova_area.premium_client;
GO

SELECT * FROM nova_area.vw_clientes_premium;