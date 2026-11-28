# Problème 1, la confiance construite à la main sur un lecteur vidéo {#sec:player}

Le premier problème applique les Définitions 1 et 2 de la mise en contexte (§\ref{sec:contexte}) à une stack de lecture vidéo. Aucun niveau de la stack ne disposait de tests automatisés. La difficulté portait donc sur le choix de leur référence et sur la définition d'un verdict exploitable.

Ce player est le composant par lequel les contenus d'une vingtaine de clients d'Hexaglobe (dont Equidia, PMU, France Galop, Zeturf, Betclic ou la Loterie Romande), arrivent chez leurs spectateurs, chacun recevant un bundle dédié. Une régression livrée ne casse donc pas un site mais un parc, souvent sur des téléviseurs où le diagnostic à distance est coûteux, et c'est ce coût de régression qui justifie l'investissement décrit dans ce chapitre.

La stack compte quatre couches, et chacune appelle une référence qui lui est propre. La Fig. \ref{fig:stack-player} situe les couches et la frontière entre l'upstream de Google et le code Hexaglobe, le tableau des couches (Tab. \ref{tab:couches}) donnant l'invariant et l'oracle de chacune. Les détails internes d'une couche ne sont jamais un invariant, puisqu'ils peuvent évoluer sans modifier ce que la couche du dessus consomme.

```{.mermaid format=pdf caption="La stack de lecture en quatre couches. Chaque couche ne consomme que le contrat de celle du dessous, et c'est ce contrat qui sert d'invariant (Tab. \ref{tab:couches}).\label{fig:stack-player}"}
%%{init: {'themeVariables': {'fontSize': '18px'}}}%%
flowchart LR
    subgraph HEXA["code Hexaglobe"]
        direction LR
        BUNDLES["Bundles propres<br/>à chaque client"] -->|"API exposée<br/>et figée"| HP["@hexaglobe/hexa-player"]
        HP -->|"upstream +<br/>features maison"| FORK["fork @hexaglobe/shaka-player<br/>modifications additives"]
    end
    subgraph GOOGLE["upstream Google, open source"]
        SHAKA["Shaka Player"]
    end
    FORK -->|"rebase sur les<br/>tags de release"| SHAKA
```

