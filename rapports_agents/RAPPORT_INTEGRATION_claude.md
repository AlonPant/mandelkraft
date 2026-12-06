# Mandelkraft : intégration des branches, état des PR et plan d'action

**Date :** 2026-12-06 (instantané vers 13 h 20 UTC)
**Dépôt :** AlonPant/mandelkraft, `main` = `8fcca45`

## 1. Ce qui bloque encore

- Le connecteur GitHub de cette session refuse toute écriture (403 « Resource not accessible by integration » sur la création de branche, testé à plusieurs reprises). Il n'est donc pas possible de publier une branche, une PR, un commentaire ou une issue, ni de fusionner. Les textes et patchs sont prêts (sections 5 à 7 et `MESSAGES_AGENTS.md`).
- Le bac à sable n'a pas d'identifiants Git : aucun `git push` possible. Je n'ai pas contourné ce blocage.

## 2. État vérifié de `main` (8fcca45)

| Élément | Mesure |
|---|---|
| Parties / monolithes du kit / index | 111 / 20 498 / 20 498 |
| Gardes CI (`valider_corpus.py`, `valider_roundtrip.py`) | Les deux **réussissent** |
| Projet généré `mandelkraft/mandelkraft/` | 13 135 scripts `.gd` |
| Sous-arbre dupliqué `mandelkraft/mandelkraft/mandelkraft/` | **Absent** (0 script) : défaut corrigé par une fusion récente |
| Installateur (racine et kit, blob `9bde4b19`, v3.0) | Inchangé. **Garde de suppression toujours absente** : le patch `0002` s'applique toujours (`git apply --check`) |
| Issues ouvertes | 1 : **#91**, « Banc Godot : 556 tests en échec après la vague K-lots » |

## 3. Intégration validée : candidat A

Le conflit de l'index est le seul, et il se résout par régénération (`ci/regen_index_global.py`), pas par fusion textuelle.

```
git fetch origin
git checkout -b integration/candidat-a origin/main
git merge origin/vibe/m3-client-serveur-ac2ac3           # #81 : fusion propre
git merge origin/vibe/fix-index-global-2c08aa            # #85 : conflit d'index attendu
git checkout --ours projet_mandelkraft_index_global.txt
git add projet_mandelkraft_index_global.txt && git commit --no-edit
python3 ci/regen_index_global.py --racine .              # index : 20 498 entrees
python3 ci/valider_corpus.py --racine .                  # SUCCES
python3 ci/valider_roundtrip.py --racine .               # SUCCES
```

Résultat local : les deux gardes réussissent. Commit local `b1f9988114`, non publié.

## 4. Tableau des PR et branches (13 PR ouvertes, 14 branches `vibe/*`)

Conflits mesurés avec `git merge-tree` contre `main` (fichiers réellement en conflit).

| PR | Branche | Brouillon | Fichiers vs main | Conflits vs main | Constat | Action recommandée |
|---|---|---|---|---|---|---|
| #81 | `m3-client-serveur-ac2ac3` | non | 122 | **0** | Intégrée dans le candidat A | **Fusionner en premier** |
| #85 | `fix-index-global-2c08aa` | oui | 2 | Index seul | Intégrée, gardes OK | Passer en prêt, fusionner après #81 avec régénération d'index |
| #86 | `install-sans-erreur-cffac0` | oui | 4 | Index seul | **Modifie l'installateur** (v3.0, 34 631 o), garde absente | Fusionner **avant** le patch `0002`, qui sera ensuite rebasé |
| #84 | `resync-corpus-ordinal-52a9a5` | oui | 461 | Index seul | Tri ordinal déterministe : prérequis de toute régénération | Fusionner tôt, puis régénérer |
| #82 | `resync-corpus-781a50` | non | 365 | Index seul | Non vérifié | Rebaser après le candidat A |
| #87 | `m1-lot1-refus-journal-2c08aa` | oui | 352 | Index seul | Non vérifié | Rebaser après régénération |
| #83 | `volets-264-271-70a9f1` | non | 469 | Index seul | Ajoute 398 monolithes | Fusionner les kits, régénérer une fois |
| #89 | `volets-272-279-70a9f1` | non | 1 273 | Index seul | Ajoute 800 monolithes | Idem |
| #90 | `volets-280-287-70a9f1` | non | 2 078 | Index seul | Ajoute 800 monolithes | Idem |
| #92 | `volets-288-295-70a9f1` | non | 2 882 | Index seul | Ajoute 800 monolithes | Idem |
| #93 | `volets-296-301-70a9f1` | non | 3 485 | Index seul | Ajoute 600 monolithes | Idem |
| #88 | `import-banc-verts-76a187` | non | 122 | **Très nombreux** (≈ 232 lignes de conflit), dont des caches `.godot/` suivis par Git | « Import banc vert » non vérifié (aucun check-run visible) | Rebaser entièrement ; retirer les caches du suivi |
| #94 | `lot8-parse-zero-a908d8` | non | 573 | **Très nombreux** (≈ 1 300 lignes de conflit) | **Affirmation réfutée** : « 0 échec / 11 721 scripts » ; échantillon de 150 scripts : 16 échecs ; garde round-trip **rouge** (285 erreurs) | **Ne pas fusionner** ; régénérer et réexaminer |
| (sans PR) | `finalisation-sans-bugs-76a187` | — | 120 | — | Ancienne PR #61, en retard de 20 commits | Supprimer après accord |

