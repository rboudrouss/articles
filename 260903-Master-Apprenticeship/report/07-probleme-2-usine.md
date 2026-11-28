# Problème 3, la confiance déléguée avec l'usine QA {#sec:usine}

La génération de code de test étant devenue une capacité banalisée, la question d'ingénierie porte sur les conditions auxquelles un agent non fiable par hypothèse peut produire du test digne de confiance au sens de la Déf. 3. La réponse construite est un système, l'usine QA, en production depuis le 27/07/2026. La production de l'usine chiffrée dans ce chapitre relève du régime (c) défini au chapitre méthode (§\ref{sec:methode}), les chiffres de l'expérience pilote (§\ref{sec:usine-pilote}), antérieurs à l'usine, restant comptés dans la production directe (Tab. \ref{tab:production-directe}).

## La question et les hypothèses de défaillance {#sec:usine-question}

Le projet a été traité comme un problème de défaillance avant d'être un problème de fonctionnalité. La roadmap, écrite avant la première ligne de code, nomme quatre risques et leur oppose chacun un mécanisme (tableau des risques, Tab. \ref{tab:risques}).

\begin{table}[htbp]
\caption{Les quatre risques nommés dans la roadmap avant le premier code, et le mécanisme opposé à chacun.}
\label{tab:risques}
\small
\setlength{\tabcolsep}{4pt}
\begin{tabular}{L{2.5cm} L{7.3cm} L{5.4cm}}
\toprule
Risque & Énoncé & Mécanisme opposé \\
\midrule
Circularité & l'IA écrit les features, les tests et les correctifs, donc elle valide son propre travail & validation humaine aux frontières de publication (architecture, §\ref{sec:usine-archi}) \\
\addlinespace[2.5pt]
Goodhart \cite{goodhart1984} & prise comme métrique de succès, la couverture brute sera gonflée & la métrique retenue est la part des features couvertes par un test \textit{validé humainement} \\
\addlinespace[2.5pt]
Dérive & tests verts par construction, sélecteurs inventés & un gate qui rejoue au lieu de croire (gate, §\ref{sec:usine-gate}), ce qui ferme le faux vert mais non le test creux (limites, §\ref{sec:usine-reponse}) \\
\addlinespace[2.5pt]
Coût de vérification & si relire coûte aussi cher qu'écrire, la délégation ne rapporte rien & point d'entrée humain unique et contrats de sortie analysés par script \\
\bottomrule
\end{tabular}
\end{table}

L'agent est non fiable par hypothèse, l'effort porte donc sur la solidité de ce qui l'encadre. Trois hypothèses en découlent.

**H1.** Un agent encadré par des vérifications déterministes rejouées produit du test digne de confiance.

**H2.** Le geste humain se déplace de l'écriture vers la validation.

**H3.** Le signal construit du socle d'intégration continue au LiveEncoder (§\ref{sec:socle} à \ref{sec:oracle}), c'est-à-dire un rapport de test daté, lisible par une machine et détaillé test par test, suffit comme condition d'arrêt. Il doit dire à lui seul si une boucle peut s'arrêter ou doit reprendre, faute de quoi un agent n'a rien sur quoi conclure et un humain doit aller regarder à sa place.

Tout fichier livré en commit par le dispositif doit enfin satisfaire un invariant de sûreté (au sens logique du terme et non de la Déf. 1), que le gate (§\ref{sec:usine-gate}) fait tenir.

$$\forall\, f \text{ livré en commit} : \text{emplacement autorisé}(f) \;\wedge\; \text{exécuté par le gate}(f) \;\wedge\; \text{verdict vert rejoué}(f)$$

## L'expérience pilote de la boucle sandcastle {#sec:usine-pilote}

