###############################################################################
# Reprodução das Figuras 1 a 4 do artigo "Índice de Condições Financeiras" (ICF)
#
# Arquivos necessários (mesma pasta do script ou ajuste os caminhos abaixo):
#   - Dados_consolidados.xlsx   -> Figuras 1, 2 e 3
#   - VAR.xlsx                  -> Figura 4 (impulso-resposta)
#
# Pacotes: readxl, dplyr, ggplot2, vars
#   install.packages(c("readxl", "dplyr", "ggplot2", "vars"))
###############################################################################

library(readxl)
library(dplyr)
library(ggplot2)

arq_dados <- "~/GitHub/Construcao_ICF_Economia_Brasileira/Database/Dados consolidados.xlsx"
arq_var   <- "~/GitHub/Construcao_ICF_Economia_Brasileira/Database/VAR.xlsx"

# Converte "2010M5" -> Date (2010-05-01)
periodo_para_data <- function(x) {
  ano <- as.integer(sub("M.*", "", x))
  mes <- as.integer(sub(".*M", "", x))
  as.Date(sprintf("%d-%02d-01", ano, mes))
}

# Tema comum (fundo branco, legenda embaixo, como no artigo)
tema_artigo <- theme_classic(base_size = 13) +
  theme(legend.position = "bottom",
        legend.title    = element_blank(),
        axis.title      = element_blank(),
        axis.line.y     = element_blank(),
        axis.ticks.y    = element_blank())

virgula <- function(d = 2) function(x) formatC(x, format = "f", digits = d, decimal.mark = ",")


###############################################################################
# FIGURA 1 – ICF oficial do BCB e proxy do ICF (diário, dez/2019 a dez/2021)
# Aba: "fci - bacen(projetado)", colunas J:L  -> data 1 | FCI | FCI-oficial
# Eixo esquerdo: FCI-oficial  (-2,5 a 1,5)
# Eixo direito : FCI (proxy)  (-4,0 a 2,0)
###############################################################################
fig1_raw <- read_excel(arq_dados, sheet = "fci - bacen(projetado)",
                       range = cell_cols("J:L"))
names(fig1_raw) <- c("data", "FCI", "FCI_oficial")
fig1 <- fig1_raw %>%
  filter(!is.na(data)) %>%
  mutate(data = as.Date(data))

# Transformação linear do eixo direito [-4, 2] para o esquerdo [-2,5, 1,5]
a1 <- (1.5 - (-2.5)) / (2 - (-4))      # = 2/3
b1 <- -2.5 - a1 * (-4)                 # = 1/6
dir_para_esq <- function(y) a1 * y + b1
esq_para_dir <- function(y) (y - b1) / a1

g1 <- ggplot(fig1, aes(x = data)) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  geom_line(aes(y = FCI_oficial, colour = "FCI-oficial"), linewidth = 1.3) +
  geom_line(aes(y = dir_para_esq(FCI), colour = "FCI"), linewidth = 0.8) +
  scale_colour_manual(values = c("FCI-oficial" = "grey75", "FCI" = "black"),
                      breaks = c("FCI-oficial", "FCI")) +
  coord_cartesian(ylim = c(-2.5, 1.5)) +
  scale_y_continuous(breaks = seq(-2.5, 1.5, 0.5),
                     labels = virgula(2),
                     sec.axis = sec_axis(esq_para_dir, breaks = seq(-4, 2, 2),
                                         labels = virgula(2))) +
  scale_x_date(breaks = as.Date(c("2019-12-01", "2020-06-01", "2020-12-01",
                                  "2021-06-01", "2021-12-01")),
               labels = c("dez-19", "jun-20", "dez-20", "jun-21", "dez-21")) +
  tema_artigo

ggsave("Figura1_FCI_oficial_vs_proxy.png", g1, width = 10, height = 5, dpi = 300)
ggsave("Image 1.eps", g1, width = 10, height = 5, dpi = 300)


