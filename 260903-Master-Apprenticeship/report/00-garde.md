---
fontsize: 12pt
geometry: margin=2.5cm
indent: true
colorlinks: true
linkcolor: NavyBlue
citecolor: NavyBlue
urlcolor: NavyBlue
header-includes:
  - \usepackage{graphicx}
  - \usepackage{amsmath}
  - \usepackage{amssymb}
  - \usepackage{stmaryrd}
  - \usepackage{mathpartir}
  - \usepackage[french]{babel}
  - \usepackage[utf8]{inputenc}
  - \usepackage{xcolor}
  - \usepackage{booktabs}
  - \usepackage{array}
  - \usepackage{float}
  - \usepackage{multicol}
  - \usepackage{subcaption}
  - \usepackage{wrapfig}
  - |
    ```{=latex}
    \newcolumntype{L}[1]{>{\raggedright\arraybackslash}p{#1}}
    \newcolumntype{R}[1]{>{\raggedleft\arraybackslash}p{#1}}
    ```
  - \floatplacement{figure}{htbp}
  - \floatplacement{table}{htbp}
  - |
    ```{=latex}
    % Borne les images à 87 % de la hauteur du texte pour laisser la place
    % de la légende dans le flottant (le \pandocbounded de pandoc borne à
    % \textheight sans compter la légende, d'où des flottants trop grands).
    \makeatletter
    \renewcommand*\pandocbounded[1]{%
      \sbox\pandoc@box{#1}%
      \Gscale@div\@tempa{0.87\textheight}{\dimexpr\ht\pandoc@box+\dp\pandoc@box\relax}%
      \Gscale@div\@tempb{\linewidth}{\wd\pandoc@box}%
      \ifdim\@tempb\p@<\@tempa\p@\let\@tempa\@tempb\fi%
      \ifdim\@tempa\p@<\p@\scalebox{\@tempa}{\usebox\pandoc@box}%
      \else\usebox{\pandoc@box}%
      \fi%
    }
    \makeatother
    ```
  - \setlength{\parskip}{3pt plus 1pt minus 1pt}
  - \interfootnotelinepenalty=10000
---

```{=latex}
\begin{titlepage}
\definecolor{SUblue}{HTML}{1F2160}
\definecolor{HXred}{HTML}{C12026}
\centering
\thispagestyle{empty}

% -- Bandeau des logos ---------------------------------------------------
\noindent
\begin{minipage}[c]{0.42\textwidth}
  \raggedright
  \includegraphics[height=1.75cm]{imgs/logoSU.png}
\end{minipage}%
\hfill
\begin{minipage}[c]{0.18\textwidth}
  \centering
  \includegraphics[height=1.45cm]{imgs/CFAINSTA.png}
\end{minipage}%
\hfill
\begin{minipage}[c]{0.36\textwidth}
  \raggedleft
  \includegraphics[height=1.05cm]{imgs/hexaglobe.pdf}
\end{minipage}

\vspace{0.9cm}
\noindent\textcolor{SUblue}{\rule{\textwidth}{1.2pt}}

\vspace{2.2cm}

% -- Titre ---------------------------------------------------------------
{\scshape\large\textcolor{SUblue}{Rapport d'alternance}}

\vspace{0.35cm}
{\color{HXred}\rule{2.2cm}{1pt}}

\vspace{1.1cm}

{\Huge\bfseries\color{SUblue} Ingénierie de la vérification\par}

\vspace{0.7cm}

{\Large\itshape Construire l'oracle et la confiance\par}

\vspace{2.4cm}

{\LARGE\bfseries Réda Boudrouss\par}
\vspace{0.25em}
{\normalsize n\textsuperscript{o} 28712638\par}

\vspace{0.5cm}
{\normalsize Master 2 Science et Technologie du Logiciel\par}
{\normalsize Sorbonne Université — Faculté des Sciences et Ingénierie\par}

\vfill

% -- Encadrement ---------------------------------------------------------
\noindent\textcolor{SUblue}{\rule{\textwidth}{0.6pt}}
\vspace{0.5cm}

\noindent
\begin{minipage}[t]{0.48\textwidth}
  \centering
  {\scshape\small\textcolor{SUblue}{Référent universitaire}}\\[0.35em]
  {\normalsize Jacques Malenfant}\\[0.15em]
  {\footnotesize Sorbonne Université}
\end{minipage}%
\hfill
\begin{minipage}[t]{0.48\textwidth}
  \centering
  {\scshape\small\textcolor{SUblue}{Encadrant en entreprise}}\\[0.35em]
  {\normalsize Vincent Thirouin}\\[0.15em]
  {\footnotesize DevOps, Hexaglobe}
\end{minipage}

\vspace{0.9cm}
\noindent\textcolor{SUblue}{\rule{\textwidth}{0.6pt}}

\end{titlepage}
```

\setcounter{secnumdepth}{4}
\setcounter{tocdepth}{2}

\newpage

```{=latex}
% Table des matières sur une colonne, dimensionnée pour tenir en une page.
\section*{\contentsname}
\begingroup
\small
\setlength{\parskip}{0pt}
\makeatletter\@starttoc{toc}\makeatother
\endgroup
\newpage
```