
# Data Sources

This directory contains the datasets used in the Black Friday retail forecasting project.

## 1. INE — Retail Trade Indicators

**Source:** Instituto Nacional de Estadística (INE), Spain.

- `raw/ine_ventas.csv`: Retail sales index.
- `raw/ine_ocupacion.csv`: Retail employment index.
- Frequency: Monthly.
- Period: January 2015 – December 2025.
- Geographic coverage: 17 autonomous communities.

Original INE tables:
- Sales: https://www.ine.es/jaxiT3/Tabla.htm?t=60111
- Employment: https://www.ine.es/jaxiT3/Tabla.htm?t=60120

## 2. Google Trends — Black Friday

**Source:** https://trends.google.com/

Search term: `black friday`

Files:
- `raw/trends_espana.csv`: Spain.
- `raw/trends_madrid.csv`: Comunidad de Madrid.
- `raw/trends_valencia.csv`: Comunitat Valenciana.

Frequency: Monthly.

Period: January 2015 – December 2025.

Google Trends provides normalized search interest indices.
Regional series downloaded separately should not be interpreted
as directly comparable absolute search volumes.

## 3. Data Processing

The `raw/` directory preserves the downloaded datasets.

The `processed/` directory contains the datasets generated
by the R preprocessing scripts.

In Google Trends, values recorded as `<1` are provisionally
represented as `0.5` for numerical analysis.

The original values and an indicator identifying these
observations are preserved in the processed dataset.

The effect of this approximation will be evaluated later.

## 4. Reproducibility

Data preparation is performed using scripts in `scripts/`.

The processed panel currently contains:
- 2 autonomous communities.
- 132 monthly observations per community.
- Retail sales, retail employment and Black Friday search interest.
