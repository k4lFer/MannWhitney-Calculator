# Mann-Whitney U Test Calculator

Una aplicación web interactiva desarrollada en **R** con **Shiny** para realizar la prueba estadística no paramétrica **U de Mann-Whitney** (también conocida como prueba de suma de rangos de Wilcoxon para muestras independientes).

Características Principales

- **Múltiples formas de ingreso de datos**:
  - Ingreso de datos de forma manual (separados por comas o espacios).
  - Carga mediante archivos `.csv`, `.xls` o `.xlsx`.
  - Uso de conjuntos de datos de ejemplo integrados (médico y educativo).
- **Cálculos detallados**: Obtención de estadísticos descriptivos, valor $U$, valor $Z$, valor $p$ y tamaño del efecto ($r$).
- **Sección teórica paso a paso**: Muestra el procedimiento matemático exacto empleado, desde la asignación de rangos hasta la aplicación de la fórmula con corrección por empates.
- **Visualizaciones e Informes**: Generación automática de diagramas de caja (boxplots) listos para publicación usando `ggpubr` y visualización de tablas dinámicas con `DT`.

## Requisitos e Instalación

Para ejecutar este proyecto localmente, necesitas tener **R** instalado (se recomienda también RStudio). 

Asegúrate de instalar los siguientes paquetes requeridos ejecutando este comando en tu consola de R:

```R
install.packages(c("shiny", "shinydashboard", "shinyWidgets", 
                   "ggplot2", "ggpubr", "DT", "dplyr", 
                   "readxl", "rstatix"))
```

## Cómo ejecutar la aplicación

1. Clona o descarga el repositorio en tu computadora.
2. Abre el archivo del proyecto `mannwhitney_app.Rproj` en RStudio.
3. Abre cualquiera de los archivos fuente (`ui.R`, `server.R` o `global.R`).
4. Haz clic en el botón **"Run App"** en la parte superior derecha del panel del editor de código en RStudio.
   
Alternativamente, puedes ejecutarla desde la consola de R mediante:
```R
shiny::runApp()
```

## Estructura del Proyecto

El código está estructurado de acuerdo con las mejores prácticas para aplicaciones Shiny modulares:

* `global.R`: Se ejecuta primero. Importa las librerías necesarias, define los conjuntos de datos de demostración y contiene las funciones lógicas centrales del cálculo matemático.
* `ui.R`: Define la interfaz gráfica del usuario utilizando `shinydashboard`.
* `server.R`: Contiene el backend de la aplicación, manejando la reactividad, las entradas del usuario y la generación del output (tablas, gráficas y texto).
