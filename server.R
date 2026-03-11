# ══════════════════════════════════════════════════════════════════════════════
#  server.R  —  Lógica del servidor
# ══════════════════════════════════════════════════════════════════════════════

function(input, output, session) {

  # ── 1. CARGAR EJEMPLOS ──────────────────────────────────────────────────────
  observeEvent(input$ej_medico, {
    ej <- EJEMPLOS$medico
    updateTextInput(session, "nombre_a", value = ej$nombre_a)
    updateTextInput(session, "nombre_b", value = ej$nombre_b)
    updateTextAreaInput(session, "datos_a", value = paste(ej$a, collapse = ", "))
    updateTextAreaInput(session, "datos_b", value = paste(ej$b, collapse = ", "))
  })

  observeEvent(input$ej_educativo, {
    ej <- EJEMPLOS$educativo
    updateTextInput(session, "nombre_a", value = ej$nombre_a)
    updateTextInput(session, "nombre_b", value = ej$nombre_b)
    updateTextAreaInput(session, "datos_a", value = paste(ej$a, collapse = ", "))
    updateTextAreaInput(session, "datos_b", value = paste(ej$b, collapse = ", "))
  })

  # ── 2. CARGA DE ARCHIVO (CSV / XLSX) ────────────────────────────────────────

  arch_df <- reactive({
    req(input$arch_file)
    tryCatch(
      leer_archivo(input$arch_file$datapath, input$arch_file$name),
      error = function(e) NULL
    )
  })

  # Badge de formato detectado
  output$arch_formato_ui <- renderUI({
    req(input$arch_file)
    ext <- tolower(tools::file_ext(input$arch_file$name))
    color <- switch(ext, xlsx = "#27ae60", xls = "#27ae60", csv = "#2980b9", "#888")
    label <- toupper(ext)
    df <- arch_df()
    filas <- if (!is.null(df)) nrow(df) else "?"
    cols  <- if (!is.null(df)) ncol(df) else "?"
    div(
      span(style = paste0("background:", color, "; color:#fff; padding:3px 10px;",
                          "border-radius:4px; font-size:12px; font-weight:700;"), label),
      span(style = "font-size:12px; color:#555; margin-left:8px;",
           sprintf(" %s filas × %s columnas", filas, cols))
    )
  })

  # Preview de primeras filas
  output$arch_preview_ui <- renderUI({
    df <- arch_df()
    if (is.null(df)) return(NULL)
    tagList(
      h5(icon("table"), " Vista previa (primeras 5 filas):"),
      div(style = "overflow-x:auto; font-size:12px;",
        renderTable({ head(df, 5) }, striped = TRUE, bordered = TRUE,
                    hover = TRUE, spacing = "xs")
      )
    )
  })

  # Selectores de columnas (valor y grupo)
  output$arch_cols_ui <- renderUI({
    df <- arch_df()
    req(!is.null(df))
    todas   <- names(df)
    num_col <- cols_numericas(df)
    grp_col <- cols_grupo(df)

    tagList(
      h5(icon("sliders-h"), " Mapear columnas:"),
      selectInput("arch_col_val", "Columna de valores (numérica):",
                  choices = num_col,
                  selected = num_col[1]),
      selectInput("arch_col_grp", "Columna de grupos (categoría):",
                  choices = todas,
                  selected = if (length(grp_col) > 0) grp_col[1] else todas[1])
    )
  })

  # Mostrar los 2 grupos encontrados en la columna seleccionada
  output$arch_grupos_ui <- renderUI({
    df  <- arch_df()
    req(!is.null(df), input$arch_col_grp %in% names(df))
    grps <- unique(df[[input$arch_col_grp]])
    if (length(grps) < 2) {
      return(div(style = "color:#c0392b; font-size:12px;",
        icon("exclamation-triangle"),
        " La columna debe tener exactamente 2 grupos."))
    }
    div(style = "background:#eaf4fb; border:1px solid #aed6f1; border-radius:6px;
                 padding:8px 12px; font-size:12px;",
      icon("users"), strong("  Grupos detectados:"),
      br(),
      span(style = "color:#2980b9; font-weight:600;",
           paste0("A → ", grps[1])),
      br(),
      span(style = "color:#e67e22; font-weight:600;",
           paste0("B → ", grps[2])),
      if (length(grps) > 2)
        div(style = "color:#888; margin-top:4px;",
            sprintf("⚠ Hay %d grupos; solo se usarán los 2 primeros.", length(grps)))
    )
  })

  # Mensaje de éxito / error al cargar
  output$arch_msg_ui <- renderUI({ uiOutput("arch_msg_inner") })

  observeEvent(input$arch_cargar, {
    df  <- arch_df()
    req(!is.null(df), input$arch_col_grp %in% names(df),
        input$arch_col_val %in% names(df))

    grps <- unique(df[[input$arch_col_grp]])
    if (length(grps) < 2) {
      output$arch_msg_inner <- renderUI({
        div(style = "color:#c0392b; font-size:12px; margin-top:4px;",
          icon("times-circle"), " Se necesitan al menos 2 grupos.")
      })
      return()
    }

    a_vals <- as.numeric(df[[input$arch_col_val]][df[[input$arch_col_grp]] == grps[1]])
    b_vals <- as.numeric(df[[input$arch_col_val]][df[[input$arch_col_grp]] == grps[2]])
    a_vals <- a_vals[!is.na(a_vals)]
    b_vals <- b_vals[!is.na(b_vals)]

    updateTextInput(session,     "nombre_a", value = as.character(grps[1]))
    updateTextInput(session,     "nombre_b", value = as.character(grps[2]))
    updateTextAreaInput(session, "datos_a",  value = paste(a_vals, collapse = ", "))
    updateTextAreaInput(session, "datos_b",  value = paste(b_vals, collapse = ", "))

    output$arch_msg_inner <- renderUI({
      div(style = "color:#1e8449; font-size:12px; margin-top:4px;",
        icon("check-circle"),
        sprintf(" Cargado: %d + %d observaciones. Ahora presiona 'Ejecutar análisis'.",
                length(a_vals), length(b_vals)))
    })
  })

  # ── 3. RESÚMENES RÁPIDOS EN TAB DATOS ───────────────────────────────────────
  output$resumen_a_ui <- renderUI({
    a <- parsear_nums(input$datos_a)
    if (length(a) > 0)
      div(style = "background:#d6eaf8;padding:6px 10px;border-radius:4px;
                   font-size:12px;font-family:monospace;color:#1a5276;margin-top:6px;",
        sprintf("n = %d  |  media = %.2f  |  mediana = %.2f  |  SD = %.2f",
                length(a), mean(a), median(a), sd(a)))
  })
  output$resumen_b_ui <- renderUI({
    b <- parsear_nums(input$datos_b)
    if (length(b) > 0)
      div(style = "background:#fdebd0;padding:6px 10px;border-radius:4px;
                   font-size:12px;font-family:monospace;color:#7e5109;margin-top:6px;",
        sprintf("n = %d  |  media = %.2f  |  mediana = %.2f  |  SD = %.2f",
                length(b), mean(b), median(b), sd(b)))
  })

  # ── 4. DATOS REACTIVOS (solo al presionar Analizar) ─────────────────────────
  datos_rv <- eventReactive(input$btn_analizar, {
    a <- parsear_nums(input$datos_a)
    b <- parsear_nums(input$datos_b)
    list(a = a, b = b,
         nombre_a = trimws(input$nombre_a),
         nombre_b = trimws(input$nombre_b),
         alternativa = input$alternativa,
         alpha = input$alpha)
  })

  output$error_datos <- renderUI({
    req(input$btn_analizar)
    d <- datos_rv()
    msgs <- c()
    if (length(d$a) < 2) msgs <- c(msgs, "El Grupo A necesita al menos 2 valores.")
    if (length(d$b) < 2) msgs <- c(msgs, "El Grupo B necesita al menos 2 valores.")
    if (length(msgs) > 0)
      div(style = "margin: 8px 0; padding: 10px 16px; background: #fde8e8;
                   border: 1px solid #f5b7b1; border-radius: 6px; color: #922b21;",
        icon("exclamation-triangle"), " ", paste(msgs, collapse = "  |  "))
  })

  # ── 5. TEST (wilcox.test) ───────────────────────────────────────────────────
  test_rv <- reactive({
    d <- datos_rv()
    req(length(d$a) >= 2, length(d$b) >= 2)
    wilcox.test(d$a, d$b,
                alternative = d$alternativa,
                exact = FALSE, correct = TRUE)
  })

  pasos_rv <- reactive({
    d <- datos_rv()
    req(length(d$a) >= 2, length(d$b) >= 2)
    pasos_mw(d$a, d$b, d$nombre_a, d$nombre_b)
  })

  # ── 6. VALUE BOXES ──────────────────────────────────────────────────────────
  output$value_boxes_ui <- renderUI({
    d  <- datos_rv()
    tr <- test_rv()
    p  <- tr$p.value
    pt <- ifelse(p < 0.001, "< 0.001", sprintf("%.4f", p))
    sig <- p < d$alpha

    # Tamaño del efecto r
    ps <- pasos_rv()
    r_val  <- abs(ps$z_val) / sqrt(ps$N)
    r_txt  <- sprintf("%.3f", r_val)
    r_mag  <- ifelse(r_val < 0.3, "pequeño", ifelse(r_val < 0.5, "mediano", "grande"))

    fluidRow(
      valueBox(sprintf("%.1f", tr$statistic), "Estadístico W (U)",
               icon = icon("calculator"), color = "blue"),
      valueBox(pt, paste0("p-valor  (α = ", d$alpha, ")"),
               icon = icon("microscope"),
               color = ifelse(sig, "green", "yellow")),
      valueBox(ifelse(sig, "✔ Significativo", "✗ No significativo"),
               "Decisión sobre H₀",
               icon = icon(ifelse(sig, "check-circle", "times-circle")),
               color = ifelse(sig, "green", "orange")),
      valueBox(paste0(r_txt, " (", r_mag, ")"), "Tamaño del efecto r",
               icon = icon("ruler"), color = "purple")
    )
  })

  # ── 7. CONCLUSIÓN ───────────────────────────────────────────────────────────
  output$conclusion_ui <- renderUI({
    d  <- datos_rv()
    tr <- test_rv()
    ps <- pasos_rv()
    p  <- tr$p.value
    sig <- p < d$alpha
    pt  <- ifelse(p < 0.001, "< 0.001", sprintf("%.4f", p))
    r_val <- abs(ps$z_val) / sqrt(ps$N)
    r_mag <- ifelse(r_val < 0.3, "pequeño", ifelse(r_val < 0.5, "mediano", "grande"))
    med_a <- median(d$a); med_b <- median(d$b)

    css <- ifelse(sig, "conclusion-sig", "conclusion-nosig")
    ico <- ifelse(sig, "check-circle",  "exclamation-circle")

    if (sig) {
      msg <- tagList(
        strong(icon(ico), " Se RECHAZA H₀"), br(),
        sprintf("Existe diferencia estadísticamente significativa entre '%s' (Md = %.2f) y '%s' (Md = %.2f).",
                d$nombre_a, med_a, d$nombre_b, med_b), br(),
        sprintf("W = %.1f, p %s, α = %s, r = %.3f (%s efecto).",
                tr$statistic, pt, d$alpha, r_val, r_mag)
      )
    } else {
      msg <- tagList(
        strong(icon(ico), " No se rechaza H₀"), br(),
        sprintf("No se encontró evidencia suficiente de diferencia entre '%s' (Md = %.2f) y '%s' (Md = %.2f).",
                d$nombre_a, med_a, d$nombre_b, med_b), br(),
        sprintf("W = %.1f, p %s ≥ α = %s. Esto no implica que los grupos sean iguales.",
                tr$statistic, pt, d$alpha)
      )
    }

    div(class = paste("conclusion-box", css), msg)
  })

  # ── 8. TABLA DESCRIPTIVOS ───────────────────────────────────────────────────
  output$tabla_desc <- renderTable({
    d <- datos_rv()
    data.frame(
      Grupo   = c(d$nombre_a, d$nombre_b),
      n       = c(length(d$a), length(d$b)),
      Media   = round(c(mean(d$a),   mean(d$b)),   3),
      Mediana = round(c(median(d$a), median(d$b)), 3),
      SD      = round(c(sd(d$a),     sd(d$b)),     3),
      Min     = c(min(d$a), min(d$b)),
      Max     = c(max(d$a), max(d$b))
    )
  }, striped = TRUE, hover = TRUE, bordered = TRUE, width = "100%")

  # ── 9. SALIDA WILCOX ────────────────────────────────────────────────────────
  output$salida_wilcox <- renderPrint({ test_rv() })

  # ── 10. CÓDIGO R REPRODUCIBLE ───────────────────────────────────────────────
  output$codigo_r_ui <- renderUI({
    d <- datos_rv()
    codigo <- generar_codigo_r(d$a, d$b, d$nombre_a, d$nombre_b,
                               d$alternativa, d$alpha)
    div(
      id = "r_code_text",
      class = "r-code",
      codigo
    )
  })

  # ── 11. GRÁFICOS ────────────────────────────────────────────────────────────
  make_df <- reactive({
    d <- datos_rv()
    data.frame(
      valor = c(d$a, d$b),
      grupo = factor(
        c(rep(d$nombre_a, length(d$a)), rep(d$nombre_b, length(d$b))),
        levels = c(d$nombre_a, d$nombre_b)
      )
    )
  })

  output$plot_box <- renderPlot({
    d   <- datos_rv()
    df  <- make_df()
    tr  <- test_rv()
    p   <- tr$p.value
    pt  <- ifelse(p < 0.001, "p < 0.001", sprintf("p = %.4f", p))
    sig <- p < d$alpha

    ggboxplot(df, x = "grupo", y = "valor", fill = "grupo",
              palette = c("#3498db", "#e67e22"),
              add = "jitter",
              add.params = list(size = 2.5, alpha = 0.55)) +
      stat_compare_means(
        comparisons = list(c(d$nombre_a, d$nombre_b)),
        method = "wilcox.test", label = "p.format",
        tip.length = 0.02, size = 4
      ) +
      labs(
        title    = "Boxplot — Prueba Mann-Whitney U",
        subtitle = paste0("W = ", round(tr$statistic, 1), "  |  ", pt,
                          "  |  ", ifelse(sig, "✔ Significativo", "✗ No significativo")),
        x = "", y = "Valor"
      ) +
      theme_pubclean(base_size = 13) +
      theme(legend.position = "none",
            plot.subtitle = element_text(color = ifelse(sig, "#1e8449", "#9a7d0a")))
  })

  output$plot_violin <- renderPlot({
    d  <- datos_rv()
    df <- make_df()
    ggviolin(df, x = "grupo", y = "valor", fill = "grupo",
             palette = c("#2ecc71", "#9b59b6"),
             add = "boxplot", add.params = list(fill = "white", width = 0.12)) +
      stat_compare_means(
        comparisons = list(c(d$nombre_a, d$nombre_b)),
        method = "wilcox.test", label = "p.signif", size = 5
      ) +
      labs(title = "Violín + boxplot interno", x = "", y = "Valor") +
      theme_pubclean(base_size = 13) +
      theme(legend.position = "none")
  })

  output$plot_density <- renderPlot({
    df <- make_df()
    ggplot(df, aes(x = valor, fill = grupo, color = grupo)) +
      geom_density(alpha = 0.35, linewidth = 1.2) +
      geom_rug(alpha = 0.5) +
      scale_fill_manual(values  = c("#3498db", "#e67e22")) +
      scale_color_manual(values = c("#2980b9", "#ca6f1e")) +
      labs(title = "Distribución de densidad",
           x = "Valor", y = "Densidad") +
      theme_minimal(base_size = 13) +
      theme(legend.title = element_blank())
  })

  output$plot_strip <- renderPlot({
    d  <- datos_rv()
    df <- make_df()
    ggstripchart(df, x = "grupo", y = "valor",
                 color = "grupo",
                 palette = c("#e74c3c", "#16a085"),
                 add = "mean_sd", jitter = 0.18,
                 size = 3.5, alpha = 0.7) +
      labs(title = "Distribución de puntos ± SD",
           x = "", y = "Valor") +
      theme_pubclean(base_size = 13) +
      theme(legend.position = "none")
  })

  # ── 12. TAB RANGOS ──────────────────────────────────────────────────────────
  output$tabla_suma_rangos <- renderTable({
    d  <- datos_rv()
    ps <- pasos_rv()
    data.frame(
      Grupo        = c(d$nombre_a, d$nombre_b),
      n            = c(ps$n1, ps$n2),
      `Suma rangos (R)` = c(ps$R1, ps$R2)
    )
  }, striped = TRUE, hover = TRUE, bordered = TRUE)

  output$tabla_u_vals <- renderTable({
    d  <- datos_rv()
    ps <- pasos_rv()
    data.frame(
      Grupo = c(d$nombre_a, d$nombre_b),
      U     = c(ps$U1, ps$U2),
      `U mínimo (usado)` = c(ifelse(ps$U == ps$U1, "✔", ""), ifelse(ps$U == ps$U2, "✔", ""))
    )
  }, striped = TRUE, hover = TRUE, bordered = TRUE)

  output$tabla_normal_approx <- renderTable({
    ps <- pasos_rv()
    data.frame(
      Parámetro = c("μᵤ (media esperada)", "σᵤ (desv. estándar)", "z", "p-valor"),
      Valor     = c(ps$mu_U, ps$sigma_U, ps$z_val,
                    ifelse(ps$p_valor < 0.001, "< 0.001", round(ps$p_valor, 4)))
    )
  }, striped = TRUE, hover = TRUE, bordered = TRUE)

  output$dt_rangos <- renderDT({
    d  <- datos_rv()
    ps <- pasos_rv()
    df <- ps$df_rangos %>%
      select(Grupo = grupo, Valor = valor, Rango = rango) %>%
      arrange(Rango)

    datatable(df, options = list(pageLength = 20, dom = "ftip"),
              rownames = FALSE, class = "table-striped table-hover") %>%
      formatRound("Rango", digits = 2) %>%
      formatStyle("Grupo",
        backgroundColor = styleEqual(
          c(d$nombre_a, d$nombre_b),
          c("#d6eaf8",  "#fdebd0")
        ))
  })

  # ── 13. PASOS (TAB TEORÍA) ───────────────────────────────────────────────────
  output$pasos_ui <- renderUI({
    ps <- tryCatch(pasos_rv(), error = function(e) NULL)
    if (is.null(ps)) {
      return(div(style = "color:#aaa; font-style:italic; padding: 10px;",
        icon("arrow-left"), " Carga datos y ejecuta el análisis para ver los cálculos detallados."))
    }
    d <- datos_rv()

    paso <- function(n, titulo, formula_html, resultado, nota = NULL) {
      div(class = "formula-step",
        div(class = "step-label", paste0("Paso ", n, ": ", titulo)),
        div(class = "formula-math", HTML(formula_html)),
        div(class = "formula-result", resultado),
        if (!is.null(nota)) div(class = "formula-note", nota)
      )
    }

    tagList(

      paso(1, "Tamaño de muestra",
        sprintf("n₁ = <b>%d</b> (%s)&nbsp;&nbsp;&nbsp;n₂ = <b>%d</b> (%s)&nbsp;&nbsp;&nbsp;N = n₁ + n₂",
                ps$n1, d$nombre_a, ps$n2, d$nombre_b),
        sprintf("N = %d", ps$N)
      ),

      paso(2, "Asignar rangos a todos los valores combinados",
        "Ordenar los N valores de menor a mayor. Asignar rango 1, 2, ..., N.<br>
         Para <b>empates</b>: usar el rango promedio de las posiciones que comparten.",
        sprintf("Se generaron %d rangos (ver tabla en pestaña Rangos)", ps$N),
        paste0("Corrección de empates (T): ", ps$T_corr)
      ),

      paso(3, "Sumar rangos por grupo",
        sprintf("R₁ = suma de rangos del grupo <b>%s</b><br>R₂ = suma de rangos del grupo <b>%s</b>",
                d$nombre_a, d$nombre_b),
        sprintf("R₁ = %.1f  |  R₂ = %.1f", ps$R1, ps$R2)
      ),

      paso(4, "Calcular estadísticos U₁ y U₂",
        sprintf("U₁ = n₁·n₂ + n₁(n₁+1)/2 − R₁<br>U₁ = %d·%d + %d(%d+1)/2 − %.1f",
                ps$n1, ps$n2, ps$n1, ps$n1, ps$R1),
        sprintf("U₁ = %.1f  |  U₂ = %.1f  |  U = min(U₁,U₂) = %.1f",
                ps$U1, ps$U2, ps$U),
        "Verificación: U₁ + U₂ debe ser igual a n₁·n₂"
      ),

      paso(5, "Media y desviación estándar de U (bajo H₀)",
        #sprintf("μᵤ = n₁·n₂ / 2 = %d·%d / 2<br>
        #         σᵤ = √[(n₁·n₂/12)·(N+1 − T/(N(N−1)))]",
        #        ps$n1, ps$n2),
        sprintf("μᵤ = n₁·n₂ / 2 = %d·%d / 2<br>
           σᵤ = √[(n₁·n₂ · (n₁ + n₂ + 1)) / 12]",ps$n1, ps$n2),
        sprintf("μᵤ = %.1f  |  σᵤ = %.4f", ps$mu_U, ps$sigma_U),
        "T es la suma de correcciones por empates: Σ(tᵢ³ − tᵢ) donde tᵢ es el tamaño de cada grupo de empates"
      ),

      paso(6, "Calcular Z (aproximación normal)",
        "z = (U − μᵤ) / σᵤ",
        sprintf("z = (%.1f − %.1f) / %.4f = %s", ps$U, ps$mu_U, ps$sigma_U, ps$z_val),
        "Válido cuando n₁ y n₂ ≥ 10 (o usar exact=TRUE para muestras pequeñas sin empates)"
      ),

      paso(7, "Calcular el p-valor (bilateral)",
        "p = 2 · P(Z > |z|) = 2 · (1 − Φ(|z|))",
        sprintf("p = %s", ifelse(ps$p_valor < 0.001, "< 0.001", round(ps$p_valor, 4))),
        paste0("Decisión: p ", ifelse(ps$p_valor < d$alpha, "<", "≥"),
               " α (", d$alpha, ") → ",
               ifelse(ps$p_valor < d$alpha, "RECHAZAR H₀", "No rechazar H₀"))
      ),

      paso(8, "Tamaño del efecto (r de Rosenthal)",
        "r = |z| / √N",
        sprintf("r = |%s| / √%d = %.3f  (%s)",
                ps$z_val, ps$N,
                abs(ps$z_val) / sqrt(ps$N),
                {rv <- abs(ps$z_val)/sqrt(ps$N)
                 ifelse(rv < 0.3, "efecto pequeño", ifelse(rv < 0.5, "efecto mediano", "efecto grande"))}),
        "Referencia: Cohen (1988): pequeño < 0.3, mediano 0.3–0.5, grande > 0.5"
      )
    )
  })

} # fin server
