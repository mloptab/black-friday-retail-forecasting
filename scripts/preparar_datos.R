
# IMPORTAR DATOS DEL INE

ventas <- read.csv2(
  "data/raw/ine_ventas.csv",
  stringsAsFactors = FALSE,
  check.names = FALSE
)

ocupacion <- read.csv2(
  "data/raw/ine_ocupacion.csv",
  stringsAsFactors = FALSE,
  check.names = FALSE
)

# CONFIGURAR LAS COMUNIDADES Y SUS ARCHIVOS

mapa_regiones <- data.frame(
  comunidad = c(
    "01 Andalucía",
    "02 Aragón",
    "07 Castilla y León",
    "09 Cataluña",
    "10 Comunitat Valenciana",
    "12 Galicia",
    "13 Madrid, Comunidad de",
    "16 País Vasco"
  ),
  archivo = c(
    "trends_andalucia.csv",
    "trends_aragon.csv",
    "trends_castilla_leon.csv",
    "trends_cataluna.csv",
    "trends_valencia.csv",
    "trends_galicia.csv",
    "trends_madrid.csv",
    "trends_pais_vasco.csv"
  )
)

# SELECCIONAR Y UNIR LOS DATOS DEL INE

ventas_base <- ventas[
  ventas[["Comunidades y Ciudades Autónomas"]] %in%
    mapa_regiones$comunidad,
  c("Comunidades y Ciudades Autónomas", "Periodo", "Total")
]

ocupacion_base <- ocupacion[
  ocupacion[["Comunidades y Ciudades Autónomas"]] %in%
    mapa_regiones$comunidad,
  c("Comunidades y Ciudades Autónomas", "Periodo", "Total")
]

names(ventas_base) <- c("comunidad", "periodo", "ventas")
names(ocupacion_base) <- c("comunidad", "periodo", "ocupacion")

panel_ine <- merge(
  ventas_base,
  ocupacion_base,
  by = c("comunidad", "periodo")
)

# IMPORTAR Y COMBINAR GOOGLE TRENDS

tablas_trends <- lapply(
  seq_len(nrow(mapa_regiones)),
  function(i) {

    datos <- read.csv(
      file.path("data/raw", mapa_regiones$archivo[i]),
      skip = 2,
      stringsAsFactors = FALSE,
      check.names = FALSE
    )

    data.frame(
      comunidad = mapa_regiones$comunidad[i],
      periodo = sub("-", "M", datos$Mes),
      interes_bf = datos[[2]]
    )
  }
)

trends_panel <- do.call(rbind, tablas_trends)

# UNIR INE Y GOOGLE TRENDS

panel_completo <- merge(
  panel_ine,
  trends_panel,
  by = c("comunidad", "periodo"),
  all.x = TRUE
)

# TRATAR LOS VALORES <1

# Google Trends muestra "<1" para valores inferiores a 1.
# Se utiliza provisionalmente 0.5 como aproximación.
# Conservamos el valor original y una variable indicadora.
# La sensibilidad a esta decisión se analizará después.

panel_completo$interes_bf_menor1 <-
  panel_completo$interes_bf == "<1"

valores <- panel_completo$interes_bf
valores[valores == "<1"] <- "0.5"

panel_completo$interes_bf_num <- as.numeric(valores)

# Extraer mes para el análisis estacional
panel_completo$mes <- as.integer(
  substr(panel_completo$periodo, 6, 7)
)

# VALIDACIONES

print(dim(panel_completo))

print(table(panel_completo$comunidad))

print(colSums(is.na(panel_completo)))

print(
  anyDuplicated(
    panel_completo[c("comunidad", "periodo")]
  )
)

print(summary(panel_completo$interes_bf_num))

# Detener el script si falla una comprobación esencial
stopifnot(
  nrow(panel_completo) == 1056,
  length(unique(panel_completo$comunidad)) == 8,
  all(table(panel_completo$comunidad) == 132),
  anyDuplicated(
    panel_completo[c("comunidad", "periodo")]
  ) == 0,
  !anyNA(panel_completo)
)

# EXPORTAR PANEL PROCESADO

write.csv(
  panel_completo,
  "data/processed/panel_black_friday.csv",
  row.names = FALSE,
  fileEncoding = "UTF-8"
)