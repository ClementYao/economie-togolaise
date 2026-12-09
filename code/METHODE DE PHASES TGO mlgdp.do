// Charger les données
use "/mnt/data/TD 2024.dta", clear

// Afficher les premières observations pour vérifier les données
list in 1/10

// Première étape : première évaluation et extrapolation de la tendance

// Calculer la moyenne mobile arithmétique de 75 périodes
gen moy_mobile_75 = 0
local m 37 // 75/2 = 37.5, arrondir à 37
forvalues i = -`m'/`m' {
    gen temp = lgdpr[_n+`i'] if _n+`i'>0 & _n+`i'<=_N
    replace moy_mobile_75 = moy_mobile_75 + temp
    drop temp
}
replace moy_mobile_75 = moy_mobile_75 / 75

// Calculer la première évaluation de la composante cyclique
gen c1 = lgdpr - moy_mobile_75

// Deuxième étape : correction pour points extrêmes

// Appliquer la moyenne mobile de Spencer
// La moyenne mobile de Spencer est une moyenne mobile spécifique utilisée pour lisser les données
gen spencer_c1 = 0
local w "0.047 0.128 0.191 0.234 0.259 0.265 0.259 0.234 0.191 0.128 0.047"
tokenize `w'
gen spencer_temp = `1'*c1[_n-5] + `2'*c1[_n-4] + `3'*c1[_n-3] + `4'*c1[_n-2] + `5'*c1[_n-1] + ///
                   `6'*c1 + `7'*c1[_n+1] + `8'*c1[_n+2] + `9'*c1[_n+3] + `10'*c1[_n+4] + `11'*c1[_n+5]
replace spencer_c1 = spencer_temp
drop spencer_temp

// Troisième étape : identification des points de retournement

// Calculer la moyenne arithmétique sur 12 mois de la série corrigée des points extrêmes
gen MA12_c1 = 0
local n 6
forvalues i = -`n'/`n' {
    gen temp = spencer_c1[_n+`i'] if _n+`i'>0 & _n+`i'<=_N
    replace MA12_c1 = MA12_c1 + temp
    drop temp
}
replace MA12_c1 = MA12_c1 / 12

// Identifier les points de retournement (potential turning points)
tsline spencer_c1, lcolor(blue) legend(off)
gen index = _n
scatter spencer_c1 index if mod(index,75)==0, ///
    mcolor(red) msize(large) legend(off)

// Quatrième étape : nouvelle évaluation de la tendance (Phase Average Trend)

/// Calculer les valeurs moyennes de phase
gen PA = 0
gen group = ceil(_n/75)
egen mean_PA = mean(lgdpr), by(group)
replace PA = mean_PA
drop mean_PA group

// Appliquer une moyenne mobile d'ordre trois aux valeurs moyennes de phase
gen triplet = 0
local p 1
forvalues i = -`p'/`p' {
    gen temp = PA[_n+`i'] if _n+`i'>0 & _n+`i'<=_N
    replace triplet = triplet + temp
    drop temp
}
replace triplet = triplet / 3

// Ajuster le niveau de la tendance
gen trend = PA
replace trend = (lgdpr[_n-1] - PA[_n-1]) + triplet

// Appliquer une moyenne mobile d'ordre douze pour lisser la tendance
gen smooth_trend = 0
local s 6
forvalues i = -`s'/`s' {
    gen temp = trend[_n+`i'] if _n+`i'>0 & _n+`i'<=_N
    replace smooth_trend = smooth_trend + temp
    drop temp
}
replace smooth_trend = smooth_trend / 12

// Visualiser les résultats
tsline lgdpr smooth_trend, lcolor(black red) legend(order(1 "LGDPR" 2 "Smooth Trend"))

****************************************************

Graphique

// Graphique de la série originale (lgdpr) et de la moyenne mobile sur 75 périodes (moy_mobile_75)
twoway (line lgdpr index) (line moy_mobile_75 index, lcolor(red)), ///
    legend(order(1 "LGDPR" 2 "Moyenne mobile (75 périodes)"))

// Graphique de la première évaluation de la composante cyclique (c1)
twoway (line c1 index), xtitle("") ytitle("Première évaluation de la composante cyclique")

// Graphique de la série corrigée des points extrêmes avec la moyenne mobile de Spencer (spencer_c1)
twoway (line spencer_c1 index), xtitle("") ytitle("Série corrigée des points extrêmes (Spencer)")

// Graphique de la moyenne arithmétique sur 12 mois de la série corrigée des points extrêmes (MA12_c1)
twoway (line MA12_c1 index), xtitle("") ytitle("Moyenne arithmétique sur 12 mois (série corrigée)")

// Graphique des valeurs moyennes de phase (PA)
twoway (line PA index), xtitle("") ytitle("Valeurs moyennes de phase")

// Graphique de la tendance ajustée (trend)
twoway (line trend index), xtitle("") ytitle("Tendance ajustée")

// Graphique de la tendance lissée avec une moyenne mobile d'ordre 12 (smooth_trend)
twoway (line smooth_trend index), xtitle("") ytitle("Tendance lissée (moyenne mobile d'ordre 12)")

// Graphique combinant la série originale (lgdpr), la tendance lissée (smooth_trend) et la composante cyclique finale (lgdpr - smooth_trend)
twoway (line lgdpr index, lcolor(black)) ///
    (line smooth_trend index, lcolor(red)) ///
    (line lgdpr index, lcolor(black)) ///
    (line smooth_trend index, lcolor(red)) ///
    (line lgdpr index, lcolor(black)) ///
    , legend(order(1 "LGDPR" 2 "Tendance lissée" 3 "Composante cyclique"))
