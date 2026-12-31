# 📊 Portfólio de SQL: Guia de Conexões, Critérios e Operações

Repositório de estudos e scripts práticos em **SQL Server (T-SQL)**, organizado por ordem progressiva de aprendizagem — da estruturação de consultas e restrições até junções, manipulação de dados, funções de texto, datas e ranqueamento.

---

## 🛠️ Conceitos e Recursos Aplicados

- **Consultas e Restrições:** `SELECT`, aliases, ordenação, filtros, validações e regras de integridade.
- **Cálculos e Agregações:** `SUM`, `COUNT`, `COUNT(DISTINCT)`, `MIN`, `MAX`, `GROUP BY`, `HAVING` e controlo de granularidade.
- **Conexões e Alternativas:** `JOIN` (`INNER`, `LEFT`, `RIGHT`, `FULL`), cláusula `ON`, cardinalidade e abordagens alternativas de cruzamento.
- **Tratamento de Texto e Datas:** funções de string (`TRIM`, `UPPER`, `LOWER`, `REPLACE`, `CONCAT`), extração/cálculo de datas (`DATEDIFF`, `DATEADD`, `EOMONTH`, `DATEPART`, `DATENAME`) e deslocamento (`LAG`, `LEAD`).
- **Modelagem e Escrita (DDL/DML):** criação, alteração e remoção de estruturas/registos (`CREATE`, `ALTER`, `DROP`, `INSERT`, `UPDATE`, `DELETE`, `TRUNCATE`).
- **Funções de Janela:** `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`, `OVER` e `PARTITION BY`.

---

## 📂 Estrutura do Repositório

| Ficheiro | Data | Escopo e Conteúdo |
| :--- | :--- | :--- |
| `00--guia-conexoes` | 05/12/2026 | Panorama de ligações entre bases, chaves/identificadores e cuidados de contexto. |
| `01--select-formas` | 05/12/2026 | Variações de projeção, formatação de saída e leitura de consultas. |
| `02--funcoes-restricoes` | 05/12/2026 | Regras, limites e comportamentos condicionais aplicados a colunas/valores. |
| `03--calculos+funcoes-agregacao` | 05/12/2026 | Consolidação numérica, métricas por grupo e atenção à granularidade. |
| `04--criterios` | 06/12/2026 | Filtros de negócio, faixas e condições (`WHERE`, `BETWEEN`, `CASE WHEN`). |
| `05--join` | 06/12/2026 | Cruzamento relacional entre tabelas via `ON` e análise de correspondência. |
| `05--x-alternativa-join` | 06/12/2026 | Estratégias alternativas de composição/comparação de conjuntos (ex.: pré-agregação, `CTE`s ou operadores de conjunto). |
| `06--funcoes-string` | 06/12/2026 | Limpeza, padronização e transformação de campos textuais. |
| `07--criar-mudar-apagar` | 07/12/2026 | Operações estruturais e de manutenção de dados (DDL/DML). |
| `08--ranqueamento+datas` | 08/12/2026 | Janelas de ordenação/faixas (`RANK`, `DENSE_RANK`, `ROW_NUMBER`, `NTILE`) e análise temporal. |

---

## 📌 Observações Técnicas

- **Convenções:** Nomes de colunas, tabelas e aliases em `snake_case`, comentários de granularidade e separação clara entre exploração e consolidação.
- **Ordem lógica de execução:** Em consultas com agregação ou classificação condicional, priorizam-se `CTE`s e pré-agregações para evitar duplicação de métricas e erros de referência a aliases.

---

*Material desenvolvido durante os estudos de SQL Server com foco em clareza analítica, código limpo e portfólio para Análise de Dados/BI.*