\begin{table}[htbp]
\caption{Les quatre couches, leur invariant (Déf. 1) et l'oracle qui en juge (Déf. 2).}
\label{tab:couches}
\small
\setlength{\tabcolsep}{4pt}
\begin{tabular}{L{4.6cm} L{5.4cm} L{5.4cm}}
\toprule
Couche & Invariant (Déf. 1) & Oracle (Déf. 2) \\
\midrule
Shaka Player (Google, open source) \cite{shakaplayer} & features et API figées & les quelque 3\,000 tests déjà fournis par Google \\
\addlinespace[2.5pt]
Fork \texttt{@hexaglobe/\allowbreak{}shaka-player}, modifications additives & le comportement de l'upstream ET l'API des features maison & la suite Google maintenue verte, des tests dédiés jugeant l'API des features maison \\
\addlinespace[2.5pt]
\texttt{@hexaglobe/\allowbreak{}hexa-player} & l'API exposée et figée & assertions sur l'état du DOM, la géométrie des éléments rendus (\texttt{boundingBox}) et la progression du média (\texttt{readyState}, \texttt{currentTime}) \\
\addlinespace[2.5pt]
Bundles propres à chaque client & le rendu de la page livrée, contrôles visibles, non chevauchants, lecture effective & identique à celui de \texttt{@hexaglobe/\allowbreak{}hexa-player}, restreint aux features utilisées \\
\bottomrule
\end{tabular}
\end{table}

## Maintenir et tester le fork

L'invariant du fork ne tient que si le fork reste synchronisable avec l'upstream. Or le fork initial divergeait sans procédure définie de mise à jour, ce qui aurait rendu chaque évolution de Google plus coûteuse à intégrer et à valider.

```{=latex}
\begin{wrapfigure}{r}{0.44\textwidth}
\centering
```

```{.mermaid format=pdf}
%%{init: {'themeVariables': {'fontSize': '18px'}}}%%
flowchart TB
    MAIN["branche main, miroir de l'upstream<br/>(branches de release 4.16.x, 4.17.x)"] -->|"+ patch Hexaglobe"| HX0["main-hexaglobe = v4.16.n + patch"]
    HX0 -->|"bump de patch :<br/>git rebase v4.16.n+1"| HX1["v4.16.n+1 + patch"]
    HX0 -->|"bump de mineure :<br/>git rebase --onto v4.17.0 v4.16.n"| HX2["v4.17.0 + patch"]
    HX2 -->|"tag 4.17.0-hexaglobe-1.0.0"| PUB[/"publication npm par la CI"/]
```

```{=latex}
\caption{La procédure de montée de version du fork, avec la commande git de chaque cas. La publication est un tag sur lequel la CI publie par regex.}\label{fig:fork-rebase}
\end{wrapfigure}
```

Après une exploration de l'historique git, toutes les modifications d'Hexaglobe ont été extraites dans un patch, ce qui a conduit à la réorganisation du dépôt de code.  

Deux branches ont été créées, `main` qui est un simple miroir de l'upstream et `main-hexaglobe` qui porte le patch maison. La procédure de montée de version, définie avec le développeur principal du player et l'encadrant, distingue le bump\footnote{Montée en version.} de patch du bump de version mineure ou majeure (Fig. \ref{fig:fork-rebase}). Le dépôt de Shaka Player s'organise en effet en branches de release (`4.16.x`) : un bump de patch reste sur la même branche et le même historique, alors qu'un bump de mineure ou de majeure rejoue le patch sur la nouvelle base.

Une autre évolution du fork est intervenue dès la première semaine de l'alternance, avec la réintégration de la suite de tests de Google dans la CI GitLab (MR créée le 19/08/2025 et fusionnée le 22/08). Le pipeline met en œuvre une matrice Firefox/ChromeHeadless pour les tests E2E et des conteneurs `node:20` complétés par le JDK nécessaire à la compilation de Shaka Player, les rapports JUnit et la couverture étant remontés dans l'interface des MR.

## Trois niveaux d'oracle

Avant la rédaction des tests, une riskmap a été établie à la lecture du code, d'abord pour identifier les features existantes, ensuite pour estimer leur probabilité de défaillance et leur criticité. Le niveau de risque détermine ensuite le niveau de test visé. Cette lecture a également identifié trois anomalies avant toute exécution, sur des fonctionnalités que la riskmap avait justement classées à risque élevé, chacune remontée en issue GitLab (extrait de la riskmap et détail des trois anomalies à l'annexe \ref{annexe-riskmap}).

La suite compte 372 tests répartis sur les trois niveaux de la pyramide des tests \cite{cohn2009} : 219 tests unitaires et 76 tests d'intégration exécutés par Jest, 77 tests E2E exécutés par Playwright. Ces niveaux diffèrent surtout par la taille du périmètre observé, qui fait varier conjointement la force de l'oracle (Déf. 2) et le coût d'exécution. À la base, l'unitaire isole le player de Shaka Player, remplacé par une doublure injectée au niveau du résolveur de modules. Le verdict est faible, muet sur le produit assemblé, mais rendu en millisecondes et précis à la ligne. Au milieu, l'intégration fait travailler le player avec le vrai Shaka Player dans un DOM simulé, et couvre les contrats entre composants que l'unitaire ne voit pas. Au sommet, l'E2E exerce le produit dans un vrai navigateur sur un vrai flux. C'est le seul oracle à juger l'invariant qui intéresse réellement le client, mais chaque cas se paie en secondes ou en dizaines de secondes et peut échouer pour une cause étrangère au code, latence réseau ou temps de rendu. D'où la forme de la pyramide, une large base bon marché pour le diagnostic, un sommet E2E restreint aux parcours dont l'échec serait le plus coûteux. Les E2E s'exécutent sur le site de démonstration, qui compte 56 pages, avec notamment des tests d'hygiène UI où chaque bouton doit être visible et ne pas chevaucher un autre élément. Ce coût croissant du sommet justifie le rationnement décrit plus loin (Tab. \ref{tab:rationnement}).