###############################################################################
# Aba "comparação" – usada nas Figuras 2 e 3 (mensal, 2010M5 a 2021M9)
###############################################################################
# (nome da aba localizado por padrão, evitando problemas de acento/encoding)
aba_comp <- grep("^compara", excel_sheets(arq_dados), value = TRUE)[1]   # "comparação"
comp <- read_excel(arq_dados, sheet = aba_comp, range = cell_cols("A:M")) %>%
  filter(!is.na(data), grepl("^[0-9]{4}M[0-9]+$", data)) %>%
  mutate(data = periodo_para_data(data))
# Colunas I e J têm acento/espaço no nome: renomeia
names(comp)[9:10] <- c("FCI_bcb_proj", "FCI_oficial_mensal")


###############################################################################
# FIGURA 2 – Previsões: variável dependente observada vs valores ajustados
#   dlnibc    = Δ[Δln(IBC-Br)] observado (ver nota na seção de regressão abaixo)
#   bc_proj   = ajustado do modelo (2) – ICF do BCB projetado (2014M2 em diante)
#   prop_proj = ajustado do modelo (1) – ICF proposto (Indice3a)
###############################################################################
fig2 <- comp %>% dplyr::select(data, dlnibc, bc_proj, prop_proj)

g2 <- ggplot(fig2, aes(x = data)) +
  geom_line(aes(y = dlnibc,    colour = "dlnibc"),    linewidth = 0.8, na.rm = TRUE) +
  geom_line(aes(y = bc_proj,   colour = "bc_proj"),   linewidth = 1.1, na.rm = TRUE) +
  geom_line(aes(y = prop_proj, colour = "prop_proj"), linewidth = 1.1, na.rm = TRUE) +
  # scale_colour_manual(values = c(dlnibc = "#4472C4", bc_proj = "#ED7D31",prop_proj = "#A5A5A5"),
                      # breaks = c("dlnibc", "bc_proj", "prop_proj")) +
  scale_colour_manual(values   = c(dlnibc = "black",  bc_proj = "gray55", prop_proj = "gray25")) +
  scale_linetype_manual(values = c(dlnibc = "solid",  bc_proj = "dashed", prop_proj = "dotdash")) +
  coord_cartesian(ylim = c(-0.15, 0.15)) +   # não descarta picos fora da escala
  scale_y_continuous(breaks = seq(-0.15, 0.15, 0.05),
                     labels = virgula(2)) +
  tema_artigo +
  theme(axis.text.x = element_blank(), axis.ticks.x = element_blank(),
        axis.line.x = element_blank())

ggsave("Figura2_Previsoes.png", g2, width = 10, height = 4.5, dpi = 300)
ggsave("Image 2.eps", g2, width = 10, height = 4.5, dpi = 300)



library(tidyr)
library(dplyr)

rotulos <- c(dlnibc    = "IBC-Br observado (Δ ln)",
             bc_proj   = "Previsão – ICF do BCB",
             prop_proj = "Previsão – ICF proposto")

fig2_long <- fig2 |>
  dplyr::select(data, dlnibc, bc_proj, prop_proj) |>
  pivot_longer(-data, names_to = "serie", values_to = "valor") |>
  mutate(serie = factor(serie, levels = names(rotulos), labels = rotulos))

g2 <- ggplot(fig2_long, aes(x = data, y = valor)) +
  geom_hline(yintercept = 0, colour = "gray70", linewidth = 0.3) +
  geom_line(colour = "black", linewidth = 0.6, na.rm = TRUE) +
  facet_wrap(~ serie, ncol = 1) +            # escala y comum: permite comparar amplitudes
  coord_cartesian(ylim = c(-0.15, 0.15)) +   # não descarta picos fora da escala
  scale_y_continuous(breaks = seq(-0.15, 0.15, 0.05),
                     labels = virgula(2)) +
  labs(x = NULL, y = NULL) +
  tema_artigo +
  theme(strip.background = element_blank(),
        strip.text       = element_text(hjust = 0, face = "bold"),
        panel.spacing    = unit(0.8, "lines"),
        legend.position  = "none")

ggsave("Figura2-2_Previsoes.png", g2, width = 10, height = 4.5, dpi = 300)
ggsave("Image 2_2.eps", g2, width = 10, height = 4.5, dpi = 300)






