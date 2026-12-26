* 02_limpieza.do: une los módulos y limpia la base
clear all
set more off
global proyecto "D:/brecha_cusco"
global llave "conglome vivienda hogar codperso"
cd "$proyecto"

* 1. Educación (300): solo lo que necesitamos
use "data_raw/1031-Modulo03/enaho01a-2025-300.dta", clear
rename *, lower
keep $llave p301b p301c
tempfile educacion
save `educacion'

* 2. Salud (400): seguro y quién lo paga
use "data_raw/1031-Modulo04/enaho01a-2025-400.dta", clear
rename *, lower
keep $llave p419*
tempfile salud
save `salud'

* 3. Empleo (500): la base principal
use "data_raw/1031-Modulo05/enaho01a-2025-500.dta", clear
rename *, lower
keep $llave ubigeo dominio estrato p204 p205 p206 p207 p208a ///
    p301a ocu500 p506r4 p507 p510 p510a1 p510b p512a p512b   ///
    p523 p524a1 i524a1 d529t i530a d536 i513t fac500a

* 4. Unir los tres módulos
merge 1:1 $llave using `educacion', keep(master match)
drop _merge
merge 1:1 $llave using `salud', keep(master match)
drop _merge

* 5. Filtros
keep if (p204 == 1 & p205 == 2) | (p204 == 2 & p206 == 1)  // residentes
keep if ocu500 == 1        // PEA ocupada
keep if p208a >= 14        // 14 años a más

* 6. Identificar Cusco (ubigeo 08) y guardar
generate cusco = (substr(ubigeo, 1, 2) == "08")
save "data_clean/enaho2025_nacional.dta", replace
* 7. Ingreso mensual de la ocupación principal
* Dependientes: i524a1 + d529t (pago en especie)
* Independientes: i530a + d536 (autoconsumo)
egen ingreso_anual = rowtotal(i524a1 d529t i530a d536)
generate ingreso_mes = ingreso_anual / 12
replace ingreso_mes = . if ingreso_mes <= 0
generate log_ingreso = ln(ingreso_mes)

* 8. Sexo y educación
generate mujer = (p207 == 2)
recode p301a (1/4 = 1 "Primaria o menos") (5/6 = 2 "Secundaria") ///
    (7/8 = 3 "Superior no univ.") (9/11 = 4 "Universitaria")      ///
    (else = .), generate(nivel_educ)

generate anios_educ = .
replace anios_educ = 0 if inlist(p301a, 1, 2)
replace anios_educ = cond(p301b > 0 & p301b < ., p301b, p301c) if inlist(p301a, 3, 4)
replace anios_educ = 6 + p301b if inlist(p301a, 5, 6)
replace anios_educ = 11 + p301b if inlist(p301a, 7, 8, 9, 10)
replace anios_educ = 16 + p301b if p301a == 11

* 9. Informalidad (reglas del INEI)
destring p506r4, replace
generate agro = inrange(p506r4, 111, 322)
egen seguro_empleador = anymatch(p419a1 p419a2 p419a3 p419a4), values(1)

generate informal = .
replace informal = (p510a1 == 3 | (agro == 1 & p510a1 == 2)) if inlist(p507, 1, 2) & p510a1 < .
replace informal = (seguro_empleador == 0) if inlist(p507, 3, 4, 6)
replace informal = 1 if inlist(p507, 5, 7)

* 10. Etiquetas y guardar
label variable ingreso_mes "Ingreso laboral mensual (S/)"
label variable log_ingreso "Logaritmo del ingreso mensual"
label variable mujer "Mujer (1 = sí)"
label variable anios_educ "Años de educación"
label variable nivel_educ "Nivel educativo"
label variable informal "Empleo informal (1 = sí)"
save "data_clean/enaho2025_nacional.dta", replace

preserve
keep if cusco == 1
save "data_clean/enaho2025_cusco.dta", replace
restore

* 11. Comprobaciones
tabulate p207 mujer
summarize ingreso_mes log_ingreso anios_educ
tabstat anios_educ, by(p301a) statistics(mean min max n)
tabulate informal, missing
tabulate informal cusco [aw = fac500a], column nofreq