# CARGAR DATOS Y LIBRERÍAS
library(forecast)

panel <- read.csv(
  "data/processed/panel_black_friday.csv",
  stringsAsFactors = FALSE
)

# Seleccionar y ordenar Madrid
madrid <- panel[
  panel$comunidad == "13 Madrid, Comunidad de",
]

madrid <- madrid[order(madrid$periodo), ]

# CREAR SERIE TEMPORAL
ventas_ts <- ts(
  madrid$ventas,
  start = c(2015, 1),
  frequency = 12
)

# Comprobaciones
stopifnot(length(ventas_ts) == 132)

start(ventas_ts)
end(ventas_ts)
frequency(ventas_ts)


# ENTRENAMIENTO Y VALIDACIÓN
# Entrenamiento: enero 2015 - diciembre 2023
entrenamiento <- window(
  ventas_ts,
  end = c(2023, 12)
)

# Validación: enero 2024 - diciembre 2025
validacion <- window(
  ventas_ts,
  start = c(2024, 1)
)

length(entrenamiento)
length(validacion)

# MODELO 1: SEASONAL NAIVE
pronostico_snaive <- snaive(
  entrenamiento,
  h = length(validacion)
)

# MODELO 2: TENDENCIA + ESTACIONALIDAD
modelo_tslm <- tslm(
  entrenamiento ~ trend + season
)

pronostico_tslm <- forecast(
  modelo_tslm,
  h = length(validacion)
)


# EVALUAR LOS PRONÓSTICOS
accuracy(pronostico_snaive, validacion)
accuracy(pronostico_tslm, validacion)


# DIAGNÓSTICO DEL MODELO TSLM
png(
  filename = "figures/diagnostico_residuos_tslm.png",
  width = 1600,
  height = 1200,
  res = 160
)

checkresiduals(modelo_tslm)

dev.off()

# MODELO CON TENDENCIA CUADRÁTICA
modelo_cuadratico <- tslm(
  entrenamiento ~ trend + I(trend^2) + season
)

pronostico_cuadratico <- forecast(
  modelo_cuadratico,
  h = length(validacion)
)

# COMPARAR LOS TRES MODELOS
comparacion <- rbind(
  Seasonal_Naive = accuracy(pronostico_snaive, validacion)[2, c("RMSE", "MAE", "MAPE")],
  TSLM = accuracy(pronostico_tslm, validacion)[2, c("RMSE", "MAE", "MAPE")],
  TSLM_Cuadratico = accuracy(pronostico_cuadratico, validacion)[2, c("RMSE", "MAE", "MAPE")]
)

print(round(comparacion, 3))


# EVALUACIÓN CON VENTANA DESLIZANTE
# Funciones de pronóstico para tsCV
f_snaive <- function(y, h) {
  snaive(y, h = h)
}

f_tslm <- function(y, h) {
  modelo <- tslm(y ~ trend + season)
  forecast(modelo, h = h)
}

# Función para evaluar un modelo con una ventana dada
evaluar_cv <- function(funcion, nombre, ventana) {

  errores <- tsCV(
    entrenamiento,
    forecastfunction = funcion,
    h = 12,
    window = ventana
  )

  data.frame(
    modelo = nombre,
    ventana = ventana,
    RMSE_h1 = sqrt(mean(errores[, 1]^2, na.rm = TRUE)),
    RMSE_h12 = sqrt(mean(errores[, 12]^2, na.rm = TRUE)),
    MAE_h1 = mean(abs(errores[, 1]), na.rm = TRUE),
    MAE_h12 = mean(abs(errores[, 12]), na.rm = TRUE)
  )
}

# Comparar modelos y tamaños de ventana
resultados_cv <- rbind(
  evaluar_cv(f_snaive, "Seasonal Naive", 60),
  evaluar_cv(f_tslm, "TSLM", 60),
  evaluar_cv(f_snaive, "Seasonal Naive", 84),
  evaluar_cv(f_tslm, "TSLM", 84)
)

print(round(
  resultados_cv[, c("ventana", "RMSE_h1",
                   "RMSE_h12", "MAE_h1", "MAE_h12")],
  3
))

print(resultados_cv)

write.csv(
  resultados_cv,
  "data/processed/resultados_cv.csv",
  row.names = FALSE
)


# DESCOMPOSICIÓN DE SERIES TEMPORALES
# Descomposición aditiva
descomp_aditiva <- decompose(
  ventas_ts,
  type = "additive"
)

# Descomposición multiplicativa
descomp_multiplicativa <- decompose(
  ventas_ts,
  type = "multiplicative"
)

# GUARDAR LAS DESCOMPOSICIONES
png(
  "figures/descomposicion_aditiva_madrid.png",
  width = 1600,
  height = 1200,
  res = 160
)

plot(descomp_aditiva)

dev.off()


png(
  "figures/descomposicion_multiplicativa_madrid.png",
  width = 1600,
  height = 1200,
  res = 160
)

plot(descomp_multiplicativa)

dev.off()


# AJUSTE ESTACIONAL
# Ajuste aditivo
ventas_ajustadas_aditiva <- ventas_ts -
  descomp_aditiva$seasonal

# Ajuste multiplicativo
ventas_ajustadas_multiplicativa <- ventas_ts /
  descomp_multiplicativa$seasonal

# Guardar comparación gráfica
png(
  "figures/ventas_ajustadas_estacionalidad_madrid.png",
  width = 1600,
  height = 900,
  res = 160
)

plot(
  ventas_ts,
  type = "l",
  main = "Ventas de Madrid: ajuste estacional",
  ylab = "Índice de ventas",
  xlab = "Año"
)

lines(ventas_ajustadas_aditiva, lty = 2)
lines(ventas_ajustadas_multiplicativa, lty = 3)

legend(
  "topleft",
  legend = c(
    "Serie original",
    "Ajuste aditivo",
    "Ajuste multiplicativo"
  ),
  lty = c(1, 2, 3),
  bty = "n"
)

dev.off()