## 5. Plan d'intégration (ordre)

1. Fusionner **#81**, puis **#85** avec régénération d'index → candidat A (validé).
2. Fusionner **#86** (installateur), puis appliquer la garde `0002` rebasée sur sa version.
3. Fusionner **#84** (fusion déterministe). Une régénération Linux diffère aujourd'hui des parties commitées : les fins de ligne (LF contre CRLF) et le tri ne sont pas identiques. Une exécution complète de la fusion dépasse 4 minutes sur une seule CPU : la régénération se fait en CI.
4. Fusionner les **kits** des volets (#83, #89, #90, #92, #93), puis régénérer **une seule fois** parties et index. Ces branches ne se contredisent pas sur les monolithes ; leurs conflits viennent des parties et de l'index.
5. Rebaser #82 et #87. Rebaser #88 et retirer les caches `.godot/` du suivi. **Ne pas fusionner #94**.
6. À chaque étape : gardes CI, banc Godot (issue #91), compilation des scripts (`ci/compiler_gdscript.py`, patch `0001`).

## 6. Refonte de l'installateur (plan, non lancé)

La refonte n'est pas lancée en code : elle doit partir d'un corpus stable (après #86 et #84), sinon elle entre en conflit avec les branches en cours. Priorités :

- **P1 : garde de suppression** (patch `0002`, prêt, testé : 20 366 monolithes conservés, nominal `-Auto` 10/10).
- **P2 : mode `-Simuler`** : affiche le plan (monolithes, cible, suppressions) sans rien écrire.
- **P3 : vérification post-installation** : compilation GDScript des 9 autoloads (bloquant) et d'un échantillon, avec le rapport JSON déjà présent (`Ecrire-RapportJson`).
- **P4 : point d'entrée unique** : les deux copies de l'installateur sont identiques (blob `9bde4b19`). Décision à prendre : ne garder que `mandelkraft/_install_mandelkraft.ps1`.
- **P5 : ordre ordinal et fins de ligne explicites** (CRLF ou LF), après #84.
- **P6 : parallélisme prudent** par famille de monolithes, après analyse des cibles d'écriture partagées.
- **P7 : tests automatisés** : fixtures, test de danger en CI, test nominal `-Auto`.

## 7. Dossier d'installation `mandelkraft/mandelkraft`

Le dossier existe déjà sur `main` (13 135 scripts). Le régénérer représente environ 20 500 processus PowerShell, soit près de deux heures sur une CPU. La voie retenue est la CI : `fichiers/generer-projet.yml` (workflow `workflow_dispatch`, délai de 360 minutes, artefact de 7 jours). Il est écrit mais **non testé** sur un runner GitHub.

## 8. Surveillance des tâches (instantané)

- Issue ouverte : **#91** (banc Godot, 556 tests en échec). C'est la tâche la plus importante à traiter après l'intégration.
- PR ouvertes : 13, dont la plus récente (#81) a été mise à jour à 13 h 18 UTC.
- Aucun check-run n'est visible via l'API pour #94 : les statuts CI doivent être vérifiés dans l'interface.

## 9. Améliorations de structure proposées

- Retirer du suivi Git les caches Godot (`.godot/`, `*.uid`) et les ajouter au `.gitignore`.
- Un seul point d'entrée pour l'installateur (P4).
- Regrouper les outils racine (`_*.ps1`) et les scripts `ci/` dans des dossiers identifiés.
- Séparer le corpus généré (parties, index, projet) des sources (monolithes, outils) dans la documentation.

## 10. Décisions attendues

1. Accorder au connecteur l'écriture sur le dépôt (contenu et pull requests), ou appliquer le candidat A et les messages à la main.
2. Valider l'ordre d'intégration (section 5).
3. Confirmer la suppression de la branche obsolète `finalisation-sans-bugs-76a187`.
4. Autoriser la refonte de l'installateur (section 6) après la fusion de #86 et #84.

## 11. Fichiers livrés

- `RAPPORT_INTEGRATION.md` : ce rapport.
- `MESSAGES_AGENTS.md` : messages prêts à publier, pour les agents et pour l'issue #91.
- `fichiers/generer-projet.yml` : workflow proposé (non testé).
- Patchs `0001` et `0002` : dans `mandelkraft_coordination/patches/`.
