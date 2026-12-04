# Agent 4 — Collisions de classes, doublons sémantiques et politique first-wins

> Mission : éliminer les collisions qui cassent le projet Godot au chargement
> (class_name dupliqués) et arbitrer les monolithes qui écrivent les mêmes fichiers.

## 1. Constats (preuves vérifiées)

### 1.1 Doublons de `class_name` GDScript (erreur Godot au chargement)
Godot 4 refuse deux scripts globaux avec le même `class_name`. Six collisions existent
(hors `Base`, réglée par la suppression de la Copie par l'Agent 1) :

| class_name | Monolithe A | Monolithe B |
|---|---|---|
| `JsonPath` | `build_mandelkraft_jsonpathkit.ps1` | `build_mandelkraft_tablekit.ps1` |
| `Merge3` | `build_mandelkraft_merge3kit.ps1` | `build_mandelkraft_mergekit.ps1` |
| `MermaidGen` | `build_mandelkraft_diagramkit.ps1` | `build_mandelkraft_mermaidgenkit.ps1` |
| `Onboarding` | `build_mandelkraft_onboardingkit.ps1` | `build_mandelkraft_onboardkit.ps1` |
| `TcpMux` | `build_mandelkraft_muxkit.ps1` | `build_mandelkraft_tcpmuxkit.ps1` |
| `Telemetry` | `build_mandelkraft_telemetrykit.ps1` | `build_mandelkraft_telemkit.ps1` |

De plus, dans chaque paire, LES DEUX écrivent souvent le même fichier cible, par exemple
`addons/mandelkrafter/ai/tools/json_path.gd` écrit par `jsonpathkit` ET `tablekit`.
Comme `Write-FileUtf8` n'écrase jamais (first-wins), le contenu installé dépend de l'ordre
alphabétique d'exécution, sans aucune garantie de cohérence classe ↔ fichier.

**Correctif** : pour chaque paire, désigner le monolithe « propriétaire » (le plus récent /
le plus complet — comparer les versions en tête de fichier et les compteurs de TOOLs),
puis dans le monolithe perdant : renommer la classe (ex. `JsonPath` → `TableJsonPath`)
ou, s'il s'agit d'un doublon pur, exclure le perdant du chaînage d'installation et le
marquer « DOUBLON DE <propriétaire> » en tête. Dans tous les cas : une seule classe par
nom, une seule écriture par fichier cible.

### 1.2 Conflit `helpdockit` vs `helpkit` (2 implémentations concurrentes)
- `build_mandelkraft_helpdockit.ps1` (v6.41-6.43) écrit
  `addons/mandelkrafter/ai/core/help_doc.gd` + `tooltip_doc.gd` (+ leurs tests).
- `build_mandelkraft_helpkit.ps1` (v6.39-6.43, absorbé tourkit/pointerkit) écrit
  `servers/agent/help_doc.gd` + `addons/mandelkrafter/ai/ui/tooltip_doc.gd`
  + `tour_guide.gd`, `tour_pointer.gd` (+ leurs tests).
- Collision directe : `tests/help_doc_test.gd` et `tests/tooltip_doc_test.gd` écrits par
  LES DEUX — le test installé ne correspondra pas forcément au module installé
  (test d'une implémentation contre l'autre → échec `/tests` garanti).

**Correctif** : arbitrer (recommandation : garder `helpkit`, le plus récent et plus complet
avec TourGuide ; ou fusionner doc + tour). Supprimer du perdant les écritures des fichiers
concurrents et ses tests, ou le marquer hors chaînage. Documenter la décision dans le README.

### 1.3 Politique first-wins et ordre d'installation
- `Write-FileUtf8` fait `if (Test-Path $full) { return }` : le PREMIER monolithe exécuté
  gagne, le suivant est ignoré SILENCIEUSEMENT.
- `_install_mandelkraft.ps1` v2.4 exécute tout par ordre alphabétique. Conséquences :
  - le socle `build_mandelkraft_base.ps1` (écrit `project.godot`, `main.tscn`, `ai/core/base.gd`)
    s'exécute APRÈS tous les kits `a*` — acceptable car fichiers distincts, mais fragile ;
  - toute copie pirate (« - Copie ») peut devancer l'original (corrigé par l'Agent 1).
- **Correctif** : dans `_install_mandelkraft.ps1`, exécuter le socle EN PREMIER
  (`build_mandelkraft_base.ps1` avant les autres), puis les monolithes par ordre
  alphabétique, puis scnegen en phase 2 (déjà prévu). Coordination avec l'Agent 6.

### 1.4 Doublon bénin à préserver
`addons/mandelkrafter/scnegen/host_refcounted.gd` écrit à l'identique par les 10
`scnegen*kit` (même hash de contenu) : ne pas « corriger », juste documenter.

## 2. Instructions pas à pas

1. Pour chacune des 6 paires de classes : comparer versions, TOOLs, tests ; choisir le
   propriétaire ; patcher le perdant (renommage de classe cohérent : nom de classe, nom de
   fichier cible, références internes `class_name`, tests du même monolithe).
2. Résoudre le conflit helpdockit/helpkit (une seule implémentation par fichier cible et
   par test).
3. Vérifier l'absence de toute autre collision de cibles : reconstruire la carte
   `cible → [monolithes]` et exiger 1 écriteur par cible (hors scnegen host).
4. Vérifier l'unicité des `class_name` sur l'ensemble du corpus après patchs
   (script Python : extraire `^class_name\s+(\w+)` du GDScript des here-strings).
5. Faire passer la modification d'ordre du socle dans `_install_mandelkraft.ps1`
   (coordination Agent 6) et relancer l'install complète en bac à sable :
   `/tests` doit passer sans erreur de classe masquée.

## 3. Critères d'acceptation

- Zéro `class_name` dupliqué dans le corpus.
- Zéro fichier cible écrit par plus d'un monolithe (hors scnegen host documenté).
- Le diff de chaque paire est limité au monolithe perdant.
- Installation complète de bout en bout : aucune erreur Godot de type
  « Class 'X' hides a global script class ».

## 4. Ne pas faire

- Ne pas supprimer de monolithes indexés sans accord explicite (préférer le marquage
  « hors chaînage » + commentaire d'en-tête).
- Ne pas toucher aux chemins d'écriture (Agent 3) ni aux autoloads (Agent 5).

## 5. Coordination

- Agent 1 : la suppression de la Copie élimine le doublon `Base` ; ne pas recréer de copie.
- Agent 3 : si tu renommes une cible de fichier, le propriétaire de la classe doit rester
  unique — signale tes renommages dans le rapport.
- Agent 5 : les classes retenues pour help/tooltip doivent être celles référencées par
  l'UI du socle.
