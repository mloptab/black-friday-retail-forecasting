# Black Friday y comercio minorista en España (2015–2025)

**Análisis económico con datos de panel y pronóstico de ventas minoristas**

Proyecto desarrollado para la asignatura EDIG del Grado en Ciencia de Datos de la Universitat Politècnica de València (UPV).

## Descripción

Este proyecto analiza la evolución mensual del comercio minorista en España entre enero de 2015 y diciembre de 2025, combinando información del Instituto Nacional de Estadística (INE) y Google Trends.

El objetivo principal es estudiar la relación entre el índice de ventas minoristas, la ocupación del sector y el interés digital por Black Friday.

Adicionalmente, se evalúan distintos métodos de pronóstico para las ventas minoristas de la Comunidad de Madrid.

## Datos utilizados

Se construye un panel equilibrado de **8 comunidades autónomas, 132 meses y 1.056 observaciones**.

Las comunidades analizadas son Andalucía, Aragón, Castilla y León, Cataluña, Comunitat Valenciana, Galicia, Comunidad de Madrid y País Vasco.

Las variables principales son el índice de ventas minoristas a precios constantes, el índice de ocupación del comercio minorista y el interés relativo de búsqueda de Black Friday en Google Trends.

Los datos proceden de las tablas 60111 y 60120 del INE y de descargas regionales de Google Trends.

Las series de Google Trends se normalizaron independientemente, por lo que sus valores no representan volúmenes absolutos comparables entre comunidades.

## Metodología

El análisis comprende estadística descriptiva, correlaciones, análisis de estacionalidad y estimación de modelos econométricos de datos de panel.

Se comparan modelos agrupados, de efectos fijos individuales, de efectos aleatorios y especificaciones con controles temporales. También se realizan contrastes de selección, análisis de sensibilidad y diagnóstico de autocorrelación.

Para el pronóstico de Madrid se utilizan modelos estacionales ingenuos y regresiones temporales con tendencia y estacionalidad. Se evalúa además una corrección AR(1) de residuos, mediante validación externa y ventanas deslizantes.

## Principales resultados

Se observa una asociación positiva entre los índices de ocupación y ventas minoristas.

La relación estimada entre el interés por Black Friday y las ventas depende de la especificación econométrica. En el modelo de efectos fijos individuales y temporales se obtiene un coeficiente positivo de 0,3282, con un p-valor convencional de 0,01484. Sin embargo, la autocorrelación residual y las limitaciones de comparabilidad de Google Trends impiden interpretar este resultado como evidencia causal o de significación robusta.

En el análisis predictivo de Madrid, la regresión temporal con tendencia lineal y estacionalidad obtiene el menor RMSE en la validación externa de 2024–2025: **2,504 puntos**, frente a 4,539 del modelo estacional ingenuo. La corrección AR(1) no mejora esta precisión.

## Organización del repositorio

- `informe_EDIG.Rmd`: código fuente del informe reproducible.
- `informe_EDIG.pdf`: informe académico final.
- `data/raw/`: archivos originales del INE y Google Trends.
- `data/processed/`: panel de datos procesado y resultados de validación temporal.
- `data/README.md`: documentación adicional sobre las fuentes y los datos.
- `scripts/`: scripts de preparación, exploración, análisis descriptivo, modelos de panel y series temporales.
- `figures/`: gráficos utilizados en el análisis.
- `renv.lock`: registro de dependencias del entorno de R.

## Reproducibilidad

El proyecto se ha desarrollado en R utilizando, entre otros, los paquetes `plm`, `forecast` y `rmarkdown`.

Desde la raíz del repositorio, se puede restaurar el entorno de dependencias mediante:

```r
renv::restore()
```

Para regenerar los datos procesados:

```r
source("scripts/preparar_datos.R", encoding = "UTF-8")
```

Para generar el informe:

```r
rmarkdown::render(
  "informe_EDIG.Rmd",
  output_format = "pdf_document"
)
```

El repositorio incluye los datos procesados, las figuras y los resultados de validación necesarios para compilar el informe. La generación del PDF requiere Pandoc y un motor LaTeX configurado.

## Autoría

María López Tabellion

Grado en Ciencia de Datos — Universitat Politècnica de València

Diciembre de 2026.