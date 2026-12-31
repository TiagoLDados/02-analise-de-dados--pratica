-- ============================================================================
-- PORTFOLIO DE BI / POWER BI - MODELOS DE FUNCOES E EXPRESSOES DAX
-- Projeto: Vendinha CBAS (Loja Física vs. Delivery)
-- Observação: Em regiões com separador ";" no DAX, ajuste virgulas conforme o padrão.
-- ============================================================================


-- ----------------------------------------------------------------------------
-- 1. AGREGACOES BASICAS (SUM, AVERAGE, MIN, MAX)
-- ----------------------------------------------------------------------------

Total Vendas = SUM(Caderneta[Valor Total])
-- Objetivo: Faturamento total bruto da coluna Valor Total.

Total Quantidade = SUM(Caderneta[Quantidade])
-- Objetivo: Soma total de itens vendidos.

Media Valor Unitario D = AVERAGE(Caderneta[Valor Total])
-- Objetivo: Media simples da coluna Valor Total (revisar se o ideal e usar Valor unitario).

Menor Preco D = MIN(Caderneta[Valor])
-- Objetivo: Menor preco unitario registrado.

Maior Preco D = MAX(Caderneta[Valor])
-- Objetivo: Maior preco unitario registrado.


-- ----------------------------------------------------------------------------
-- 2. ITERADORES (SUMX, AVERAGEX)
-- ----------------------------------------------------------------------------

Total Vendas 2 = SUMX(Caderneta, Caderneta[Quantidade] * Caderneta[Valor])
-- Objetivo: Calcula linha a linha (Quantidade x Valor) e soma no contexto do visual.

Media Vendas D = AVERAGEX(Caderneta, Caderneta[Quantidade] * Caderneta[Valor])
-- Objetivo: Media do resultado linha a linha (Quantidade x Valor).


-- ----------------------------------------------------------------------------
-- 3. CONDICIONAIS E REGRAS DE NEGOCIO (IF, SWITCH, ISINSCOPE)
-- ----------------------------------------------------------------------------

Cor Quantidade = IF([Total Quantidade] < 4, BLANK(), "#1E40AF")
-- Objetivo: Retorna cor HEX para formatacao condicional (usar "Valor do campo").

Valor Liq D =
SWITCH(
    TRUE(),
    SELECTEDVALUE(Caderneta[Produto]) = "Feijao",   [Total Vendas] * 0.96,
    SELECTEDVALUE(Caderneta[Produto]) = "Manteiga", [Total Vendas] * 0.94,
    SELECTEDVALUE(Caderneta[Produto]) = "Leite",    [Total Vendas] * 0.97,
    [Total Vendas] * 0.98
)
-- Objetivo: Valor liquido estimado por categoria/produto (descontos de 4%, 6%, 3% e 2%).

Prioridade =
SWITCH(
    CadernetaExtendida[Nome],
    "Ouro",   1,
    "Prata",  2,
    "Bronze", 3,
    BLANK()
)
-- Objetivo: Mapeia classificacao textual para ordem numerica.

Media Valores de Produtos Unitarios D =
IF(
    ISINSCOPE(CadernetaExtendida[Produto]),
    AVERAGE(CadernetaExtendida[Valor])
)
-- Objetivo: Exibe a media apenas no nivel de escopo de Produto (evita ruido no total).


-- ----------------------------------------------------------------------------
-- 4. CONTEXTO DE FILTRO E PARTICIPACAO (ALL, ALLSELECTED, ALLEXCEPT, DIVIDE)
-- ----------------------------------------------------------------------------

All Total Vendas = SUMX(ALL(Caderneta), Caderneta[Quantidade] * Caderneta[Valor])
-- Objetivo: Base fixa ignorando filtros da tabela (util para % do total geral).

%Vendas = DIVIDE([Total Vendas], [All Total Vendas], 0)
-- Objetivo: Participacao percentual sobre o total geral.

AllSelected Total Vendas = SUMX(ALLSELECTED(Caderneta), Caderneta[Quantidade] * Caderneta[Valor])
-- Objetivo: Base respeitando filtros externos/slicers, mas ignorando o detalhe da linha.

