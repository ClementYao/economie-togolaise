// Paramètres du modèle
scalar alpha = 0.33   // Élasticité de la production par rapport au capital
scalar beta = 0.99    // Facteur d'actualisation
scalar delta = 0.025  // Taux de dépréciation du capital
scalar rho = 0.95     // Persistance des chocs technologiques
scalar sigma = 0.01   // Écart-type des chocs technologiques

// Simulation des chocs technologiques
set obs 200
gen t = _n
tsset t
gen epsilon = rnormal(0, sigma)
gen a = 1
replace a = a[_n-1]^rho * exp(epsilon) if _n > 1
label variable a "Chocs technologiques"

// Valeurs initiales pour le capital et la production
gen k = 1
gen y = 1
label variable k "Capital"
label variable y "Production"

// Simulation du modèle RBC
gen i = 0
gen c = 0
label variable i "Investissement"
label variable c "Consommation"
forvalues t = 1/199 {
    replace i = y - c
    replace k = (1 - delta) * k + i
    replace y = a * k^alpha
    replace c = (1 - alpha) * y
}

// Graphique des séries temporelles simulées
tsline y, name(y, replace) title("Évolution de la production") xtitle("Période") ytitle("Production")
tsline c, name(c, replace) title("Évolution de la consommation") xtitle("Période") ytitle("Consommation")
tsline i, name(i, replace) title("Évolution de l'investissement") xtitle("Période") ytitle("Investissement")
tsline k, name(k, replace) title("Évolution du capital") xtitle("Période") ytitle("Capital")
graph combine y c i k, rows(2) title("Séries temporelles simulées du modèle RBC")

// Ajustement des séries pour l'estimation GMM
gen yt_yt1 = y / L.y
gen yt_kt1 = y / L.k
gen it_yt = i / y
gen ct_yt = c / y

// Valeurs initiales des paramètres
matrix init_params = (0.99, 0.025, 0.33)

// Estimation du modèle RBC par la méthode des moments généralisée (GMM)
gmm (yt_yt1 - {beta}*F.yt_yt1*((1-{delta})+{alpha}*F.yt_kt1)) ///
    (yt_kt1 - {alpha}*L.yt_kt1/((1-{delta})+L.yt_kt1)), ///
    instruments(L.yt_yt1 L.yt_kt1) onestep winitial(identity) ///
    from(init_params) vce(robust) technique(nr) 
	
***********************************************************

Commentaires

GMM estimation 

Number of parameters =   3
Number of moments    =   6
Initial weight matrix: Identity                   Number of obs   =        197

------------------------------------------------------------------------------
             |               Robust
             | Coefficient  std. err.      z    P>|z|     [95% conf. interval]
-------------+----------------------------------------------------------------
       /beta |    1.09516          .        .       .            .           .
      /delta |   .1587997   .0012754   124.51   0.000        .1563    .1612995
      /alpha |   .9188036   .0021928   419.00   0.000     .9145057    .9231014
------------------------------------------------------------------------------
Instruments for equation 1: L.yt_yt1 L.yt_kt1 _cons
Instruments for equation 2: L.yt_yt1 L.yt_kt1 _cons

. 
end of do-file



Les résultats de l'estimation GMM du modèle RBC fournissent des informations intéressantes sur les paramètres structurels de l'économie simulée :

Facteur d'actualisation (beta) : Le coefficient estimé pour le facteur d'actualisation est de 1,09516. Cependant, l'écart-type et les intervalles de confiance ne sont pas disponibles, ce qui suggère que l'estimation de ce paramètre peut ne pas être fiable. En théorie, le facteur d'actualisation devrait être compris entre 0 et 1, avec des valeurs typiques proches de 0,99 pour des données trimestrielles. Une valeur supérieure à 1 peut indiquer des problèmes d'identification ou de spécification du modèle.
Taux de dépréciation du capital (delta) : Le taux de dépréciation du capital est estimé à 0,1588, avec un écart-type faible de 0,0013. Cela signifie qu'environ 15,88% du stock de capital se déprécie à chaque période. Ce taux de dépréciation est relativement élevé par rapport aux valeurs généralement observées dans les économies réelles, qui se situent autour de 2,5% par trimestre. Cela peut suggérer que le modèle simule une économie avec une dépréciation rapide du capital.
Élasticité de la production par rapport au capital (alpha) : L'élasticité de la production par rapport au capital est estimée à 0,9188, avec un écart-type faible de 0,0022. Cette valeur est proche de 1, ce qui implique que la production est presque proportionnelle au stock de capital. Dans les économies réelles, l'élasticité de la production par rapport au capital est généralement comprise entre 0,3 et 0,4. Une valeur élevée comme celle estimée ici suggère que le modèle simule une économie très intensive en capital, où le capital joue un rôle dominant dans la production.

