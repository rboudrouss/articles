# Mise en contexte {#sec:contexte}

## Le poste et le périmètre

L'alternance s'est déroulée chez Hexaglobe, une PME de quelques dizaines de personnes organisée en petites équipes produit (player web, vidéo avec l'encodage live, plateforme média CMS\footnote{Content Management System, application permettant de gérer des médias, notamment leur publication et leur tri.}/OTT\footnote{Over The Top, service de livraison de média sans la participation d'un fournisseur d'accès internet traditionnel.}, analytics CDN\footnote{Content Delivery Network, serveurs mettant à disposition du contenu, ici des médias, auprès d'utilisateurs généralement proches géographiquement.}), adossées à une équipe Sysadmin et une équipe DevOps, et entourées de filiales dont BBright, spécialisée dans le broadcast.  
\indent Le poste est le seul dédié à la QA dans l'entreprise. Rattaché à l'équipe DevOps et encadré par le DevOps principal, il est transverse aux produits développés par l'ensemble des équipes. Le suivi passe par les réunions quotidiennes des équipes de développement, dont l'avancement et les blocages déterminent les issues à remonter et les tests à concevoir. Les rituels propres à chaque mission sont présentés au chapitre méthode (§\ref{sec:methode}).

L'intitulé administratif du poste est celui d'apprenti QA (Quality Analyst), formulation qui décrit imparfaitement le travail rencontré. Le travail a surtout consisté à rendre vérifiable un logiciel qui ne l'était pas encore, plus qu'à écrire des tests ou à les exécuter automatiquement. La majorité des cas relevaient de code existant, souvent ancien, dont les comportements devaient être compris par un lecteur qui n'en était pas l'auteur, et dont la sortie correcte n'était pas toujours une valeur exacte immédiatement comparable.

La question qui traverse l'alternance, et ce rapport, se formule donc ainsi : **contre quoi décider qu'un comportement est correct, et par quel mécanisme produire ce verdict ?** Le travail s'est progressivement déplacé d'une logique de contrôle vers une logique d'ingénierie de la vérification. Sur une partie des produits, il fallait reconstruire un socle de tests autour de code dépourvu de filet de sécurité, en identifiant les comportements pouvant servir de référence. Sur d'autres, il fallait décider qu'un flux vidéo était conforme alors qu'il n'existe pas, pour un tel objet, de sortie exacte à comparer à une réponse attendue, et construire un verdict à partir de propriétés observables du média. Les travaux de fin d'alternance ajoutent une dernière dimension, celle de la confiance accordée au verdict lorsque la production des tests est elle-même déléguée à une machine.

## De la référence au verdict

\noindent Trois notions permettent de préciser le problème rencontré au cours de l'alternance.

**Définition 1, Invariant stable**. Un invariant stable désigne le point d'ancrage retenu comme référence pour juger les comportements observés. Selon le système considéré, cet ancrage peut être une version de référence, un contrat d'interface, une sortie observable du système, ou une propriété du comportement du produit, attendue ou constatée puis figée lorsque le code ne peut pas être modifié. Un ancrage ne vaut que s'il est plus stable que le système qu'il sert à juger.

**Définition 2, Oracle**. Un oracle désigne le mécanisme qui, pour une entrée donnée et au regard d'une référence, produit un verdict sur la correction du comportement observé. Lorsque la sortie correcte ne peut être ni calculée ni comparée directement, l'oracle doit être construit à partir de propriétés observables, de mesures ou de connaissances du domaine. Un oracle peut aussi constater qu'il n'est pas en mesure de juger, cas qu'il doit distinguer d'un verdict négatif.

**Définition 3, Confiance**. Un test est digne de confiance lorsque son verdict peut être utilisé pour décider d'une action. Un verdict rouge doit conduire à une investigation ou à une correction, tandis qu'un verdict vert doit permettre de poursuivre avec un niveau de confiance jugé suffisant.

Le problème de l'oracle est identifié dans la littérature. Barr et al. montrent qu'un test automatisé ne peut remplacer la décision humaine que s'il dispose d'un moyen de déterminer si le comportement observé est correct \cite{barr2015}, et Weyuker avait déjà montré que cette hypothèse pouvait être difficile à satisfaire lorsque la construction d'un oracle représente un effort trop important \cite{weyuker1982}. Ce vocabulaire a été acquis en fin d'alternance, au moment de la rédaction. Il ne décrivait donc pas les décisions prises pendant l'alternance, mais permet, après coup, de relier des choix initialement empiriques.

## Trois formes d'un même problème

À partir de cette grille de lecture, les travaux se regroupent autour d'un même problème de vérification, décliné en trois formes de difficulté croissante de l'oracle. Le rapport suit cette progression plutôt que le calendrier, après le bilan chiffré des volumes (§\ref{sec:douze-mois}) et la méthode de travail (§\ref{sec:methode}).

**La confiance construite à la main**, du socle d'intégration continue au player (§\ref{sec:socle}–\ref{sec:player}). Rendre vérifiable une stack de lecture vidéo legacy, peu documentée et dépourvue de tests, en identifiant les comportements pouvant servir de référence puis en construisant les mécanismes qui détectent les régressions.

**La confiance mesurée**, sur le LiveEncoder (§\ref{sec:oracle}). Valider un encodeur vidéo live, pour lequel il n'existe pas de sortie exacte à comparer, un flux pouvant être lisible tout en étant noir, figé, silencieux ou visuellement dégradé. L'oracle est construit à partir de propriétés mesurables du média, des caractéristiques du flux jusqu'à des scores perceptuels.

**La confiance déléguée**, avec l'usine QA (§\ref{sec:usine}). Lorsque la production des tests est confiée à des agents, la question n'est plus d'écrire des tests mais de préserver la confiance au sens de la Définition 3. Les travaux aboutissent à l'usine QA, où spécification, génération, vérification, revue et traçabilité sont séparées, et où rien de ce que les agents écrivent n'est retenu sans qu'un gate déterministe l'ait réexécuté, ni publié sans validation humaine.

Les deux derniers chapitres en tirent les enseignements, la testabilité comme prédicteur de l'exploitabilité par agents (§\ref{sec:rex-technique}) puis un retour personnel (§\ref{sec:rex-personnel}).
