\appendix
\addtocontents{toc}{\protect\setcounter{tocdepth}{0}}

# Les merge requests, conventions de comptage et statuts au gel {#annexe-mrs}

Tous les états de cette annexe sont relevés au 12/08/2026, date du gel final des chiffres. L'annexe fixe les conventions de comptage citées au bilan chiffré (§\ref{sec:douze-mois}) pour les deux blocs, production directe (Tab. \ref{tab:production-directe}) et production déléguée (Tab. \ref{tab:production-deleguee}), qui ne sont jamais sommés. Noms de projets abrégés, *hexa* = player/hexa-player, *conf* = player/hexa-player-conf, *shaka* = player/shaka-player (fork), *kafka* = analytics/kafkalogfilter, *testsuite* = liveencoder/liveencoderuitestsuite, *LEC* = liveencoder/LiveEncoderCore, *cms* = mediaplatform/cms.

**Issues publiées par l'usine, 97.** Le registre de l'usine compte 97 issues `status: published` sur 115 rédigées, les 18 autres se partageant entre 13 restées en draft et 5 rejetées. le label `qa-factory` n'en retrouve que 96 côté GitLab (une issue publiée sans le label). Le rapport cite 97, le référentiel étant le registre.

**MR de l'usine, 18 côté GitLab dont 13 fusionnées.** Comptage GitLab dédoublonné par union de trois filtres, le label `qa-factory`, l'auteur depuis le 20/07 et les branches source `qa-*`, en séparant correctifs (13 fusionnées plus 1 draft ouverte), tests générés (4, dont 3 drafts ouvertes et 1 fermée sans fusion) et reporting (un commit du 29/07 déposé sur la MR manuelle cms !142, qui reste comptée une seule fois, dans le bloc manuel). La MR testsuite !2, travail manuel antérieur au premier commit de l'usine mais capturée par ces filtres, est décomptée (12 fusionnées nettes), d'où l'écart d'une unité assumé entre les deux référentiels. Le détail MR par MR est consultable sur GitLab via le label `qa-factory` ; aucune MR n'existe sur le projet GitLab de l'usine elle-même, toute sa production visible vit dans les dépôts cibles.

## Les 26 MR de la production directe

La ventilation par projet donne 18 fusionnées, 5 fermées et 3 ouvertes, toutes trois en draft. Les MR structurantes fusionnées sont datées dans le corps du rapport à leur première mention.

\begingroup
\small
\setlength{\tabcolsep}{4pt}
\begin{tabular}{L{2.6cm} R{1.2cm} R{2.0cm} R{1.6cm} L{4.6cm}}
\toprule
Projet & MR & Fusionnées & Fermées & Ouvertes \\
\midrule
shaka & 11 & 8 & 3 & 0 \\
hexa & 4 & 3 & 1 & 0 \\
conf & 3 & 1 & 1 & 1 (draft !7) \\
ci-scripts & 5 & 5 & 0 & 0 \\
cms & 1 & 0 & 0 & 1 (draft !142) \\
LEC & 1 & 0 & 0 & 1 (draft !21) \\
testsuite & 1 & 1 & 0 & 0 \\
\midrule
\textbf{Total} & \textbf{26} & \textbf{18} & \textbf{5} & \textbf{3} \\
\bottomrule
\end{tabular}
\endgroup

# Catalogue des oracles {#annexe-oracles}

Cette annexe donne pour chaque oracle du chapitre LiveEncoder (§\ref{sec:oracle}) la commande exacte, les seuils et leur justification, et la sortie réelle d'un run. Les sorties ci-dessous proviennent du rejeu de chaque commande (`ffmpeg` n8.1.2, libvmaf) sur les mires produites par le générateur versionné du dépôt (`scripts/generate-test-videos.sh`, mire standard 1280×720 15 s à compteur de frames incrusté, variantes blackscreen et frozen). Le wrapper commun est `Result<T, FfmpegError>` (media.ts), avec les profils **lighter** (sondage et détecteurs, sources URL/SDI) et **full** (alignement, MSE et VMAF, source fichier).

