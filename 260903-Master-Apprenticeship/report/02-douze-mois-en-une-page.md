# Douze mois résumés {#sec:douze-mois}

La période couverte court du 18 août 2025 au 12 août 2026, date du gel final de tous les chiffres de ce rapport. Elle est entrecoupée de deux périodes académiques (du 20/09 au 30/11/2025 et du 14/02 au 12/04/2026), soit environ sept mois et demi effectifs en entreprise sur douze mois calendaires. Le Gantt général de la Fig. \ref{fig:gantt} situe les onze périodes **P0 à P10**, qui ne couvrent que le temps passé en entreprise. Ces identifiants sont réutilisés tels quels dans tout le rapport, du corps aux annexes.

```{.mermaid format=pdf caption="Gantt général de la période, P0–P10 (grain semaine). Les barres grises sont les deux périodes académiques.\label{fig:gantt}"}
gantt
    dateFormat YYYY-MM-DD
    axisFormat %m/%y
    tickInterval 1month
    todayMarker off
    section Université
    Période académique                         :done, u1, 2025-09-20, 2025-11-30
    Période académique                         :done, u2, 2026-02-14, 2026-04-12
    section Socle et player
    P0 Onboarding et premières contributions   :p0, 2025-08-18, 2025-08-31
    P1 Découverte stack player, débuts de la suite :p1, 2025-09-01, 2025-09-19
    P2 Formalisation QA et industrialisation   :p2, 2025-12-01, 2026-01-31
    P3 CMS vague 1, abandonnée                 :crit, p3, 2026-01-14, 2026-02-06
    P4 Transition avant départ                 :p4a, 2026-02-07, 2026-02-13
    P4 Maintenance ci-scripts au retour        :p4b, 2026-04-13, 2026-04-22
    section Oracle perceptuel
    P5 LiveEncoderCore sous CI                 :p5, 2026-04-15, 2026-04-20
    P6 Fondations de la testsuite              :p6, 2026-04-17, 2026-05-17
    section Usine
    P7 Prototype sandcastle                    :p7, 2026-05-18, 2026-06-15
    P8 Généralisation à deux terrains          :p8, 2026-06-15, 2026-06-30
    P9 Durcissement CMS, conception de l'usine :p9, 2026-07-01, 2026-07-26
    P10 Usine QA en production                 :active, p10, 2026-07-27, 2026-08-12
    Gel final des chiffres                      :milestone, 2026-08-12, 0d
```

Les tableaux de la production directe (Tab. \ref{tab:production-directe}) et de la production déléguée (Tab. \ref{tab:production-deleguee}) chiffrent ce travail en deux blocs, le premier pour la production directe, livrée et versionnée sous revue humaine, le second pour la production déléguée à l'usine QA (§\ref{sec:usine}) sur les dix-sept jours de P10.

\begin{table}[htbp]
\caption{Production directe par période, chiffres gelés au 12/08/2026.}
\label{tab:production-directe}
\centering
\small
\setlength{\tabcolsep}{4pt}
\begin{tabular}{L{0.6cm} L{4.1cm} L{0.8cm} L{6.7cm} L{3.5cm}}
\toprule
P & Objet & Sem. & Livrables & Statut \\
\midrule
P0 & Onboarding, fork shaka & 2 & 2 MR\footnotemark{} (tests Google en CI) & fusionné \\
\addlinespace[2.5pt]
P1 & Débuts de la suite player & 3 & infra de test 3 niveaux, 1\textsuperscript{re} E2E\footnotemark{}, refonte webpack & fusionné (via la MR de P2) \\
\addlinespace[2.5pt]
P2 & Formalisation QA, industrialisation & 9 & 372 tests player, riskmaps, 2 composants CI & en production \\
\addlinespace[2.5pt]
P3 & CMS vague 1 & 3,5 & 46 commits, 6 issues sécurité & perte actée \\
\addlinespace[2.5pt]
P4 & Transition, maintenance & 2,5 & ci-scripts, bumps players & en production \\
\addlinespace[2.5pt]
P5 & LiveEncoderCore sous CI & 1 & 14 PHPUnit, 3 jobs CI, 15 pipelines & MR draft, ouverte \\
\addlinespace[2.5pt]
P6 & Fondations de la testsuite & 4,5 & 33 pytest, 5 primitives d'oracle média & fusionné \\
\addlinespace[2.5pt]
P7 & Prototype sandcastle, sonde streamprobe & 4 & 86 Playwright, 42/72 issues fermées, 41 pytest & prototype validé, repris par l'usine QA (§\ref{sec:usine}) \\
\addlinespace[2.5pt]
P8 & Généralisation à deux terrains & 2 & $\sim$720 CMS, $\sim$100 kafkalogfilter & fusionné \\
\addlinespace[2.5pt]
P9 & Durcissement CMS, conception de l'usine & 4 & roadmap de l'usine, risques nommés a priori & aboutit à P10 \\
\bottomrule
\end{tabular}
\end{table}
\addtocounter{footnote}{-2}
\stepcounter{footnote}\footnotetext{\textit{Merge request} : proposition de modification du code soumise à revue avant fusion sur GitLab.}
\stepcounter{footnote}\footnotetext{\textit{End-to-End} : test de bout en bout qui exerce le produit entier comme le ferait un utilisateur. Se rapproche le plus possible des conditions en production.}

\begin{table}[htbp]
\caption{Production déléguée supervisée par l'usine QA sur P10 (27/07 $\rightarrow$ 12/08/2026, date du gel). Une fournée est la production de tests d'une nuit pour un projet (§\ref{sec:usine-archi}).}
\label{tab:production-deleguee}
\centering
\small
\setlength{\tabcolsep}{4pt}
\begin{tabular}{L{2.4cm} L{2.6cm} L{2.5cm} L{3.2cm} L{1.9cm} L{2.6cm}}
\toprule
Commits du dépôt usine & Features inventoriées & Fournées de génération & Cas de test générés livrés & Issues publiées & Merge requests (GitLab) \\
\midrule
707, dont 216 du poller & 1\,173, dont 288 validées humainement & 62, dont 35 livrées & 4\,781, soit 79\,831 lignes en 230 fichiers & 97 & 18, dont 13 fusionnées \\
\bottomrule
\end{tabular}
\end{table}

La production directe (Tab. \ref{tab:production-directe}) totalise environ 1 400 cas de test en quatre langages (TS/Jest et Playwright, Python/pytest, PHP/PHPUnit, JS/Karma), et 26 MR dont 18 fusionnées au 12/08/2026.

Les conventions de comptage des deux blocs sont détaillées à l'annexe des merge requests (\ref{annexe-mrs}).