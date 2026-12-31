-- =================================================
-- Projeto SQL - Análise de Vendas e Variáveis
-- =================================================


-- *CONSTRUÇÃO SIMULADA*

-- OBJETIVO:
-- Elaborar e organizar repositório para armazenamento efetivo dos dados;
-- Contribuir para o processo de análise de vendas e variáveis.

-- QUERY:


-- CRIAÇÃO DE BANCO DE DADOS:


CREATE DATABASE BaseDeDados

USE BaseDeDados


-- ==========================================


-- EXECUÇÃO DE COMANDOS COM SEGURANÇA;

BEGIN TRANSACTION;

-- CRIAÇÃO DAS TABELAS

CREATE TABLE tabela_cliente (
  id_cliente   INT PRIMARY KEY,
  nome_cliente VARCHAR(100) NOT NULL,
  cpf          VARCHAR(11) NOT NULL,
  data_nascto  DATE NOT NULL,
  idade        SMALLINT NOT NULL,
  endereco     VARCHAR(100) NOT NULL,
  municipio    VARCHAR(100) NOT NULL,
  uf           CHAR(2) NOT NULL,
  estado_civil VARCHAR(100) NOT NULL,
  filhos       INT NOT NULL,
  profissao    VARCHAR(100) NOT NULL,
  pet          VARCHAR (100) NOT NULL,
  qual_pet     VARCHAR(50) NOT NULL,
  obs          VARCHAR(200) NOT NULL,
  tipo_cliente VARCHAR(50) NOT NULL
);

CREATE TABLE tabela_vendas (
  id_pedido                INT PRIMARY KEY,
  id_produto               INT NOT NULL,
  quantidade               INT NOT NULL,
  id_cliente               INT NOT NULL,
  nome_cliente             VARCHAR(100) NOT NULL,
  data_da_compra           DATE NOT NULL,
  data_de_entrega          DATE NOT NULL,
  preco                    DECIMAL(10,2) NOT NULL,
  forma_de_pagamento       VARCHAR(100) NOT NULL,
  FOREIGN KEY (id_cliente) REFERENCES tabela_cliente(id_cliente)
);

CREATE TABLE tabela_frete (
  id_ordem_remessa         VARCHAR(100) PRIMARY KEY,
  id_cliente               INT NOT NULL,
  nome_cliente             VARCHAR(100) NOT NULL,
  endereco                 VARCHAR(255) NOT NULL,
  municipio                VARCHAR(100) NOT NULL,
  uf                       CHAR(2) NOT NULL,
  modalidade               VARCHAR(100) NOT NULL,
  transportadora           VARCHAR(100) NOT NULL,
  frete                    DECIMAL(10,2)NOT NULL,
  concluido                VARCHAR(50) NOT NULL,
  FOREIGN KEY (id_cliente) REFERENCES tabela_cliente(id_cliente)
);

CREATE TABLE tabela_desconto (
  id_item            INT PRIMARY KEY,
  id_produto         INT NOT NULL,
  desconto_designado DECIMAL(10,2) NOT NULL,
  forma_de_pagamento VARCHAR(100) NOT NULL
);


-- ==========================================


-- INSERÇÃO DE DADOS (INSERTS)

INSERT INTO tabela_cliente (id_cliente, nome_cliente, cpf, data_nascto, idade, endereco, municipio, uf, estado_civil, filhos, profissao, pet, qual_pet, obs, tipo_cliente) VALUES
(1, 'Ana Amorim', '12345678911', '2001-01-01', 25, 'Avenida Paulista 111', 'São Paulo', 'SP', 'solteiro(a)', 0, 'atriz', 1, 'gato', '---', 'Cliente Bronze'),
(2, 'Bernardo Batista', '23456789111', '2002-02-02', 24, 'Avenida Fortaleza 222', 'Fortaleza', 'CE', 'casado(a)', 1, 'borracheiro', 1, 'cão', '---', 'Cliente Bronze'),
(3, 'Cecília Costa', '34567891222', '2003-03-03', 23, 'Avenida Curitiba 333', 'Curitiba', 'PR', 'solteiro(a)', 2, 'cantora', 1, 'cão', '---', 'Cliente Bronze'),
(4, 'Daniel Dolaris', '45678993333', '2004-04-04', 22, 'Avenida Manaus 444', 'Manaus', 'AM', 'casado(a)', 0, 'professor', 1, 'gato', '---', 'Cliente Prata'),
(5, 'Eliana Elaka', '56790095444', '2005-05-05', 21, 'Avenida Brasília 555', 'Brasília', 'DF', 'solteiro(a)', 3, 'médica', 1, 'cão', '---', 'Cliente Ouro');

