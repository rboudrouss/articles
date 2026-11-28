# Acte 3 : la confiance déléguée

## L'usine QA : l'agent est non fiable par hypothèse

```{.mermaid format=pdf}
%%{init: {'themeVariables': {'fontSize': '20px'}}}%%
flowchart LR
    P[["poller<br/>script"]] --> A["agents<br/>extract · triage · planner<br/>writer · fix"]
    A --> G{"GATE"}
    G -->|"vert rejoué"| MR[/"MR draft"/]
    G -->|"sinon"| R(("rejet"))
    MR --> H(["validation humaine"])
```

4 risques nommés avant le premier code : **circularité · Goodhart · dérive · coût de vérification**

Le writer **n'a pas git** · en production depuis le **27/07/2026**

## Le gate ne croit personne {.fragile}

```
gate_and_commit(fournée, config):
    fichier hors des emplacements autorisés   → REJET
    test existant modifié                     → REJET
    rejouer chaque commande de test, réellement
    verdict ≠ vert                            → REJET de toute la fournée
    git add de la seule liste vérifiée, commit
```

29/07, deux jours après la mise en production : 7 fichiers **intégralement jetés**

## Savoir ce que signifie « il casse »

```{.mermaid format=pdf}
%%{init: {'themeVariables': {'fontSize': '20px'}}}%%
flowchart LR
    RED[/"test rouge<br/>rapport Allure"/] --> T["agent<br/>triage"]
    T -->|"test · env · amont"| D(("verdict typé"))
    T -->|"bug-code"| L["lecture du code<br/>de production"]
    L --> I[/"issue draft"/]
    D --> H(["validation humaine"])
    I --> H
```

Six verdicts **fermés**, un seul accuse le produit

\alert{Un échec cesse d'être un test à réparer : il devient un constat sur le produit}


## 17 jours : le vrai goulot n'était pas la machine

\begin{center}
{\Large\textbf{4 781 tests} $\cdot$ \textbf{97 issues} $\cdot$ \textbf{13 MR fusionnées}\par}
\end{center}

dont **3 bugs critiques de paiement**, trouvés en autonomie nocturne

Trois files d'attente qui n'existent que pour l'humain :

\begin{center}
\begin{tikzpicture}[every node/.style={font=\small}]
  % foncé : acquis au 03/08 · clair : ajouté du 03 au 12/08 · fond : le reste de la file
  % features validées, 288 sur 1 173, inchangé sur la fenêtre
  \fill[mDarkTeal!10] (0,0) rectangle (6.8,0.34);
  \fill[mDarkTeal]    (0,0) rectangle (1.67,0.34);
  \node[anchor=east] at (-0.2,0.17) {features validées};
  \node[anchor=west] at (7.0,0.17) {\textbf{288} / 1 173};
  % issues approuvées, 97 sur 115 rédigées, dont +63 sur la fenêtre
  \fill[mDarkTeal!10] (0,-0.8) rectangle (6.8,-0.46);
  \fill[mDarkTeal!45] (2.01,-0.8) rectangle (5.74,-0.46);
  \fill[mDarkTeal]    (0,-0.8) rectangle (2.01,-0.46);
  \node[anchor=east] at (-0.2,-0.63) {issues approuvées};
  \node[anchor=west] at (7.0,-0.63) {\textbf{97} / 115};
  % verdicts de triage confirmés, aucun
  \fill[mDarkTeal!10] (0,-1.6) rectangle (6.8,-1.26);
  \node[anchor=east] at (-0.2,-1.43) {verdicts confirmés};
  \node[anchor=west, mLightBrown] at (7.0,-1.43) {\textbf{0} / 170};
\end{tikzpicture}
\end{center}

foncé : les 8 premiers jours · clair : les 9 derniers, **où la machine a doublé sa production**

\alert{Le débit de la machine ne crée pas de confiance : le goulot c'est la vérification.}
