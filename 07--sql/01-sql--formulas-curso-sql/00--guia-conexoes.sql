# GUIA DE CONEXÕES — EXCEL, SQL SERVER (SSMS) E POWER BI
> **Objetivo:** Documento de referência para conectar bases de dados SQL Server ao Excel e ao Power BI, bem como importar planilhas Excel para o SQL Server.

---

## 01. VÍNCULO DO EXCEL COM BANCO DE DADOS SQL SERVER

### Passo a passo de conexão
1. No Excel, vá até a guia **Dados** > **Obter Dados** > **De Banco de Dados** > **De Banco de Dados do SQL Server**.
2. Em **Servidor**, informe o nome da instância do SQL Server (geralmente o primeiro nome exibido no **Pesquisador de Objetos** à esquerda no SSMS, ou o nome visível nas propriedades do servidor).
3. Em **Banco de Dados** (opcional na tela inicial, mas recomendado), informe o nome do banco de dados de destino.
4. Em **Instrução SQL** (opcional; exige o nome do banco de dados), você pode colar uma `QUERY` já testada no SSMS para trazer apenas as colunas e linhas necessárias.
5. Na janela **Navegador**, selecione o banco de dados, a tabela, a visualização (`VIEW`) ou o resultado da consulta, e clique em **Transformar Dados** (para abrir o Power Query) ou **Carregar**.

### Mesclagem de consultas no Power Query (`JOIN`)
1. Na guia **Dados** do Power Query / Editor de Consultas, vá em **Combinar Consultas** > **Mesclar**.
2. Selecione a **tabela principal** e a **tabela complementar**.
3. Clique na **coluna comum** (chave de ligação) em ambas as tabelas.
4. Escolha o tipo de junção — por exemplo, **Externa Esquerda** (`Left Outer Join`, equivalente ao `LEFT JOIN` no SQL: mantém todos os registros da consulta principal e traz os correspondentes da complementar).
5. Confira o indicativo de correspondência (quando as chaves casam) e expanda apenas as colunas desejadas da tabela complementar.

### Atualização com Macro (VBA)
* Para evitar navegar até o botão **Atualizar Tudo** toda vez que os dados mudarem, você pode gravar ou escrever uma macro simples no Excel (ex.: `ActiveWorkbook.RefreshAll`) e associá-la a um botão na planilha.

---

## 02. CRIAR BANCO DE DADOS E IMPORTAR EXCEL NO SQL SERVER (SSMS)

### Parte A — Criar um novo banco de dados no SSMS
1. No **Pesquisador de Objetos** (barra lateral esquerda), clique com o botão direito na pasta **Bancos de Dados** (`Databases`).
2. Clique em **Novo Banco de Dados...** (`New Database...`).
3. Na janela **Novo Banco de Dados**, digite o **Nome do banco de dados** (evite espaços e caracteres especiais; prefira `snake_case`, ex.: `projeto_conglomerado`).
4. Clique em **OK** para criar o banco.
5. Pressione **F5** ou clique com o botão direito em **Bancos de Dados** > **Atualizar** (`Refresh`) para visualizar o novo banco na árvore.
6. Se precisar padronizar ou limpar os dados após a carga, abra uma nova janela de consulta (`New Query`) e trate com scripts SQL (`TRIM`, `CAST`, `COALESCE`, etc.).

### Parte B — Importar planilha Excel para o SQL Server
1. No **Pesquisador de Objetos**, clique com o botão direito no **banco de dados de destino** > **Tarefas** (`Tasks`) > **Importar Dados...** (`Import Data...`).
2. Na tela de origem (**Fonte de Dados**), selecione **Microsoft Excel**.
3. Em **Caminho do arquivo do Excel** (`Excel file path`), localize o arquivo no computador.
   * *Observação prática:* dependendo do driver instalado na máquina, arquivos `.xls` (formato Excel 97–2003) ou `.xlsx` podem exigir atenção à versão do provedor selecionado no assistente.
4. Avance em **Avançar** (`Next`) até a tela de **Destino** (`Destination`).
5. Em **Destino**, selecione o provedor **SQL Server** (ex.: *SQL Server Native Client* ou *Microsoft OLE DB Driver for SQL Server*), informe o **Servidor**, escolha a autenticação (Windows ou SQL Server com usuário/senha, se aplicável) e confirme o **Banco de Dados** de destino.
6. Escolha a opção de copiar dados de uma ou mais tabelas/exibições (primeira opção) e avance.
7. Marque as abas/tabelas desejadas.
   * *Atenção ao `$` e à tabela de destino:* no assistente do Excel, os nomes de planilha costumam aparecer com `$` no final (ex.: `Planilha1$`). Ao definir o nome da tabela de destino no SQL Server, remova o `$` e padronize o nome (ex.: `vendas_brutas`).
8. Revise as etapas e clique em **Avançar** até **Concluir** (`Finish`) para executar a importação.

---

## 03. VÍNCULO DO POWER BI COM BANCO DE DADOS SQL SERVER

### Passo a passo de conexão
1. No Power BI Desktop, na guia **Página Inicial**, clique em **Obter Dados** > **SQL Server**.
2. Informe o **Servidor** (o mesmo nome exibido no topo da barra lateral esquerda do SSMS ou nas propriedades do servidor).
3. É recomendável preencher também o **Banco de Dados** (especialmente quando você vai usar uma consulta SQL nativa ou quer filtrar o escopo logo na entrada).
4. Em **Opções avançadas**, você pode colar uma **Instrução SQL** para trazer apenas os dados já filtrados/preparados do banco.
5. Escolha o **Modo de Conectividade de Dados**:
   * **Importar (`Import`):** carrega uma cópia dos dados para a memória/modelo do Power BI. Em geral é a opção recomendada para análises, relatórios e dashboards mais fluidos, pois o **DirectQuery** (atualização direta na origem a cada interação) pode deixar o relatório mais lento e sobrecarregar o servidor dependendo do volume e das fórmulas.
6. Na janela **Navegador**, marque as tabelas desejadas e clique em **Transformar Dados** para realizar limpezas, tipagens e ajustes no **Power Query** antes de carregar o modelo.