# --- Recalcular bc_proj e prop_proj a partir da equação (8) ----------------
# ATENÇÃO: a coluna "dlnibc" da planilha NÃO é Δln(IBC-Br); é a 2ª diferença,
# Δ[Δln(IBC-Br)]. É com ela que os coeficientes da Tabela 4 são reproduzidos
# exatamente (−0,4799; 0,0027; −0,0040 e −0,4804; −0,0097; −0,0010).
#   prop_proj: regressor = Δ Indice3a (nível do índice, base 100)
#   bc_proj  : regressor = Δ "FCI- bacen_ proj (média)" (coluna I)
reg <- comp %>%
  arrange(data) %>%
  mutate(y        = c(NA, NA, diff(diff(log(IBC_BR)))),   # = coluna dlnibc
         y_l1     = lag(y),
         d_icf_l1 = lag(c(NA, diff(Indice3a))),
         d_bcb_l1 = lag(c(NA, diff(FCI_bcb_proj))))   # col. I
m1 <- lm(y ~ y_l1 + d_icf_l1, data = reg)   # Tabela 4, coluna (1)
m2 <- lm(y ~ y_l1 + d_bcb_l1, data = reg)   # Tabela 4, coluna (2)
print(round(coef(m1), 4)); print(round(coef(m2), 4))

# Conferência: ajustados == colunas prop_proj e bc_proj da planilha
reg$prop_proj_R <- predict(m1, newdata = reg)
reg$bc_proj_R   <- predict(m2, newdata = reg)
cat("Dif. máx. prop_proj:", max(abs(reg$prop_proj_R - reg$prop_proj), na.rm = TRUE), "\n")
cat("Dif. máx. bc_proj  :", max(abs(reg$bc_proj_R   - reg$bc_proj),   na.rm = TRUE), "\n")
# RMSE da Tabela 5: sqrt(mean(resid(m1)^2)); sqrt(mean(resid(m2)^2))
# Erros-padrão robustos (HC1, como "robust" do Stata):
# lmtest::coeftest(m1, vcov = sandwich::vcovHC(m1, type = "HC1"))


###############################################################################
# FIGURA 3 – Comparativo dos índices
#   Eixo esquerdo: Indice1 (metodologia BCB) e Indice2 (Azzoni & Latif)
#   Eixo direito : Indice3a (índice proposto, base 2010M5 = 100)
###############################################################################
fig3 <- comp %>% dplyr::select(data, Indice1, Indice2, Indice3a)

# Eixo direito [0, 300] -> eixo esquerdo [-2, 2,5]
a3 <- (2.5 - (-2)) / 300
dir3 <- function(y) a3 * y - 2
esq3 <- function(y) (y + 2) / a3

g3 <- ggplot(fig3, aes(x = data)) +
  geom_line(aes(y = Indice1,        colour = "Indice1",  linetype = "Indice1"),  linewidth = 1.1) +
  geom_line(aes(y = Indice2,        colour = "Indice2",  linetype = "Indice2"),  linewidth = 0.8) +
  geom_line(aes(y = dir3(Indice3a), colour = "Indice3a", linetype = "Indice3a"), linewidth = 1.2) +
  scale_colour_manual(name = NULL, values = c(Indice1 = "grey75", Indice2 = "grey30", Indice3a = "black")) +
  scale_linetype_manual(name = NULL, values = c(Indice1 = "solid", Indice2 = "dashed", Indice3a = "solid")) +
  coord_cartesian(ylim = c(-2, 2.5)) +
  scale_y_continuous(breaks = seq(-2, 2.5, 0.5),
                     labels = virgula(2),
                     sec.axis = sec_axis(esq3, breaks = seq(0, 300, 30))) +
  scale_x_date(breaks = seq(as.Date("2010-05-01"), as.Date("2021-09-01"), by = "14 months"),
               labels = function(d) paste0(format(d, "%Y"), "M", as.integer(format(d, "%m")))) +
  tema_artigo

ggsave("Figura3_Comparativo_indices.png", g3, width = 11, height = 5, dpi = 300)
ggsave("Image 3.eps", g3, width = 11, height = 5, dpi = 300)


