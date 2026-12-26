* 01_descarga.do: baja la ENAHO 2025 del INEI
clear all
set more off
global proyecto "D:/brecha_cusco"

* 1. Crear las carpetas del proyecto
capture mkdir "$proyecto"
foreach c in data_raw data_clean scripts resultados {
    capture mkdir "$proyecto/`c'"
}
cd "$proyecto/data_raw"
* 2. Descargar y descomprimir (1031 = ENAHO 2025)
* 03 = educación, 04 = salud, 05 = empleo e ingresos
* Se usa curl de Windows porque el Java de Stata 16
* no reconoce el certificado del INEI
foreach m in 03 04 05 {
    capture confirm file "modulo`m'.zip"
    if _rc != 0 {
        shell curl -L -f -o "modulo`m'.zip" "https://proyectos.inei.gob.pe/iinei/srienaho/descarga/STATA/1031-Modulo`m'.zip"
    }
    confirm file "modulo`m'.zip"
    unzipfile "modulo`m'.zip", replace
}
* 3. Ver qué se descargó
dir
capture noisily dir "1031-Modulo05"