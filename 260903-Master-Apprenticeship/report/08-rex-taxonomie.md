# La testabilité prédit l'exploitabilité par agents {#sec:rex-technique}

Les trois chapitres précédents ont construit des oracles de coût croissant, et il reste à dire ce qui décide de leur rendement. Les propriétés qui rendent un produit testable par un humain, des invariants stables, un signal détaillé et des tests rejouables, sont aussi celles qui le rendent exploitable par des agents. Le CMS sert ici de démonstration, étant le terrain le plus difficile du parc et le seul à avoir été abordé trois fois dans l'année, à produit et à équipe constants.

## Le CMS aux trois passages {#sec:cms-trois-passages}

Le CMS est un monorepo NestJS/TypeORM d'environ 250 routes REST et GraphQL et trois frontends Angular dont une application TV, avec le rythme de développement le plus soutenu du parc. Trois passages s'y sont succédé dans l'année, à la main, avec un outillage multi-agents, puis sous l'usine.

Le premier passage est manuel, et il échoue. La vague 1 (46 commits, +7 126/−1 939) construit un harnais Jest d'intégration, des tests de sécurité sur l'authentification et des specs de composants Angular, et remonte 6 anomalies de sécurité en issues GitLab.  
\indent La cause de l'échec ne tient pas à la suite elle-même. Sur les quatre mois suivants, l'équipe produit a poussé 281 commits sur la branche principale, soit +188 387/−60 321 lignes de churn\footnote{\textit{Churn}, volume de code réécrit sur une période, mesuré ici en lignes ajoutées et supprimées sur la branche principale.}. Les tests, ancrés sur les internals (composants et guards), devenaient obsolètes plus vite qu'ils n'étaient écrits. La suite a échoué par son point d'ancrage. Le critère qui en découle vaut pour tout le parc : un oracle n'a de valeur que si son invariant est plus stable que le churn du système testé.

Le deuxième passage avec la boucle sandcastle ne change que ce point d'ancrage. La vague 2 teste en boîte noire, et n'exerce plus que les routes HTTP publiques. Le harnais démarre l'application réelle contre des instances Postgres et Redis éphémères (Testcontainers \cite{testcontainers}) et ne remplace que ce qui la relie à l'extérieur.  
\indent Reste à dire quel contrat a été spécifié. L'authentification de l'application TV suit le déroulé complet d'OAuth 2.0 Device Authorization Grant (RFC 8628 \cite{rfc8628}). Les droits d'accès tiennent dans une table qui donne, pour chaque couple méthode et chemin, la réponse attendue pour un visiteur anonyme, un utilisateur et un administrateur. Un plan de test de 311 lignes en tire environ 720 cas répartis en 64 fichiers, avec 11 fabriques de données typées et 5 bugs backend documentés avec leur cause. L'exécution a été déléguée à un workflow multi-agents et a tenu en trois jours ouvrés. La conception, elle, est restée du temps humain. Et l'invariant de contrat a survécu au churn qui avait mis fin à la vague 1.

Le troisième passage place le CMS sous l'usine (§\ref{sec:usine}). Le dépôt y devient le plus gros registre du parc, 838 features inventoriées au gel dont 60 seulement validées. Le goulot de validation exposé aux limites de l'usine (§\ref{sec:usine-reponse}) s'y concentre. La production suit la même asymétrie, avec 3 064 cas de test livrés sur une branche `qa` jamais fusionnée et une MR de tests générés fermée sans fusion.

Le dépôt a malgré tout donné 16 issues publiées, dont 3 bugs critiques sur le paiement trouvés pendant l'autonomie d'août. Le contraste avec hexa-player mesure la testabilité, pas l'effort consenti. Hexa-player, petit, stable et déjà équipé (chapitre player, §\ref{sec:player}), est validé à 73/74, quand le CMS, volumineux et soumis à un fort churn, produit beaucoup et convertit peu en confiance.

## Une typologie des oracles construits

Le problème de l'oracle, posé en mise en contexte (§\ref{sec:contexte}), veut que le coût soit dans le verdict et non dans l'exécution. Le Tab. \ref{tab:taxonomie} décompose ce coût pour les quatre familles d'oracles construites pendant l'alternance, chaque case renvoyant à un fait des trois chapitres précédents. La quatrième famille est d'une autre nature, jugeant les trois autres plutôt qu'un produit, son invariant étant qu'un run doit produire un verdict et qu'un rapport vert doit être digne de confiance.

