# ══════════════════════════════════════════════════════════════════════════════
#  global.R  —  Librerías, datos de ejemplo y funciones compartidas
#  Se carga automáticamente ANTES que ui.R y server.R
# ══════════════════════════════════════════════════════════════════════════════

# ─── Librerías ────────────────────────────────────────────────────────────────
# Instalar si faltan:
# install.packages(c("shiny","shinydashboard","shinyWidgets",
#                    "ggplot2","ggpubr","DT","dplyr","readxl"))

library(shiny)
library(shinydashboard)
library(shinyWidgets)
library(ggplot2)
library(ggpubr)
library(DT)
library(dplyr)
library(readxl)    # para .xlsx / .xls

# ─── Datos de ejemplo ─────────────────────────────────────────────────────────
EJEMPLOS <- list(
  medico = list(
    nombre_a = "Tratamiento",
    nombre_b = "Control",
    a = c(12.5, 15.3, 11.8, 14.2, 16.7, 13.1, 15.9, 12.0),
    b = c(9.2,  10.5,  8.7, 11.3,  9.8, 10.1,  8.3,  9.6)
  ),
  educativo = list(
    nombre_a = "Método A",
    nombre_b = "Método B",
    a = c(78, 85, 92, 76, 88, 95, 71, 83),
    b = c(65, 70, 68, 72, 75, 63, 69, 74)
  )
)

# ─── Función: leer CSV o XLSX ─────────────────────────────────────────────────
# Detecta el formato por extensión y devuelve un data.frame
leer_archivo <- function(path, nombre) {
  ext <- tolower(tools::file_ext(nombre))
  if (ext %in% c("xlsx", "xls")) {
    readxl::read_excel(path)
  } else {
    # Intentar detectar separador automáticamente
    linea1 <- readLines(path, n = 2, warn = FALSE)
    sep <- if (any(grepl(";", linea1))) ";" else ","
    read.csv(path, sep = sep, stringsAsFactors = FALSE)
  }
}

# ─── Función: detectar cuáles columnas son numéricas ─────────────────────────
cols_numericas <- function(df) {
  names(df)[sapply(df, function(x) is.numeric(x) || suppressWarnings(!any(is.na(as.numeric(x)))))]
}

# ─── Función: detectar cuáles columnas podrían ser de grupo (pocas categorías)
cols_grupo <- function(df) {
  names(df)[sapply(df, function(x) {
    n_uniq <- length(unique(x))
    n_uniq >= 2 && n_uniq <= 10
  })]
}
parsear_nums <- function(txt) {
  txt_limpio <- gsub("[\n\r\t]", ",", txt)
  partes     <- unlist(strsplit(txt_limpio, "[,;\\s]+"))
  nums       <- suppressWarnings(as.numeric(partes))
  nums[!is.na(nums)]
}

# ─── Función: calcular rangos con empates ─────────────────────────────────────
calcular_rangos <- function(a, b, nombre_a = "A", nombre_b = "B") {
  df <- data.frame(
    valor = c(a, b),
    grupo = c(rep(nombre_a, length(a)), rep(nombre_b, length(b)))
  ) %>%
    arrange(valor) %>%
    mutate(
      rango_bruto = row_number(),
      rango       = ave(rango_bruto, valor, FUN = mean)
    )
  df
}

# ─── Función: cálculo paso a paso (para la pestaña Teoría) ───────────────────
pasos_mw <- function(a, b, nombre_a = "A", nombre_b = "B") {
  n1 <- length(a); n2 <- length(b); N <- n1 + n2

  df_rangos <- calcular_rangos(a, b, nombre_a, nombre_b)
  R1 <- sum(df_rangos$rango[df_rangos$grupo == nombre_a])
  R2 <- sum(df_rangos$rango[df_rangos$grupo == nombre_b])

  U1 <- R1 - n1 * (n1 + 1) / 2
  U2 <- R2 - n2 * (n2 + 1) / 2
  U  <- min(U1, U2)

  mu_U <- n1 * n2 / 2

  # corrección empates
  tie_tbl <- table(df_rangos$valor)
  T_corr  <- sum(tie_tbl^3 - tie_tbl)

  #sigma_U <- sqrt(
  #  (n1 * n2 / 12) * ((N + 1) - T_corr / (N * (N - 1)))
  #)
  sigma_U <- sqrt((n1 * n2 * (n1 + n2 + 1)) / 12)

  z_val   <- (U - mu_U) / sigma_U
  p_valor <- 2 * pnorm(-abs(z_val))

  list(
    n1 = n1, n2 = n2, N = N,
    R1 = R1, R2 = R2,
    U1 = round(U1, 3), U2 = round(U2, 3), U = U,
    mu_U = mu_U,
    T_corr = T_corr,
    sigma_U = round(sigma_U, 4),
    z_val   = round(z_val, 4),
    p_valor = p_valor,
    df_rangos = df_rangos
  )
}

# ─── Función: generar código R reproducible ───────────────────────────────────
generar_codigo_r <- function(a, b, nombre_a, nombre_b, alternativa, alpha) {
  na <- gsub(" ", "_", nombre_a)
  nb <- gsub(" ", "_", nombre_b)
  paste0(
    "# ── Datos ──────────────────────────────────────────────\n",
    na, " <- c(", paste(a, collapse = ", "), ")\n",
    nb, " <- c(", paste(b, collapse = ", "), ")\n\n",
    "# ── Estadísticos descriptivos ───────────────────────────\n",
    "tapply(\n",
    "  c(", na, ", ", nb, "),\n",
    "  rep(c('", nombre_a, "','", nombre_b, "'), c(", length(a), ",", length(b), ")),\n",
    "  function(x) round(c(n=length(x), media=mean(x),\n",
    "                       mediana=median(x), sd=sd(x)), 3)\n",
    ")\n\n",
    "# ── Prueba Mann-Whitney U ───────────────────────────────\n",
    "resultado <- wilcox.test(\n",
    "  ", na, ", ", nb, ",\n",
    "  alternative = '", alternativa, "',\n",
    "  exact   = FALSE,   # aprox. normal (recomendado n > 10)\n",
    "  correct = TRUE     # corrección de continuidad\n",
    ")\n",
    "print(resultado)\n\n",
    "# ── Tamaño del efecto r = z / sqrt(N) ──────────────────\n",
    "library(rstatix)\n",
    "datos <- data.frame(\n",
    "  valor = c(", na, ", ", nb, "),\n",
    "  grupo = rep(c('", nombre_a, "','", nombre_b, "'),\n",
    "              c(", length(a), ", ", length(b), "))\n",
    ")\n",
    "wilcox_effsize(datos, valor ~ grupo)\n\n",
    "# ── Visualización ───────────────────────────────────────\n",
    "library(ggpubr)\n",
    "ggboxplot(datos, x='grupo', y='valor', fill='grupo',\n",
    "          palette = 'jco', add = 'jitter') +\n",
    "  stat_compare_means(\n",
    "    method       = 'wilcox.test',\n",
    "    comparisons  = list(c('", nombre_a, "', '", nombre_b, "')),\n",
    "    label        = 'p.format'\n",
    "  ) +\n",
    "  labs(title = 'Mann-Whitney U  (", nombre_a, " vs ", nombre_b, ")',\n",
    "       x = '', y = 'Valor')\n"
  )
}