Cette suite a été construite par itérations. La MR qui la porte a été ouverte dès le 28/08/2025 comme support de la mission, avant même les premiers tests, écrits en septembre. Une première version a été reprise de manière structurée le 04/12/2025, et la MR a été fusionnée le 22/01/2026, soit environ cinq mois entrecoupés de la première période académique.


## Arbitrage entre coût et couverture

L'oracle E2E étant le plus coûteux, son usage a été indexé sur le risque de chaque étape du développement plutôt que payé partout (Tab. \ref{tab:rationnement}). Le pipeline d'hexa-player est organisé en six stages, du build aux étapes parallélisées de tests unitaires, d'intégration, E2E et de linting, puis à l'agrégation Allure avant l'analyse, la publication npm et le déploiement de la démonstration, ces deux dernières s'appuyant sur les composants du socle d'intégration continue (§\ref{sec:socle}).

\begin{table}[htbp]
\caption{Le rationnement de l'oracle E2E selon le moment du cycle. Le coût croît avec la proximité de la livraison client.}
\label{tab:rationnement}
\small
\setlength{\tabcolsep}{4pt}
\begin{tabular}{L{3.2cm} L{5.4cm} L{6.8cm}}
\toprule
Déclencheur & Oracle E2E payé & Ce qui s'y ajoute \\
\midrule
Merge request & Chromium seul, pour garder un temps de retour compatible avec le cycle de revue & sur les bundles clients, une \textit{review app} à URL unique et expiration automatique, qui intègre la vérification visuelle à la revue \\
\addlinespace[2.5pt]
Branche principale & matrice de 5 navigateurs et environnements, dont desktop, Pixel 5 et iPhone 12 & agrégation Allure de toutes les suites \\
\addlinespace[2.5pt]
Création de tag & la même matrice de 5, avant toute version destinée aux clients & publication npm et déploiement de la démonstration \\
\bottomrule
\end{tabular}
\end{table}

La mise en place de ces pipelines a été précédée d'une refonte du build, webpack 5 remplaçant plus de 1 000 lignes de Bash et des composants Docker, accompagnée de 549 lignes de tests E2E dédiés aux bundles (MR comptées à l'annexe des merge requests, \ref{annexe-mrs}).

## Confiance obtenue et coût humain

En cinq mois, la stack est passée d'aucun test automatisé à 372 tests fusionnés, un fork rebasable sur l'upstream et une CI qui produit les artefacts et centralise les résultats (socle d'intégration continue, §\ref{sec:socle}). Les verdicts satisfont la Déf. 3 en ce qu'ils commandent une décision dans les deux sens : un échec bloque la livraison jusqu'à correction, et un vert obtenu sur la matrice de cinq navigateurs à la release autorise la publication npm.

Chacun de ces 372 tests a demandé une analyse du risque, le choix d'un niveau, la construction d'un oracle et une revue, soit un coût entièrement humain qui ne se partage pas d'un périmètre à l'autre, chaque nouveau produit imposant de refaire ces mêmes étapes. Étendre le dispositif à un parc multi-produits reviendrait donc à augmenter d'autant le temps de validation, à moins de changer le mode de production des tests et de leurs oracles (piste étudiée au chapitre sur l'usine QA, §\ref{sec:usine}).

Les oracles utilisés ici restent structurels, le verdict reposant sur l'état observable du DOM. Le chapitre suivant traite d'un problème où cette observation ne suffit plus, un flux pouvant présenter une structure conforme tout en produisant une image noire, une lecture figée ou une absence de son.
