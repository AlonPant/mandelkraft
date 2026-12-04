# Agent 5 — Socle Godot 4 fonctionnel : autoloads, point d'entrée, modules centraux

> Mission : que le projet généré s'ouvre dans Godot 4 sans erreur et que les 8 autoloads
> annoncés par `project.godot` existent réellement (pas seulement en stubs).

## 1. Constats (preuves vérifiées)

`build_mandelkraft_base.ps1` (avec correctif `MANDELKRAFT-CORRECTIF-V2.0`) écrit :
`project.godot`, `export_presets.cfg`, `mod.json`, `start_ollama.bat`, `main.tscn`,
`main.gd`, `ai/core/base.gd`, `tests/base_test.gd` et 8 stubs d'autoload.

`project.godot` déclare 8 autoloads, avec `config/features=PackedStringArray("4.3", …)` :

| Autoload | Chemin déclaré | Fournisseur réel dans le corpus ? |
|---|---|---|
| `AIDebogger` | `addons/mandelkrafter/ai/core/ai_debogger.gd` | AUCUN (stub seul) |
| `AIMemoryStore` | `servers/agent/ai_memory_store.gd` | AUCUN (stub seul) |
| `OllamaClient` | `servers/ollama/ollama_client.gd` | AUCUN (stub seul) |
| `SagaClient` | `servers/llm/saga_client.gd` | `routerkit` mais via chemin `$TargetDir\…` (mauvaise destination, cf. Agent 3) |
| `TTSService` | `servers/tts/tts_service.gd` | AUCUN (stub seul) |
| `ExportManager` | `servers/export/export_manager.gd` | AUCUN (stub seul) |
| `AIAgentManager` | `servers/agent/ai_agent_manager.gd` | AUCUN (stub seul) — or c'est le moteur multi-tours du README |
| `MissionControl` | `servers/agent/mission_control.gd` | AUCUN (stub seul) |

Conséquence : le « clone d'Antigravity » démarre avec 8 stubs — le moteur agentique, la
mémoire permanente, le client Ollama n'existent pas dans le corpus. Aucun monolithe du
dépôt n'écrit ces fichiers (recherche exhaustive des `Write-FileUtf8[Kraft]` effectuée).

Par ailleurs, le README décrit (mais le corpus ne contient pas) :
- le dispatch de TOOLs dans `AIAgentManager._execute_tool` ;
- la règle « chaque TOOL renvoie ERROR si le module correspondant n'a pas été exécuté » ;
- le banc de tests `res://tests/` via TOOL `run_tests` ou commande `/tests` ;
- `plugin.cfg` (écrit seulement par `ui.ps1` et `validator.ps1`, aux mauvais endroits) ;
- `icon.svg` : écrit par AUCUN monolithe (Godot affichera une icône par défaut, bénin).

## 2. Instructions pas à pas

1. **Décider de la stratégie de complétion** (à documenter dans le README) :
   - Option A (recommandée) : écrire UN nouveau monolithe `build_mandelkraft_socle_autoloads.ps1`
     qui génère les 6 autoloads manquants en implémentation minimale MAIS FONCTIONNELLE
     (contrats du README : plan → exécution → vérification pour `AIAgentManager`, mémoire
     `user://ia/souvenirs/` pour `AIMemoryStore`, client HTTP Ollama local, routage
     « gemini » → SagaClient, TTS via `DisplayServer`, export headless pour
     `ExportManager`, `MissionControl` pour les missions) ;
   - Option B : générer les modules depuis les classes existantes du corpus
     (`agentcorekit`, `protocolkit`, `testkit`, `reqbuildkit`, …) en les adaptant aux
     chemins d'autoload — plus risqué.
2. Corriger le fournisseur `SagaClient` : après le patch des chemins par l'Agent 3,
   vérifier que `routerkit` écrit bien `servers/llm/saga_client.gd` (+ `saga_stream.gd`)
   et que le stub du socle ne le devance pas (ordre d'exécution, cf. Agent 4 §1.3 :
   socle en premier puis kits — dans ce cas le kit DOIT écraser le stub : introduire un
   mécanisme « stub remplaçable », ex. le socle écrit `<chemin>.stub.gd` et
   `project.godot`… non : préférer « le kit écrit le fichier, le socle ne crée le stub
   que s'il est absent APRÈS les kits » ; documenter le choix).
3. Vérifier `main.tscn` / `main.gd` : scène racine valide (node + script attaché),
   `run/main_scene="res://main.tscn"` cohérent.
4. Vérifier `project.godot` :
   - `config_version=5`, features `4.3` (le README annonce « Godot 4.7 » qui n'existe pas ;
     aligner le README sur la version réellement ciblée, 4.3+) ;
   - les 8 chemins d'autoload existent tous après installation complète ;
   - `[application]` ok, `[display]`, `[rendering]` gl_compatibility ok.
5. Ajouter `icon.svg` (un SVG minimal) écrit par le socle, et un `plugin.cfg` correct si le
   projet est déclaré comme éditeur-plugin (sinon supprimer les écritures de `plugin.cfg`
   par `ui.ps1`/`validator.ps1`, qui vont de toute façon aux mauvais endroits — Agent 3).
6. Banc de tests : garantir que `res://tests/` contient le harnais (`extends SceneTree`)
   et que `/tests` (TOOL `run_tests`) fonctionne avec les ~1 205 fichiers `tests/*.gd`
   générés ; chaque `*_test.gd` doit correspondre à son module (cf. Agent 4).
7. Test final Godot headless obligatoire :
   - `godot --headless --import` puis `godot --headless --quit` : ZÉRO erreur de parse ;
   - lancer la scène principale : les 8 autoloads s'instancient sans erreur ;
   - `/tests` : rapport vert sur les tests du socle.

## 3. Critères d'acceptation

- `godot --headless --quit` sur le projet installé : 0 erreur, 0 script non parsable.
- Les 8 autoloads chargés (log Godot), dont au minimum `AIAgentManager`, `AIMemoryStore`,
  `OllamaClient` fonctionnels (appel TOOL basique OK, mémoire persistée dans `user://`).
- `main.tscn` s'ouvre dans l'éditeur sans dépendance manquante.
- README mis à jour : stratégie des autoloads, version Godot cible corrigée.

## 4. Ne pas faire

- Ne pas modifier les 14 929 gabarits r3 (Agent 3) ni les familles de classes (Agent 4).
- Ne pas stocker de clé API (SagaClient lit `/saga` ou `SAGA_API_KEY` : garder ce mécanisme).
- Ne pas faire dépendre le démarrage d'Ollama : le client doit gérer l'absence du service.

## 5. Coordination

- Agent 3 : cible d'écriture de `routerkit` et des modules centraux — synchroniser les chemins.
- Agent 4 : ordre socle/kits et stub remplaçable.
- Agent 6 : `_install_mandelkraft.ps1` doit vérifier à la fin que les 8 autoloads existent
  (contrôle final déjà prévu pour project.godot/export_presets/mod.json — l'étendre).
