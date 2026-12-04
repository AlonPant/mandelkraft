# Agent 3 — Harmonisation des layouts et des chemins d'écriture

> Mission : faire en sorte que TOUS les monolithes installent leurs fichiers au bon endroit,
> dans un layout unique et cohérent avec `project.godot`, quel que soit le répertoire de
> lancement.

## 1. Constat : 4 layouts incompatibles cohabitent

Répartition vérifiée des 18 925 monolithes par famille (première ligne du fichier) :

| Famille | Nombre | Écrit dans | Problème |
|---|---|---|---|
| `classic` (`# build_mandelkraft_x.ps1 - v… - Lot N`) | 1 754 | `Set-Location $PSScriptRoot` puis `mandelkraft/`, cibles `addons/mandelkrafter/…` + `tests/…` | SAIN (référence) |
| `r3-volet` (`# Mandelkraft - volet NNN - kit NNNNN/17000 - lot NNNN`) | 14 929 | `ia/<famille>/<kit>.gd`, `tests/`, `fiches/` **relatifs au CWD du process** | Hors arbre Godot, dépend du CWD |
| `v6-banner` (en-tête `# ====` ou `# ----`, « socle v6.0 ») | 2 093 | `$TargetDir\…` (relatif au CWD process) et `mandelkraft/ai/…` legacy | Chemins dupliqués + layout legacy |
| `chris0-v17` (`# Copyright (c) 2026 chris.0`) | 100 | via `Convert-GdMarque` | Défaut `_T_` (Agent 2) |
| divers (`v6-log`, autres) | 49 | divers | à inventorier |

Répartition des cibles d'écriture (toutes familles) : 568 vers `addons/mandelkrafter/…`,
1 204 vers `tests/…`, 12 100 vers `fiches/…`, 636 vers `ai/…` (legacy racine), 5 vers
`servers/…`, le reste en racine (`project.godot`, `main.tscn`, …).

## 2. Bugs précis à corriger

### 2.1 Les 97 monolithes « `$TargetDir\…` » (chemins dupliqués)
97 monolithes (liste en fin de fichier) écrivent via des appels du type :
`Write-FileUtf8 "$TargetDir\addons\mandelkrafter\ai\core\help_doc.gd" $HelpDoc`
alors que d'autres (famille classic) font d'abord `Set-Location mandelkraft` puis écrivent
des chemins SANS préfixe. Selon le CWD du process, ces 97 écrivent soit au bon endroit
par hasard, soit dans un arbre dupliqué `mandelkraft/mandelkraft/…`. De plus
`[System.IO.File]::WriteAllText` résout les chemins relatifs par rapport au CWD du
PROCESS, pas à `Set-Location` de PowerShell — seule la famille classic appelle
`[System.IO.Directory]::SetCurrentDirectory` explicitement.

