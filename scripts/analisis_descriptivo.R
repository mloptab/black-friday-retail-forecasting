# CARGAR DATOS PROCESADOS

panel <- read.csv(
    "data/processed/panel_black_friday.csv",
    stringsAsFactors = FALSE
)

dim(panel)
str(panel)

# ESTADÍSTICAS DESCRIPTIVAS GENERALES
summary(panel[, c("ventas", "ocupacion", "interes_bf_num")])

# ESTADISTICAS DESCRIPTIVAS POR COMUNIDAD AUTÓNOMA
aggregate(
    panel[, c("ventas", "ocupacion", "interes_bf_num")],
    by = list(comunidad = panel$comunidad),
    FUN = mean
)


# EVOLUCIÓN TEMPORAL 
# convertir el periodo a formato fecha
panel$fecha <- as.Date(
    paste0(
        substr(panel$periodo, 1, 4), "-",
        substr(panel$periodo, 6, 7), "-01"
    )
)

# ordenar cronológicamente
panel <- panel[order(panel$comunidad, panel$fecha), ]

png(
  filename = "figures/evolucion_ventas_trends.png",
  width = 1800,
  height = 1400,
  res = 180
)

# configutar una cuadrícula de gráficos
par(mfrow = c(2, 2))

# gráficos por comunidad
for (zona in unique(panel$comunidad)) {
    datos_zona <- panel[panel$comunidad == zona, ]

    nombre <- if (grepl("Madrid", zona)) {
        "Madrid"
    } else {
        "Comunitat Valenciana"
    }

    # evolucion de las ventas
    plot(
        datos_zona$fecha,
        datos_zona$ventas,
        type = "l",
        main = paste("Ventas -", nombre),
        xlab = "Año",
        ylab = "Índice de ventas"
    )

    # evolución del interés por Black Friday
    plot(
        datos_zona$fecha, 
        datos_zona$interes_bf_num,
        type = "l",
        main = paste("Googlr Trends -", nombre),
        xlab = "Año", 
        ylab = "Interés de búsqueda"
    )
}

# restablecer la configuración de gráficos
par(mfrow = c(1, 1)) 
dev.off()


# EVOLUCIÓN TEMPORAL DE LA OCUPACIÓN

png(
  filename = "figures/evolucion_ocupacion.png",
  width = 1600,
  height = 800,
  res = 160
)

par(mfrow = c(1, 2))

for (zona in unique(panel$comunidad)) {

    datos_zona <- panel[panel$comunidad == zona, ]

    nombre <- if (grepl("Madrid", zona)) {
        "Madrid"
    } else {
        "Comunitat Valenciana"
    }

    plot(
        datos_zona$fecha,
        datos_zona$ocupacion,
        type = "l",
        main = paste("Ocupación -", nombre),
        xlab = "Año",
        ylab = "Índice de ocupación"
    )
}

par(mfrow = c(1, 1))
dev.off()


# comparación impacto 2020
# seleccionar abril de 2019 y abril de 2020
comparacion_covid <- panel[panel$periodo %in% c("2019M04", "2020M04"), c("comunidad", "periodo", "ocupacion")]
print(comparacion_covid)

# Calcular la variación interanual por comunidad
for (zona in unique(panel$comunidad)) {

  datos <- comparacion_covid[
    comparacion_covid$comunidad == zona,
  ]

  ocupacion_2019 <- datos$ocupacion[datos$periodo == "2019M04"]
  ocupacion_2020 <- datos$ocupacion[datos$periodo == "2020M04"]

  variacion <- (
    (ocupacion_2020 / ocupacion_2019) - 1
  ) * 100

  cat(zona, ":", round(variacion, 2), "%\n")
}



# ANÁLISIS DE ESTACIONALIDAD MENSUAL 
# Calcular medias por comunidad y mes
medias_mensuales <- aggregate(
  cbind(ventas, ocupacion, interes_bf_num) ~ comunidad + mes,
  data = panel,
  FUN = mean
)

# Ordenar por comunidad y mes
medias_mensuales <- medias_mensuales[
  order(medias_mensuales$comunidad, medias_mensuales$mes),
]

print(medias_mensuales)

# Comparar octubre, noviembre y diciembre
meses_clave <- medias_mensuales[
  medias_mensuales$mes %in% c(10, 11, 12),
]

print(meses_clave)

# gráficos de estacionalidad mensual
png(
  "figures/estacionalidad_mensual.png",
  width = 1800,
  height = 1400,
  res = 180
)

par(mfrow = c(2, 2))

meses <- c(
  "Ene", "Feb", "Mar", "Abr", "May", "Jun",
  "Jul", "Ago", "Sep", "Oct", "Nov", "Dic"
)

for (zona in unique(medias_mensuales$comunidad)) {

  datos <- medias_mensuales[
    medias_mensuales$comunidad == zona,
  ]

  nombre <- if (grepl("Madrid", zona)) {
    "Madrid"
  } else {
    "Comunitat Valenciana"
  }

  # Ventas por mes
  plot(
    datos$mes,
    datos$ventas,
    type = "b",
    xaxt = "n",
    xlab = "Mes",
    ylab = "Índice medio de ventas",
    main = paste("Ventas -", nombre),
    ylim = c(75, 125)
  )

  axis(1, at = 1:12, labels = meses, cex.axis = 0.7)

  # Interés por Black Friday
  plot(
    datos$mes,
    datos$interes_bf_num,
    type = "b",
    xaxt = "n",
    xlab = "Mes",
    ylab = "Interés medio",
    main = paste("Google Trends -", nombre),
    ylim = c(0, 80)
  )

  axis(1, at = 1:12, labels = meses, cex.axis = 0.7)
}

par(mfrow = c(1, 1))
dev.off()


# ANÁLISIS DE CORRELACIONES
# Variables numéricas que queremos estudiar
variables <- c("ventas", "ocupacion", "interes_bf_num")

# Matriz de correlaciones general
cor(panel[, variables])

# Matrices de correlación por comunidad
correlaciones <- by(
  panel[, variables],
  panel$comunidad,
  cor
)

print(correlaciones)

# visualiziación de correlaciones
png(
  "figures/correlaciones_ventas_trends.png",
  width = 1600,
  height = 800,
  res = 160
)

par(mfrow = c(1, 2))

for (zona in unique(panel$comunidad)) {

  datos <- panel[panel$comunidad == zona, ]

  nombre <- if (grepl("Madrid", zona)) {
    "Madrid"
  } else {
    "Comunitat Valenciana"
  }

  # Distinguir noviembre del resto de meses
  colores <- ifelse(
    datos$mes == 11,
    "tomato",
    "gray65"
  )

  plot(
    datos$interes_bf_num,
    datos$ventas,
    pch = 16,
    col = colores,
    xlab = "Interés por Black Friday",
    ylab = "Índice de ventas",
    main = nombre
  )

  legend(
    "topleft",
    legend = c("Noviembre", "Otros meses"),
    col = c("tomato", "gray65"),
    pch = 16,
    bty = "n",
    cex = 0.8
  )
}

par(mfrow = c(1, 1))
dev.off()