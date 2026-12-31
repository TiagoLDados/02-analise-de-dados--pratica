README.


# 📊 Portfólio de SQL: E-commerce, Logística e Marketing

Repositório estruturado para demonstrar competências avançadas em **SQL**, abrangendo desde a concepção e arquitetura de banco de dados relacionais até consultas analíticas complexas, tratamentos de dados e criação de visões (`VIEWS`) para suporte à tomada de decisão nos setores de logística e marketing.

---

## 🛠️ Tecnologias e Conceitos Aplicados:

* **Banco de Dados Relacional (SGBD):** Modelagem DDL e manipulação DML.
* **Segurança e Transações:** `BEGIN TRANSACTION`, `COMMIT`, `ROLLBACK`.
* **Integridade Referencial:** Chaves Primárias (`PRIMARY KEY`) e Chaves Estrangeiras (`FOREIGN KEY` com *constraints* nomeadas).
* **Consultas e Agregações:** `JOIN` (Inner/Left), `GROUP BY`, `HAVING`, `DISTINCT`, `UNION`, `UNION ALL`.
* **Funções Avançadas e Tratamento de Dados:** Funções de texto (`CONCAT`, `UPPER`, `LOWER`, `TRIM`), funções de data (`DATEDIFF`, `YEAR`, `MONTH`), tratamento de nulos (`COALESCE`, `IS NULL`) e funções de janela (`RANK`, `DENSE_RANK`, `OVER`, `PARTITION BY`).
* **Automação:** Criação de visões recorrentes (`VIEWS`).

---

## 📂 Estrutura do Repositório

Os scripts estão organizados sequencialmente para refletir o ciclo de vida do projeto:

| Arquivo | Descrição |
| :--- | :--- |
| **`01_estrutura_tabelas_simulada.sql`** | Script fundacional: Criação do banco, DDL das tabelas (`cliente`, `vendas`, `frete`, `desconto`), chaves primárias/estrangeiras, cargas iniciais (`INSERT`) e controles de transação. |
| **`02_consultas_iniciais_e_tratamento.sql`** | Auditoria de dados (`NOT NULL`/`IS NULL`), criação de `VIEWS` para Logística e Marketing, união de bases históricas (`UNION`) e funções de tratamento de texto. |
| **`03_segmentacao_clientes_base.sql`** | Consultas transacionais iniciais e segmentação da base de clientes. |
| **`04_vendas_detalhadas_estados.sql`** | Detalhamento transacional de vendas por região e estado. |
| **`05_vendas_totais_estados.sql`** | Agregação e consolidação de vendas totais por localidade. |
| **`06_variaveis_estatisticas_mensais.sql`** | Exploração estatística, sazonalidade e métricas mensais. |

---

*Projeto desenvolvido com foco em boas práticas de mercado, código limpo em `snake_case` e rigor técnico em modelagem de dados.*


---

-- *Para mais informações - Métodos Sugeridos para seguir com os dados*

-- VENDAS DETALHADAS POR REGIÃO NO SEGUNDO SEMESTRE DE 2024:

-- obter relação robusta para auxiliar as próximas análises no detalhe;


-- VENDAS TOTAIS POR REGIÃO NO SEGUNDO SEMESTRE DE 2024:

-- Maior Venda;
-- Maior Preço;
-- Maior Frete;
-- Maior Desconto.
-- Menor Venda;
-- Menor Preço;
-- Menor Frete;
-- Menor Desconto.
-- UF com mais compras;
-- UF com mais compradores;
-- UF com mais compradores premium;
-- UF com maior lucro;
-- UF com maior frete;
-- UF com menos compras;
-- UF com menos compradores;
-- UF com menos compradores premium;
-- UF com menor lucro;
-- UF com menor frete;
-- Produto mais procurado;
-- Produto menos procurado;


-- VARIÁVEIS POR NO SEGUNDO SEMESTRE DE 2024:

-- Maior Preço;
-- Maior Frete;
-- Maior Desconto.
-- Menor Preço;
-- Menor Frete;
-- Menor Desconto.
-- Mês com mais compras;
-- Mês com mais compradores;
-- Mês com mais compradores premium;
-- Mês com maior preço;
-- Mês com maior frete;
-- Mês com menos compras;
-- Mês com menos compradores;
-- Mês com menos compradores premium;
-- Mês com menor preço;
-- Mês com menor frete;
-- Produto mais procurado;
-- Produto menos procurado;


-- CONCLUSÕES PARA SEGUIMENTO:

-- Analisar as informações extraídas;
-- Identificar contexto dos dados;
-- Levantar hipóteses de melhorias;
-- Estudar condições para melhorias;
-- Elaborar Plano de Ações para:
-- *Marqueting;
-- *Vendas;
-- *Logística;
-- *Entre outros, por exemplo:
--- Condições para Reduzir Frete;
--- Promoções de combos de vendas;
--- Aborto de vendas em lugares não rentáveis.
--- Redução de Devoluções.

-- ==========================================