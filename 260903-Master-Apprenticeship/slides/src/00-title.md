---
title: "Ingénierie de la vérification"
subtitle: "Construire l'oracle et la confiance"
author: Reda Boudrouss, apprenti QA chez Hexaglobe
institute: M2 STL, Sorbonne Université · CFA INSTA
date: Soutenance d'apprentissage, 2026
lang: fr
aspectratio: 169
theme: metropolis
themeoptions:
  - numbering=fraction
  - progressbar=frametitle
  - sectionpage=none
header-includes:
  - \usepackage{graphicx}
  - \usepackage{tikz}
  - \usepackage{appendixnumberbeamer}
  - \gdef\appendixtotalframenumber{1}
  - |
    ```{=latex}
    \makeatletter
    \newif\ifreservenext
    \newcommand{\reserveswitch}{%
      \xdef\mainend{\theframenumber}%
      \immediate\write\@auxout{\string\global\string\@namedef{mainendframenumber}{\mainend}}%
      \headcommand{\gdef\inserttotalframenumber{\appendixtotalframenumber}}%
      \setcounter{framenumber}{0}}
    \AtBeginSection[]{\ifreservenext\reserveswitch\global\reservenextfalse\fi}
    \makeatother
    ```
  - \metroset{block=fill}
  - \setmonofont[Scale=0.85]{DejaVu Sans Mono}
  - \usepackage{fancyvrb}
  - \newcommand{\hlbad}[1]{\begingroup\setlength{\fboxsep}{1pt}\colorbox{red!15}{#1}\endgroup}
  - \newcommand{\hlgood}[1]{\begingroup\setlength{\fboxsep}{1pt}\colorbox{green!20}{#1}\endgroup}
  - \makeatletter\newcommand{\fixstandoutleak}{\ifbool{metropolis@standout}{\endgroup\boolfalse{metropolis@standout}}{}}\makeatother
  - \BeforeBeginEnvironment{frame}{\fixstandoutleak}
  - \pretocmd{\section}{\fixstandoutleak}{}{}
  - \setsansfont[BoldFont=FiraSans-Bold.otf, ItalicFont=FiraSans-Italic.otf, BoldItalicFont=FiraSans-BoldItalic.otf]{FiraSans-Regular.otf}
  - |
    ```{=latex}
    \titlegraphic{%
      \noindent
      \begin{minipage}[c]{0.42\textwidth}
        \raggedright\includegraphics[height=1.1cm]{imgs/logoSU.png}
      \end{minipage}%
      \hfill
      \begin{minipage}[c]{0.18\textwidth}
        \centering\includegraphics[height=0.92cm]{imgs/CFAINSTA.png}
      \end{minipage}%
      \hfill
      \begin{minipage}[c]{0.36\textwidth}
        \raggedleft\includegraphics[height=0.66cm]{imgs/hexaglobe.pdf}
      \end{minipage}}
    ```
---