**H1** a d'abord été testée à petite échelle sur la suite du LiveEncoder (§\ref{sec:oracle}), en mai et juin. La boucle d'agent, utilisant la bibliothèque d'orchestration sandcastle \cite{sandcastle}, part d'un PRD de test de 483 lignes, décomposé en 72 issues dans un tracker (beads \cite{beads}) à graphe de dépendances. L'exécution se fait par lots de deux sandboxes Docker avec un worktree git par issue, chaque sandbox enchaînant un agent implémenteur plafonné à 10 itérations et soumis à la règle du test vert obligatoire avant tout commit (boucle tant que ce n'est pas atteint), puis un agent relecteur à checklist bloquante. Le merge final est humain, l'IA ne poussant jamais sur la branche d'intégration.

Une règle de sûreté en est sortie, née d'agents surpris à verdir un run en désactivant des tests. Elle impose « jamais de `test.fixme` ni de `skip`, jamais de commit rouge » et est versionnée dans les prompts.

La boucle a ensuite été rejouée hors du LiveEncoder, notamment sur kafkalogfilter (26/06), un pipeline analytics Python qui analyse les logs des CDN, sans aucun test et avec cinq hotfixes de production dans les deux mois précédents. La suite produite est de la caractérisation \cite{feathers2004} au sens du chapitre LiveEncoder (§\ref{sec:oracle}), par exemple un test de régression par hotfix de production tracé par le hash du commit qu'il rejoue et le rejeu d'un corpus de données réel de 44 Mo anonymisé. Un PRD de 143 lignes, exécuté en orchestration agentique, a livré 96 tests en une journée. Les bugs réels trouvés pendant l'écriture de la suite n'ont pas été corrigés, la correction étant hors du mandat QA. Ils sont devenus des échecs documentés, un test « failure-on-fix » fige le comportement cassé et cassera le jour du correctif, et une issue documente le fix proposé (règle « les tests documentent l'état actuel », §\ref{sec:oracle}).

L'orchestration comprime l'exécution et laisse la conception intacte, le PRD restant une étape manuelle. Les manques du prototype étaient tout aussi visibles que ses apports. Rien ne déclenchait ces boucles, rien n'inventoriait ce qui restait à tester, et les livrables n'avaient ni états ni frontières de publication. L'usine est l'ajout de ces trois choses, un déclencheur, un inventaire et des cycles de vie.

## L'architecture de l'usine {#sec:usine-archi}

L'usine est un service permanent, déclenché par des timers, qui surveille les cinq dépôts du parc. À chaque poll, elle lit l'état de leurs pipelines GitLab, en déduit ce qu'il y a à faire, confie la production à des agents spécialisés, un par mission, et dépose le résultat en attente d'un arbitrage humain. Elle ne fusionne rien et ne publie rien d'elle-même.

C'est ce qui la sépare du prototype sandcastle (§\ref{sec:usine-pilote}). Le prototype était lancé à la main sur un backlog fini d'issues déjà rédigées, sur un seul dépôt, et se terminait en même temps que ce backlog. L'usine n'a pas de backlog d'entrée, elle décide à chaque poll de ce qu'elle traite et sur quel dépôt.

Le fichier `registry/<slug>/features.yaml` inventorie les features de chaque dépôt cible en identifiants `FEAT-NNN` et constitue le point central du dispositif, les agents n'étant que des producteurs autour de lui. Chaque entrée porte un niveau de confiance `proposed | validated | rejected` dont les transitions sont réservées à l'humain. Le registre est versionné dans git, une validation est donc un commit et une review un `git show`. Une base Postgres n'en tient que le miroir, pour les tableaux de bord.

L'usine s'appuie sur un registre git plutôt que sur une base de données et n'exécute qu'un agent à la fois sous verrou `flock`, l'intérêt principal étant de garder le dispositif assez transparent pour la validation humaine. Ces décisions sont consignées avec leur alternative écartée au registre des décisions (annexe \ref{annexe-adr}). Le schéma de flux de la Fig. \ref{fig:flux-poll} suit un poll de bout en bout (une itération complète du cycle API $\rightarrow$ base $\rightarrow$ agents $\rightarrow$ publication $\rightarrow$ commit), et fait apparaître la \emph{fournée}, la production de tests d'une nuit pour un projet donné, livrée sur une MR draft unique où s'empilent les fournées successives.

```{.mermaid format=pdf caption="Le flux d'un poll, déclenché par timers systemd (11 h, 14 h, 17 h, nuit de 20 h à 9 h). Seuls les rectangles y sont des agents, les scripts déterministes portant une double bordure, les décisions (dont le gate) un losange, les stockages un cylindre et les objets GitLab un parallélogramme.\label{fig:flux-poll}"}
flowchart TB
    POLL[["Poller (script déterministe)"]] -->|"1 · poll"| GL[/"GitLab, API en lecture seule<br/>pipelines, jobs, rapports Allure"/]
    POLL -->|"2 · échec de tests"| TRIAGE["agent triage"]
    POLL -->|"3 · nouveau merge ou extraction non terminée"| EXTRACT["agent extract"]
    POLL -->|"4 · nuit uniquement, 1 fournée max/projet"| TODO{"reste-t-il des tests<br/>à implémenter ?"}
    TODO -->|"non, ou pas de plan"| PLANNER["agent planner"]
    TODO -->|"oui"| WRITER["agent writer"]
    EXTRACT -->|"features proposed"| REG[("Registre versionné git")]
    TRIAGE -->|"issues draft + verdicts.json"| REG
    PLANNER -->|"plan de test, golden path à valider"| REG
    WRITER --> GATE{"GATE"}
    GATE -->|"OK"| MRS[/"MR draft sur GitLab"/]
    GATE -->|"KO"| REJ(("rejet"))
    REG --> HUM(["Validation Humaine"])
    HUM -->|"5 · issues approved"| PUB[["publication GitLab (script)"]]
    HUM -->|"6 · fix approuvé sur l'issue<br/>(champ mr: approved)"| FIX["agent fix<br/>ne push pas lui-même"] --> MRS
    POLL -->|"7 · sync registre"| DB[("Postgres")]
    DB -->|"affichage"| GRAF(["Grafana, tableaux de bord"])
```

La production de tests se fait en deux temps et par deux agents distincts. Le planner lit le registre, ne retient que les features `validated` et écrit le plan de test du dépôt, `plan.yaml`, qu'il crée s'il n'existe pas et complète sinon. Chaque item y porte un identifiant permanent `TG-NNN`, la feature couverte, le fichier de test visé, le scénario attendu et un statut. Le writer ne touche pas au registre, il prend les items du plan, écrit les fichiers correspondants et rend son état dans le même plan, `done` ou bloqué avec un champ `reason` qui motive le blocage. Le plan est versionné à côté du registre, un humain peut donc le relire et l'amender entre deux fournées.

Chaque agent dispose des seuls droits nécessaires à sa mission (tableau des droits, Tab. \ref{tab:agents-droits}), l'accès au navigateur passant par MCP\footnote{Model Context Protocol, protocole ouvert qui relie un agent à des outils externes, ici le pilotage d'un navigateur.}.

