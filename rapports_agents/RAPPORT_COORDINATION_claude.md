# Mandelkraft : coordination avec les agents, état réel de main et corrections prêtes

**Date :** 2026-12-05
**Dépôt :** AlonPant/mandelkraft, `main` = 2f417af6 (PR #54 fusionnée)
**Environnement :** Linux, PowerShell 7.7.0, Godot 4.7.2-stable headless, une CPU

## 1. Blocage : aucune PR ni fusion possible depuis cette session

- Création de branche refusée : `POST /repos/AlonPant/mandelkraft/git/refs` renvoie **403 « Resource not accessible by integration »**. Le connecteur GitHub de cette session n'a pas les droits d'écriture sur le dépôt.
- `git push` depuis le bac à sable : aucun identifiant (« could not read Username »). Je n'ai pas cherché d'autres identifiants.
- **Action requise de votre part** : accorder au connecteur les droits `contents: write` et `pull_requests: write`, ou appliquer les patchs ci-dessous avec les commandes du §6.

## 2. État réel de `main` (mesuré, pas supposé)

| Élément | Mesure | Commentaire |
|---|---|---|
| Parties / monolithes / index | 111 / 20 366 / 20 366 | Gardes Python de la CI `valider_corpus.py` et `valider_roundtrip.py` : SUCCES en local |
| Projet commité `mandelkraft/mandelkraft/` | 12 616 `.gd`, 33 061 fichiers | Import Godot 4.7.2 : code 0, aucune erreur |
| Autoloads (9) | 9/9 compilent | Le défaut `await requete.request(` ne figure plus sur main |
| **Sous-arbre dupliqué** `mandelkraft/mandelkraft/mandelkraft/` | 7 069 `.gd`, 20 207 fichiers | Copie fautive du projet, à l'intérieur du projet. Cause : chemins doublés (agent 3) |
| `celage` (faute pour `calage`) | 4 969 fichiers, **tous** dans le sous-arbre dupliqué | 0 hors de ce sous-arbre |
| `String(<expr>.size())` (invalide en Godot 4) | 4 969 fichiers, **tous** dans le sous-arbre dupliqué | 0 hors de ce sous-arbre |
| Noms de tests non cotés (`<kit>_run`, `_report`, `_plan`, `_sync` dans `TESTS_DE_BASE`) | 3 360 fichiers hors sous-arbre, et 3 360 monolithes | Défaut présent aussi dans le projet racine |
| **Scripts racine** (hors sous-arbre) | 5 547 `.gd` | Échantillon aléatoire de 120 (graine 7) : **35 compilent (29 %), 85 échouent (71 %)**, marge ±8 points à 95 % |
| Causes des 85 échecs | 63 identifiants non déclarés ; 8 `class_name` en cascade ; 4 indentations ; 3 fonctions dupliquées ; 3 dictionnaires mal fermés ; 6 autres | Dont `tmp` (12 fois) et `horloge` (2 fois) utilisés hors de leur portée |
| **Installateur** `_install_mandelkraft.ps1` (racine et kit, même blob `9bde4b19`) | Suppression de la cible sans garde (ligne ~501) | **Test de danger** : `-KitDir .` puis réponse `O` efface **20 366 monolithes sur 20 366** |

**Conséquence importante :** la CI n'attrape pas ces défauts. L'import Godot ne compile pas les scripts (il n'a remonté aucune erreur alors que des scripts ne compilent pas). Le banc de tests ne charge qu'une partie du projet.

## 3. PR #61 (agent Vibe, brouillon) : constats

- Branche `vibe/finalisation-sans-bugs-76a187`, **brouillon**, `mergeable_state: dirty` (conflits avec `main`).
- Base `39cbaa3` : ancienne (106 parties, 20 051 monolithes). `main` a depuis 111 parties et 20 366 monolithes.
- Ampleur : 19 894 fichiers modifiés, 33 069 supprimés. Le projet généré est retiré du suivi Git (`mandelkraft/mandelkraft/`).
- Sur sa branche : 0 `celage`, 0 `String(...size())`, 0 `TESTS_DE_BASE` nu dans les monolithes du kit. Les corrections semblent donc faites côté kit, mais la branche ne se rebase pas en l'état.
- Son installateur garde la suppression sans garde (ligne 229 de la branche).
- Sa revendication « 14 436 scripts compilent, fails=0 » **n'est pas vérifiable** à partir de la branche (non reproduite ici).
- **Recommandation :** rebaser sur `main`, ne retirer le projet généré du suivi qu'après décision explicite, ajouter la garde de l'installateur, puis lancer la compilation complète (patch 0001).

## 4. Corrections prêtes (patchs vérifiés par `git apply --check` sur main)

| Patch | Contenu | Test |
|---|---|---|
| `patches/0001-ci-compilation-gdscript.patch` | Deux fichiers **nouveaux** : `ci/compiler_gdscript.py` et `.github/workflows/compilation-gdscript.yml`. Compile chaque `.gd` avec Godot 4.7.2 `--check-only`, produit un rapport JSON et un artefact. **Informatif** (`continue-on-error`). Option `--autoloads-bloquants`. | Local : 40 scripts traités, JSON valide, échecs listés. YAML valide. ASCII pur. Coût : environ 15 à 20 min de CI par PR. |
| `patches/0002-garde-suppression-installateur.patch` | Garde juste avant `Remove-Item -LiteralPath $CibleSocle` : refus si la cible contient des monolithes (`build_mandelkraft_*.ps1`) ou le kit. Appliqué aux deux copies. | Danger : version actuelle 20 366 → 0 ; version corrigée 20 366 → 20 366 (refus). Nominal `-Auto` : 10/10 monolithes réussis, projet créé. Analyse PowerShell OK. |

Les patchs ne touchent ni les parties, ni l'index, ni les monolithes : la garde round-trip reste intacte.

**Non fait, et pourquoi :** les défauts `celage`, `String` et `TESTS_DE_BASE` se corrigent dans le **kit** (monolithes), puis les **parties** doivent être régénérées par le fusionneur pour que la CI reste cohérente. Pour `celage` et `String`, il faut d'abord supprimer ou régénérer le sous-arbre dupliqué. Test : sur 3 fichiers à `celage` (en place, puis restaurés), `celage` → `calage` seul fait passer l'erreur à `String(int)`. La recette doit donc inclure les deux corrections et le retrait du sous-arbre, et elle n'est pas encore validée sur un fichier entier.

## 5. Routage proposé aux agents (à valider ou modifier par vous)

| Agent | Objet | Constat à transmettre |
|---|---|---|
| 1 (intégrité) | Sous-arbre dupliqué | `mandelkraft/mandelkraft/mandelkraft/` : 7 069 `.gd`, 20 207 fichiers. Décider de sa suppression. |
| 2 (gabarit) | Syntaxe et noms de tests | Erreurs d'indentation, de dictionnaires et de corps de classe dans le gabarit. `TESTS_DE_BASE` : 3 360 fichiers hors sous-arbre avec des noms non cotés. |
| 3 (chemins, layout) | Cause du sous-arbre | Écritures à chemins doublés dans la génération. Vérifier qu'aucun `.gd` n'est écrit hors du projet. |
| 4 (collisions) | Doublons | 3 fonctions dupliquées, 8 `class_name` en cascade à réparer. |
| 5 (socle) | Installateur | Autoloads 9/9 OK. Intégrer la garde (patch 0002) au point d'entrée. |
| 6 (outillage) | CI et harnais | Patch 0001 (compilation informative). Passer en bloquant après correction. Mettre à jour le README. |
| À attribuer | Variables hors portée | `tmp` (12), `horloge` (2) : scope à corriger dans le gabarit. |

## 6. Commandes pour appliquer (par vous ou par un agent avec accès Git)

```
git fetch origin && git checkout -b claude/ci-compilation-gdscript origin/main
git am < patches/0001-ci-compilation-gdscript.patch
git push -u origin claude/ci-compilation-gdscript
gh pr create --base main --title "CI : compilation GDScript informative" --body-file corps_pr_0001.md

git checkout -b claude/garde-suppression-installateur origin/main
git am < patches/0002-garde-suppression-installateur.patch
git push -u origin claude/garde-suppression-installateur
gh pr create --base main --title "Installateur : garde avant suppression de la cible" --body-file corps_pr_0002.md
```

### Corps de PR (modèle du dépôt)

**0001** : *Summary* : ajoute une étape CI (informative) qui compile chaque `.gd` du projet commité avec Godot 4.7.2 et publie un rapport JSON. *Verification* : `python3 ci/compiler_gdscript.py --godot <godot> --projet mandelkraft/mandelkraft --limite 40` (40 scripts traités, JSON valide). Rappels : ASCII pur, aucun secret, aucune modification du corpus.

**0002** : *Summary* : l'installateur refuse de supprimer une cible qui contient des monolithes ou le kit (défaut : 20 366 monolithes effacés avec `-KitDir .` et réponse `O`). *Verification* : test de danger avant/après ; `-Auto` sur 10 monolithes : 10/10. Rappels : ASCII pur, aucune modification du corpus. Remarque : PR #61 modifie aussi l'installateur (branche obsolète, à rebaser).

### Commentaire proposé sur PR #61 (non publié)

> Revue factuelle (sans modification) : la branche repose sur une base antérieure à `main` (106 parties, 20 051 monolithes ; `main` = 111 parties, 20 366). Elle est en conflit (`dirty`) et supprime 33 069 fichiers du projet généré. L'installateur de la branche garde la suppression sans garde (ligne 229) : voir le patch 0002. Sur `main`, l'import Godot ne compile pas les scripts : la compilation complète est proposée en patch 0001. Demande : rebaser sur `main`, décider du sort du projet généré, puis relancer la compilation.

## 7. Décisions attendues de vous

1. **Droits du connecteur** : accorder l'écriture (contents et pull requests), ou appliquer les patchs vous-même.
2. **Sous-arbre dupliqué** : le supprimer (dépôt plus léger, changement visible) ou le régénérer proprement.
3. **PR #61** : la confier à l'agent Vibe pour rebasage, ou la fermer et repartir de `main`.

## 8. Limites

- Aucune PR ouverte, aucune fusion : les patchs ne sont testés que localement.
- Échantillon de 120 scripts racine sur 5 547 (estimation, pas un recensement complet ; une compilation complète dure environ 30 min sur cette machine).
- La CI n'a pas été exécutée sur les patchs (pas d'accès aux runners).
- Aucune modification du dépôt GitHub.
