# Rapport : compilation Godot 4.7 headless du GDScript des monolithes

Auteur : Claude (session avec acces lecture seule au depot). Base : main @ 2a17ef4c1c.

## Methode

1. Extraction du GDScript de chaque monolithe (here-strings contenant extends /
   class_name / func ; pour les 100 kits chris0-v17, reconstitution via la meme
   conversion que Convert-GdMarque : marqueur _T_ -> tabulation).
2. Chargement de chaque script isole (load + can_instantiate) avec Godot
   4.7-stable linux headless, par lots de 1500 monolithes.
3. Classement de la premiere erreur de chaque script.

Limite : chaque script est compile isole, sans autoloads ni project.godot reel.
Les erreurs "Could not find type X" (908) et une partie de "Identifier not
declared" (ToolProtocol, AICmd...) sont des references croisees non resolues par
ce test : ce ne sont pas des defauts confirmes. Seul le banc Godot de la CI
(ci/banc_tests.gd) dans le vrai projet tranche.

## Resultats sur main (21 823 scripts)

- avant correction : 2029 scripts en echec ;
- apres ci/corriger_gdscript.py : 1579 (dont 908 "Could not find type").

Familles corrigees mecaniquement (1361 monolithes, 6917 lignes, aucun
changement du nombre de lignes) :

- G1 String(x) -> str(x) ;
- G2 celage -> calage, raport -> rapport ;
- G3 deux-points manquant apres if / elif / while ;
- G4 _h_X_set / _sync / _plan appeles mais non definis -> _h_X_run ;
- G5 TESTS_DE_BASE avec identifiants nus -> chaines ;
- G6 appel direct garde par has_method -> call("nom") ;
- G7 "{, " parasite dans un dictionnaire ;
- G8 "kit": nom (et chemin d'etat) -> constante NOM, quand nom n'est pas declare.

## Restant (non corrige, a lire kit par kit)

- 100 scripts famille ackledgerkit : fonction run() declaree deux fois et
  declarations sans var ;
- 130 "Unexpected X in class body" : fragments indentes ou scripts dependant
  d'un contexte (a confirmer dans le banc) ;
- 27 acces de membre sur un int (journal.clear()) ;
- 25 _h_plan introuvables (handler voulu a determiner par kit).

## Constat hors perimetre : index global

ci/valider_corpus.py echoue sur main : 13660 plages "lignes A a B" inexactes de
l'index global (exemple : a11yauditkit, index 188 a 756, bloc reel 188 a 776).
Les monolithes ont grossi lors de lots recents sans realignement de l'index.
A traiter par un resync fusion v3.4 une fois les PR ouvertes qui touchent les
parts fusionnees (#64, #74, #67) ; ce correcteur ne modifie pas l'index.

## Verification du correcteur

- simulation puis application : 1361 monolithes, 0 saute ;
- 2e execution : 0 modification (idempotent) ;
- ci/valider_roundtrip.py : SUCCES ; ci/balayer_secrets.py : SUCCES ;
- ci/valider_corpus.py : meme nombre d'erreurs avant et apres (13660) ;
- aucun caractere non ASCII ajoute ; insertions == suppressions sur chaque fichier.

## Utilisation

    python3 ci/corriger_gdscript.py --racine .              # simulation
    python3 ci/corriger_gdscript.py --racine . --appliquer  # ecrit monolithes + parts
    python3 ci/valider_roundtrip.py --racine .