**Sondage structurel** (`probeHlsStream` et `probeMp4Streams`).

```
ffprobe -v error -show_streams -show_format -of json <input>
```

Le verdict est la conformité au contrat, codecs, dimensions et présence des pistes attendues. Sortie réelle sur la mire standard, champs verbeux élidés et marqués `[...]`.

```json
{ "streams": [
    { "codec_name": "h264", "codec_type": "video", "width": 1280, "height": 720,
      "r_frame_rate": "30/1", "duration": "15.000000", "nb_frames": "450", [...] },
    { "codec_name": "aac", "codec_type": "audio", "sample_rate": "44100",
      "channels": 1, "duration": "15.000000", [...] } ],
  "format": { "format_name": "mov,mp4,m4a,3gp,3g2,mj2", "duration": "15.000000",
      "size": "1641042", "bit_rate": "875222", [...] } }
```

**Écran noir** (`blackdetect`).

```
ffmpeg -i <segment> -vf "blackdetect=d=0.5:pix_th=0.1" -an -f null -
```

`d=0.5` impose au moins 0,5 s de noir, pour ignorer fondus et transitions légitimes, et `pix_th=0.1` fixe le seuil de luminance par pixel. Sortie réelle sur la mire blackscreen, noire de bout en bout.

```
[Parsed_blackdetect_0 @ 0x7fb348003500] black_start:0 black_end:14.966667
black_duration:14.966667
```

**Gel d'image** (`freezedetect`).

```
ffmpeg -i <segment> -vf "freezedetect=n=-60dB:d=2" -map 0:v -f null -
```

`n=−60 dB` règle la sensibilité de différence inter-images et `d=2` impose deux secondes de gel avant alerte, contre les faux positifs sur plans fixes courts. Sortie réelle sur la mire frozen, où le gel court jusqu'à la fin du clip, `freeze_end` et `freeze_duration` n'étant émis que si le gel se termine avant la fin du flux.

```
[Parsed_freezedetect_0 @ 0x7f6084003500] lavfi.freezedetect.freeze_start: 0
```

**Silence** (`volumedetect`), avec `ffmpeg -i <segment> -af volumedetect -vn -f null -`. Le flux est jugé muet si `max_volume < −80 dBFS`, plancher de bruit numérique en dessous duquel il y a absence réelle de signal. Sortie réelle sur la mire standard, sonore et donc non muette.

```
[Parsed_volumedetect_0 @ 0x7fd71c003440] n_samples: 661504
[Parsed_volumedetect_0 @ 0x7fd71c003440] mean_volume: -18.2 dB
[Parsed_volumedetect_0 @ 0x7fd71c003440] max_volume: -10.5 dB
```

**Correspondance audio (MSE)**, avec les deux flux décodés en PCM flottant mono 8 kHz (`ffmpeg -i <x> -vn -ac 1 -ar 8000 -f f32le pipe:1`), échantillons normalisés dans [−1, 1], puis erreur quadratique moyenne échantillon par échantillon, avec un seuil de 0,05 sur cette amplitude normalisée et le `maxBuffer` de `spawnSync` monté à 256 Mo. Un échantillonnage à 8 kHz suffit à détecter désynchronisation ou inversion de piste sans décoder à pleine fréquence.

**Qualité perceptuelle (VMAF)**.

```
ffmpeg -i <dist> -i <ref> -lavfi "[0:v]scale=<ref>:flags=bicubic[d];
       [d][1:v]libvmaf=n_subsample=5:pool=harmonic_mean" -f null -
```

Le seuil de 80 est posé en retrait du plancher sain mesuré, les captures saines alignées se tenant entre 87 et 91 (justification au chapitre LiveEncoder, §\ref{sec:oracle}). `n_subsample=5` échantillonne une frame sur cinq en compromis coût/précision, et `pool=harmonic_mean` pénalise les creux de qualité. La référence est bit-identique à compteur de frames incrusté, l'alignement temporel préalable étant attribué en note au chapitre LiveEncoder (§\ref{sec:oracle}). Sortie réelle sur la mire standard comparée à elle-même réencodée en 640×360 CRF 32, rendition volontairement dégradée.

