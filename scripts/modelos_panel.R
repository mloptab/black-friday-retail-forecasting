# CARGAR LIBRERIAS Y DATOS

library(plm)

panel <- read.csv(
    "data/processed/panel_black_friday.csv",
    stringsAsFactors = FALSE
)


# CREAR LA ESTRUCTURA DE PANEL
datos_panel <- pdata.frame(
    panel,
    index = c("comunidad", "periodo")
)

# comprobar la estructura del panel
pdim(datos_panel)
is.pbalanced(datos_panel)


# MODELO DE POOLING
modelo_pool <- plm(
    ventas ~ ocupacion + interes_bf_num,
    data = datos_panel,
    model = "pooling"
)

# MODELO DE EFECTOS FIJOS INDIVIDUALES
modelo_fe <- plm(
  ventas ~ ocupacion + interes_bf_num,
  data = datos_panel,
  model = "within",
  effect = "individual"
)

# Contraste F: pooling frente a efectos fijos individuales
contraste_individual <- pFtest(modelo_fe, modelo_pool)
print(contraste_individual)


# MODELO DE EFECTOS ALEATORIOS
 modelo_re <- plm(
  ventas ~ ocupacion + interes_bf_num,
  data = datos_panel,
  model = "random",
  effect = "individual"
)

summary(modelo_re)

# contraste de Hausman
hausman <- phtest(modelo_fe, modelo_re)
print(hausman)


# MODELO DE EFECTOS FIJOS CON ESTACIONALIDAD
modelo_fe_estacional <- plm(
  ventas ~ ocupacion + interes_bf_num + factor(mes),
  data = datos_panel,
  model = "within",
  effect = "individual"
)

summary(modelo_fe_estacional)


# MODELO DE EFECTOS FIJOS CON ESTACIONALIDAD Y TENDENCIA
# Crear un índice temporal: enero 2015 = 1
panel$tendencia <- (
  as.integer(substr(panel$periodo, 1, 4)) - 2015
) * 12 + as.integer(substr(panel$periodo, 6, 7))

# Actualizar la estructura del panel
datos_panel <- pdata.frame(
  panel,
  index = c("comunidad", "periodo")
)

# Estimar el modelo ampliado
modelo_fe_tendencia <- plm(
  ventas ~ ocupacion + interes_bf_num +
    factor(mes) + tendencia,
  data = datos_panel,
  model = "within",
  effect = "individual"
)

summary(modelo_fe_tendencia)

# MODELO DE EFECTOS FIJOS INDIVIDUALES Y TEMPORALES
modelo_fe_doble <- plm(
  ventas ~ ocupacion + interes_bf_num,
  data = datos_panel,
  model = "within",
  effect = "twoways"
)

summary(modelo_fe_doble)


# CONTRASTE EF INDIVIDUALES VS EF INDIVIDUALES Y TEMPORALES
# H0: los efectos temporales adicionales no son necesarios
# H1: existen efectos temporales adicionales

contraste_temporal <- pFtest(
  modelo_fe_doble,
  modelo_fe
)

print(contraste_temporal)


# SENSIBILIDAD DEL MODELO DE EFECTOS DOBLES

for (valor in c(0, 0.5, 0.99)) {

  datos <- panel

  datos$interes_bf_num[
    datos$interes_bf_menor1
  ] <- valor

  datos <- pdata.frame(
    datos,
    index = c("comunidad", "periodo")
  )

  modelo <- plm(
    ventas ~ ocupacion + interes_bf_num,
    data = datos,
    model = "within",
    effect = "twoways"
  )

  resultado <- summary(modelo)$coefficients[
    "interes_bf_num",
  ]

  cat(
    "Valor:", valor,
    "| Coeficiente:", round(resultado["Estimate"], 4),
    "| p-valor:", round(resultado["Pr(>|t|)"], 5),
    "\n"
  )
}


# DIAGNÓSTICO DE AUTOCORRELACIÓN DE RESIDUOS

indices <- index(datos_panel)

datos_residuos <- data.frame(
  comunidad = as.character(indices[[1]]),
  periodo = as.character(indices[[2]]),
  residuo = as.numeric(residuals(modelo_fe_doble))
)

# Ordenar por comunidad y periodo
datos_residuos <- datos_residuos[
  order(datos_residuos$comunidad, datos_residuos$periodo),
]

# Calcular ACF de primer orden por comunidad
acf_regional <- sapply(
  split(datos_residuos$residuo, datos_residuos$comunidad),
  function(x) {
    acf(x, lag.max = 1, plot = FALSE)$acf[2]
  }
)

print(round(acf_regional, 3))