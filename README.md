# Mandelkraft : livraison 19101-25100

Clone local d'Antigravity sous Godot 4.7. Monolithes PowerShell generant du GDScript type strictement.
Standard r3 : 25 tests par monolithe (6 base + 19 extension), garde D1 triple, ascii pur, sans walrus, sans pop_front, pop_at(0), String.chr.
Nommage : `build_mandelkraft_<famille>_<nomkit>.ps1`. Marqueurs miroir : `[START/build_X.ps1]` / `[build_X.ps1/END]`.

[![Validation corpus](https://github.com/AlonPant/mandelkraft/actions/workflows/ci.yml/badge.svg)](https://github.com/AlonPant/mandelkraft/actions/workflows/ci.yml)

## Architecture

- `mandelkraft/build_mandelkraft_*.ps1` : le corpus de monolithes generateurs (pour chacun : here-strings GDScript ASCII + verificateurs internes + livraison via `Write-FileUtf8`, qui ne reecrit jamais un fichier existant).
- `mandelkraft/_install_mandelkraft.ps1` : l'installateur (enchainement des monolithes dans l'ordre du socle, puis generation des scenes) ; produit le projet Godot 4 dans `mandelkraft/mandelkraft/` (non versionne).
- `mandelkraft/_valider_mandelkraft.ps1` : le harnais de validation (7 controles : integrite du corpus, structure des monolithes, miroir parts/index, projet installe, socle, tests/modules, scenes generees).
- `mandelkraft/_mandelkraft_extractor.ps1` : l'extracteur (reconstitue chaque `build_mandelkraft_*.ps1` depuis les parts, avec controle post-extraction et rapport).
- `mandelkraft/_corriger_mandelkraft.ps1` : le correcteur (reparation du socle base.ps1, kits a arguments invalides, kits gabarit, normalisation `:=`) ; idempotent, marqueur `MANDELKRAFT-CORRECTIF-V*`.
- `mandelkraft/_renamer_mandelkraft.ps1` et le fusionneur `mandelkraft/_mandelkraft_fusion.ps1` : renommage et regenerations des parts/index (versions evolutives, chantier en cours).
- `projet_mandelkraft_part_*.txt` + `projet_mandelkraft_index_global.txt` : le miroir round-trip du corpus (chaque bloc `[START/...] ... [.../END]` re-extrait identique au monolithe source).
- `volets/` + `sources/` : les fiches sources par volet (100 kits par volet).
- `phases/` : les roadmaps de suivi par lots (`monolithes_suivants_*`).
- `outils/gestion_comptes_ia.ps1` : le gestionnaire multi-comptes IA avec limites par compte (voir section dédiée).
- `ci/` + `.github/workflows/` : la CI (garde de coherence Python, balayage des secrets, banc de tests Godot).

## Installation

Pre-requis : PowerShell 7 (`pwsh`), Godot 4.7 (gl_compatibility), Ollama optionnel.

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File mandelkraft/_install_mandelkraft.ps1 -KitDir mandelkraft -Auto
```

Banniere attendue en fin d'installation : `INSTALL TERMINEE : N reussi(s) / N execute(s), 0 echec`.

## Validation

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File _valider_mandelkraft.ps1 -KitDir mandelkraft
```

Resultat attendu : `VALIDATION REUSSIE : 0 erreur, 0 avertissement(s)` (code de sortie 0). Le workflow GitHub Actions `Validation corpus` relance la garde de coherence (Python) et le harnais complet (PowerShell) a chaque push et pull request.

La CI enchaine deux gardes Python complementaires : `ci/valider_corpus.py` (structure : parties contigues, blocs fermes, index global, ensembles parts/index/kit) puis `ci/valider_roundtrip.py` (contenu : chaque bloc `[START/x]` des parties strictement identique au monolithe `mandelkraft/x`, normalisation BOM/CRLF comprise). Elle ajoute une garde statique du projet Godot (`ci/valider_projet.py`, mode souple : autoloads, scene principale, references `res://` cassees, `class_name` dupliques, fichiers de test sans `test_*` ; basculez en `--strict` quand le lot connu est solde, voir `rapports_agents/audit_banc_main.md`).

## Conventions du corpus (standard r3)

- GDScript ASCII strict (accents via `String.chr(233)`), indentations tabulations, typage explicite, operateur walrus `:=` interdit.
- 25 tests par monolithe (6 base + 19 extension), garde D1 triple.
- Modules livres sous `addons/mandelkrafter/<categorie>/`, autoloads du socle sous `servers/` a la racine du projet.
- Cible figee : `config/features=PackedStringArray("4.7", "GL Compatibility")`.

## Contenu

- `sources/fiches_192_251.txt` : les 6000 fiches sources (sections `### VOLET V`, 100 fiches par volet).
- `volets/` : 60 documents, un par volet, 100 monolithes chacun (51 130 lignes, index des lignes START/END en tete).

## Volets

- `volets/mandelkraft-w192-19101-19200.md` : kits 19101-19200, DEN 20000, lots 1911-1920.
- `volets/mandelkraft-w193-19201-19300.md` : kits 19201-19300, DEN 20000, lots 1921-1930.
- `volets/mandelkraft-w194-19301-19400.md` : kits 19301-19400, DEN 20000, lots 1931-1940.
- `volets/mandelkraft-w195-19401-19500.md` : kits 19401-19500, DEN 20000, lots 1941-1950.
- `volets/mandelkraft-w196-19501-19600.md` : kits 19501-19600, DEN 20000, lots 1951-1960.
- `volets/mandelkraft-w197-19601-19700.md` : kits 19601-19700, DEN 20000, lots 1961-1970.
- `volets/mandelkraft-w198-19701-19800.md` : kits 19701-19800, DEN 20000, lots 1971-1980.
- `volets/mandelkraft-w199-19801-19900.md` : kits 19801-19900, DEN 20000, lots 1981-1990.
- `volets/mandelkraft-w200-19901-20000.md` : kits 19901-20000, DEN 20000, lots 1991-2000.
- `volets/mandelkraft-w201-20001-20100.md` : kits 20001-20100, DEN 21000, lots 2001-2010.
- `volets/mandelkraft-w202-20101-20200.md` : kits 20101-20200, DEN 21000, lots 2011-2020.
- `volets/mandelkraft-w203-20201-20300.md` : kits 20201-20300, DEN 21000, lots 2021-2030.
- `volets/mandelkraft-w204-20301-20400.md` : kits 20301-20400, DEN 21000, lots 2031-2040.
- `volets/mandelkraft-w205-20401-20500.md` : kits 20401-20500, DEN 21000, lots 2041-2050.
- `volets/mandelkraft-w206-20501-20600.md` : kits 20501-20600, DEN 21000, lots 2051-2060.
- `volets/mandelkraft-w207-20601-20700.md` : kits 20601-20700, DEN 21000, lots 2061-2070.
- `volets/mandelkraft-w208-20701-20800.md` : kits 20701-20800, DEN 21000, lots 2071-2080.
- `volets/mandelkraft-w209-20801-20900.md` : kits 20801-20900, DEN 21000, lots 2081-2090.
- `volets/mandelkraft-w210-20901-21000.md` : kits 20901-21000, DEN 21000, lots 2091-2100.
- `volets/mandelkraft-w211-21001-21100.md` : kits 21001-21100, DEN 22000, lots 2101-2110.
- `volets/mandelkraft-w212-21101-21200.md` : kits 21101-21200, DEN 22000, lots 2111-2120.
- `volets/mandelkraft-w213-21201-21300.md` : kits 21201-21300, DEN 22000, lots 2121-2130.
- `volets/mandelkraft-w214-21301-21400.md` : kits 21301-21400, DEN 22000, lots 2131-2140.
- `volets/mandelkraft-w215-21401-21500.md` : kits 21401-21500, DEN 22000, lots 2141-2150.
- `volets/mandelkraft-w216-21501-21600.md` : kits 21501-21600, DEN 22000, lots 2151-2160.
- `volets/mandelkraft-w217-21601-21700.md` : kits 21601-21700, DEN 22000, lots 2161-2170.
- `volets/mandelkraft-w218-21701-21800.md` : kits 21701-21800, DEN 22000, lots 2171-2180.
- `volets/mandelkraft-w219-21801-21900.md` : kits 21801-21900, DEN 22000, lots 2181-2190.
- `volets/mandelkraft-w220-21901-22000.md` : kits 21901-22000, DEN 22000, lots 2191-2200.
- `volets/mandelkraft-w221-22001-22100.md` : kits 22001-22100, DEN 23000, lots 2201-2210.
- `volets/mandelkraft-w222-22101-22200.md` : kits 22101-22200, DEN 23000, lots 2211-2220.
- `volets/mandelkraft-w223-22201-22300.md` : kits 22201-22300, DEN 23000, lots 2221-2230.
- `volets/mandelkraft-w224-22301-22400.md` : kits 22301-22400, DEN 23000, lots 2231-2240.
- `volets/mandelkraft-w225-22401-22500.md` : kits 22401-22500, DEN 23000, lots 2241-2250.
- `volets/mandelkraft-w226-22501-22600.md` : kits 22501-22600, DEN 23000, lots 2251-2260.
- `volets/mandelkraft-w227-22601-22700.md` : kits 22601-22700, DEN 23000, lots 2261-2270.
- `volets/mandelkraft-w228-22701-22800.md` : kits 22701-22800, DEN 23000, lots 2271-2280.
- `volets/mandelkraft-w229-22801-22900.md` : kits 22801-22900, DEN 23000, lots 2281-2290.
- `volets/mandelkraft-w230-22901-23000.md` : kits 22901-23000, DEN 23000, lots 2291-2300.
- `volets/mandelkraft-w231-23001-23100.md` : kits 23001-23100, DEN 24000, lots 2301-2310.
- `volets/mandelkraft-w232-23101-23200.md` : kits 23101-23200, DEN 24000, lots 2311-2320.
- `volets/mandelkraft-w233-23201-23300.md` : kits 23201-23300, DEN 24000, lots 2321-2330.
- `volets/mandelkraft-w234-23301-23400.md` : kits 23301-23400, DEN 24000, lots 2331-2340.
- `volets/mandelkraft-w235-23401-23500.md` : kits 23401-23500, DEN 24000, lots 2341-2350.
- `volets/mandelkraft-w236-23501-23600.md` : kits 23501-23600, DEN 24000, lots 2351-2360.
- `volets/mandelkraft-w237-23601-23700.md` : kits 23601-23700, DEN 24000, lots 2361-2370.
- `volets/mandelkraft-w238-23701-23800.md` : kits 23701-23800, DEN 24000, lots 2371-2380.
- `volets/mandelkraft-w239-23801-23900.md` : kits 23801-23900, DEN 24000, lots 2381-2390.
- `volets/mandelkraft-w240-23901-24000.md` : kits 23901-24000, DEN 24000, lots 2391-2400.
- `volets/mandelkraft-w241-24001-24100.md` : kits 24001-24100, DEN 25000, lots 2401-2410.
- `volets/mandelkraft-w242-24101-24200.md` : kits 24101-24200, DEN 25000, lots 2411-2420.
- `volets/mandelkraft-w243-24201-24300.md` : kits 24201-24300, DEN 25000, lots 2421-2430.
- `volets/mandelkraft-w244-24301-24400.md` : kits 24301-24400, DEN 25000, lots 2431-2440.
- `volets/mandelkraft-w245-24401-24500.md` : kits 24401-24500, DEN 25000, lots 2441-2450.
- `volets/mandelkraft-w246-24501-24600.md` : kits 24501-24600, DEN 25000, lots 2451-2460.
- `volets/mandelkraft-w247-24601-24700.md` : kits 24601-24700, DEN 25000, lots 2461-2470.
- `volets/mandelkraft-w248-24701-24800.md` : kits 24701-24800, DEN 25000, lots 2471-2480.
- `volets/mandelkraft-w249-24801-24900.md` : kits 24801-24900, DEN 25000, lots 2481-2490.
- `volets/mandelkraft-w250-24901-25000.md` : kits 24901-25000, DEN 25000, lots 2491-2500.
- `volets/mandelkraft-w251-25001-25100.md` : kits 25001-25100, DEN 26000, lots 2501-2510.

## Utilisation

Extraire le bloc `[START/build_X.ps1]` ... `[build_X.ps1/END]` du volet vise, l'enregistrer comme `build_X.ps1`, puis : `powershell -ExecutionPolicy Bypass -File build_X.ps1` depuis le dossier du projet Godot. Chaque kit ecrit 2 fichiers verifies : `ia/<famille>/<gdb>.gd` et `fiches/<gdb>.md`.

## Gestion multi-comptes IA

`outils/gestion_comptes_ia.ps1` gere autant de comptes d'agents IA en ligne que l'on souhaite (GitHub Copilot, OpenAI, Anthropic, Mistral, Gemini ou endpoint personnalise) et repartit les executions en respectant les limites de chaque compte (requetes/minute et requetes/jour).

- Aucun secret stocke : le registre `outils/comptes_ia.json` garde uniquement le nom de la variable d'environnement qui contient chaque jeton.
- `choisir` rend le compte actif suivant dont les deux fenetres (minute, jour) ne sont pas saturees (round-robin, code 2 si tout est sature) ; `enregistrer-usage` compte la requete effectuee.
- `etat` affiche l'usage courant de chaque compte ; `definir-limites` ajuste les quotas ; `reinitialiser` remet les compteurs a zero.
- `verifier` controle la presence de chaque variable d'environnement declaree (code 1 si au moins une manque, utilisable en pre-vol) ; `exporter` ecrit un rapport CSV des comptes et de leur usage (`-Chemin` pour changer l'emplacement, par defaut `outils/_rapport_comptes_ia.csv`, hors depot).
- `ajouter` accepte uniquement les fournisseurs de la liste blanche : github, openai, anthropic, mistral, gemini, autre.