```
[Parsed_libvmaf_1 @ 0x7f7e6c010ec0] VMAF score: 77.328540
```

77,3 < 80, l'oracle refuse donc cette rendition, comportement attendu sur une dégradation de ce niveau.

**Ratio de frames noires (streamprobe, PyAV)**, avec décodage PyAV, moyenne de luma du plan Y par échantillonnage strié (stride 16, sans numpy), fixture déterministe de 750 frames dont 250 noires donnant un ratio de 0,333 calculable à la main, fenêtrage head\_tail/full avec anti-recouvrement.

**Mires vraies par construction** (générateur ffmpeg versionné), avec un bip 1 kHz de 50 ms valant exactement 50 cycles, coupés au passage à zéro donc sans clic, synchronisé à un flash blanc, timecode et compteur de frames incrustés, variantes multi-pistes (1 et 15 pistes), blackscreen et frozen pour tester les détecteurs eux-mêmes.

**Note technique sur l'oracle trompé**, relevée en portant ces mêmes contrôles sur livegateway, une passerelle de flux du parc (juin 2026). Le GOP\footnote{Group of Pictures, l'intervalle entre deux images clés. L'IDR est l'image clé sur laquelle un décodeur peut redémarrer.} x264 par défaut, soit 250 images, environ 17 s sur le flux de test à 15 im/s, entraîne une republication d'audio sans image jusqu'à la première IDR, invisible pour un contrôle de lisibilité (correctif `-g 30`, une image clé toutes les deux secondes). La capture se fait toujours en `-c copy`, le réencodage masquerait les défauts. `-stimeout` a été supprimé de ffmpeg 8.x, bug d'infrastructure de test attrapé par la suite de tests.

# Cadre agentique reproductible {#annexe-cadre}

Matériel de l'usine QA (§\ref{sec:usine}), reproduit pour permettre à un successeur de rejouer le dispositif. Cette annexe décrit une production du régime (c) défini au chapitre méthode (§\ref{sec:methode}), les extraits étant repris verbatim des fichiers du dépôt de l'usine et jamais réécrits.

## Taxonomie fermée du triage (extrait de prompts/triage.md)

Classification imposée, un choix obligatoire par groupe d'échecs, définitions abrégées ici et verbatim dans le prompt.

```
flaky          échec non reproductible (suspicion : réessai vert)
test-outdated  le test est en retard sur le produit (le code a raison)
bug-test       le test a tort (assertion, fixture ou attente fausses)
bug-code       le produit a tort (candidat issue)
env            environnement/infrastructure (runner, image CI, réseau)
bug-upstream   défaut d'une dépendance amont
```

La sortie est contrainte, un rapport daté et un `verdicts.json` analysé par le script, avec des labels GitLab en vocabulaire fermé (un `type::`, un `priority::`, cadrage imposé le 03/08 après la salve de juillet en labels libres), l'API créant silencieusement tout label inconnu.

## Règles de gate injectées au writer (extrait de testgen.sh / TESTGEN.md)

Depuis la fournée jetée du 29/07 (le gate, §\ref{sec:usine-gate}), toutes les règles du gate sont visibles depuis le prompt du writer, avec la consigne de bloquer un item plutôt que de violer une règle.

- fichiers nouveaux uniquement sous `testgen.test_globs` (défaut `tests/*`)
- fichiers existants intouchables hors `editable_globs`, jamais `src/`, jamais un test existant, jamais `package.json`
- au moins un fichier conforme à `test_file_globs`, « sans fichier rejoué, le gate ne vérifierait rien »
- aucun jargon interne (`FEAT-`, `ISS-`, `QA-Factory`) dans les fichiers livrés
- les commandes de gate (`unit_cmd`, `e2e_cmd`) seront réexécutées par le script, un verdict annoncé n'étant pas un verdict
- toute violation jette la fournée entière (`revert_workspace`)