\begin{table}[htbp]
\caption{Les quatre familles d'oracles construites, leur coût, leur durabilité au churn et leurs faux positifs. Chaque case renvoie à un fait chiffré du corps du rapport.}
\label{tab:taxonomie}
\footnotesize
\setlength{\tabcolsep}{3pt}
\begin{tabular}{L{2.6cm} L{3.2cm} L{2.6cm} L{3.2cm} L{3.4cm}}
\toprule
Famille & Coût de construction & Coût d'exécution & Durabilité au churn & Faux positifs \\
\midrule
\textbf{Structurels}, player (§\ref{sec:player}) et vague 1 CMS & élevé, cinq mois pour 372 tests & faible à moyen, Chromium sur MR, 5 navigateurs sur main & celle de l'ancrage, tient sur le contrat public et le tag upstream, cède sur les internals (cas du CMS, §\ref{sec:cms-trois-passages}) & modérés, contenus par des assertions sur l'état du média (\texttt{readyState}, \texttt{currentTime}) \\
\addlinespace[2.5pt]
\textbf{Perceptuels}, chaîne de verdict (§\ref{sec:oracle}) & très élevé, mires vraies par construction, référence bit-identique, seuils calibrés (VMAF $\geq$ 80) & élevé, décodage et calcul VMAF, nécessite une instance bare-metal & haute, le flux de sortie survit au refactoring interne & contenus, le verdict est conjonctif et le type \texttt{Result} sépare la panne d'oracle du flux mauvais (annexe \ref{annexe-oracles}) \\
\addlinespace[2.5pt]
\textbf{Caractérisation}, legacy figé (§\ref{sec:oracle}, kafkalogfilter §\ref{sec:usine-pilote}) & moyen, lecture du legacy, environnement reconstruit en conteneur, golden files et corpus rejoué & faible & très haute par construction, fige le comportement actuel & voulus et lisibles, le test « failure-on-fix » de kafkalogfilter (§\ref{sec:usine-pilote}) \\
\addlinespace[2.5pt]
\textbf{Méta-oracles}, le dispositif de verdict jugé (§\ref{sec:usine}) & le plus élevé, toute l'infrastructure de l'usine, qui prend les trois familles pour matière première & modéré, gate qui rejoue, boucle bornée (un agent à la fois, fournées plafonnées) & haute, l'invariant porte sur le dispositif et non sur le produit testé & intolérables en boucle, cas de l'image CI sans libvmaf (issue \#2, annexe \ref{annexe-issues}) \\
\bottomrule
\end{tabular}
\end{table}

Ces quatre profils de coût se résument en un critère à trois conditions. Un produit est exploitable par agents si (i) ses invariants sont plus stables que son churn, (ii) son signal remonte en granularité test et (iii) un gate peut rejouer localement ses tests. Appliqué aux cinq dépôts du parc, ce critère retrouve les résultats mesurés de l'usine (§\ref{sec:usine-resultats}), la confrontation étant faite dépôt par dépôt au Tab. \ref{tab:critere}.

\begin{table}[htbp]
\caption{Le critère (i)--(iii) confronté aux résultats mesurés de l'usine (§\ref{sec:usine-resultats}), dépôt par dépôt, au gel du 12/08/2026. Les deux dernières colonnes sont les mêmes ratios pour tous les dépôts, features validées sur features inventoriées et issues fermées sur issues publiées, repris du tableau par dépôt (Tab. \ref{tab:usine-repos}).}
\label{tab:critere}
\small
\setlength{\tabcolsep}{4pt}
\begin{tabular}{L{2.4cm} L{2.7cm} L{2.8cm} L{2.3cm} L{2.1cm} L{2.1cm}}
\toprule
Dépôt & (i) invariant plus stable que le churn & (ii) signal en granularité test & (iii) gate rejouable localement & Features validées & Issues fermées \\
\midrule
hexa-player & oui, contrat public & oui & oui & 73/74 & 16/25 \\
\addlinespace[2.5pt]
shaka-player & oui, tag upstream & oui & oui & 20/21 & 1/5 \\
\addlinespace[2.5pt]
testsuite & oui, flux de sortie & oui, rouge mais détaillé & oui & 59/95 & 5/16 \\
\addlinespace[2.5pt]
kafkalogfilter & oui, legacy figé & acquis en août seulement & oui & 76/145 & 0/35 \\
\addlinespace[2.5pt]
cms & partiel & partiel & oui & 60/838 & 0/16 \\
\bottomrule
\end{tabular}
\end{table}

Les deux ratios se lisent ensemble, le premier disant ce que l'inventaire a converti en features de confiance et le second ce que la production a converti en corrections effectives. Seul hexa-player boucle le cycle complet, et les deux dépôts qui ne ferment aucune issue sont ceux dont une condition manquait, kafkalogfilter n'ayant acquis son signal détaillé qu'en août et le CMS restant sous un churn plus rapide que ses invariants. La testabilité prédit donc le rendement de l'automatisation plus qu'elle n'en conditionne la mise en place, l'usine ayant tourné partout, y compris là où le critère n'était pas rempli, mais sans y convertir sa production en confiance.

## Retour à la question initiale

La mise en contexte (§\ref{sec:contexte}) demandait contre quoi décider qu'un comportement est correct, et par quel mécanisme produire ce verdict. La réponse tient en trois points.

Aucun système testé ne fournit sa propre référence, il faut la choisir, et c'est là que se trouve la vraie décision d'ingénierie. Ce qui rend un ancrage bon n'est pas qu'il décrive fidèlement le comportement attendu, mais qu'il bouge moins vite que le code qu'il sert à juger. Le contrat public du player et le tag de l'upstream ont tenu, les internals du CMS ont cédé (§\ref{sec:cms-trois-passages}). Le mécanisme du verdict dépend ensuite de ce que le produit laisse observer. Quand une sortie exacte existe, on compare. Quand le code ne peut pas être modifié, on fige le comportement constaté. Quand aucune sortie exacte n'est calculable, cas du flux vidéo, on mesure et on pose un seuil. Dans tous les cas, l'oracle doit pouvoir dire qu'il n'a pas pu juger, sans quoi ses propres pannes passent pour des verdicts négatifs.

La question a fini par se déplacer. Dès lors que la production des tests est déléguée, ce qu'il faut juger n'est plus le produit mais le dispositif qui rend les verdicts. Les trois notions de la mise en contexte s'y appliquent telles quelles, l'invariant devenant qu'un run doit produire un verdict et qu'un rapport vert doit être digne de confiance. Reste que la Déf. 3 attache la valeur d'un verdict à la décision qu'il permet de prendre. Les limites de l'usine (§\ref{sec:usine-reponse}) le vérifient en creux, une production que personne ne valide ne produit aucune confiance, quelle que soit sa qualité.
