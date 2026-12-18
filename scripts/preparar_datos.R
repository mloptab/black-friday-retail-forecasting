# SELECCIÓN DE COMUNIDADES AUTÓNOMAS

"""
Google Trends utiliza <1 para valores inferiores a 1.
Se reemplazan provisionalmente por 0.5 para poder modelizarlos.
Se conservan los valores originales y una variable indicadora.
La influencia de esta aproximación se evaluará posteriormente.
Los índices regionales están normalizados por separado. 
"""

# comunidades a estudiar
comunidades <- c(
    "10 Comunitat Valenciana",
    "13 Madrid, Comunidad de"
)

# seleccionar las observaciones de ventas
ventas_seleccionadas <- ventas[ventas[["Comunidades y Ciudades Autónomas"]] %in% comunidades, ]

# seleccionar las observaciones de ocupación
ocupacion_seleccionada <- ocupacion[ocupacion[["Comunidades y Ciudades Autónomas"]] %in% comunidades, ]

# COMPROBACIONES
dim(ventas_seleccionadas)
dim(ocupacion_seleccionada)

# observaciones por comunidad autónoma
table(ventas_seleccionadas[["Comunidades y Ciudades Autónomas"]])
table(ocupacion_seleccionada[["Comunidades y Ciudades Autónomas"]])

# comparar valores ausentes
sum(is.na(ventas_seleccionadas[["Total"]]))
sum(is.na(ocupacion_seleccionada[["Total"]]))


# UNIR VENTAS Y OCUPACIÓN

# seleccionamos las columnas relevantes
ventas_base <- ventas_seleccionadas[c("Comunidades y Ciudades Autónomas", "Periodo", "Total")]
ocupacion_base <- ocupacion_seleccionada[c("Comunidades y Ciudades Autónomas", "Periodo", "Total")]

# renombramos las columnas para evitar conflictos
names(ventas_base) <- c("comunidad", "periodo", "ventas")
names(ocupacion_base) <- c("comunidad", "periodo", "ocupacion")

# union
panel_ine <- merge(
    ventas_base,
    ocupacion_base,
    by = c("comunidad", "periodo"),
    all = FALSE
)


# COMPROBAR EL RESULTADO DE LA UNIÓN

dim(panel_ine)
head(panel_ine)

# observaciones por comunidad
table(panel_ine$comunidad)

# comprobar duplicados
anyDuplicated(panel_ine[c("comunidad", "periodo")])

# valores ausentes
colSums(is.na(panel_ine))

# INCORPORAR DATOS DE GOOGLE TRENDS POR COMUNIDAD AUTÓNOMA

trends_valencia_base <- data.frame(
  comunidad = "10 Comunitat Valenciana",
  periodo = sub("-", "M", trends_valencia$Mes),
  interes_bf = trends_valencia[[2]]
)

trends_madrid_base <- data.frame(
  comunidad = "13 Madrid, Comunidad de",
  periodo = sub("-", "M", trends_madrid$Mes),
  interes_bf = trends_madrid[[2]]
)

# Unir los datos regionales
trends_panel <- rbind(
  trends_valencia_base,
  trends_madrid_base
)

# Comprobar el resultado
dim(trends_panel)
head(trends_panel)


# UNIR LOS DATOS DE GOOGLE TRENDS CON EL PANEL DEL INE

panel_completo <- merge(
    panel_ine,
    trends_panel,
    by = c("comunidad", "periodo"),
    all.x = TRUE
)

# comprobar dimensiones y visualizar las primeras filas
dim(panel_completo)
head(panel_completo)

# valores ausentes
colSums(is.na(panel_completo))

# comprobar duplicados por comunidad y mes
anyDuplicated(panel_completo[c("comunidad", "periodo")])

# valores marcados como inferiores a 1
sum(panel_completo$interes_bf == "<1", na.rm = TRUE)

# valores iguales a 0
sum(panel_completo$interes_bf == "0", na.rm = TRUE)

# recuento por comunidad
table(panel_completo$comunidad, panel_completo$interes_bf == "<1")


# EXPLORAR VALORES ESPECIALES DE GOOGLE TRENDS

# extraer el mes a partir del periodo
panel_completo$mes <- substr(panel_completo$periodo, 6, 7)

# contar valores <1 por mes
table(panel_completo$mes, panel_completo$interes_bf == "<1")

# examinar los valores de noviembre
noviembre <- panel_completo[panel_completo$mes == "11", c("comunidad", "periodo", "interes_bf")]


# INSPECCIONAR VALORES ESPECIALES

# localizar los registros cuyo interés es 0
panel_completo[panel_completo$interes_bf == "0", c("comunidad", "periodo", "interes_bf")]

# examinar datos de noviembre de todos los añños 
noviembre <- panel_completo[panel_completo$mes == "11", c("comunidad", "periodo", "ventas", "ocupacion", "interes_bf")]
print(noviembre)


# TRATAMIENTO DE LOS VALORES <1 DE GOOGLE TRENDS

# Identificar valores inferiores a 1
panel_completo$interes_bf_menor1 <-
  panel_completo$interes_bf == "<1"

# Crear una variable numérica, utilizando 0.5 para <1
panel_completo$interes_bf_num <- as.numeric(
  ifelse(
    panel_completo$interes_bf_menor1,
    0.5,
    panel_completo$interes_bf
  )
)


# VALIDACIONES
summary(panel_completo$interes_bf_num)
sum(is.na(panel_completo$interes_bf_num))
range(panel_completo$interes_bf_num)
sum(panel_completo$interes_bf_num == 0)


# EXPORTAR EL PANEL PROCESADO
write.csv(
    panel_completo,
    "data/processed/panel_black_friday.csv",
    row.names = FALSE,
    fileEncoding = "UTF-8"
)


panel_verificacion <- read.csv(
  "data/processed/panel_black_friday.csv"
)

dim(panel_verificacion)
sum(is.na(panel_verificacion$interes_bf_num))
head(panel_verificacion)