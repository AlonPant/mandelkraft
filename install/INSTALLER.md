# Mandelkraft : guide d'installation

Mandelkraft est un IDE Godot 4.7 agent-first, 100 % local, pilote par Ollama.
Ce guide couvre l'installation complete du projet a partir des monolithes
(build_mandelkraft_*.ps1) avec l'installateur universel v3.1.

## Prerequis

| Composant | Role | Obligatoire |
| --- | --- | --- |
| Windows PowerShell 5.1 ou PowerShell 7 (pwsh) | execution des monolithes | oui |
| Godot 4.7 | ouverture du projet installe | oui (local) |
| Ollama | moteur IA local de l'IDE | recommande (l'IDE le lance seul au premier demarrage) |

## Installation rapide

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File _install_mandelkraft.ps1
```

Puis :

1. ouvrez le dossier `mandelkraft/mandelkraft` dans Godot 4.7 ;
2. lancez `main.tscn` (F5) ;
3. le statut doit passer a : ollama en ligne (lie au projet).

L'installateur :

1. execute le socle `build_mandelkraft_base.ps1` (arborescence, project.godot
   avec 8 autoloads, export_presets.cfg, mod.json, lanceur ollama, logs) ;
2. enchaine TOUS les `build_mandelkraft_*.ps1` presents dans le kit, par
   ordre alphabetique (phase 1 standard, puis phase 2 scenes scnegen) ;
3. verifie le projet final : fichiers cardinaux (project.godot,
   export_presets.cfg, mod.json, main.tscn), coeur addons/mandelkrafter,
   10 autoloads attendus, couverture scenes/.gd.

Journal : `_install_mandelkraft_log.txt`. Rapport : `_install_mandelkraft_rapport.json`.
Code de sortie : 0 si installation exploitable, 1 sinon (integration continue).

## Options (v3.1)

| Option | Effet |
| --- | --- |
| `-Auto` | mode completion sans question, rien n'est ecrase |
| `-Silencieux` | aucune question, aucune pause finale (CI) |
| `-Purge` | supprime le dossier projet cible sans question, installe a neuf |
| `-Liste` | n'execute rien : liste les monolithes qui seraient executes |
| `-Simuler` | simulation detaillee de l'installation (preflight complet) |
| `-Reprendre` | relit le journal precedent et saute les monolithes deja reussis |
| `-VerifierSeul` | n'installe rien : controles finaux sur un projet existant |
| `-ArretPremiereErreur` | arrete au premier monolithe en echec |
| `-PasserScnegen` | saute la generation des scenes |
| `-InclureRemplaces` | execute aussi les monolithes remplaces par la fusion v6.56 |
| `-Exclure <liste>` | noms de monolithes a exclure, separes par des virgules |
| `-KitDir <dossier>` | dossier des monolithes (defaut : dossier du script, ou `mandelkraft/` extrait) |
| `-ProjetDir <dossier>` | cible du socle (defaut : `<KitDir>/mandelkraft`) |

## Exemples

```powershell
# installation a neuf sans question (integration continue)
powershell -NoProfile -ExecutionPolicy Bypass -File _install_mandelkraft.ps1 -Purge -Silencieux

# verifier un projet deja installe
powershell -NoProfile -ExecutionPolicy Bypass -File _install_mandelkraft.ps1 -VerifierSeul

# reprendre une installation interrompue
powershell -NoProfile -ExecutionPolicy Bypass -File _install_mandelkraft.ps1 -Reprendre

# lister le contenu du kit (diff de kit, pipelage)
powershell -NoProfile -ExecutionPolicy Bypass -File _install_mandelkraft.ps1 -Liste
```

## Projet installe

Le projet Godot complet est livre dans `mandelkraft/` (dossier du kit) et
installe par defaut dans `mandelkraft/mandelkraft/` :

- `addons/mandelkrafter/` : coeur de l'IDE (console agent, editeur, outils IA) ;
- `scenes_generated/` : une scene par script .gd du projet (scnegen) ;
- `tests/` : banc headless (`/tests` dans l'IDE, ou `ci/banc_tests.gd`) ;
- `main.tscn` : chargeur minimal qui instancie l'addon.

## Depannage

- **Impossible de supprimer le dossier projet** : fermez-le dans Godot ou
  l'explorateur, relancez (ou `-Purge` apres fermeture).
- **`powershell` introuvable** : installez PowerShell 7 (`pwsh`), la bascule
  est automatique.
- **`godot` / `ollama` absents du PATH** : avertissement non bloquant ;
  ouvrez le projet via l'editeur Godot 4.7 local, l'IDE lance ollama seule.
- **Monolithes en echec** : la liste est affichee au resume, le journal
  contient la sortie complete de chaque monolithe ; `-Reprendre` relance
  uniquement les echecs apres correction.
- **Scenes absentes** : les monolithes scnegen (lots 1 a 10) sont chaines en
  phase 2 ; verifiez leur presence dans le kit (`-Simuler` les liste).
