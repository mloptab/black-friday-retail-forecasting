# Inspección inicial de los datos. 

# comprobar directorio de trabajo y los archivos disponibles
getwd()
list.files("data/raw")

# ver las primeras lienas del CSV del INE
readLines("data/raw/ine_ventas.csv", n = 8)

# ver las primeras lineas del CSV de Google Trends
readLines("data/raw/trends_espana.csv", n = 8)


# IMPORTAR DATOS ORIGINALES

# INE: separador ; y decimal ,
ventas <- read.csv2(
    "data/raw/ine_ventas.csv", 
    stringsAsFactors = FALSE, 
    check.names = FALSE
    )

# INE: índice de ocupación
ocupacion <- read.csv2(
  "data/raw/ine_ocupacion.csv",
  stringsAsFactors = FALSE,
  check.names = FALSE
)

# Google Trends: omitir las dos primeras líneas
trends_espana <- read.csv(
    "data/raw/trends_espana.csv", 
    skip = 2, 
    stringsAsFactors = FALSE, 
    check.names = FALSE
    )

# Google Trends: Comunidad Valenciana
trends_valencia <- read.csv(
  "data/raw/trends_valencia.csv",
  skip = 2,
  stringsAsFactors = FALSE,
  check.names = FALSE
)

# Google Trends: Madrid
trends_madrid <- read.csv(
  "data/raw/trends_madrid.csv",
  skip = 2,
  stringsAsFactors = FALSE,
  check.names = FALSE
)


# EXPLORACION DE LOS DATOS DEL INE

# comunidades autónomas disponibles
unique(ventas[["Comunidades y Ciudades Autónomas"]])

# número de comunidades autónomas
length(unique(ventas[["Comunidades y Ciudades Autónomas"]]))

# primer y último periodo disponible
range(ventas[["Periodo"]])

# número de meses distintos
length(unique(ventas[["Periodo"]]))

# comprobar si existen valores ausentes
sum(is.na(ventas[["Total"]]))
sum(is.na(ocupacion[["Total"]]))


# COMPROBAR LA ESTRUCTURA DEL PANEL

# Número de observaciones por comunidad autónoma
table(ventas[["Comunidades y Ciudades Autónomas"]])

# ¿Todas las comunidades tienen 132 observaciones?
all(table(ventas[["Comunidades y Ciudades Autónomas"]]) == 132)

# ¿Hay alguna comunidad y mes repetidos?
anyDuplicated(
  ventas[c("Comunidades y Ciudades Autónomas", "Periodo")]
)

# Repetimos las comprobaciones para ocupación
all(table(ocupacion[["Comunidades y Ciudades Autónomas"]]) == 132)

anyDuplicated(
  ocupacion[c("Comunidades y Ciudades Autónomas", "Periodo")]
)


# COMPROBAR LA CORRESPONDENCIA ENTRE VENTAS Y OCUPACIÓN
setequal(
  paste(ventas[["Comunidades y Ciudades Autónomas"]], ventas[["Periodo"]]),
  paste(ocupacion[["Comunidades y Ciudades Autónomas"]], ocupacion[["Periodo"]])
)

# Comprobar que los tres archivos de Google Trends contienen los mismos meses y en el mismo orden

identical(trends_espana$Mes, trends_valencia$Mes)
identical(trends_espana$Mes, trends_madrid$Mes)


# VALIDACION DE LAS NUEVAS SERIES REGIONALES

archivos_nuevos <- c(
  "trends_cataluna.csv",
  "trends_andalucia.csv",
  "trends_pais_vasco.csv",
  "trends_galicia.csv",
  "trends_aragon.csv",
  "trends_castilla_leon.csv"
)

# Importar los archivos
tablas <- lapply(archivos_nuevos, function(archivo) {
  read.csv(
    file.path("data/raw", archivo),
    skip = 2,
    stringsAsFactors = FALSE,
    check.names = FALSE
  )
})

# Resumen de las comprobaciones
comprobacion <- data.frame(
  archivo = archivos_nuevos,
  filas = sapply(tablas, nrow),
  columnas = sapply(tablas, ncol),
  inicio = sapply(tablas, function(x) x$Mes[1]),
  fin = sapply(tablas, function(x) tail(x$Mes, 1))
)

print(comprobacion)

# ¿Todos contienen exactamente los mismos meses?
meses_referencia <- tablas[[1]]$Mes

coinciden_meses <- all(sapply(tablas, function(x) {
  identical(x$Mes, meses_referencia)
}))

print(coinciden_meses)

# Detener la ejecución si las fechas no coinciden
stopifnot(coinciden_meses)