# 📊 Portfólio de SQL: RH, Comercial, Logística e Financeiro

Repositório estruturado para demonstrar competências em **SQL Server (T-SQL)** voltadas para Análise de Dados e BI, cobrindo rotinas operacionais e analíticas por área — da extração e limpeza de dados até agregações, CTEs encadeadas, funções de janela e prevenção de inflação de granularidade.

---

## 🛠️ Tecnologias e Conceitos Aplicados

- **Banco de Dados Relacional (SGBD):** Modelagem DDL (`CREATE`, `ALTER`, `DROP`), manipulação DML (`INSERT`, `UPDATE`, `DELETE`, `TRUNCATE`) e controle transacional quando aplicável.
- **Integridade Referencial:** Chaves primárias (`PRIMARY KEY`), chaves estrangeiras (`FOREIGN KEY` com *constraints* nomeadas), `CHECK` e `DEFAULT`.
- **Junções e Granularidade:** `INNER JOIN`, `LEFT JOIN`, `FULL OUTER JOIN`, controle de cardinalidade (1:1, 1:N, N:N) e pré-agregação para evitar duplicação em `SUM` e `COUNT`.
- **Consultas e Agregações:** `GROUP BY`, `HAVING`, `DISTINCT`, `UNION` e `UNION ALL`.
- **Funções Avançadas e Tratamento de Dados:**
  - Texto: `TRIM`, `UPPER`, `LOWER`, `REPLACE`, `TRANSLATE`, `CONCAT`.
  - Datas e deslocamento: `YEAR`, `MONTH`, `DAY`, `DATEPART`, `DATENAME`, `DATEFROMPARTS`, `DATEDIFF`, `DATEADD`, `EOMONTH`, `LAG`, `LEAD`.
  - Nulos e conversão: `COALESCE`, `IS NULL`, `CAST`, `CONVERT`, `FORMAT`.
  - Janela e faixas: `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`, `OVER`, `PARTITION BY`.
- **Estruturação e Reuso:** `CTE`s (`WITH`), subconsultas (*subqueries*), tabelas temporárias locais (`#`) e `VIEW`s para consultas recorrentes.

---

## 📂 Estrutura do Repositório

Os scripts estão organizados por domínio de negócio para refletir casos práticos de análise:

| Arquivo | Escopo e Entregas Principais |
| :--- | :--- |
| `01_rh.sql` | Tempo de casa (`DATEDIFF`), classificação por faixas (`CASE WHEN`), consolidação com `CTE` e tabela temporária (`#`), além de análises salariais e de headcount. |
| `02_comercial.sql` | Receita e pedidos concluídos (`COUNT(DISTINCT)`), faixas de faturamento por cliente, ranqueamento (`RANK`, `DENSE_RANK`, `NTILE`) e recorrência de compra (`LAG`/`LEAD`). |
| `03_logistica.sql` | Prazos e status de entrega (`DATEDIFF`, `DATEADD`, `EOMONTH`), rastreamento multi-evento e pré-agregação antes do `JOIN` para evitar inflar valores. |
| `04_financeiro.sql` | Conciliação de valores, séries temporais, variações periódicas, tratamento de nulos e visões de apoio a relatórios gerenciais. |

---

## 📌 Observações Técnicas

- **Convenções:** Nomes de colunas e aliases em `snake_case`, formatação padronizada e comentários explicando granularidade de entrada e saída.
- **Limitação conhecida:** Em consultas com `CASE WHEN` e `GROUP BY`, o SQL Server avalia o agrupamento antes do `SELECT`; por isso, os scripts priorizam `CTE`s ou repetição explícita da expressão em vez de depender de aliases no `GROUP BY`.

---

*Projeto desenvolvido com foco em boas práticas de mercado, clareza analítica e rigor técnico em dados.*