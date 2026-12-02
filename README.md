# Construção de um Índice de Condições Financeiras para a Economia Brasileira

**Repositório de dados, códigos e material suplementar do artigo**

Este repositório reúne os dados, os códigos e o material suplementar necessários para reproduzir os resultados do artigo *Construção de um Índice de Condições Financeiras para a Economia Brasileira*, aceito para publicação na revista **Economia Aplicada** (*Brazilian Journal of Applied Economics*, FEA-RP/USP).

> *Construction of a Financial Conditions Index for the Brazilian Economy*

---

## Sumário

- [Resumo do artigo](#resumo-do-artigo)
- [Autores](#autores)
- [Estrutura do repositório](#estrutura-do-repositório)
- [Descrição dos arquivos](#descrição-dos-arquivos)
- [Dados](#dados)
- [Estimações em Stata](#estimações-em-stata)
- [Correspondência entre artigo e repositório](#correspondência-entre-artigo-e-repositório)
- [Requisitos de software](#requisitos-de-software)
- [Licença](#licença)
- [Como citar](#como-citar)

---

## Resumo do artigo

A crise norte-americana de 2008 reforçou a magnitude da influência que as condições financeiras exercem sobre as economias globais. O artigo constrói um Índice de Condições Financeiras (ICF) para o Brasil com capacidade de explicar a atividade econômica brasileira. O ICF utiliza dados mensais de **maio de 2010 a setembro de 2021** e recorre à **análise de componentes principais**, captando agregados monetários, crédito, custo de oportunidade, mercado de capitais, setor externo e preços.

Principais resultados:

- O ICF proposto apresenta **erro de previsão menor** que o da metodologia do indicador oficial do Banco Central do Brasil (BCB).
- Em um modelo **VAR(3)**, há **causalidade de Granger** do ICF para a atividade econômica medida pelo IBC-Br.
- A análise de **impulso-resposta** sugere que esse impacto é sutil.

**Palavras-chave:** Índice de Condições Financeiras; Análise de Componentes Principais; Atividade Econômica; Vetores Autorregressivos.
**Classificação JEL:** E44, C43, C32.

---

## Autores

| Autor | Filiação | ORCID |
|---|---|---|
| Marcelo Kfoury Muinhos | Insper | [0000-0002-0441-4249](https://orcid.org/0000-0002-0441-4249) |
| Bruno Tebaldi de Queiroz Barbosa | Escola de Economia de São Paulo (EESP-FGV) | [0000-0001-9638-5651](https://orcid.org/0000-0001-9638-5651) |
| Lucas Pires Ferreira | Barclays Investment Bank - New York | — |

---

## Estrutura do repositório

```
Construcao_ICF_Economia_Brasileira/
├── README.md                     # Este arquivo
├── LICENSE.md                    # Licença MIT
├── .gitignore
│
├── Code/                         # Logs de estimação no Stata (.smcl)
│   ├── fatores.smcl              # Construção dos índices (padronização, PCA, ponderação)
│   ├── projecao.smcl             # Modelos de projeção da atividade (Tabelas 4 e 5)
│   └── var.smcl                  # Modelo VAR e pós-estimação (Tabelas 7 e 8, Figura 4)
│
├── Database/                     # Bases de dados
│   ├── Dados consolidados.xlsx   # Base principal: séries, tratamentos e índices
│   ├── Series mestrado.xlsx      # Séries brutas complementares
│   └── VAR.xlsx                  # Base do modelo VAR
│
├── Images/                       # Figuras do artigo
│   ├── Figura1_FCI_oficial_vs_proxy.png   ├── Image 1.eps
│   ├── Figura2_Previsoes.png              ├── Image 2.eps
│   ├── Figura2-2_Previsoes.png            ├── Image 2_2.eps
│   ├── Figura3_Comparativo_indices.png    ├── Image 3.eps
│   └── Figura4_IRF_ICF_IBC.png            └── image 4.eps
│
├── scripts/
│   └── figuras_ICF.R             # Reprodução das Figuras 1 a 4 e checagens em R
│
└── Suplementar/                  # Material suplementar do artigo
    ├── Material Suplementar.pdf  # Apêndices A, B e C do artigo
    ├── ICF_tabelas.xlsx          # Tabelas 1 a 8 do artigo em Excel
    ├── referencias.bib           # Referências bibliográficas (BibTeX)
    └── Versao inicial Construcao  ICF Brasil.docx   # Versão inicial (pré-publicação) do texto
```

---

## Descrição dos arquivos

### `Code/` — Estimações em Stata

Os arquivos `.smcl` são **logs de sessão do Stata**. Eles registram os comandos executados e as saídas de cada estimação. Para abri-los, use `File > View` no Stata ou converta para texto com `translate arquivo.smcl arquivo.log`.

| Arquivo | Conteúdo |
|---|---|
| `fatores.smcl` | Preparação dos dados (datas mensais, `tsset`), padronização das variáveis em escores Z, análise de componentes principais por grupo e cálculo dos índices (Índices 1, 2 e 3a). |
| `projecao.smcl` | Modelos de projeção da variação do IBC-Br com o ICF proposto e com o ICF do BCB (Tabelas 4 e 5). |
| `var.smcl` | Importação de `VAR.xlsx` (aba `stata`), teste de exclusão das *dummies*, seleção de defasagens, VAR(3), testes de estabilidade e de autocorrelação (LM), causalidade de Granger, decomposição da variância e funções impulso-resposta. |

> **Nota:** os logs contêm caminhos de diretório da máquina onde foram gerados (`C:\Users\...`). Para reexecutar os comandos, extraia-os do log e ajuste os caminhos para a sua máquina.

### `Database/` — Bases de dados

**`Dados consolidados.xlsx`** é a base principal do artigo. Suas abas são:

| Aba | Conteúdo |
|---|---|
| `variaveis` | Dicionário das 26 séries: descrição, mensuração, ajuste aplicado, grupo, fonte e sigla (Tabela 2 do artigo). |
| `dados` | Séries brutas mensais (maio/2010 a setembro/2021). |
| `deflacionado` | Séries deflacionadas pelo IPCA ou pelo CPI dos EUA. |
| `ajuste_SA` | Séries com ajuste sazonal (X-12 ARIMA multiplicativo). |
| `IV` | Cargas dos fatores 1 a 5 (matriz rotacionada do Stata), peso de cada variável no índice (`IV`) e unicidades. |
| `Indice` | Séries transformadas em número-índice (base maio/2010 = 100) e índices construídos. |
| `Indice_z` | Séries padronizadas em escores Z, usadas no índice alternativo `IV_z` (Apêndice A). |
| `comparação` | Série mensal de todos os índices (`IV_z`, `Indice1`, `Indice1a`, `Indice2`, `Indice2a`, `Indice3a`), IBC-Br, ICF do BCB e valores projetados (Figuras 2 e 3; Tabelas 4 e 5). Traz também a definição de cada índice. |
| `comparação (2)` | Os mesmos índices a partir de fevereiro de 2014, junto com a média mensal do ICF do BCB (base da segunda matriz do Apêndice B). |
| `fci - bacen(projetado)` | Proxy diária do ICF do BCB a partir de fev/2014, com média móvel de 4 semanas, e ICF oficial a partir de dez/2019 (Figura 1). |

**`VAR.xlsx`** traz as variáveis do modelo VAR:

| Aba | Conteúdo |
|---|---|
| `dados brutos` | Séries originais de IBC-Br, Índice 3a, exportações, importações e IPCA, e os índices de preços de exportação e importação (média 2018 = 100) usados para deflacioná-las. |
| `stata` | Base pronta para estimação: `data`, `IBC_BR`, `Indice3a`, `Exportações`, `importações`, `IPCA`, e as *dummies* `covid`, `greve` e `crise_2016`. |

**`Series mestrado.xlsx`** reúne séries complementares coletadas na pesquisa: CRB Commodities, WTI, CPI Brasil, INPC, PTAX, desemprego (PNAD), *spread* de crédito (ICC), PMI industrial, Baltic Dry Index, IMOB, DXY e S&P 500.

#### Definição dos índices

| Índice | Definição |
|---|---|
| `Indice1` | Replicação da metodologia do BCB (2020): um componente principal por grupo e, depois, um novo componente extraído dos componentes dos grupos (rotação varimax). |
| `Indice1a` | Igual ao `Indice1`, com escores calculados pelo método de Bartlett. |
| `Indice2` | Metodologia de Azzoni e Latif (2000): extração de *n* componentes sem agrupamento, ponderados pela parcela da variância explicada (matriz rotacionada). |
| `Indice2a` | Igual ao `Indice2`, com escores pelo método de Bartlett. |
| `Indice3a` | **ICF proposto no artigo** (base maio/2010 = 100). |
| `IV_z` | Mesmos pesos do `Indice3a`, aplicados às variáveis em escores Z em vez de base 100 (Apêndice A). |
| `dlnibc` | Variável dependente das Tabelas 4 e 5, construída a partir do IBC-Br. Veja a nota no script `figuras_ICF.R` sobre sua definição exata. |
| `bc_proj`, `prop_proj` | Valores ajustados dos modelos de projeção com o ICF do BCB e com o ICF proposto, respectivamente. |

### `Images/` — Figuras

Cada figura está disponível em `.png` (300 dpi, para visualização) e em `.eps` (vetorial, como submetida à revista). Os arquivos são gerados pelo script `scripts/figuras_ICF.R`.

| Figura do artigo | PNG | EPS |
|---|---|---|
| Figura 1 – ICF oficial do BCB × proxy (dez/2019 a dez/2021) | `Figura1_FCI_oficial_vs_proxy.png` | `Image 1.eps` |
| Figura 2 – Previsões da atividade econômica | `Figura2_Previsoes.png` | `Image 2.eps` |
| Figura 2 (versão alternativa, em painéis) | `Figura2-2_Previsoes.png` | `Image 2_2.eps` |
| Figura 3 – Comparativo dos Índices 1, 2 e 3a | `Figura3_Comparativo_indices.png` | `Image 3.eps` |
| Figura 4 – Impulso-resposta: choque no ICF sobre o IBC-Br | `Figura4_IRF_ICF_IBC.png` | `image 4.eps` |

### `scripts/` — Código em R

`figuras_ICF.R` reproduz as quatro figuras do artigo a partir das planilhas em `Database/`. O script também faz três checagens:

- reestima os modelos da **Tabela 4** e confere os valores ajustados com as colunas `prop_proj` e `bc_proj` da planilha;
- reestima o **VAR(3)** com o pacote `vars`, com seleção de defasagens, raízes do polinômio característico e teste de autocorrelação;
- recalcula o **teste de Granger** do ICF sobre o IBC-Br (Tabela 7) e a **função impulso-resposta** com intervalo de confiança de 95% por *bootstrap* (Figura 4).

### `Suplementar/` — Material suplementar

| Arquivo | Conteúdo |
|---|---|
| `Material Suplementar.pdf` | **Apêndice A**: validação da adoção da base 100. **Apêndice B**: matrizes de correlação entre os índices e o ICF do BCB. **Apêndice C**: construção, validação e pós-estimação do VAR (teste das *dummies*, critérios de informação, coeficientes das cinco equações, estabilidade, teste LM, Granger, decomposição da variância e as 25 funções impulso-resposta). |
| `ICF_tabelas.xlsx` | Tabelas 1 a 8 do artigo, uma por aba. |
| `referencias.bib` | Referências bibliográficas do artigo em BibTeX. |
| `Versao inicial Construcao  ICF Brasil.docx` | Versão inicial do texto, anterior à revisão e à editoração da revista. A versão de referência é a publicada na *Economia Aplicada*. |

---

## Dados

- **Período:** maio de 2010 a setembro de 2021 (137 observações mensais).
- **Número de séries:** 26, em seis grupos: agregados monetários, crédito, custo de oportunidade, mercado de capitais, setor externo e preços.
- **Fontes:** Instituto Brasileiro de Geografia e Estatística (IBGE), Banco Central do Brasil (BCB), Economática e Yahoo Finance.

---

## Estimações em Stata

Os comandos de cada etapa estão nos logs da pasta `Code/`. A ordem de execução é:

1. `fatores.smcl`: construção dos índices, a partir de `Database/Dados consolidados.xlsx`;
2. `projecao.smcl`: modelos de projeção (Tabelas 4 e 5);
3. `var.smcl`: modelo VAR e pós-estimação, a partir de `Database/VAR.xlsx`, aba `stata`.

---

## Correspondência entre artigo e repositório

| Elemento do artigo | Onde encontrar |
|---|---|
| Tabela 1 – Grupos e pesos do ICF do BCB | `Suplementar/ICF_tabelas.xlsx` (aba `Tabela 1`) |
| Tabela 2 – Séries e tratamentos | `Database/Dados consolidados.xlsx` (aba `variaveis`); `ICF_tabelas.xlsx` |
| Tabela 3 – Índices comparados | `ICF_tabelas.xlsx` (aba `Tabela 3`) |
| Tabelas 4 e 5 – Projeção e RMSE | `Code/projecao.smcl`; `scripts/figuras_ICF.R`; aba `comparação` |
| Tabela 6 – Variáveis do VAR | `Database/VAR.xlsx`; `ICF_tabelas.xlsx` |
| Tabela 7 – Causalidade de Granger | `Code/var.smcl`; `scripts/figuras_ICF.R`; Apêndice C |
| Tabela 8 – Decomposição da variância | `Code/var.smcl`; Apêndice C |
| Figuras 1 a 4 | `Images/`; `scripts/figuras_ICF.R` |
| Justificativa da base 100 | `Suplementar/Material Suplementar.pdf` (Apêndice A) |
| Correlações com o ICF do BCB | `Suplementar/Material Suplementar.pdf` (Apêndice B) |
| VAR completo e diagnósticos | `Suplementar/Material Suplementar.pdf` (Apêndice C) |

---

## Requisitos de software

| Software | Uso | Versão testada |
|---|---|---|
| R (≥ 4.1) | Figuras e checagens | pacotes `readxl`, `dplyr`, `tidyr`, `ggplot2`, `vars` |
| Stata | Estimações originais | logs gerados em 2022 |
| Excel ou LibreOffice | Leitura das bases | — |

---

## Licença

Os **códigos** deste repositório estão sob a [Licença MIT](LICENSE.md). Os **dados** de terceiros (BCB, IBGE, Economática, Yahoo Finance) seguem os termos de uso de suas fontes originais. O texto do artigo publicado está sujeito aos direitos cedidos à revista *Economia Aplicada*.

---

## Como citar

Se você usar dados, códigos ou materiais deste repositório, cite-o da seguinte forma:

> Barbosa, B. T. Q. (2025). *Construção de um Índice de Condições Financeiras para a Economia Brasileira: dados, códigos e material suplementar*. Repositório GitHub. https://github.com/btebaldi/Construcao_ICF_Economia_Brasileira

```bibtex
@misc{barbosa2025repositorioICF,
  author       = {Barbosa, Bruno Tebaldi de Queiroz},
  title        = {Construção de um Índice de Condições Financeiras para a Economia Brasileira:
                  dados, códigos e material suplementar},
  year         = {2025},
  publisher    = {GitHub},
  howpublished = {\url{https://github.com/btebaldi/Construcao_ICF_Economia_Brasileira}},
  url          = {https://github.com/btebaldi/Construcao_ICF_Economia_Brasileira},
  note         = {Repositório de replicação. Acesso em: [data]}
}
```