\begin{table}[htbp]
\caption{Droits par rôle d'agent (moindre privilège).}
\label{tab:agents-droits}
\small
\setlength{\tabcolsep}{4pt}
\begin{tabular}{L{2.0cm} L{3.6cm} L{5.4cm} L{3.2cm}}
\toprule
Agent & Mission & Outils autorisés & Jamais \\
\midrule
extract & inventaire des features & lecture/écriture de fichiers & Bash, réseau \\
\addlinespace[2.5pt]
triage & diagnostic des échecs & lecture/écriture, sur des logs préparés par le script & Bash, il ne peut pas exécuter de code \\
\addlinespace[2.5pt]
planner & plan de fournée & lecture/écriture, modèle léger & navigateur (MCP) \\
\addlinespace[2.5pt]
writer & écrire les tests & Bash en allowlist étroite (les runners de test uniquement), navigateur MCP pour l'E2E, plafonné à 80 tours & git, pour qu'il ne puisse pas contourner le gate \\
\addlinespace[2.5pt]
fix & MR de correction & git local (status, diff, add, commit) & push, reset \\
\bottomrule
\end{tabular}
\end{table}

Leurs sorties sont aussi encadrées. Chaque agent doit remplir un contrat (pattern YAML) que le script rejette quand il ne le reconnaît pas. Le triage classe ainsi chaque échec dans une catégorisation fermée de six verdicts (`flaky`, `test-outdated`, `bug-test`, `bug-code`, `env`, `bug-upstream`). La publication obéit à la même contrainte, les labels GitLab appartenant à un vocabulaire fermé parce que l'API crée sans le signaler tout label inconnu, et un niveau de confiance non reconnu étant dégradé en `proposed` plutôt que validé par accident. Les extraits réels sont reproduits à l'annexe du cadre agentique (\ref{annexe-cadre}).

Les livrables suivent enfin trois cycles de vie explicites (Fig. \ref{fig:cycles-vie}), où chaque transition porte le seul acteur autorisé à la franchir. Aucune transition vers un état validé ou publié n'est accessible à un agent, et la fusion appartient à l'équipe cible.

```{.mermaid format=pdf caption="Les trois cycles de vie des livrables de l'usine. Chaque flèche porte le seul acteur autorisé à franchir la transition, et aucune n'est accessible à un agent.\label{fig:cycles-vie}"}
%%{init: {'themeVariables': {'fontSize': '18px'}}}%%
flowchart LR
    subgraph F["cycle feature"]
        direction LR
        f0("proposed") -->|"humain"| f1("validated")
        f0 -->|"humain"| f2("rejected")
    end
    subgraph I["cycle issue"]
        direction LR
        i0("draft") -->|"humain"| i1("approved")
        i0 -->|"humain"| i2("rejected")
        i1 -->|"script"| i3("published")
    end
    subgraph M["cycle MR"]
        direction LR
        m0("draft") -->|"humain"| m1("ready")
        m1 -->|"équipe cible"| m2("merged")
    end
    F ~~~ I ~~~ M
```

À la racine du projet se trouve un fichier `ACTIONS.md` régénéré à chaque poll qui liste tout ce qui attend une intervention/validation humaine.

## Le gate rejoue au lieu de croire {#sec:usine-gate}

Le writer annonce des tests verts, et le script `gate_and_commit` relance lui-même la commande sur les fichiers produits, ne commitant que ce qu'il a vérifié. Le principe est celui de l'\textit{assured LLMSE} \cite{alshahwan2024assured}, c'est-à-dire que ce que produit le modèle n'est accepté qu'après des vérifications rejouables par la machine. TestGen-LLM, chez Meta, applique ce principe en soumettant chaque test candidat à trois filtres successifs, il doit compiler, passer sur chacune des cinq exécutions, puis faire gagner de la couverture \cite{alshahwan2024}. Le gate décrit ici en est la déclinaison à l'échelle de l'usine.

```
gate_and_commit(fournée F, config C) :
    N ← fichiers créés par le writer
    si C ne définit aucune commande de gate               → REJET
    si un f de N est hors des emplacements C.test_globs   → REJET
    si un fichier existant est modifié hors C.editable    → REJET
    si aucun f de N ne matche C.test_file_globs           → REJET
    pour chaque commande de gate g de C (unit, e2e) :
        rejouer g sur N, exécution réelle, par le script
        si verdict != vert                                → REJET
    git add de la seule liste vérifiée N, commit, nettoyage du reste
    # tout REJET jette TOUTE la fournée et restaure le plan
```

L'agent a dérivé sous ce gate dès le 29/07, deux jours après la mise en production. Une fournée de sept fichiers sur le CMS a été intégralement jetée, le writer ayant violé une règle de périmètre qui ne lui avait jamais été transmise. La règle méta qui en est sortie est qu'aucune règle de gate ne doit être invisible depuis le prompt. Emplacements autorisés, fichiers éditables et commandes de gate sont depuis injectés dans le prompt du writer.

Le dernier étage est l'arbitrage. Un champ `human_review` posé sur un item bloqué du plan prime sur le jugement des agents et reste intouchable par le planner comme par le writer, le premier cas étant l'item TG-002 où l'arbitrage humain contredisait le plan (extrait de `plan.yaml`, annexe \ref{annexe-cadre}). À la frontière de publication, rien ne part sur GitLab sans un passage humain `draft → approved`.

## Résultats mesurés {#sec:usine-resultats}

Le système est en production depuis le 27/07/2026, au sens d'un déclenchement par timers systemd jour et nuit, d'une autonomie nocturne totale depuis le 30/07, accordée par l'encadrement au vu des garde-fous décrits plus haut, et de livrables déposés dans les GitLab des équipes dès le premier jour. Le tableau par dépôt cible (Tab. \ref{tab:usine-repos}) donne l'état au gel final, auquel s'ajoutent 62 fournées de génération dont 35 effectivement livrées et 79 831 lignes de test dans 230 fichiers.

\begin{table}[htbp]
\caption{L'usine par dépôt cible au 12/08/2026 (gel final). Issues publiées comptées au registre (convention de comptage à l'annexe des merge requests, \ref{annexe-mrs}), sélection reproduite à l'annexe des issues (\ref{annexe-issues}). Fermetures et MR comptées côté GitLab. Le tiret de la colonne des cas livrés signale que l'usine ne génère pas de tests sur la testsuite, où elle ne fait que du triage et des correctifs.}
\label{tab:usine-repos}
\small
\setlength{\tabcolsep}{4pt}
\begin{tabular}{L{3.2cm} L{2.5cm} L{1.6cm} L{1.8cm} L{1.9cm} L{3.3cm}}
\toprule
Dépôt & Features (dont validées) & Cas livrés & Issues publiées & Fermées (GitLab) & MR liées (GitLab) \\
\midrule
hexa-player & 74 (73) & 613 & 25 & 16/25 & 8, dont 7 fusionnées \\
cms & 838 (60) & 3\,064 & 16 & 0/16 & 1, fermée sans fusion \\
kafkalogfilter & 145 (76) & 982 & 35 & 0/35 & 1, draft \\
shaka-player & 21 (20) & 122 & 5 & 1/5 & 2, dont 1 fusionnée \\
testsuite & 95 (59) & — & 16 & 5/16 & 6, dont 5 fusionnées (1 pré-usine, annexe \ref{annexe-mrs}) \\
\midrule
\textbf{Total} & \textbf{1\,173 (288)} & \textbf{4\,781} & \textbf{97} & \textbf{22/97} & \textbf{18, dont 13 fusionnées} \\
\bottomrule
\end{tabular}
\end{table}

