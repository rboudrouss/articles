# Problème 2, la confiance mesurée sur le LiveEncoder {#sec:oracle}

Le second problème applique les mêmes Définitions 1 et 2 (§\ref{sec:contexte}) au LiveEncoder, le produit qui encode les flux envoyés aux clients. L'enjeu est proportionné à sa place dans l'infrastructure. Le LiveEncoder est au fondement d'une grande partie des flux opérés par l'entreprise, dont le direct du Sénat et les flux d'Equidia, et un défaut d'encodage y est visible à l'antenne en temps réel, un direct ne se rejouant pas. Deux choses changent par rapport au player. L'invariant ne porte plus sur du code que l'on peut faire évoluer, mais sur le flux de sortie et sur le comportement d'un legacy qu'il est interdit de modifier. Et l'oracle cesse d'être structurel, un flux pouvant présenter une sortie parfaitement conforme tout en sortant noir, gelé ou muet chez le téléspectateur.

La difficulté porte donc sur la construction du verdict lui-même. Juger un flux suppose de mesurer l'image et le son plutôt que de lire une structure, et une mesure n'a de valeur que si l'on sait à quoi la comparer, ce qui déplace le problème sur la référence à laquelle l'oracle est lui-même confronté.

**État initial** : des démons PHP procéduraux supervisés qui forkent FFmpeg, chaque instance d'encodage ainsi lancée occupant un slot, le canal configurable exposé par le produit, avec une UI Angular et une API au-dessus.  
\indent \textbf{Invariant (Déf. 1)} : le flux de sortie et le contrat HTTP des slots  
\indent \textbf{Oracles (Déf. 2)}  : perceptuels objectifs (l'image et le son mesurés) et, sur le legacy, vérification de lancement d'un faux ffmpeg avec les bons paramètres.

Les fondations de la suite relèvent du régime (b) défini au chapitre méthode (§\ref{sec:methode}), et une bonne partie de sa couverture Playwright \cite{playwright} vient du prototype d'orchestration sandcastle décrit à l'expérience pilote de l'usine (§\ref{sec:usine-pilote}).

Les orientations ont été arbitrées au point hebdomadaire du jeudi avec l'équipe vidéo (§\ref{sec:methode}). La grille des niveaux de tests A/V\footnote{Audio / Vidéo.} (présence des flux, vérification grossière par captures, détection fine du noir, du gel et du silence, qualité perceptuelle) y a été définie collectivement, puis suivie de semaine en semaine. Les contrôles perceptuels viennent d'une réunion avec la filiale BBright du 27/04/2026\footnote{Réunion « Test A/V, BBright / Hexaglobe » avec Paul Leclercq, QA de BBright. Les problématiques y différaient, BBright travaillant sur des tests orientés backend broadcast et Hexaglobe sur de la validation frontend, mais cet échange a fait connaître les contrôles qualité live (écran noir, VMAF) repris dans ce chapitre.}, qui a aussi posé la question d'une bibliothèque d'analyse A/V partagée par le groupe. La réalisation en a été confiée à l'équipe vidéo, la mieux placée pour en valider les paramètres FFmpeg, qui en a livré la première version (`video-toolkit`) le 16/07/2026\footnote{Version réalisée par Paul Haardt, ingénieur de l'équipe vidéo.}.

## Caractériser sans modifier

Une première approche a été celle des tests de caractérisation \cite{feathers2004} en CI, qui figent ce que le legacy fait plutôt que ce qu'il devrait faire, afin de pouvoir modifier son environnement sans le casser. Le harnais reconstruit le layout d'exécution du démon dans un conteneur et remplace FFmpeg par un faux (`fake_ffmpeg.sh`) qui journalise ses arguments et rend la main immédiatement.

Quatorze tests PHPUnit couvrent les fonctions du legacy. Ils sont rattachés aux identifiants du plan de test (plage UT-001 à UT-024). Ces tests sont ensuite convertis en rapports JUnit et Allure, avec des scripts shell, puis envoyés au serveur Allure grâce au composant CI (§\ref{sec:socle}).

L'approche en CI a vite montré ses limites, notamment l'impossibilité de vérifier certaines fonctionnalités critiques, telles que l'entrée SDI\footnote{Serial Digital Interface, entrée vidéo matérielle utilisée en broadcast, raccordée par un câble coaxial dédié.}, ou le bon fonctionnement dans l'environnement de production, par exemple avec des cartes graphiques NVIDIA.

## La chaîne de verdict perceptuel

Une solution plus « E2E » s'est imposée, l'idée étant de tester directement une instance lancée sur son serveur bare-metal. La suite de test se compose d'étapes qui sont chacune un wrapper typé autour de `ffmpeg`/`ffprobe` \cite{ffmpegfilters}, assemblées en une chaîne de verdict (Fig. \ref{fig:chaine-verdict}), un sondage du flux, trois détections négatives, puis quand une référence existe, deux comparaisons au média attendu, dont le score perceptuel VMAF \cite{vmaf} (échelle de 0 à 100) calculé via libvmaf contre une référence bit-identique\footnote{L'alignement temporel pré-VMAF (dHash 8×8 \cite{krawetz2013}, recherche de lag par distance de Hamming) et la matrice des 9 combinaisons de désynchronisation sont l'œuvre d'un collègue, Paul Haardt.}. Les commandes exactes, les seuils et des sorties réelles sont donnés au catalogue des oracles (annexe \ref{annexe-oracles}).

