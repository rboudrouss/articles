# Méthode de travail et outils {#sec:methode}

## Outils existants, ajouts et évaluations

L'environnement en place repose sur un GitLab auto-hébergé, utilisé pour l'intégration continue des produits, et sur un registre npm privé. Un serveur Allure\footnote{Allure \cite{allure} est un outil de génération de rapports de tests, utilisé ici pour centraliser et consulter les résultats des différentes campagnes.} a été ajouté avec l'équipe DevOps afin de centraliser les rapports issus des différentes suites.

Les outils ont été choisis en fonction de leur adéquation avec les besoins identifiés et avec l'environnement existant. SonarQube a été conservé comme job d'analyse mais n'a pas été intégré aux vérifications bloquantes, ses résultats étant jugés moins pertinents dans ce contexte que ceux des linters déjà utilisés, et son exploitation supposant une discipline de traitement de la dette qui n'était pas une priorité de l'entreprise. BrowserStack a été écarté, son parc d'appareils ne comprenant pas de téléviseurs alors que les produits concernés sont principalement utilisés sur ce type de support. Stagehand, un outil d'E2E piloté par IA, a été étudié en décembre 2025 mais n'a pas été retenu en raison de son coût et de son caractère non déterministe.

## Suivi, revue et restitution

Le travail s'inscrit dans le fonctionnement quotidien des équipes de développement, notamment par la participation à leurs réunions quotidiennes, qui permettent de faire évoluer les tests selon l'avancement des développeurs et de suivre les issues remontées. Les orientations techniques ont également bénéficié des retours de l'équipe, la conception des pipelines CI s'appuyant sur les remarques de l'architecte et de l'encadrant. Pour l'encodeur live, un point hebdomadaire, mis en place et animé par l'alternant, s'est tenu chaque jeudi du 23/04 au 16/07/2026 avec un ingénieur senior de l'équipe vidéo et un stagiaire de cette même équipe, élargi selon les sujets à l'architecte et à la direction technique.

La revue des merge requests est systématique, aucun livrable n'est fusionné sans relecture. Les MR liées aux tests et à la CI sont relues par l'encadrant, celles concernant le player le sont également par le développeur principal du player.

Le travail a par ailleurs fait l'objet de deux restitutions. Une première présentation QA interne, consacrée au bilan de la mission sur le player et à ses suites, a eu lieu le 02/01/2026. La seconde, préparée et donnée par l'alternant le 27/05/2026 devant l'ensemble de l'entreprise et de ses filiales, portait sur la méthode de travail avec des agents IA, de la spécification (PRD, registres de décisions) au découpage en issues, jusqu'à l'orchestration d'agents en sandboxes démontrée avec le prototype du chapitre sur l'usine QA (§\ref{sec:usine}). Elle s'est conclue par la diffusion d'un compte-rendu et d'une procédure d'installation permettant aux équipes de rejouer le dispositif.

## Le cadre de travail avec l'IA

Une grande partie du code réalisé en entreprise a été produite avec l'aide de modèles génératifs. Cette utilisation s'est accompagnée d'un cadre structuré autour de trois règles, dont la mise en œuvre est développée dans chaque chapitre concerné :

1. **L'humain spécifie et valide**, les éléments nécessaires à la production étant définis en amont au travers des PRD\footnote{\textit{Product Requirements Document} : document de spécification fixant périmètre, priorités et critères d'acceptation avant toute production.} et des plans de test détaillés.
2. **La production est vérifiée avant d'être retenue**, les résultats d'un agent n'étant pas valides par défaut mais soumis à un mécanisme déterministe capable de rejouer les tests produits, principe d'abord appliqué au prototype avec la règle du « test vert obligatoire avant commit » puis intégré aux contrôles de l'usine, le gate (§\ref{sec:usine-gate}).
3. **La production est tracée**, les commits portant des trailers de co-signature ou un marqueur textuel apposé par les boucles d'orchestration, et chaque invocation d'agent étant journalisée (architecture de l'usine, §\ref{sec:usine-archi}).

Pour distinguer les formes de production dans la suite du rapport, trois régimes sont retenus.

* **Régime (a) : écrit à la main.** Il correspond à l'ensemble de l'ère player, du socle d'intégration continue au chapitre player (§\ref{sec:socle}–\ref{sec:player}), et ne comporte aucun marqueur particulier.
* **Régime (b) : co-écrit en session interactive.** Le code est produit avec l'aide d'un assistant, puis relu et retravaillé. Les commits portent des trailers de co-signature et les livrables concernés sont signalés dans le texte.
* **Régime (c) : généré par l'usine sous gate.** La production est réalisée par le système d'orchestration puis soumise aux contrôles et aux validations humaines. Elle est comptabilisée séparément dans le tableau de la production déléguée (Tab. \ref{tab:production-deleguee}).

## Intégration continue {#sec:socle}

L'intégration continue est le socle qui permet à l'infrastructure de test de fonctionner, notamment en distribuant les artefacts relatifs aux tests mais aussi en centralisant leurs résultats. Ce socle repose sur deux composants GitLab CI/CD \cite{gitlabcomponents} qui peuvent être consommés facilement par n'importe quel projet du GitLab de l'entreprise via `include: component:...@vx.y.z`.  
\indent Le composant **publish-npm** publie les paquets versionnés sur le registre privé, que ce soit une release ou une version de test pouvant ainsi être installée pour tester une modification sans toucher à `latest`. Il est utilisé par tous les projets qui distribuent des paquets JavaScript, notamment les couches du player.  
\indent Le composant **send-allure** transmet les rapports de test au serveur Allure, avec `project_id` déduit du dépôt et de la branche. Il est utilisé dès que des tests sont présents dans le projet, ce qui centralise tous les rapports produits en pipeline.

Ce socle, conçu en janvier pour des humains, est devenu six mois plus tard central pour l'usine détaillée au §\ref{sec:usine}.
