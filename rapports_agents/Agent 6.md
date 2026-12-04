# Agent 6 — Scripts PowerShell racine : bugs, cohérence et harnais de validation final

> Mission : corriger les 8 scripts d'outillage à la racine du dépôt et fournir le harnais
> de validation qui prouve que le corpus est sain après le travail des Agents 1 à 5.

## 1. Constats (preuves vérifiées)

### 1.1 `patch_mandelkraft_end.ps1` — motif de fichiers ne correspondant à rien
Par défaut `$Motif = "projet_mandelkraft_lot_*.txt"`, or le dépôt contient
`projet_mandelkraft_part_1..100.txt`. Lancé tel quel : « aucun fichier trouvé » (exit 1).
**Correctif** : `-Motif "projet_mandelkraft_part_*.txt"` par défaut (ou les deux motifs via
un tableau), et documenter que le patch est pour les lots reçus du web.

### 1.2 `_combine_txt.ps1` — filtre copié-collé de `_combine_log.ps1`
`_combine_txt.ps1` déclare `$outputFilename = "corpus_combine_txt.txt"` mais parcourt
`Get-ChildItem -Filter "*.log"` (copié de `_combine_log.ps1`). Il combine donc les LOGS au
lieu des `.txt` et s'exclut lui-même du résultat par accident.
**Correctif** : `-Filter "*.txt"` + exclusion de `corpus_combine_txt.txt` et des sources
`projet_mandelkraft_part_*.txt` si on ne veut pas les recombiner (à préciser).

### 1.3 `_corriger_mandelkraft.bat` — en-tête mensongé
Le .bat annonce « lanceur du correctif v1.1 » alors que le `.ps1` est en v2.0.
**Correctif** : mettre « v2.0 » dans le commentaire.

### 1.4 `_corriger_mandelkraft.ps1` — phases devenues sans objet + correctif Agent 2 absent
- Phase B (9 kits `args.get("X=", …)`) et Phase C (100 kits gabarit v1.5 `@XNOM@`) : les
  motifs n'existent plus dans le corpus extrait (vérifié par grep) → phases mortes qui
  rapportent 0. Les garder est inoffensif mais trompeur : les marquer « historiques ».
- Le vrai défaut actuel (100 monolithes gabarit v1.7 avec `Convert-GdMarque` bugué,
  cf. rapport Agent 2) n'est PAS couvert : ajouter une **Phase E** idempotente qui applique
  la substitution officielle de `Convert-GdMarque` (5 lignes) aux 100 fichiers
  `# Copyright (c) 2026 chris.0`, avec marqueur de passage et journal.
- La Phase A (réparation de base.ps1) est déjà incluse dans le corpus (marqueur
  `MANDELKRAFT-CORRECTIF-V2.0` présent) : la laisser, elle est idempotente.

### 1.5 `_install_mandelkraft.ps1` — chaînage à durcir
- Exécuter `build_mandelkraft_base.ps1` EN PREMIER, avant les monolithes (cf. Agent 4) ;
- Exclure tout fichier dont le nom contient « - Copie » (défense en profondeur avec l'Agent 1) ;
- Lancer chaque monolithe avec `-WorkingDirectory` explicite (racine du dépôt) pour rendre
  l'installation indépendante du CWD de la console (cf. Agent 3) ;
- Étendre le contrôle final : vérifier les 8 chemins d'autoload de `project.godot` (Agent 5),
  l'absence d'arbre dupliqué `mandelkraft/mandelkraft`, et le nombre de `.gd` installés.

### 1.6 `_mandelkraft_extractor.ps1` — deux améliorations mineures
- Il lit aussi `projet_mandelkraft_index_global.txt` comme un compacté et journalise
  « ATTENTION : aucun bloc .ps1 ferme » (voir `_mandelkraft_extractor_log.txt`) : exclure
  les fichiers `*_index_global.txt` de la découverte automatique ;
- À défaut, réduire le message à une note d'information (comportement attendu).

### 1.7 `_renamer_mandelkraft.ps1` — OK, sans action
v3, simulation par défaut, annulation prévue. Rien à corriger ; le documenter comme outil
historique (les noms sont déjà en `build_mandelkraft_*`).

### 1.8 `_combine_log.ps1` — OK
Fonctionnel pour son rôle (fusion des `.log`). RAS.

## 2. Le harnais de validation final (livrable principal)

Créer `_valider_mandelkraft.ps1` (et son `.bat`), exécutable après install, qui vérifie et
journalise, avec code de sortie global 0/1 :

1. Intégrité corpus : nombre de `.ps1` == entrées de l'index == blocs `[START/]` des parts ;
   aucun fichier vide, aucun « - Copie » ;
2. Structure des monolithes : équilibre des here-strings `@'` / `'@`, ASCII pur du GDScript,
   pas de `:=` hors self-checks PowerShell pour les familles qui l'interdisent, présence de
   `func self_test` (familles concernées) ;
3. Unicité : zéro `class_name` dupliqué, zéro cible d'écriture partagée (hors scnegen host) ;
4. Chemins : zéro `Write-FileUtf8 "$TargetDir…"` restant, zéro arbre `mandelkraft/mandelkraft`
   après install, zéro `.gd` nu à la racine projet ;
5. Socle : `project.godot` présent, 8 chemins d'autoload existants, `main.tscn`/`main.gd`
   présents ;
6. Tests : lancement de `/tests` (harnais Godot headless si Godot est disponible,
   sinon vérification statique que chaque `tests/*_test.gd` a son module).
Rapport final : `_mandelkraft_validation_rapport.txt`.

## 3. Instructions pas à pas

1. Appliquer les correctifs 1.1 à 1.6 (petits diffs, un commit par script si possible).
2. Écrire `_valider_mandelkraft.ps1` + `_valider_mandelkraft.bat` (section 2).
3. Exécuter la chaîne complète en bac à sable :
   `_mandelkraft_extractor.ps1` → `_corriger_mandelkraft.ps1` (avec Phase E) →
   `_install_mandelkraft.ps1` → `_valider_mandelkraft.ps1` → corriger ce qui remonte.
4. Documenter dans le README la chaîne d'outils complète dans l'ordre d'usage, les codes de
   sortie de chaque script, et le rôle des 6 agents (référence `rapports_agents/`).

## 4. Critères d'acceptation

- `patch_mandelkraft_end.ps1` trouve et traite les `part_*.txt` (simulation sans erreur).
- `_combine_txt.ps1` combine bien des `.txt` (test sur un petit dossier d'essai).
- `_corriger_mandelkraft.ps1` : Phase E patche 100/100 et est idempotente (2e exécution :
  0 modification).
- `_install_mandelkraft.ps1` : socle en premier, Copie exclue, contrôle final étendu vert.
- `_valider_mandelkraft.ps1` : 0 erreur sur le corpus finalisé.

## 5. Ne pas faire

- Ne pas modifier le contenu métier des monolithes (Agents 2 à 5).
- Ne pas changer le format des sources compactées ni de l'index.
- Aucune clé/secret dans les scripts (aucun n'en contient : à préserver).

## 6. Coordination

- Dépend des travaux des Agents 1-5 pour la validation finale ; les correctifs des scripts
  (1.1-1.6) peuvent être faits en parallèle.
- C'est le dernier agent de la chaîne : son harnais fait foi pour la livraison.