INSERT INTO tabela_vendas (id_pedido, id_produto, quantidade, id_cliente, nome_cliente, data_da_compra, data_de_entrega, preco, forma_de_pagamento) VALUES
(1, 101, 1, 1, 'Ana Amorim', '2024-06-01', '2024-06-10', 2000.00, 'pix'),
(2, 102, 1, 2, 'Bernardo Batista', '2024-06-02', '2024-06-11', 2200.00, 'credito'),
(3, 103, 1, 3, 'Cecília Costa', '2024-06-03', '2024-06-12', 2400.00, 'débito'),
(4, 104, 1, 4, 'Daniel Dolaris', '2024-06-04', '2024-06-13', 7000.00, 'espécie'),
(5, 105, 1, 5, 'Eliana Elaka', '2024-06-05', '2024-06-14', 8000.00, 'pix');

INSERT INTO tabela_frete (id_ordem_remessa, id_cliente, nome_cliente, endereco, municipio, uf, modalidade, transportadora, frete, concluido) VALUES
('1', 1, 'Ana Amorim', 'Avenida Paulista 111', 'São Paulo', 'SP', 'Rodoviário', 'Pneu', 100.00, 'Sim'),
('2', 2, 'Bernardo Batista', 'Avenida Fortaleza 222', 'Fortaleza', 'CE', 'Aéreo', 'Asa', 200.00, 'Sim'),
('3', 3, 'Cecília Costa', 'Avenida Curitiba 333', 'Curitiba', 'PR', 'Rodoviário', 'Flip', 300.00, 'Sim'),
('4', 4, 'Daniel Dolaris', 'Avenida Manaus 444', 'Manaus', 'AM', 'Aéreo', 'Pneu', 250.00, 'Sim'),
('5', 5, 'Eliana Elaka', 'Avenida Brasília 555', 'Brasília', 'DF', 'Aéreo', 'Asa', 150.00, 'Sim');

INSERT INTO tabela_desconto (id_item, id_produto, desconto_designado, forma_de_pagamento) VALUES
(1, 1, 50.00, 'pix'),
(2, 2, 20.00, 'credito'),
(3, 3, 150.00, 'débito'),
(4, 4, 250.00, 'espécie'),
(5, 5, 20.00, 'pix');


-- COMMIT - Comandos certos? COMMIT para salvar.
-- ROLLBACK - Comandos errados? ROLLBACK para desfazer.


-- ==========================================


-- CONVERSÃO DE COLUNA (ALTER TABLE)


ALTER TABLE tabela_cliente ALTER COLUMN pet INT NOT NULL;


ALTER TABLE tabela_desconto 
ADD CONSTRAINT fk_desconto_produto 
FOREIGN KEY (id_produto)
REFERENCES tabela_vendas(id_produto);


-- ==========================================


-- ALTERAÇÕES DE ESTRUTURA (ALTER TABLE)


ALTER TABLE tabela_frete ADD COLUMN status VARCHAR(50);
ALTER TABLE tabela_frete ADD COLUMN obs VARCHAR(200);

-- Caso a coluna "obs" não atender, excluir a coluna "obs" usando o comando a seguir: ALTER TABLE tabela_frete DROP COLUMN obs;


-- ==========================================


-- EXECUÇÃO DE COMANDOS COM SEGURANÇA;

BEGIN TRANSACTION;

ALTER TABLE tabela_frete RENAME TO tabela_fretes;

-- Caso o nome "tabela_fretes" não atenda ao padrão desfazer o comando: ROLLBACK;
-- Caso o nome "tabela_fretes" atenda ao padrão salvar o comando: COMMIT;


-- ==========================================


-- CREATE DATABASE : cria um novo banco de dados;
-- USE : direciona os próximos comandos para o banco de dados;
-- BEGIN TRANSACTION : inicia uma transação de segurança para permitir salvar ou desfazer;
-- COMMIT : salva permanentemente os últimos comandos realizados;
-- ROLLBACK : desfaz as operações realizadas na transação atual;
-- CREATE TABLE : cria tabelas novas;
-- INT : formato do campo para números inteiros;
-- SMALLINT : formato do campo para números inteiros pequenos (economiza espaço, ideal para idade);
-- PRIMARY KEY : define o campo como chave primária (identificador único da tabela);
-- NOT NULL : restrição que não permite o campo ficar vazio (nulo);
-- VARCHAR : formato de texto de tamanho variável;
-- CHAR : formato de texto de tamanho fixo;
-- DATE : formato de campo para datas no padrão 'AAAA-MM-DD';
-- DECIMAL : formato de número decimal, utilizado para valores monetários (ex: 10,2);
-- FOREIGN KEY : define a chave estrangeira para ligar tabelas;
-- REFERENCES : aponta para a tabela e coluna de origem da chave estrangeira;
-- INSERT INTO : insere novas linhas de dados na tabela;
-- VALUES : especifica os valores correspondentes que acompanham o INSERT INTO;
-- ALTER TABLE : altera a estrutura de uma tabela existente;
-- ALTER COLUMN : modifica o tipo de dado ou restrição de uma coluna existente;
-- ADD COLUMN : adiciona uma nova coluna na tabela;
-- DROP COLUMN : exclui uma coluna existente;
-- RENAME TO : renomeia uma tabela ou coluna existente;


-- ==========================================