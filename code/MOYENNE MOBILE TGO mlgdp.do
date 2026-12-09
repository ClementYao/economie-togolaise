// Charger les données
use "/mnt/data/TD 2024.dta", clear

// Afficher les premières observations pour vérifier les données
list in 1/10

// Définir l'ordre de la moyenne mobile (par exemple, ici 5 périodes de chaque côté)
local m 5

// Générer une variable d'index
gen index = _n

// Calculer la moyenne mobile centrée d'ordre 2m+1
gen moy_mobile = 0
forvalues i = -`m'/`m' {
    gen temp = lgdpr[index+`i'] if index+`i'>0 & index+`i'<=_N
    replace moy_mobile = moy_mobile + temp
    drop temp
}
replace moy_mobile = moy_mobile / (2*`m'+1)

// Calculer l'écart cyclique
gen ecart_cyclique = lgdpr - moy_mobile

// Visualiser les résultats
twoway (line lgdpr index, sort) ///
       (line moy_mobile index, sort lcolor(red)) ///
       (line ecart_cyclique index, sort lcolor(blue))

// Commenter les résultats
display "La moyenne mobile permet de dégager la tendance de la série temporelle."
display "L'écart cyclique représente les fluctuations autour de cette tendance."
display "Les limitations de cette méthode incluent la perte de données aux extrémités de la série et la nécessité de connaître la durée du cycle à l'avance."