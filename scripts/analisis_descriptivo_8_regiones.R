# AED ACTUALIZADO: 8 COMUNIDADES AUTÓNOMAS

# Cargar el panel actualizado
panel <- read.csv(
  "data/processed/panel_black_friday.csv",
  stringsAsFactors = FALSE
)

# Variables del análisis
variables <- c("ventas", "ocupacion", "interes_bf_num")

# Comprobar dimensiones
dim(panel)

# Estadísticas descriptivas generales
summary(panel[, variables])

# Medias por comunidad
medias_regionales <- aggregate(
  panel[, variables],
  by = list(comunidad = panel$comunidad),
  FUN = mean
)

print(medias_regionales)

# Correlaciones por comunidad
correlaciones_regionales <- by(
  panel[, variables],
  panel$comunidad,
  cor
)

print(correlaciones_regionales)


# ESTACIONALIDAD MENSUAL: 8 COMUNIDADES
# Calcular promedios por comunidad y mes
medias_mensuales <- aggregate(
  cbind(ventas, ocupacion, interes_bf_num) ~ comunidad + mes,
  data = panel,
  FUN = mean
)

# Asegurar el orden cronológico de los meses
medias_mensuales <- medias_mensuales[
  order(medias_mensuales$comunidad, medias_mensuales$mes),
]

# Etiquetas de los meses
meses <- c(
  "Ene", "Feb", "Mar", "Abr", "May", "Jun",
  "Jul", "Ago", "Sep", "Oct", "Nov", "Dic"
)

# Crear carpeta de figuras si no existe
dir.create("figures", showWarnings = FALSE)

# Generar una figura por variable
for (variable in c("ventas", "ocupacion", "interes_bf_num")) {

  png(
    filename = paste0(
      "figures/estacionalidad_", variable, "_8_regiones.png"
    ),
    width = 2400,
    height = 1800,
    res = 180
  )

  par(mfrow = c(4, 2), mar = c(3.5, 4, 2.5, 1))

  # Misma escala vertical para todas las regiones
  limites <- range(medias_mensuales[[variable]])

  for (zona in unique(medias_mensuales$comunidad)) {

    datos <- medias_mensuales[
      medias_mensuales$comunidad == zona,
    ]

    nombre <- sub("^[0-9]{2} ", "", zona)

    plot(
      datos$mes,
      datos[[variable]],
      type = "b",
      pch = 16,
      xaxt = "n",
      xlab = "",
      ylab = "Índice medio",
      main = nombre,
      ylim = limites,
      cex.main = 0.9
    )

    axis(
      1,
      at = 1:12,
      labels = meses,
      cex.axis = 0.7
    )
  }

  dev.off()
}


# EVOLUCIÓN TEMPORAL: 8 COMUNIDADES
# Crear fechas
panel$fecha <- as.Date(
  paste0(
    substr(panel$periodo, 1, 4), "-",
    substr(panel$periodo, 6, 7), "-01"
  )
)

# Ordenar cronológicamente
panel <- panel[order(panel$comunidad, panel$fecha), ]

# Variables que vamos a representar
variables_grafico <- c(
  "ventas",
  "ocupacion",
  "interes_bf_num"
)

# Generar una figura por variable
for (variable in variables_grafico) {

  png(
    paste0("figures/evolucion_", variable, "_8_regiones.png"),
    width = 2400,
    height = 1800,
    res = 180
  )

  par(mfrow = c(4, 2), mar = c(3, 4, 2.5, 1))

  limites <- range(panel[[variable]])

  for (zona in unique(panel$comunidad)) {

    datos <- panel[panel$comunidad == zona, ]

    nombre <- sub("^[0-9]{2} ", "", zona)

    plot(
      datos$fecha,
      datos[[variable]],
      type = "l",
      main = nombre,
      xlab = "",
      ylab = "Índice",
      ylim = limites,
      cex.main = 0.9
    )
  }

  dev.off()
}

# Restaurar configuración gráfica
par(mfrow = c(1, 1))