## Un bloc de fin de run réel (RESUME_WRITE)

Chaque agent termine par un bloc contractuel parsé par le script, canal de retour structuré de l'agent vers le script. Bloc verbatim de la fournée cms du 12/08/2026, writer unit à 20 h 24, fournée livrée avec gate passé et commit effectué, 3 items traités et 1 bloqué.

```
RESUME_WRITE
items_done: 3
items_blocked: 1
tests_count: 92
bugs_found: 1
files: backend/src/cms-write-dto-validation.spec.ts,
  backend/src/cms-zones-view-details.spec.ts,
  backend/src/payment-provider-relay.spec.ts
summary: add unit tests for the unchecked request bodies of the menu and
  media-folder write routes, for the remaining ways a page zone is served to
  a visitor, and for the payment provider adapter and the public notification
  relay
```

L'item bloqué (TG-104) l'est pour une raison que le writer explicite dans le même message final, le build de test de `frontend-user` échouant sur deux specs existantes qu'il n'a pas le droit de modifier, et le champ `bugs_found: 1` correspond au brouillon d'issue ISS-018 déposé au registre. Le verdict livré ou jeté ne vient jamais de ce bloc mais du code retour du gate rejoué par le script.

## Extrait de plan.yaml, l'arbitrage humain prime (cas TG-002)

Item du plan.yaml hexa-player, verbatim et orthographe d'origine conservée (scénario et note de livraison élidés). Le writer avait bloqué l'item (champ `reason`), l'arbitrage humain (`human_review`, intouchable par le planner comme par le writer, le gate au §\ref{sec:usine-gate}) a levé les deux obstacles point par point, et la fournée suivante a livré (`status: done`).

```yaml
- id: TG-002
  kind: e2e
  feature: FEAT-030
  target: "tests/e2e/features/live.spec.js"
  rationale: "Aucune couverture e2e de la vignette de prévisualisation sur flux live."
  # ... (scenario : 4 étapes)
  status: done
  reason: "Aucune page de démo n'active thumbnail_track_live (grep
    'thumbnail_track_live' dans demo/js/ : zéro résultat ; live-fully-featured et
    live-chapters n'ont pas d'image track). La feature exige un manifeste live
    contenant une piste d'images (player.getImageTracks) : aucun des flux live des
    démos (livesim.dashif.org) n'en fournit. Rendre l'item testable demande de
    créer/modifier une page de démo sous demo/, hors des emplacements autorisés
    au writer."
  human_review: |
    cree là, pas une raison de ne pas l'implémenter, tu peux implémenter la page
    de démo pour rendre l'item testable. Les deux obstacles du reason sont levés :
    - Manifeste live AVEC piste d'images :
      https://livesim.dashif.org/livesim/testpic_2s/Manifest_thumbs.mpd
      […] (vérifié le 2026-07-30). getImageTracks() renvoie donc une piste.
    - Emplacements : demo/js/* est maintenant autorisé et webpack.config.demo.js
      est déclaré modifiable (testgen.editable_globs).
    […] Le point 4 du scénario (position de la vignette dans les bornes du player
    en plein écran) est secondaire : si le plein écran n'est pas pilotable de
    façon fiable en headless, écris les points 1-3 et dis-le en note, ne bloque
    pas l'item pour ça.
  fournee: "2026-08-01"
  files: ["tests/e2e/features/liveThumbnails.spec.js"]
  # note : 5 cas livrés, page de démo live-thumbnails créée ; limite fenêtrée
  # (70 %) vérifiée, limite plein écran non pilotable en headless — dit en note.
```

## Registre des décisions (ADR) {#annexe-adr}

Le format retenu est Statut, Contexte, Décision et Conséquences. Les trois ADR ci-dessous documentent les décisions structurantes de l'usine (architecture, §\ref{sec:usine-archi}). Le dépôt streamprobe en compte quatre autres (`docs/adr/0001` à `0004`), propres à la sonde de flux et sans portée sur le dispositif décrit ici.