Il est important de noter que les instruments utilisés pour les deux équations sont les mêmes (L.yt_yt1 et L.yt_kt1), ce qui peut indiquer une faiblesse potentielle dans l'identification du modèle. Idéalement, chaque équation devrait avoir ses propres instruments spécifiques.
Dans l'ensemble, les résultats de l'estimation GMM suggèrent que le modèle RBC simulé représente une économie avec une forte dépendance au capital, une dépréciation rapide du capital et un facteur d'actualisation potentiellement problématique. Ces caractéristiques peuvent ne pas correspondre parfaitement aux économies réelles, ce qui souligne les limites potentielles du modèle RBC de base pour expliquer les fluctuations économiques observées.
Pour améliorer le modèle, on pourrait envisager d'inclure d'autres éléments tels que le travail, les chocs de préférences, les rigidités nominales ou les imperfections du marché. De plus, une sélection plus rigoureuse des instruments et une analyse de sensibilité des résultats aux valeurs initiales des paramètres pourraient renforcer la robustesse de l'estimation GMM.

II. Graphes

Les graphiques présentent les séries temporelles simulées pour quatre variables clés du modèle de cycle économique réel (RBC) : la production, la consommation, l'investissement et le capital.

Évolution de la production :
La production simulée présente des fluctuations cycliques autour d'une tendance croissante. Ces fluctuations reflètent les chocs technologiques qui affectent la productivité et entraînent des expansions et des récessions. La tendance croissante de la production indique une croissance économique à long terme, résultant de l'accumulation du capital et du progrès technologique.
Évolution de la consommation :
La consommation simulée suit une tendance similaire à celle de la production, mais avec des fluctuations moins prononcées. Cela s'explique par le lissage de la consommation opéré par les ménages, qui cherchent à maintenir un niveau de consommation stable malgré les variations du revenu. La théorie du revenu permanent et de l'hypothèse du cycle de vie suggère que les ménages ajustent leur consommation en fonction de leur revenu permanent anticipé plutôt que des fluctuations transitoires.
Évolution de l'investissement :
L'investissement simulé présente des fluctuations plus marquées que la production et la consommation. Cela reflète la nature volatile de l'investissement, qui est influencé par les anticipations des entreprises quant aux rendements futurs et par le coût du capital. Dans le modèle RBC, les chocs technologiques positifs incitent les entreprises à investir davantage pour profiter de la hausse de productivité, tandis que les chocs négatifs entraînent une baisse de l'investissement.
Évolution du capital :
Le stock de capital simulé augmente de manière régulière au fil du temps, avec de légères fluctuations. Cette accumulation du capital résulte de l'investissement réalisé par les entreprises. Le stock de capital joue un rôle crucial dans le modèle RBC, car il détermine la capacité de production de l'économie. La tendance croissante du capital reflète l'investissement net positif, c'est-à-dire que l'investissement dépasse la dépréciation du capital à chaque période.

L'interaction entre ces variables dans le modèle RBC génère des cycles économiques endogènes. Les chocs technologiques entraînent des fluctuations de la production, qui se répercutent sur la consommation et l'investissement. L'investissement, à son tour, fait varier le stock de capital, qui influence la production future. Ce mécanisme de propagation des chocs explique les co-mouvements observés entre les variables macroéconomiques dans les données réelles.
Cependant, il convient de noter que le modèle RBC de base présente certaines limites. Il se concentre principalement sur les chocs technologiques comme source de fluctuations, négligeant d'autres facteurs tels que les chocs de demande, les imperfections du marché ou les rigidités nominales. De plus, les fluctuations simulées peuvent paraître trop régulières par rapport aux données réelles, qui présentent souvent des caractéristiques plus complexes.
Malgré ces limites, le modèle RBC offre un cadre cohérent pour analyser les interactions entre les variables macroéconomiques et pour étudier les mécanismes de propagation des chocs dans l'économie. Il constitue une base importante pour le développement de modèles plus avancés, tels que les modèles DSGE, qui intègrent des éléments supplémentaires pour mieux reproduire les caractéristiques observées des cycles économiques.