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