**ADR-5, mode pull plutôt que push** (usine). *Statut*, accepté. *Contexte*, observer les dépôts cibles sans dépendre d'une modification de leurs CI. *Décision*, polling de l'API GitLab en lecture seule (PAT `read_api`), les fragments CI « push » étant conservés mais non utilisés. *Conséquences*, aucune intrusion dans les dépôts des équipes, latence acceptée jusqu'à 3 h en journée.

**ADR-6, registre YAML versionné git et base de données en miroir** (usine). *Statut*, accepté. *Contexte*, « la génération de tests est une commodité, le registre est le différenciateur » (verbatim de l'ADR). *Décision*, la source de vérité est `features.yaml` versionné, Postgres n'étant qu'un miroir pour Grafana. *Conséquences*, review par `git show`, validation humaine tracée en commit et édition à la main, au prix d'une double écriture et d'une synchronisation défensive à maintenir.

**ADR-7, MR draft cumulative par projet** (usine). *Statut*, accepté. *Contexte*, livrer les fournées successives sans multiplier les MR. *Décision*, une MR draft cumulative par projet, retrouvée via l'API (label et draft) sans état local, où marquer « ready » est un geste humain qui clôt la fournée, sans jamais de force-push sur branche partagée. *Conséquences*, MR volumineuses acceptées, jamais d'auto-merge.

# Extrait de la riskmap du player {#annexe-riskmap}

La riskmap hexa-player (154 lignes, 40 features) croise pour chaque feature une probabilité de casse, une criticité et le niveau de test visé (chapitre player, §\ref{sec:player}). Extrait verbatim du fichier de notes (`features.md`, dépôt de notes QA interne, lignes non contiguës, orthographe d'origine conservée).

```
- **chapters_vod** - forte
   - Dépends de ChapterService
    - chaptersVOD.js line 157, le else est pas dans le bon if ?
    - chaptersVOD.js line 287, attend exprès 1.5 secondes avant de récupérer
      les chapitres. Devrait plutôt faire une promesse qui est résolu quand
      on a les chapitres.
- **thumbnail_track_live** - forte
    - BUG: thumbnailTrackLive.js line 97, utilise e au lieu d'event, erreur de nom.
```

Les trois bugs trouvés en lecture seule, avant toute exécution, se situaient aux endroits que la carte désignait.

- `chaptersVOD.js` l. 157, `else` mal placé, ce qui désactive les chapitres en boucle
- `chaptersVOD.js` l. 287, attente arbitraire de 1,5 s là où une promesse était disponible
- `thumbnailTrackLive.js` l. 97, variable `e` utilisée au lieu d'`event`

Tous trois ont été remontés en issues GitLab, matérialisation de la doctrine « tester au risque » du chapitre player (§\ref{sec:player}).

# Issues publiées par l'usine {#annexe-issues}

Le registre compte 97 issues publiées (96 sous le label `qa-factory` côté GitLab, convention de comptage à l'annexe des merge requests, \ref{annexe-mrs}). Ventilation par projet, hexa 25, shaka 5, kafka 35, testsuite 16 et cms 16, soit 75 ouvertes et 22 fermées au gel (hexa 16, testsuite 5, shaka 1). La liste complète est consultable sur GitLab via le label `qa-factory` et dans les JSON du gel (`qa-data-2026-08-12/issues_<id>.json`). Le tableau ci-dessous en donne une sélection resserrée à titres verbatim, une issue emblématique par dépôt. Le label `qa-factory`, commun à toutes, est omis de la colonne Labels.

\begingroup
\footnotesize
\setlength{\tabcolsep}{3pt}
\begin{tabular}{L{1.3cm} R{0.6cm} L{8.0cm} L{3.2cm} R{1.1cm} L{1.0cm}}
\toprule
Projet & \# & Titre (verbatim) & Labels & Créée & État \\
\midrule
hexa & 25 & CI : image Playwright v1.58.1 obsolète — les 565 tests e2e ne démarrent plus & ci, env & 27/07 & fermée \\
shaka & 18 & Tests onOffCaptions cassés : ils espionnent l'API texte de Shaka v4 (isTextTrackVisible/setTextTrackVisibility) & ci, test & 28/07 & fermée \\
kafka & 10 & Le mois d'octobre est ignoré silencieusement au rejeu des archives & priority::high, type::bug & 03/08 & ouverte \\
testsuite & 2 & L'image CI n'a pas d'ffmpeg avec libvmaf — tout le profil full échoue & ci, env & 28/07 & fermée \\
cms & 173 & Modifier un moyen de paiement écrase ses secrets par le masque affiché à l'écran & priority::high, type::bug::critical & 12/08 & ouverte \\
\bottomrule
\end{tabular}
\endgroup

## Une issue complète, kafkalogfilter \#10

L'issue « Le mois d'octobre est ignoré silencieusement au rejeu des archives » (résultats de l'usine, §\ref{sec:usine-resultats}), reproduite depuis le fichier du registre `registry/analytics-kafkalogfilter/issues/ISS-004-october-is-skipped-on-the-replay-profiles.md`. Sa provenance illustre le circuit complet, le défaut ayant été découvert par un *test généré* (champ `detected_by`), l'issue rédigée puis vérifiée le lendemain lors du triage, vérification consignée dans le fichier même (section Triage ci-dessous), avant publication GitLab. Comme pour tous les verdicts de triage de l'usine au gel, cette vérification n'avait reçu aucune confirmation humaine formelle (limites de l'usine, §\ref{sec:usine-reponse}). Extraits verbatim, préambules et détail des preuves élidés et marqués `[…]`.

```
---
id: ISS-004
title: "Le mois d'octobre est ignoré silencieusement au rejeu des archives"
status: published
severity: high
labels: [type::bug, priority::high]
source: testgen
detected_by: "tests/unit/consumer/test_replay_month_pattern.py::
  TestArchiveTreeWalk::test_a_full_year_loses_its_october_directory"
features: [FEAT-056]
created: "2026-08-02"
---

# Problème

Les trois profils de rejeu (`archive`, `zip`, `s3`) déclarent le même joker de
mois pour parcourir une arborescence `<année>/<mois>/<jour>/<heure>` :

    _MONTH_PATTERN = '[0-1][1-9]'

(`consumer/archivefileconsumer.py:38`, `consumer/zipfileconsumer.py:15`,
`consumer/s3fileconsumer.py:35`)

C'est une classe de caractères de shell, développée par `glob.glob` contre des
noms de répertoires `01` … `12`. La deuxième classe exclut le chiffre `0`, donc
`10` ne matche jamais : **octobre est sauté**. Le joker est également embarqué
dans `_FILENAME_PATTERN` : la même perte se répète sur les noms de fichiers.

[…]

# Preuves

Une année synthétique contenant les douze répertoires de mois :

    list_sort_dirs('<année>/[0-1][1-9]')
    → ['01','02','03','04','05','06','07','08','09','11','12']

[…]

# Impact

Tout rejeu couvrant octobre produit un trou d'un mois entier dans les données
reconstruites, sans avertissement ni compteur d'erreur — le traitement se
termine normalement et déclare avoir tout traité. Le défaut est dupliqué à
l'identique dans trois modules : corriger l'un des trois laisse les deux autres
cassés. […]

# Triage

> *This was generated by AI during triage.*

**Vérifié le 2026-08-03 contre `qa` (6cdfb99) — issue confirmée.**

- `_MONTH_PATTERN = '[0-1][1-9]'` présent aux trois endroits annoncés […],
  consommé par `glob.glob` via `list_sort_dirs`, et embarqué dans
  `_FILENAME_PATTERN` […] — la perte se produit donc bien aux deux niveaux
  (répertoires de mois et noms de fichiers).
- `consumer/logfileconsumer.py:33` déclare bien `[0-1][0-9]` : l'écart entre
  ingestion en ligne et rejeu est confirmé.
```
