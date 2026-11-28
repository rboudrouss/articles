# Acte 2 : la confiance mesurée

##  {.standout}

\begin{center}
{\Large L'oracle structurel s'arrête ici\par}

\bigskip

{\normalsize Un flux conforme peut sortir \alert{noir}, \alert{gelé} ou \alert{muet} chez le téléspectateur.\par}

\end{center}


## Acte 2 · des propriétés, faute de sortie attendue

```{.mermaid format=pdf}
%%{init: {'themeVariables': {'fontSize': '20px'}}}%%
flowchart LR
    FLUX[/"flux de sortie"/] --> PROBE[["probe<br/>ffprobe"]]
    PROBE --> DET[["blackdetect · freezedetect<br/>volumedetect"]]
    DET --> REF{"référence ?"}
    REF -->|"oui"| COMP[["MSE audio · VMAF<br/>vs référence bit-identique"]]
    REF -->|"non"| V(("verdict"))
    COMP --> V
```

$$\mathit{verdict} = \mathit{lisible} \land \lnot\mathit{noir} \land \lnot\mathit{gel\acute{e}} \land \lnot\mathit{muet} \;\land \underbrace{(\mathit{MSE} \le 0{,}05) \land (\mathit{VMAF} \ge 80)}_{\text{si référence}}$$


## Comment tester l'oracle lui-même ?

Chaque détecteur affronte un média dont la réponse est **connue d'avance**

clip **noir de bout en bout**, clip **gelé**, rendition **dégradée**

| rendition dégradée | seuil retenu | captures saines |
| :----------------: | :----------: | :-------------: |
|      **77,3**      |  **VMAF 80** |     87 – 91     |

La chaîne complète tourne ensuite sur un **extrait réel**, aux propriétés connues
