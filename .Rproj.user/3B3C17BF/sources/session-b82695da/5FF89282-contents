# ══════════════════════════════════════════════════════════════════════════════
#  ui.R  —  Interfaz de usuario
# ══════════════════════════════════════════════════════════════════════════════

dashboardPage(
  skin = "blue",

  # ── Header ──────────────────────────────────────────────────────────────────
  dashboardHeader(
    title = span(icon("chart-bar"), " Mann-Whitney U")
  ),

  # ── Sidebar ─────────────────────────────────────────────────────────────────
  dashboardSidebar(
    sidebarMenu(
      menuItem("Datos",          tabName = "tab_datos",      icon = icon("database")),
      menuItem("Resultados",     tabName = "tab_resultados", icon = icon("flask")),
      menuItem("Visualizaciones",tabName = "tab_plots",      icon = icon("chart-area")),
      menuItem("Rangos",         tabName = "tab_rangos",     icon = icon("sort-numeric-up")),
      menuItem("Teoría",         tabName = "tab_teoria",     icon = icon("book-open")),
      menuItem("Acerca de",      tabName = "tab_acerca",     icon = icon("info-circle"))
    ),
    hr(),
    div(style = "padding: 10px 15px 0; font-size: 11px; color: #aaa; line-height: 1.7;",
      icon("lightbulb"), strong(" Tip rápido:"),
      br(), "Mann-Whitney no asume",
      br(), "distribución normal.",
      br(), "Ideal para muestras",
      br(), "pequeñas o datos ordinales."
    )
  ),

  # ── Body ────────────────────────────────────────────────────────────────────
  dashboardBody(

    tags$head(
      tags$style(HTML("
        /* Layout base */
        .content-wrapper, .right-side { background: #f4f6f9; }
        .box { border-radius: 6px; }
        .box-header .box-title { font-weight: 600; font-size: 14px; }

        /* Value boxes */
        .small-box { border-radius: 6px; }
        .small-box h3 { font-size: 26px; }

        /* Acuerdo (acordeón) */
        .accordion-panel { border: 1px solid #ddd; border-radius: 6px;
                           margin-bottom: 8px; overflow: hidden; }
        .accordion-header {
          background: #2c3e50; color: #ecf0f1;
          padding: 10px 16px; cursor: pointer;
          display: flex; align-items: center; gap: 8px;
          font-weight: 600; font-size: 13px;
          user-select: none;
        }
        .accordion-header:hover { background: #34495e; }
        .accordion-header .chevron { margin-left: auto; transition: transform 0.3s; }
        .accordion-header.open .chevron { transform: rotate(180deg); }
        .accordion-body { display: none; background: #fff; padding: 16px; }
        .accordion-body.open { display: block; }

        /* Código R */
        .r-code {
          background: #1e272e; color: #d2dae2;
          padding: 16px; border-radius: 6px;
          font-family: 'Courier New', monospace; font-size: 12px;
          line-height: 1.7; white-space: pre; overflow-x: auto;
          position: relative;
        }
        .r-code .r-comment { color: #6ab0f5; }
        .r-code .r-func    { color: #f7b731; }
        .r-code .r-str     { color: #78e08f; }
        .r-code .r-num     { color: #fd9644; }

        /* Fórmulas paso a paso */
        .formula-step {
          background: #fff;
          border-left: 4px solid #3498db;
          border-radius: 0 6px 6px 0;
          padding: 14px 18px;
          margin-bottom: 12px;
          box-shadow: 0 1px 4px rgba(0,0,0,0.07);
        }
        .formula-step .step-label {
          font-size: 10px; font-weight: 700; letter-spacing: 0.12em;
          text-transform: uppercase; color: #3498db; margin-bottom: 6px;
        }
        .formula-step .formula-math {
          font-size: 15px; font-family: 'Georgia', serif;
          color: #2c3e50; margin: 6px 0;
        }
        .formula-step .formula-result {
          font-size: 13px; font-family: 'Courier New', monospace;
          color: #27ae60; background: #f0faf4;
          display: inline-block; padding: 2px 8px; border-radius: 4px;
          margin-top: 4px;
        }
        .formula-step .formula-note {
          font-size: 12px; color: #7f8c8d; margin-top: 6px; font-style: italic;
        }

        /* Semáforo de decisión */
        .decision-card {
          border-radius: 8px; padding: 18px 22px; margin-bottom: 12px;
          border-left: 6px solid;
        }
        .decision-reject   { background: #eafaf1; border-color: #27ae60; }
        .decision-noreject { background: #fef9e7; border-color: #f39c12; }
        .decision-card h4  { margin: 0 0 6px; font-size: 15px; }
        .decision-card p   { margin: 0; font-size: 13px; color: #555; }

        /* Interpretación p-value */
        .pval-table td, .pval-table th {
          padding: 8px 12px; font-size: 13px;
        }
        .pval-table th { background: #2c3e50; color: #fff; font-weight: 600; }
        .pval-table tr:nth-child(even) { background: #f8f9fa; }

        /* Botones */
        .btn-run { font-weight: 700; letter-spacing: 0.04em; }

        /* Conclusión */
        .conclusion-box {
          padding: 16px 20px; border-radius: 6px;
          font-size: 15px; line-height: 1.6;
        }
        .conclusion-sig    { background: #eafaf1; border: 1px solid #a9dfbf; color: #1e8449; }
        .conclusion-nosig  { background: #fef9e7; border: 1px solid #f9e79f; color: #9a7d0a; }
      "))
    ),

    # ── JavaScript para acordeón ──────────────────────────────────────────────
    tags$script(HTML("
      $(document).on('click', '.accordion-header', function() {
        $(this).toggleClass('open');
        $(this).next('.accordion-body').toggleClass('open');
      });
    ")),

    tabItems(

      # ════════════════════════════════════════════════════════════════════════
      # TAB 1: DATOS
      # ════════════════════════════════════════════════════════════════════════
      tabItem(tabName = "tab_datos",

        fluidRow(
          box(title = "Configuración", width = 3, status = "primary", solidHeader = TRUE,

            h5(icon("flask"), " Parámetros del test"),
            numericInput("alpha", "Nivel α:", value = 0.05, min = 0.001, max = 0.10, step = 0.01),
            selectInput("alternativa", "Hipótesis alternativa:",
              choices = c("Bilateral (≠)"  = "two.sided",
                          "Mayor que (>)"  = "greater",
                          "Menor que (<)"  = "less"),
              selected = "two.sided"
            ),
            hr(),
            h5(icon("database"), " Ejemplos precargados"),
            actionButton("ej_medico",    icon("stethoscope"), " Médico",    class = "btn-info btn-sm btn-block"),
            br(),
            actionButton("ej_educativo", icon("graduation-cap"), " Educativo", class = "btn-info btn-sm btn-block"),
            hr(),
            actionButton("btn_analizar", icon("play"), " Ejecutar análisis",
                         class = "btn-primary btn-block btn-run", style = "margin-top: 4px;")
          ),

          box(title = "Grupo A", width = 4, status = "info", solidHeader = TRUE,
            textInput("nombre_a", "Nombre:", value = "Grupo A"),
            textAreaInput("datos_a",
              "Valores (separados por coma, espacio o línea nueva):",
              rows = 7,
              placeholder = "Ej:\n12.5, 15.3, 11.8\n14.2, 16.7, 13.1"
            ),
            uiOutput("resumen_a_ui")
          ),

          box(title = "Grupo B", width = 4, status = "warning", solidHeader = TRUE,
            textInput("nombre_b", "Nombre:", value = "Grupo B"),
            textAreaInput("datos_b",
              "Valores (separados por coma, espacio o línea nueva):",
              rows = 7,
              placeholder = "Ej:\n9.2, 10.5, 8.7\n11.3, 9.8, 10.1"
            ),
            uiOutput("resumen_b_ui")
          )
        ),

        # ── Fila 2: Cargar archivo ──────────────────────────────────────────────
        fluidRow(
          box(
            title       = tagList(icon("file-upload"), " Cargar desde archivo (CSV o Excel)"),
            width       = 12,
            status      = "primary",
            collapsible = TRUE,
            collapsed   = TRUE,

            fluidRow(
              # Columna izquierda: subir archivo
              column(4,
                fileInput("arch_file",
                  label       = "Seleccionar archivo:",
                  accept      = c(".csv", ".xlsx", ".xls"),
                  placeholder = "CSV, XLSX o XLS",
                  buttonLabel = tagList(icon("folder-open"), " Examinar")
                ),
                uiOutput("arch_formato_ui"),   # badge de formato detectado
                hr(),
                h5(icon("question-circle"), " Formatos aceptados:"),
                tags$ul(style = "font-size: 13px; color: #555; line-height: 2;",
                  tags$li(strong(".csv"), " — separador coma o punto y coma"),
                  tags$li(strong(".xlsx / .xls"), " — Excel, primera hoja")
                )
              ),

              # Columna centro: preview de la tabla
              column(5,
                uiOutput("arch_preview_ui")
              ),

              # Columna derecha: mapeo de columnas
              column(3,
                uiOutput("arch_cols_ui"),
                br(),
                uiOutput("arch_grupos_ui"),   # muestra los 2 grupos encontrados
                br(),
                actionButton("arch_cargar",
                  label = tagList(icon("check"), " Aplicar a Grupo A / B"),
                  class = "btn-success btn-block"
                ),
                br(),
                uiOutput("arch_msg_ui")
              )
            )
          )
        ),

        # Mensaje de error del análisis
        uiOutput("error_datos")
      ),

      # ════════════════════════════════════════════════════════════════════════
      # TAB 2: RESULTADOS
      # ════════════════════════════════════════════════════════════════════════
      tabItem(tabName = "tab_resultados",

        uiOutput("value_boxes_ui"),

        fluidRow(
          box(title = "Conclusión", width = 12, status = "primary", solidHeader = TRUE,
            uiOutput("conclusion_ui")
          )
        ),

        fluidRow(
          box(title = "Estadísticos descriptivos", width = 5, status = "info",
            tableOutput("tabla_desc")
          ),
          box(title = "Salida de wilcox.test()", width = 7, status = "success",
            verbatimTextOutput("salida_wilcox")
          )
        ),

        # Acordeón: Código R reproducible
        fluidRow(
          box(title = NULL, width = 12, status = "primary", style = "padding: 0;",
            div(class = "accordion-panel",
              div(class = "accordion-header",
                icon("code"), " Código R reproducible",
                span(class = "chevron", icon("chevron-down"))
              ),
              div(class = "accordion-body",
                uiOutput("codigo_r_ui"),
                br(),
                actionButton("copy_code", icon("copy"), " Copiar código",
                             class = "btn-primary btn-sm",
                             onclick = "
                               var code = document.getElementById('r_code_text');
                               if (code) {
                                 var txt = code.innerText;
                                 navigator.clipboard.writeText(txt).then(function() {
                                   alert('Código copiado al portapapeles');
                                 });
                               }
                             ")
              )
            )
          )
        )
      ),

      # ════════════════════════════════════════════════════════════════════════
      # TAB 3: VISUALIZACIONES
      # ════════════════════════════════════════════════════════════════════════
      tabItem(tabName = "tab_plots",

        fluidRow(
          box(title = "Boxplot con p-valor", width = 6, status = "primary", solidHeader = TRUE,
            plotOutput("plot_box", height = 380)
          ),
          box(title = "Violín + boxplot", width = 6, status = "info", solidHeader = TRUE,
            plotOutput("plot_violin", height = 380)
          )
        ),

        fluidRow(
          box(title = "Densidad de distribución", width = 6, status = "warning", solidHeader = TRUE,
            plotOutput("plot_density", height = 340)
          ),
          box(title = "Puntos por grupo ± SD", width = 6, status = "success", solidHeader = TRUE,
            plotOutput("plot_strip", height = 340)
          )
        )
      ),

      # ════════════════════════════════════════════════════════════════════════
      # TAB 4: RANGOS
      # ════════════════════════════════════════════════════════════════════════
      tabItem(tabName = "tab_rangos",

        fluidRow(
          box(title = "Suma de rangos por grupo", width = 4, status = "primary",
            tableOutput("tabla_suma_rangos")
          ),
          box(title = "U₁ y U₂", width = 4, status = "info",
            tableOutput("tabla_u_vals")
          ),
          box(title = "μᵤ y σᵤ (aproximación normal)", width = 4, status = "success",
            tableOutput("tabla_normal_approx")
          )
        ),

        fluidRow(
          box(title = "Tabla completa de rangos combinados", width = 12,
            solidHeader = TRUE, status = "primary",
            DTOutput("dt_rangos")
          )
        )
      ),

      # ════════════════════════════════════════════════════════════════════════
      # TAB 5: TEORÍA
      # ════════════════════════════════════════════════════════════════════════
      tabItem(tabName = "tab_teoria",

        fluidRow(
          # ── ¿Qué es el p-valor? ────────────────────────────────────────────
          box(title = icon("question-circle", "¿Qué es el p-valor?"),
              width = 12, status = "info", solidHeader = TRUE,
            p("El ", strong("p-valor"), " es la probabilidad de obtener un resultado tan
              extremo como el observado (o más), ", em("asumiendo que la hipótesis nula
              es verdadera"), ". En otras palabras:"),
            tags$blockquote(
              style = "border-left: 4px solid #3498db; padding: 10px 16px;
                       background: #ebf5fb; border-radius: 0 6px 6px 0;",
              "Si H₀ fuera cierta, ¿qué tan probable sería observar esta diferencia
               entre grupos solo por azar?"
            ),
            br(),
            p("Un p-valor ", strong("pequeño"), " indica que la diferencia es poco probable
              que sea producto del azar → evidencia en contra de H₀."),
            p("Un p-valor ", strong("grande"), " significa que la diferencia observada
              podría explicarse perfectamente por el azar → no hay evidencia para rechazar H₀."),
            br(),

            h4("Escala de interpretación del p-valor:"),
            tags$table(class = "table pval-table",
              tags$thead(tags$tr(
                tags$th("p-valor"), tags$th("Interpretación"), tags$th("Evidencia contra H₀")
              )),
              tags$tbody(
                tags$tr(tags$td("≥ 0.10"),             tags$td("No significativo"),       tags$td("Ninguna o muy débil")),
                tags$tr(tags$td("0.05 ≤ p < 0.10"),   tags$td("Tendencia"),              tags$td("Débil")),
                tags$tr(tags$td("0.01 ≤ p < 0.05"),   tags$td("Significativo *"),        tags$td("Moderada")),
                tags$tr(tags$td("0.001 ≤ p < 0.01"),  tags$td("Muy significativo **"),   tags$td("Fuerte")),
                tags$tr(tags$td("< 0.001"),             tags$td("Altamente sig. ***"),     tags$td("Muy fuerte"))
              )
            ),
            div(style = "background: #ffeeba; border: 1px solid #ffc107; border-radius: 6px;
                         padding: 10px 14px; margin-top: 10px; font-size: 13px;",
              icon("exclamation-triangle"),
              strong(" Cuidado:"), " el p-valor NO mide la magnitud del efecto ni la
              probabilidad de que H₀ sea verdadera. Siempre complementar con el
              tamaño del efecto (r = z/√N)."
            )
          )
        ),

        fluidRow(
          # ── Cuándo rechazar H₀ ────────────────────────────────────────────
          box(title = icon("balance-scale", " Cuándo aceptar o rechazar H₀"),
              width = 6, status = "warning", solidHeader = TRUE,
            h5("Hipótesis de Mann-Whitney:"),
            tags$ul(
              tags$li(strong("H₀:"), " Las dos poblaciones tienen la misma distribución
                (no hay diferencia sistemática entre grupos)."),
              tags$li(strong("H₁ bilateral:"), " Las distribuciones son diferentes."),
              tags$li(strong("H₁ (mayor):"), " El grupo A tiende a tener valores más altos."),
              tags$li(strong("H₁ (menor):"), " El grupo A tiende a tener valores más bajos.")
            ),
            hr(),
            div(class = "decision-card decision-reject",
              h4(icon("times-circle"), " Rechazar H₀ (diferencia significativa)"),
              p("Condición: p-valor < α  (ej. p = 0.023 < α = 0.05)"),
              p("Conclusión: Existe evidencia estadística de que los grupos difieren.")
            ),
            div(class = "decision-card decision-noreject",
              h4(icon("check-circle"), " No rechazar H₀ (sin diferencia significativa)"),
              p("Condición: p-valor ≥ α  (ej. p = 0.31 ≥ α = 0.05)"),
              p("Conclusión: No hay evidencia suficiente de diferencia (≠ demostrar igualdad).")
            ),
            div(style = "font-size: 12px; color: #888; margin-top: 8px;",
              icon("info-circle"),
              " Se dice 'no rechazar' (no 'aceptar') porque la ausencia de evidencia
              no es evidencia de ausencia."
            )
          ),

          # ── Cómo interpretar resultados ───────────────────────────────────
          box(title = icon("search", " Cómo interpretar los resultados"),
              width = 6, status = "success", solidHeader = TRUE,
            h5("Pasos para una interpretación completa:"),
            tags$ol(style = "line-height: 2;",
              tags$li(strong("Ver el p-valor"), " y compararlo con α."),
              tags$li(strong("Mirar las medianas"), " de cada grupo (Mann-Whitney compara medianas/distribuciones)."),
              tags$li(strong("Calcular el tamaño del efecto"), " r = z / √N:
                     pequeño (0.1–0.3), mediano (0.3–0.5), grande (> 0.5)."),
              tags$li(strong("Revisar los gráficos"), " (boxplot, violín) para ver la distribución real."),
              tags$li(strong("Redactar la conclusión"), " con W, p-valor y contexto del estudio.")
            ),
            hr(),
            h5("Ejemplo de redacción de resultados:"),
            div(style = "background: #f0f0f0; padding: 12px; border-radius: 6px;
                         font-size: 13px; font-style: italic; line-height: 1.7;",
              '"Se encontró una diferencia estadísticamente significativa entre el grupo
              Tratamiento (Md = 13.5) y el grupo Control (Md = 9.7),
              W = 63, p = 0.001 (bilateral, α = 0.05), r = 0.71 (efecto grande)."'
            )
          )
        ),

        # ── Desarrollo paso a paso ─────────────────────────────────────────
        fluidRow(
          box(title = icon("calculator", " Desarrollo paso a paso con tus datos"),
              width = 12, status = "primary", solidHeader = TRUE,
            p(style = "color: #888; font-size: 13px;",
              icon("info-circle"),
              " Ejecuta primero el análisis en la pestaña Datos para ver los cálculos con tus valores."),
            uiOutput("pasos_ui")
          )
        )
      ),

      # ════════════════════════════════════════════════════════════════════════
      # TAB 6: ACERCA DE
      # ════════════════════════════════════════════════════════════════════════
      tabItem(tabName = "tab_acerca",
        fluidRow(
          box(title = "Sobre esta app", width = 7, status = "info",
            h4("Prueba de Mann-Whitney U / Wilcoxon rank-sum test"),
            p("Aplicación Shiny para análisis estadístico no paramétrico de dos grupos independientes.
              Construida con la misma arquitectura que ", strong("bibliometrix/biblioshiny.")),
            hr(),
            h5("Paquetes utilizados"),
            tags$ul(
              tags$li(strong("shiny + shinydashboard"), " — framework y diseño"),
              tags$li(strong("shinyWidgets"), " — componentes UI extendidos"),
              tags$li(strong("ggplot2 + ggpubr"), " — visualizaciones con p-valor integrado"),
              tags$li(strong("DT"), " — tablas interactivas"),
              tags$li(strong("dplyr"), " — manipulación de datos")
            ),
            hr(),
            h5("Estructura de archivos"),
            div(style = "background: #1e272e; color: #d2dae2; padding: 14px;
                         border-radius: 6px; font-family: monospace; font-size: 13px;",
              "mannwhitney_app/", br(),
              "├── global.R   → librerías, funciones, datos de ejemplo", br(),
              "├── ui.R       → interfaz de usuario (todas las pestañas)", br(),
              "└── server.R   → lógica, cálculos y gráficos"
            )
          ),
          box(title = "Referencias", width = 5, status = "primary",
            tags$ul(style = "line-height: 2; font-size: 13px;",
              tags$li(strong("Mann & Whitney (1947)"), br(),
                em("On a test of whether one of two random variables is
                   stochastically larger than the other."),
                " Annals of Math. Stat., 18(1), 50–60."),
              tags$li(strong("Wilcoxon (1945)"), br(),
                em("Individual comparisons by ranking methods."),
                " Biometrics Bulletin, 1(6), 80–83."),
              tags$li(strong("Hollander & Wolfe (1973)"), br(),
                em("Nonparametric Statistical Methods.")),
              tags$li(strong("R Core Team"), br(),
                code("wilcox.test()"), " con corrección de continuidad y empates.")
            )
          )
        )
      )

    ) # fin tabItems
  ) # fin dashboardBody
) # fin dashboardPage