```{.mermaid format=pdf caption="La chaîne de verdict perceptuel sur un flux capturé. Mêmes conventions de formes qu'à la Fig. \ref{fig:flux-poll}, les étapes à double bordure sont des wrappers déterministes autour de ffmpeg/ffprobe, le losange est la seule décision de la chaîne.\label{fig:chaine-verdict}"}
%%{init: {'themeVariables': {'fontSize': '18px'}}}%%
flowchart LR
    FLUX[/"flux de sortie<br/>du LiveEncoder"/] --> PROBE[["probe (ffprobe)<br/>codecs, dimensions, pistes"]]
    PROBE --> DET[["détections négatives<br/>blackdetect (noir)<br/>freezedetect (gel)<br/>volumedetect (muet, −80 dBFS)"]]
    DET --> REF{"référence<br/>disponible ?"}
    REF -->|"oui, source fichier"| COMP[["comparaison à la référence<br/>pistes audio (MSE), score VMAF<br/>contre référence bit-identique"]]
    REF -->|"non, lien ou SDI"| VERDICT(("verdict"))
    COMP --> VERDICT
```

Le verdict est une conjonction de toutes les étapes de la chaîne.

$$\mathit{verdict} \;=\; \mathit{lisible} \;\wedge\; \neg\,\mathit{noir} \;\wedge\; \neg\,\mathit{gel\acute{e}} \;\wedge\; \neg\,\mathit{muet} \;\; \underbrace{\wedge\;\; (\mathit{MSE} \le 0{,}05) \;\wedge\; (\mathit{VMAF} \ge 80)}_{\text{si présence d'une référence uniquement}}$$

Le seuil VMAF de 80 est posé en retrait du plancher sain mesuré sur la chaîne. Les captures saines alignées se tiennent entre 87 et 91, dont une rendition\footnote{Déclinaison d'un même média à une autre résolution et un autre débit.} 720p comparée à sa référence 1080p, mesurée à 87,8. La mire volontairement dégradée de l'annexe \ref{annexe-oracles} tombe pour sa part à 77,3. Le seuil sépare donc les deux populations observées, avec une marge d'environ huit points. Le seuil MSE de 0,05, calculé sur l'amplitude audio normalisée dans $[-1,1]$, est en revanche assumé comme empirique, retenu parce qu'il laisse passer les captures saines tout en refusant désynchronisation et inversion de piste.

Le LiveEncoder accepte un fichier, un lien (la suite exerce le cas RTMP\footnote{Real-Time Messaging Protocol, protocole de transport de flux en direct. HLS (HTTP Live Streaming) et SRT (Secure Reliable Transport), les autres protocoles du produit, sont exercés par la suite en sortie d'encodage.}) et une entrée SDI. Seul le fichier offre une référence exploitable, puisque l'entrée est alors un média local connu bit à bit, auquel la sortie peut être comparée. Sur un lien, la capture démarre à un instant arbitraire d'un flux qui tourne en continu, ce qui écarte par conception toute comparaison à une référence. L'entrée SDI, matérielle, ne peut pas non plus être contrôlée aisément. Les comparaisons MSE et VMAF sont donc réservées à la source fichier, les autres entrées ne recevant que le sondage et les détections négatives (profils \textit{full} et \textit{lighter}, annexe \ref{annexe-oracles}).

Ces mesures ne valent que si les médias de test, les « mires », ont une réponse connue d'avance. Confronter un oracle à une autre mesure ne fait que déplacer la question, d'où des mires vraies par construction. Celle qui sert à mesurer la synchronisation porte un bip de 1 kHz d'une durée de 50 ms, le son commence et finit à zéro, sans bruit parasite qui brouillerait la mesure. Ce bip tombe en même temps qu'un flash blanc, et l'image porte un timecode et un compteur de frames, tout écart mesuré entre le son et le flash est donc un décalage introduit par la chaîne d'encodage. La mire de détection de noir, elle, compte 750 frames dont 250 noires, l'oracle doit donc rendre 0,333. Ce qui valide l'oracle est une vérité arithmétique et non un autre oracle, ce qui autorise à faire confiance à son verdict là où, en production, aucune référence n'existe.


## Un oracle sous surveillance

Au gel du 12/08/2026, la suite tourne chaque nuit et pousse son rapport vers le serveur Allure central (nightly mis en place fin juillet). Depuis le 28/07 elle est surveillée par l'usine du §\ref{sec:usine}, qui observe sans rien déclencher. Au gel, 24 pipelines ont été observés, tous en échec, au sens où ils contiennent au moins un test qui ne passe pas. Ce rouge permanent se ventile pourtant : sur les 47 verdicts que le triage de l'usine a portés au registre pour cette suite, 26 désignent un test fautif (`bug-test`), 17 un défaut d'environnement (`env`) et 4 un test en retard sur le produit (`test-outdated`), aucun un bug du LiveEncoder lui-même. L'échec continu documente donc l'usure de la suite et de son environnement plutôt qu'une régression du produit, ces verdicts restant, comme tous ceux de l'usine au gel, en attente de confirmation humaine (§\ref{sec:usine-reponse}).

Ce verdict est objectif, typé et vérifiable contre des mires vraies par construction. Il peut donc servir de condition d'arrêt à une machine, et pas seulement informer un humain. Le chapitre suivant, l'usine QA (§\ref{sec:usine}), en fait l'infrastructure d'un dispositif complet et affronte le méta-problème que ce chapitre effleure, protéger des agents le signal même qui sert à les contrôler.
