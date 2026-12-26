* 03_diseno_muestral.do: declara el diseño de la ENAHO
clear all
set more off
global proyecto "D:/brecha_cusco"
cd "$proyecto"
capture log close
log using "resultados/03_diseno_muestral.log", text replace

* 1. Declarar el diseño en las dos bases
foreach b in nacional cusco {
    use "data_clean/enaho2025_`b'.dta", clear
    svyset conglome [pweight = fac500a], strata(estrato)
    save "data_clean/enaho2025_`b'.dta", replace
}

* 2. Informalidad: Cusco y resto del país
use "data_clean/enaho2025_nacional.dta", clear
svy: mean informal, over(cusco)

* 3. Ingreso promedio en Cusco, por sexo
svy, subpop(cusco): mean ingreso_mes, over(mujer)

* 4. ¿Hay ingresos raros en Cusco?
summarize ingreso_mes if cusco == 1, detail
count if ingreso_mes < 50 & cusco == 1

log close
