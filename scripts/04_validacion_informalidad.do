* 04_validacion_informalidad.do: compara nuestra regla
* con la variable oficial del INEI (ENAHO 2023)
clear all
set more off
global proyecto "D:/brecha_cusco"
global llave "conglome vivienda hogar codperso"
cd "$proyecto/data_raw"

* 1. Descargar la ENAHO 2023 (906)
foreach m in 04 05 {
    capture confirm file "modulo`m'_2023.zip"
    if _rc != 0 {
        shell curl -L -f -o "modulo`m'_2023.zip" "https://proyectos.inei.gob.pe/iinei/srienaho/descarga/STATA/906-Modulo`m'.zip"
    }
    confirm file "modulo`m'_2023.zip"
    unzipfile "modulo`m'_2023.zip", replace
}
cd "$proyecto"
capture log close
log using "resultados/04_validacion_informalidad.log", text replace

* 2. Unir empleo y salud
use "data_raw/906-Modulo04/enaho01a-2023-400.dta", clear
rename *, lower
keep $llave p419a*
tempfile salud
save `salud'

use "data_raw/906-Modulo05/enaho01a-2023-500.dta", clear
rename *, lower
keep $llave ubigeo p204 p205 p206 p208a ocu500 p506r4 p507 ///
    p510a1 p512b fac500a ocupinf
merge 1:1 $llave using `salud', keep(master match) nogenerate

* 3. Los mismos filtros de 2025
keep if (p204 == 1 & p205 == 2) | (p204 == 2 & p206 == 1)
keep if ocu500 == 1 & p208a >= 14
generate cusco = (substr(ubigeo, 1, 2) == "08")

* 4. La misma regla de 2025
destring p506r4, replace
generate agro = inrange(p506r4, 111, 322)
egen seguro_empleador = anymatch(p419a1 p419a2 p419a3 p419a4), values(1)
generate informal = .
replace informal = (p510a1 == 3 | (agro == 1 & p510a1 == 2)) if inlist(p507, 1, 2) & p510a1 < .
replace informal = (seguro_empleador == 0) if inlist(p507, 3, 4, 6)
replace informal = 1 if inlist(p507, 5, 7)

* 5. Comparar con la variable oficial
numlabel _all, add
tabulate ocupinf, missing
generate acierto = (informal == (ocupinf == 1)) if ocupinf < . & informal < .
summarize acierto [aw = fac500a]
tabulate ocupinf informal [aw = fac500a], cell nofreq
tabstat acierto [aw = fac500a], by(p507) statistics(mean n)
tabulate informal cusco [aw = fac500a], column nofreq
tabulate ocupinf cusco [aw = fac500a], column nofreq

log close