Le coût machine se chiffre à 687 runs d'agents, dont 265 appartiennent à une boucle de crash survenue du 06 au 08/08. Chaque run d'extraction du CMS mourait immédiatement, mais le libellé de cette erreur n'était pas reconnu par le filtre de quota des scripts, qui classait ces runs en échec ordinaire au lieu de déclencher le report d'une heure prévu pour ce cas. Le poller a donc relancé l'extraction toutes les cinq minutes jusqu'au réarmement du quota. Ces 265 runs avortés ont un coût négligeable, et ce soucis a été corrigé. Restent 422 runs utiles, pour 15,94 M de tokens de sortie, 62 heures d'exécution cumulées. Les agents s'exécutent sur des modèles Claude d'Anthropic épinglés par rôle dans la configuration, claude-opus-5 pour tous les rôles à l'exception du planner, confié à claude-sonnet-5, sa mission de lecture et de priorisation se satisfaisant d'un modèle plus léger.

## Réponse et limites {#sec:usine-reponse}

Les trois hypothèses posées en ouverture (§\ref{sec:usine-question}) ne se vérifient pas au même degré, avec un recul court, le dispositif comptant moins de trois semaines de production au gel. Le cas de shaka-player va dans le sens de H1, le gate ayant refusé trois fournées qu'il n'avait pas pu rejouer avant de laisser passer 122 cas une fois l'environnement réparé.