###############################################################################
# FIGURA 4 – Impulso-resposta: choque de 1 d.p. no ICF (Indice3a) sobre o IBC-Br
# Aba "stata" do VAR.xlsx (Exportações e importações já em número-índice)
# Especificação (Seção 6.3, Tabela 6):
#   Endógenas (ordem de Cholesky): IBC-Br, Indice3a, Exportações, Importações, IPCA
#   Tratamento: ld1 (Δln) para as 4 primeiras; d1 (Δ) para o IPCA
#   Exógena: dummy covid (mar/2020 a set/2021) | VAR(3) | constante | 8 passos
#   Δln multiplicado por 100 -> resposta em pontos percentuais
###############################################################################
library(vars)

v <- read_excel(arq_var, sheet = "stata")
v$data <- periodo_para_data(v$data)
v <- v[order(v$data), ]

# Colunas da aba: data | IBC_BR | Indice3a | Exportações | importações | IPCA | covid | greve | crise_2016
names(v)[4:5] <- c("Exportacoes", "Importacoes")   # remove acentos

y <- data.frame(
  d_ibc  = 100 * diff(log(v$IBC_BR)),
  d_icf  = 100 * diff(log(v$Indice3a)),
  d_exp  = 100 * diff(log(v$Exportacoes)),
  d_imp  = 100 * diff(log(v$Importacoes)),
  d_ipca = diff(v$IPCA)
)
covid <- matrix(v$covid[-1], ncol = 1, dimnames = list(NULL, "covid"))

# Seleção de defasagens (artigo: HQ escolhe 3)
print(VARselect(y, lag.max = 8, type = "const", exogen = covid)$selection)

modelo_var <- VAR(y, p = 3, type = "const", exogen = covid)
print(roots(modelo_var))                         # estabilidade (< 1)
print(serial.test(modelo_var, lags.pt = 12))     # autocorrelação

# Causalidade de Granger do ICF sobre o IBC (Tabela 7, linha Indice3a)
# Em vars: causality(modelo_var, cause = "d_icf") testa ICF -> todas as demais;
# para o teste bivariado da Tabela 7 use um teste de Wald nos lags de d_icf
# na equação de d_ibc:
eq_ibc <- modelo_var$varresult$d_ibc
lags_icf <- grep("^d_icf\\.l", names(coef(eq_ibc)), value = TRUE)
R <- matrix(0, length(lags_icf), length(coef(eq_ibc)),
            dimnames = list(lags_icf, names(coef(eq_ibc))))
R[cbind(lags_icf, lags_icf)] <- 1
b <- coef(eq_ibc); V <- vcov(eq_ibc)
wald <- t(R %*% b) %*% solve(R %*% V %*% t(R)) %*% (R %*% b)
cat("Granger Indice3a -> IBC: chi2 =", round(wald, 3),
    " p =", round(pchisq(wald, length(lags_icf), lower.tail = FALSE), 3), "\n")

# Impulso-resposta ortogonalizada (Cholesky)
set.seed(123)
ir <- irf(modelo_var, impulse = "d_icf", response = "d_ibc",
          n.ahead = 8, ortho = TRUE, boot = TRUE, ci = 0.95, runs = 1000)

fig4 <- data.frame(step  = 0:8,
                   oirf  = ir$irf$d_icf[, "d_ibc"],
                   lower = ir$Lower$d_icf[, "d_ibc"],
                   upper = ir$Upper$d_icf[, "d_ibc"])
print(round(fig4, 3))

g4 <- ggplot(fig4, aes(x = step)) +
  geom_ribbon(aes(ymin = lower, ymax = upper), fill = "grey75") +
  geom_line(aes(y = oirf), colour = "black", linewidth = 0.6) +
  scale_x_continuous(breaks = seq(0, 8, 2)) +
  scale_y_continuous(breaks = seq(-0.5, 1, 0.5), labels = function(x) sub("^0\\.", ".", sub("^-0\\.", "-.", x))) +
  theme_bw(base_size = 13) +
  theme(panel.grid.major.x = element_blank(), panel.grid.minor = element_blank(),
        axis.title = element_blank())

ggsave("Figura4_IRF_ICF_IBC.png", g4, width = 8, height = 4, dpi = 300)
ggsave("image 4.eps", g4, width = 8, height = 4, dpi = 300)