Exemple :

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File outils/gestion_comptes_ia.ps1 ajouter -Nom copilot1 -Fournisseur github -VarJeton MON_JETON_COPILOT_1 -Rpm 50 -Rpd 2000
powershell -NoProfile -ExecutionPolicy Bypass -File outils/gestion_comptes_ia.ps1 choisir
powershell -NoProfile -ExecutionPolicy Bypass -File outils/gestion_comptes_ia.ps1 enregistrer-usage -Nom copilot1
```

## Profils memoire

`outils/gestion_memoire.ps1` permet a mandelkraft de laisser de la place aux autres activites sur les machines d'ancienne generation (faible RAM/VRAM) : des profils limitent ce que le projet et son serveur Ollama gardent en memoire.

- Knobs reels, verifies dans le code : `MK_NUM_PARALLEL` et `MK_KEEP_ALIVE` sont lus par `servers/ollama/ollama_client.gd` ; `OLLAMA_MAX_LOADED_MODELS` et `OLLAMA_MAX_QUEUE` sont herites par `ollama serve` lance par le projet ; `--audio-driver Dummy` economise la RAM audio ; la priorite BelowNormal rend la main aux autres applications.
- Profils par defaut : `minimal` (<= 6 Go RAM, modele decharge immediatement, audio muet, priorite inferieure), `eco` (8 Go, profil de `start_ollama.bat`), `standard` (16 Go), `large` (32 Go et plus).
- `recommander` suggere un profil selon la RAM totale ; `appliquer -Profil <nom>` rend le profil actif et genere `demarrer_mandelkraft.ps1` a la racine ; `ajouter-profil` cree autant de profils personnalises que l'on veut (registre `outils/profils_memoire.json`, hors depot).

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File outils/gestion_memoire.ps1 recommander
powershell -NoProfile -ExecutionPolicy Bypass -File outils/gestion_memoire.ps1 appliquer -Profil minimal
powershell -NoProfile -ExecutionPolicy Bypass -File demarrer_mandelkraft.ps1 -CheminGodot "C:\Godot\Godot_v4.7.2-stable_win64.exe"
```

## Parts et monolithes

Les parts `projet_mandelkraft_part_1.txt` a `part_111.txt` sont la fusion compactee des monolithes du dossier `mandelkraft/` (format `[START/nom.ps1]` ... `[nom.ps1/END]`, limite 3.8 Mo par partie, aucun bloc coupe). L'index `projet_mandelkraft_index_global.txt` liste les 20718 monolithes `build_mandelkraft_*.ps1` avec leur partie, leurs plages de lignes et leur taille.

- Les 111 parts sont regenerees par une fusion globale v3.4 (ordre trie, en-tete + INDEX_SUMMARY + AI_STRATEGY dans chaque partie, plages calculees par la formule `19 + n` du fusionneur, copies de contenu exclues, verification finale round-trip des plages).
- Chaque bloc de part est identique ligne a ligne au monolithe source `mandelkraft/` (20 410/20 410).
- Les 4 scripts non-monolithes du dossier (`Mandelkraft_Environment.ps1`, `Mandelkraft_GodotBridge.ps1`, `Mandelkraft_Orchestrator.ps1`, `_install_mandelkraft.ps1`) restent hors parts, conformement au glob `build_mandelkraft_*.ps1` du fusionneur et du validateur.

