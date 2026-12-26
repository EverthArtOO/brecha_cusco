# Brechas salariales de género e informalidad laboral en Cusco

Análisis empírico con la Encuesta Nacional de Hogares (ENAHO) 2025 del INEI.

**Autor:** Everth Arturo Quispe Tacca  
**Curso:** Análisis de datos

## Pregunta económica

¿Cómo influye la informalidad laboral en la brecha de ingresos entre hombres y mujeres en Cusco, y en qué medida el nivel educativo mitiga esta brecha?

## Estructura

```
brecha_cusco/
├── data_raw/      datos originales del INEI (no se modifican)
├── data_clean/    bases limpias: nacional y Cusco
├── scripts/       do-files numerados en orden de ejecución
├── resultados/    registros (log) y resultados
├── diccionario_variables.xlsx
└── README.md
```

## Cómo reproducir el análisis

Se necesita Stata 16 o superior, Windows 10 u 11 y conexión a internet.

1. Cambiar la ruta en la línea `global proyecto` de cada do-file.
2. Ejecutar los scripts en este orden:

| Script | Qué hace |
|---|---|
| `01_descarga.do` | Crea las carpetas y descarga los módulos 300, 400 y 500 |
| `02_limpieza.do` | Une los módulos, filtra la muestra y crea las variables |
| `03_diseno_muestral.do` | Declara el diseño muestral con `svyset` |
| `04_validacion_informalidad.do` | Compara la variable de informalidad con la oficial (ENAHO 2023) |

## Muestra

PEA ocupada de 14 años a más, residente habitual: 56 914 personas en el país y 2168 en Cusco (ubigeo 08).

## Primeros resultados: Cusco, 2025

| Indicador | Estimación | Intervalo de confianza 95 % |
|---|---|---|
| Ingreso mensual promedio, hombres | S/ 1444 | 1309 a 1579 |
| Ingreso mensual promedio, mujeres | S/ 1104 | 1001 a 1206 |
| Tasa de informalidad | 82,3 % | 79,5 % a 85,1 % |

La brecha bruta es de 23,6 %. No controla por educación, informalidad ni otras características.

## Nota sobre la informalidad

La ENAHO 2025 no incluye la variable oficial `ocupinf`. Se reconstruyó con las reglas del INEI y se validó con la ENAHO 2023, donde coincide con la oficial en el 98,9 % de los casos (ponderado). El detalle está en la hoja `decisiones` del diccionario.

## Fuente

Instituto Nacional de Estadística e Informática (INEI). Encuesta Nacional de Hogares 2025 (código 1031) y 2023 (código 906). https://proyectos.inei.gob.pe/microdatos/