**Correctif** : dans ces 97 fichiers, supprimer le préfixe `$TargetDir\` (ou `$TargetDir/`)
des chemins et garantir en tête de script le même mécanisme que la famille classic :
```powershell
Set-Location -LiteralPath $PSScriptRoot
[System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; ... ; Set-Location -LiteralPath $TargetDir
[System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)
```

### 2.2 Les 14 929 monolithes r3 : sortie hors arbre Godot
Ils génèrent `ia/<famille>/<kit>.gd`, `tests/…`, `fiches/…` (12 100 fiches !) **relatifs au
CWD**, alors que `project.godot` (écrit par `build_mandelkraft_base.ps1`) ne référence que
`addons/mandelkrafter/…`, `servers/…` et `main.tscn`. Résultat : même installés, les 14 929
modules ne sont chargés par RIEN (aucun autoload, aucun preload, aucune scène).

**Correctif minimal** (sans réécrire 14 929 gabarits à la main) :
1. faire précéder chaque script r3 du même bloc d'ancrage que la famille classic
   (Set-Location `$PSScriptRoot` + `SetCurrentDirectory` + `Set-Location mandelkraft`),
   par patch textuel du gabarit r3 ;
2. décider et documenter la destination : soit `addons/mandelkrafter/ai/…` (fusion avec le
   layout classic), soit conserver `ia/…` MAIS alors l'Agent 5 doit référencer ce layout
   dans `project.godot` / le chargeur de TOOLs. **Recommandation** : mapper
   `ia/<famille>/<kit>.gd` → `addons/mandelkrafter/ai/kits/<kit>.gd` par patch du gabarit
   (`$CheminGd = "ia/…"` → `"addons/mandelkrafter/ai/kits/…"`) ;
3. rediriger les 12 100 `fiches/*.md|txt` vers `<projet>/docs/fiches/` (hors chargement)
   ou les désactiver par une option.

### 2.3 La famille v6 « socle v6.0 » (layout legacy `ai/…` à la racine)
2 093 monolithes écrivent `mandelkraft/ai/tools/…`, `mandelkraft/docs/…`,
`mandelkraft/logs/…` via `Join-Path $Repertoire 'ai/tools'` avec
`$Repertoire = 'mandelkraft'` relatif au CWD. Ancien layout pré-addon.
**Correctif** : patcher le gabarit pour écrire dans
`addons/mandelkrafter/ai/tools/…` (mêmes répertoires logiques que la famille classic),
et ancrer le CWD comme en 2.1. Les `logs/` peuvent rester sous `<projet>/logs/`.

### 2.4 Cibles à la racine projet (fichiers nus)
Quelques monolithes écrivent des `.gd` nus à la racine (`help_doc.gd`,
`health_kit.gd`, `frame_budget.gd`, … via `$TargetDir\<nom>.gd`). Après correction 2.1,
ils arrivent à la racine du projet : les déplacer vers
`addons/mandelkrafter/ai/tools/` ou `ai/core/` selon le module, et corriger les
`const`/références `res://` correspondantes dans le même monolithe.

## 3. Liste des 97 monolithes « `$TargetDir` »

evictkit, framekit, freshrankkit, geomkit, graykit, gridkit, hanoikit, healthkit, heapkit,
helpdockit, helpkit, hexkit, historykit, hullkit, i18nkit, memauditkit, morsekit, mpsckit,
muxkit, natokit, navkit, netkit, ngramkit, notekit, nqueenskit, onboardkit, paletkit,
panelayoutkit, passkit, perf, physkit, pickkit, pinmemkit, pluginkit, poissonkit,
primekit, promptkit, protocolkit, radixkit, railfencekit, randkit, rationkit, regextest,
relpathkit, reqbuildkit, reqqueuekit, ringkit, rngkit, rollbackkit, rollkit, romankit,
routerkit, scaffold, schedkit, selfmod, semsearch, semverkit, sessionkit, sfxkit,
sharekit, sheetkit, signalkit, slugkit, soclekit, soundexkit, sparkkit, spatialkit,
spellkit, statekit, statmath, stealkit, syllabkit, tablekit, telemkit, testkit, textkit,
themekit, tickkit, tiermemkit, triekit, ui, uidocs, unionkit, unitconvkit, unpackkit,
updatekit, urlkit, uuidkit, validator, vaultkit, whatsnewkit, windowkit, wordcountkit,
wordplaykit, wordskit, writeguard, zerokit (préfixe `build_mandelkraft_`, suffixe `.ps1`).

Détection : `grep -l 'Write-FileUtf8.*"\$TargetDir' mandelkraft/*.ps1` (attendu : 97).

## 4. Critères d'acceptation

- `grep -l 'Write-FileUtf8.*"\$TargetDir' mandelkraft/*.ps1` → vide après correction.
- Après exécution de `_install_mandelkraft.ps1` depuis la racine du dépôt, TOUT le GDScript
  généré se trouve sous `<racine>/mandelkraft/` (projet Godot) — aucun arbre
  `mandelkraft/mandelkraft/`, aucun `ia/`, aucun `.gd` nu à la racine (hors `main.gd`).
- Un échantillon de 20 monolithes (10 r3, 5 v6, 5 classic) relancé deux fois produit des
  sorties identiques (indépendance au CWD vérifiée en lançant depuis 2 répertoires
  différents).
- `project.godot` et l'arborescence restent ceux du socle (pas de fichiers écrasés).

## 5. Ne pas faire

- Ne pas fusionner ni renommer les classes (Agent 4).
- Ne pas toucher à `Convert-GdMarque` (Agent 2) ni aux autoloads (Agent 5).
- Ne pas supprimer les `fiches/` des sources compactées ; seulement leur destination.

## 6. Coordination

- Agent 5 : si tu conserves un layout `ai/kits/`, il doit référencer exactement ce chemin
  dans le chargeur de TOOLs ; synchronisez la constante de chemin.
- Agent 6 : `_install_mandelkraft.ps1` doit lancer chaque monolithe avec un
  `-WorkingDirectory` normalisé (racine du dépôt) pour que l'ancrage `$PSScriptRoot` soit le
  seul mécanisme de localisation.
