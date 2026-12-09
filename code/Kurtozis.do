* Boucle pour calculer l'asymétrie et la kurtosis pour toutes les variables numériques
ds, has(type numeric)
foreach var in `r(varlist)' {
    summarize `var', detail
    local skewness = r(skewness)
    local kurtosis = r(kurtosis)
    di "Skewness of `var': `skewness'"
    di "Kurtosis of `var': `kurtosis'"
}

***************************************************

* Histogramme avec estimation de densité pour la variable 'gdp'
histogram gdp, frequency normal
graph export histogram_gdp.png, replace

* Diagramme de densité
kdensity gdp
graph export density_gdp.png, replace

*********************************************

* Box plot pour 'gdp'
graph box gdp
graph export boxplot_gdp.png, replace

************************************************

* Q-Q plot pour 'gdp'
qnorm gdp
graph export qqplot_gdp.png, replace

***********************************************

* Scatter plot entre 'gdp' et une autre variable économique 'investment'
scatter gdp investment
graph export scatter_gdp_investment.png, replace

************************************************
* Combinaison d'histogramme, box plot, et Q-Q plot pour 'gdp'
graph combine (histogram gdp, width(3000)) (graph box gdp, width(3000)) (qnorm gdp, width(3000))
graph export combined_gdp.png, replace
