# La question

## Tester n'est pas encore vérifier

```{.mermaid format=pdf}
%%{init: {'themeVariables': {'fontSize': '26px'}}}%%
flowchart LR
    E[/"entrée"/] --> S["système"]
    S --> O["observation"]
    O --> Q{"correct ?"}
```

Écrire un test est facile. Savoir ce que signifie \alert{« il passe »} ne l'est pas.

L'**oracle** est le mécanisme qui transforme une observation en verdict