%AllSelected Produtos = DIVIDE([Total Vendas], [AllSelected Total Vendas], 0)
-- Objetivo: Participacao percentual dentro do recorte selecionado.

ALLN =
CALCULATE(
    [Total Vendas],
    ALLEXCEPT(Caderneta, Caderneta[Nome])
)
-- Objetivo: Remove filtros da tabela, mantendo apenas o filtro de Caderneta[Nome].


-- ----------------------------------------------------------------------------
-- 5. RANKING DINAMICO E TOP N (TOPN, KEEPFILTERS, COALESCE)
-- ----------------------------------------------------------------------------
-- Como usar com Slicer:
-- 1. Criar parametro numerico (Modelagem > Novo Parametro > Intervalo Numerico).
-- 2. Aplicar medida de filtro no painel Filtros do visual (ex.: igual a 1).

Filtro TOP-PR =
VAR Limite = COALESCE([Valor TOP-PR], 10)
RETURN
    IF([Rank Din D] <= Limite, 1, 0)
-- Objetivo: Flag (1/0) para filtrar visuais conforme o limite selecionado.

TOP 10 =
VAR vTop = SELECTEDVALUE('TOP-PR'[TOP-PR], 10)
VAR TabelaTop =
    TOPN(
        vTop,
        ALLSELECTED(CadernetaExtendida[Produto]),
        [Faturamento],
        DESC
    )
RETURN
    CALCULATE(
        [Faturamento],
        KEEPFILTERS(TabelaTop)
    )
-- Objetivo: Faturamento restrito aos TOP N produtos (Loja Fisica).

Vendas TOP-PR por Cliente =
VAR Limite = COALESCE([Valor TOP-PR], 10)
VAR TopProdutos =
    TOPN(
        Limite,
        ALLSELECTED(Caderneta[Produto]),
        [Total Vendas],
        DESC
    )
RETURN
    CALCULATE(
        [Total Vendas],
        KEEPFILTERS(TopProdutos)
    )
-- Objetivo: Vendas filtradas pelos TOP N produtos do canal Delivery.


-- ----------------------------------------------------------------------------
-- 6. INTELIGENCIA TEMPORAL E CALENDARIO
-- ----------------------------------------------------------------------------
-- Criacao de tabela calendario (Nova Tabela / DAX):
-- dCalendario = CALENDAR(DATE(YEAR([Data Inicio]), 1, 1), DATE(YEAR([Data Final]), 12, 31))
-- Alternativa automatica: dCalendarioAuto = CALENDARAUTO()

Ano = YEAR('dCalendario'[Date])
-- Objetivo: Extrai o ano da data.

Mes = MONTH('dCalendario'[Date])
-- Objetivo: Extrai o numero do mes.

Nome do Mes = FORMAT('dCalendario'[Date], "mmm")
-- Objetivo: Nome abreviado do mes para ordenacao/rotulos.

Vendas Dia Anterior =
CALCULATE(
    [Total Vendas],
    PREVIOUSDAY('Calendario'[Date])
)
-- Objetivo: Comparativo com o dia anterior.

Vendas Mes Anterior D =
CALCULATE(
    [Total Vendas],
    DATEADD('Calendario'[Date], -1, MONTH)
)
-- Objetivo: Comparativo com o mes anterior.

Vendas Acumuladas D =
CALCULATE(
    [Faturamento],
    DATESYTD('Calendario'[Date])
)
-- Objetivo: Acumulado no ano (YTD).

Acumulado Total D =
CALCULATE(
    [Faturamento],
    FILTER(
        ALL('Calendario'),
        'Calendario'[Date] <= MAX('Calendario'[Date])
    )
)
-- Objetivo: Acumulado continuo ao longo de todo o periodo.

Total Ano Anterior D =
CALCULATE(
    [Faturamento],
    SAMEPERIODLASTYEAR('Calendario'[Date])
)
-- Objetivo: Comparativo mesmo periodo do ano anterior (YoY).

Diferenca Anos D = DATEDIFF([Data Inicio], [Data Final], YEAR)
-- Objetivo: Diferenca em anos entre duas datas.