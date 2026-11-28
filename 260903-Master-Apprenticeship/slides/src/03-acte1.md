# Acte 1 : la confiance construite à la main

## Comment faire adopter une pratique qui n'existe pas ?

:::: columns

::: {.column width="31%"}
### écarté
BrowserStack

Stagehand

lint bloquant
:::

::: {.column width="31%"}
### obtenu
présentation du 02/01

Allure, 2 composants CI

la visibilité
:::

::: {.column width="31%"}
### perdu
CMS, première vague
:::

::::

**Aucune référence QA dans l'entreprise** : tout le périmètre est à définir soi-même

## Acte 1 · avant de tester, choisir ce qui ne doit pas bouger

\begin{center}
{\setlength{\fboxsep}{0pt}\setlength{\fboxrule}{0.4pt}%
\fcolorbox{black!25}{white}{\includegraphics[width=0.46\textwidth]{imgs/player-equidia-crop.png}}}
\end{center}

\vspace{-1.2em}

```{.mermaid format=pdf}
%%{init: {'themeVariables': {'fontSize': '24px'}}}%%
flowchart LR
    B["bundles clients<br/>Equidia ci-dessus"] -->|"API figée"| HP["hexa-player"]
    HP -->|"features maison"| F["fork shaka-player"]
    F -->|"rebase"| S["Shaka Player, Google<br/>≈ 3 000 tests"]
```

**≈ 20 clients** (PMU, Betclic, France Galop…) : une régression casse plusieurs sites clients.

Un invariant par couche : **le contrat qu'elle expose**, jamais ses internals

## 372 tests : plus fort n'est pas toujours plus rentable

\begin{center}
\begin{tikzpicture}[scale=1.0]
  % la hauteur porte le coût et la force du verdict, pas le volume
  \fill[mDarkTeal]      (-1.07,2.66) -- (1.07,2.66) -- (0,4) -- cycle;
  \fill[mDarkTeal!70]   (-2.13,1.33) -- (2.13,1.33) -- (1.07,2.66) -- (-1.07,2.66) -- cycle;
  \fill[mDarkTeal!20]   (-3.2,0) -- (3.2,0) -- (2.13,1.33) -- (-2.13,1.33) -- cycle;
  \draw[white, line width=1.2pt] (-2.13,1.33) -- (2.13,1.33);
  \draw[white, line width=1.2pt] (-1.07,2.66) -- (1.07,2.66);
  \node[white, font=\small]              at (0,3.12) {\textbf{77} E2E};
  \node[white, font=\small]              at (0,1.95) {\textbf{76} intégration};
  \node[mDarkTeal, font=\small]          at (0,0.62) {\textbf{219} unitaires};
  \draw[->, mDarkTeal, thick] (-3.85,0.1) -- (-3.85,3.9)
    node[midway, sloped, above, font=\small] {coût par cas};
  \draw[->, mDarkTeal, thick] (3.85,0.1) -- (3.85,3.9)
    node[midway, sloped, below, font=\small] {force du verdict};
\end{tikzpicture}
\end{center}

