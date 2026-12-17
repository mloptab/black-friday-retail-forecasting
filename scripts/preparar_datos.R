# SELECCIÓN DE COMUNIDADES AUTÓNOMAS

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