H3 se vérifie surtout par la négative, c'est quand le signal manque que son rôle se voit. Un dépôt dont les jobs ne publient pas de rapport détaillé reste hors de portée du triage, l'usine voyant un pipeline rouge sans pouvoir dire quel test a échoué ni pourquoi, donc sans pouvoir en tirer un diagnostic ni décider si l'affaire est close. C'est ce qui a tenu kafkalogfilter et le CMS à l'écart jusqu'à ce que la boucle Allure du socle d'intégration continue (§\ref{sec:socle}) y soit refermée, entre le 03/08 et le 12/08. Là où ce signal existait, il a effectivement servi de condition d'arrêt. Le signal Allure existe désormais sur les cinq dépôts, mais il n'est vert en continu que sur deux, ce qui borne ce que l'hypothèse peut prétendre.

H2 est en revanche à moitié vérifiée. Le geste humain a bien quitté l'écriture mais il ne s'est pas reporté pour autant sur la validation, l'humain n'ayant pas suivi le débit de la machine.  
Sur la fenêtre du 03/08 au 12/08, les cas de test livrés et les issues publiées ont plus que doublé (2 741 cas et 63 issues de plus) et l'inventaire a crû de moitié (408 features de plus), pendant que tout ce qui mesure la confiance restait figé à l'unité près, 288 features validées, 22 issues fermées, 13 MR fusionnées et aucun verdict de triage confirmé. Au gel, les 170 verdicts de triage attendent tous une confirmation humaine, 883 features attendent une validation (sur les 885 non validées, 2 sont dépourvues de niveau de confiance, défaut d'extraction) et 13 issues restent en draft.

Le gate établit que le test est au bon endroit, que ni `src/` ni un test existant n'ont été touchés et qu'une exécution réelle lancée par le script sort verte. Il ferme donc le faux vert, mais pas le test creux, celui qui ne porte aucune assertion, qui est isolé par des doublures au point de ne traverser aucun code de production, ou qui fige un comportement déjà faux. Un tel test passe tous les contrôles du gate, et seule la relecture humaine l'attrape aujourd'hui, ce qui ramène le coût de vérification que le tableau des risques (Tab. \ref{tab:risques}) voulait précisément éviter. Le mécanisme déterministe qui manque est un contrôle négatif, rejouer le nouveau test contre une version volontairement cassée du code et exiger le rouge, un test qui reste vert contre un code cassé ne contraignant rien. C'est un test de mutation \cite{jia2011} borné à un mutant, et il s'insère là où le gate rejoue déjà. Deux approximations moins chères existent, refuser un fichier sans aucune assertion et exiger un delta de couverture non nul sur les lignes visées.

La dernière limite porte sur la durée de vie de cette production. Une évaluation de huit modèles sur 22 374 variantes de programmes montre que les tests générés par LLM s'ancrent sur la surface du code plus que sur son comportement, le taux de passage tombe à 66,5 \% après une modification sémantique, mais aussi à 78,9 \% après un refactoring pourtant sans effet sur le comportement, et à la régénération 18,1 \% seulement des tests sont conservés \cite{haroon2026}. Rapportées à l'usine, les 79 831 lignes livrées vieilliront donc au rythme du churn des dépôts cibles. Le dispositif a une réponse, le verdict `test-outdated` du triage, mais elle est réactive, un test généré n'est réexaminé que lorsqu'il casse, et elle repose sur une confirmation humaine dont H2 vient de montrer qu'elle ne suit pas le débit.
