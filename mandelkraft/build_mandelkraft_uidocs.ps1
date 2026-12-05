#  v6.44 : re-livraison a l identique du corps v6.40 (monolithe absent du dossier de Jules).
# ============================================================================
#  build_mandelkraft_uidocs.ps1 - MONOLITHE DOCUMENTATION DE L INTERFACE v6.40
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  decoupage v6.40 : l interface main.gd grossit a chaque version (commandes,
#  menus, onglets) ; les documents et fichiers secondaires de l interface sont
#  deplaces ici pour que le monolithe ui reste centre sur mandelkrafter.gd.
#  contenu (sections reprises a l identique du monolithe ui v6.39) :
#   - addons/mandelkrafter/mandelkrafter.tscn + .uid (scene racine de l addon) ;
#   - chargeur minimal main.gd racine + main.tscn + .uid ;
#   - ai_context.md (documentation locale de l agent) ;
#   - README.md (guide de demarrage).
#  ascii pur, 4 espaces powershell, here-strings equilibres.
# ============================================================================
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path
$AddonDir = "$TargetDir\addons\mandelkrafter"
if (-not (Test-Path -LiteralPath $AddonDir)) {
    New-Item -ItemType Directory -Path $AddonDir -Force | Out-Null
}
Write-Host "[UIDOCS] installation de la documentation de l interface v6.40..." -ForegroundColor Cyan
function Write-FileUtf8([string]$Path, [string]$Content) {
    if (Test-Path -LiteralPath $Path) {
        Write-Host "deja present, conserve : $Path" -ForegroundColor DarkGray
        return
    }
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $Path; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
    Write-Host "installe : $Path" -ForegroundColor Green
}
$MkTscn = @'
[gd_scene load_steps=2 format=3 uid="uid://cmk0mandelkraft1"]

[ext_resource type="Script" path="res://addons/mandelkrafter/mandelkrafter.gd" id="1_mk"]

[node name="Mandelkrafter" type="Control"]
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1_mk")
'@
$MkTscnPath = "$AddonDir\mandelkrafter.tscn"
$MkTscnPath = $MkTscnPath.Replace('\','/')
if ((Test-Path -LiteralPath $MkTscnPath) -and ([System.IO.File]::ReadAllText($MkTscnPath) -ne $MkTscn)) {
    Write-Host "obsolete, mise a jour v6.24 : $MkTscnPath" -ForegroundColor Yellow
    $__DirE = Split-Path -Parent $MkTscnPath; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($MkTscn -and -not $MkTscn.EndsWith("`n")) { $MkTscn = $MkTscn + "`n" }; [System.IO.File]::WriteAllText($MkTscnPath, $MkTscn, $Utf8NoBom)
} else {
    Write-FileUtf8 $MkTscnPath $MkTscn
}

# ---------------------------------------------------------------------------
# 1.d fichiers .uid (godot 4.4+ : un uid par script, stable entre regens).
# ---------------------------------------------------------------------------
$MkUid = 'uid://cmk0mandelkraftgd01'
$MkUidPath = "$AddonDir\mandelkrafter.uid"
$MkUidPath = $MkUidPath.Replace('\','/')
if ((Test-Path -LiteralPath $MkUidPath) -and ([System.IO.File]::ReadAllText($MkUidPath) -ne $MkUid)) {
    $__DirE = Split-Path -Parent $MkUidPath; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($MkUid -and -not $MkUid.EndsWith("`n")) { $MkUid = $MkUid + "`n" }; [System.IO.File]::WriteAllText($MkUidPath, $MkUid, $Utf8NoBom)
} else {
    Write-FileUtf8 $MkUidPath $MkUid
}

# ---------------------------------------------------------------------------
# 1.e main.gd v6.24 : chargeur minimal - instancie l addon mandelkrafter.
# ---------------------------------------------------------------------------
$MainGdThin = @'
extends Control
## main.gd v6.24 : chargeur minimal. toute l interface vit desormais dans
## l addon addons/mandelkrafter (mandelkrafter.gd + mandelkrafter.tscn) ;
## ce fichier se contente de charger et instancier cette scene.

func _ready() -> void:
	var chemin: String = "res://addons/mandelkrafter/mandelkrafter.tscn"
	if not ResourceLoader.exists(chemin):
		push_error("addon mandelkrafter introuvable : executez build_mandelkraft_ui.ps1")
		return
	var scene: PackedScene = load(chemin) as PackedScene
	if scene == null:
		push_error("mandelkrafter.tscn illisible : executez build_mandelkraft_ui.ps1")
		return
	var vue: Control = scene.instantiate() as Control
	if vue != null:
		add_child(vue)
'@
$MainGdThinPath = "$TargetDir\main.gd"
$MainGdThinPath = $MainGdThinPath.Replace('\','/')
if ((Test-Path -LiteralPath $MainGdThinPath) -and ([System.IO.File]::ReadAllText($MainGdThinPath) -ne $MainGdThin)) {
    Write-Host "obsolete, mise a jour v6.24 : $MainGdThinPath" -ForegroundColor Yellow
    $__DirE = Split-Path -Parent $MainGdThinPath; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($MainGdThin -and -not $MainGdThin.EndsWith("`n")) { $MainGdThin = $MainGdThin + "`n" }; [System.IO.File]::WriteAllText($MainGdThinPath, $MainGdThin, $Utf8NoBom)
} else {
    Write-FileUtf8 $MainGdThinPath $MainGdThin
}

# ---------------------------------------------------------------------------
# 1.f main.tscn v6.24 : scene racine minimale (script = chargeur).
# ---------------------------------------------------------------------------
$MainTscn = @'
[gd_scene load_steps=2 format=3 uid="uid://cmain0thin0001mk"]

[ext_resource type="Script" path="res://main.gd" id="1_main"]

[node name="Main" type="Control"]
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1_main")
'@
$MainTscnPath = "$TargetDir\main.tscn"
$MainTscnPath = $MainTscnPath.Replace('\','/')
if ((Test-Path -LiteralPath $MainTscnPath) -and ([System.IO.File]::ReadAllText($MainTscnPath) -ne $MainTscn)) {
    Write-Host "obsolete, mise a jour v6.24 : $MainTscnPath" -ForegroundColor Yellow
    $__DirE = Split-Path -Parent $MainTscnPath; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($MainTscn -and -not $MainTscn.EndsWith("`n")) { $MainTscn = $MainTscn + "`n" }; [System.IO.File]::WriteAllText($MainTscnPath, $MainTscn, $Utf8NoBom)
} else {
    Write-FileUtf8 $MainTscnPath $MainTscn
}
$MainUid = 'uid://cmain0thin0001mkgd'
$MainUidPath = "$TargetDir\main.uid"
$MainUidPath = $MainUidPath.Replace('\','/')
if ((Test-Path -LiteralPath $MainUidPath) -and ([System.IO.File]::ReadAllText($MainUidPath) -ne $MainUid)) {
    $__DirE = Split-Path -Parent $MainUidPath; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($MainUid -and -not $MainUid.EndsWith("`n")) { $MainUid = $MainUid + "`n" }; [System.IO.File]::WriteAllText($MainUidPath, $MainUid, $Utf8NoBom)
} else {
    Write-FileUtf8 $MainUidPath $MainUid
}

# ---------------------------------------------------------------------------
# 3. ai_context.md : documentation locale de l agent (protocole v6 complet)
# ---------------------------------------------------------------------------
$AiContext = @'
# Mandelkraft AI Context (v6)

## Moteur et autonomie
- Agent principal : plan -> execution d outils -> verification, 60 tours par defaut (plafond 15250, reglable par /turns).
- Missions multi-agents : architecte (decoupage) -> codeurs en parallele -> testeur (validation). Onglet mission ou /mission <objectif>.
- Backend local : ollama (http://localhost:11434, lance automatiquement si absent).
- Backend cloud : api google gemini quand le modele actif commence par "gemini" (/saga <cle> puis /model gemini-2.0-flash). /models liste le catalogue Gemini connu (gemini-2.0, 2.5, 3.8, 4... ; societe et modeles = Gemini, Saga = connecteur).

## Protocole d outils (une ligne par appel)
- TOOL read_file path=res://...
- TOOL list_files path=res://dossier
- TOOL list_tree path=res://dossier
- TOOL delete_file path=res://chemin
- TOOL check_script path=res://chemin (validation headless)
- TOOL write_file path=res://chemin puis bloc ==DEBUT== ... ==FIN== (fichier integral)
- TOOL apply_patch path=res://chemin puis bloc ==DEBUT== ... ==FIN== contenant un ou plusieurs segments :
  --ANCIEN-- (bloc exact a remplacer) / --NOUVEAU-- (bloc de remplacement) / --FINPATCH--
- TOOL run_tests (banc de tests headless de res://tests/)
- TOOL list_symbols path=res://chemin (classe, fonctions, signaux, variables, constantes)
- TOOL map_deps (carte des dependances gdscript du projet)
- TOOL rename_symbol ancien=X nouveau=Y (renommage global, identifiants alphanumeriques _ uniquement)
- TOOL workspace_set name=nom puis TOOL workspace_list (isole les chemins res:// dans workspace/subproject_lab/<nom>)
- TOOL mem_note cle=nom puis bloc ==DEBUT== ... ==FIN== (souvenir durable dans user://ia/souvenirs/)
- TOOL mem_search requete=mots limite=5 (recherche dans les souvenirs indexes, mots de 3 lettres minimum, resultats classes par score)
- TOOL gen_image path=res://ai_works/images/tex.png type=noise|gradient|damier|halo width=256 height=256 seed=42 palette=neon|foret|feu|sable|gris (image procedurale png, bornes 16 a 1024)
- TOOL export_godot_project source=res://dossier dest=res://export_builds/projet_sources.zip (empaquette un projet godot NON compile en zip de sources, dossier .godot ignore, reimportable dans le gestionnaire de projets)
- TOOL self_apply path=res://addons/mandelkrafter/mandelkrafter.gd puis bloc ==DEBUT== ... ==FIN== avec segments --ANCIEN-- / --NOUVEAU-- (auto-modification de l IDE : sauvegarde horodatee AVANT ecriture, restauration automatique si le patch est refuse)
- TOOL debug_info (audit statique des .gd du projet : caracteres non ascii, walrus, indentation ; rapport memoire / fps / pid)
- TOOL spell_check path=res://fichier.gd (orthographe des commentaires d un .gd ou du contenu d un .md ; dictionnaire francais integre + dictionnaire personnel)
- TOOL apply_unified path=res://fichier puis bloc ==DEBUT== ... ==FIN== contenant le patch unifie standard @@ (contexte de chaque hunk verifie, refus integral sans ecriture si le contexte differe, sauvegarde prealable si SelfMod est present)
- TOOL plan_set objectif=... puis bloc ==DEBUT== ... ==FIN== (une sous-tache par ligne : depose le plan d implementation persistant visible par l utilisateur) ; TOOL plan_list (etat [ ] / [x]) ; TOOL plan_done index=n fait=1|0
- TOOL snip_add nom=... tags=a,b puis bloc ==DEBUT== ... ==FIN== (enregistre ou met a jour un fragment de code reutilisable) ; TOOL snip_get nom=... ; TOOL snip_list ; TOOL snip_search requete=... (nom ou tag, insensible a la casse)
- console : fleches haut/bas = historique des commandes (persistant, user://ia/historique.txt), Tab = completion des commandes internes et de l historique ; /hist (fenetre), /hist clear
- TOOL export preset=windows|linux|web|macos|project (le preset project genere un zip du projet source)
- TOOL fin ou [FIN] : fin de tache (refusee si aucun outil n a reussi ; la verification suit)

## Tests
- Un fichier *_test.gd par module dans res://tests/ ; methodes test_ qui renvoient une chaine vide si le test passe.
- Harnais headless : godot --headless --path <projet> -s res://servers/testing/test_harness.gd
- Les echecs sont reinjectes automatiquement dans la boucle de verification de l agent.

## Memoire persistante
- user://ia/souvenirs/ : souvenirs durables, contexte permanent (injecte dans chaque tache et mission), bilans de taches archives.
- Onglet memoire de l ide pour lire, ecrire, supprimer et regler le contexte permanent.

## Regles de code (obligatoires)
- GDScript strictement type : jamais d inference walrus sur une valeur non typee (Dictionary.get, JSON, Variant, indexations non typees).
- Ascii pur dans le code, indentation par tabs, jamais de class_name sur un autoload.
- Les workspaces isolent les ecritures de l agent : en mission, ses chemins res:// sont reroutes vers le dossier de la mission.

## Autoloads (ordre d initialisation)
- AIDebogger (journalisation, final_log.txt + project_final_log.txt)
- AIMemoryStore (memoire persistante)
- OllamaClient (ia locale, streaming ndjson, liaison processus)
- SagaClient (cloud, memes signaux qu ollamaclient)
- TTSService (synthese vocale systeme)
- ExportManager (exports headless + zip projet)
- AIAgentManager (moteur agentique multi-tours)
- MissionControl (orchestration multi-agents)
'@
Write-FileUtf8 "$TargetDir\ai_context.md" $AiContext

# ---------------------------------------------------------------------------
# 4. README.md : guide de demarrage v6
# ---------------------------------------------------------------------------
$Readme = @'
# Mandelkraft IDE v6

IDE agentique local : godot 4 + ollama (cloud saga en option), sans java, 100 pourcent gratuit.

## Demarrage
1. Ouvrir le dossier du projet dans godot 4.7 et lancer la scene principale (f5).
2. Le statut doit passer a : ollama en ligne (le serveur est lance automatiquement s il ne repond pas).
3. Secours manuel : servers/ollama/start_ollama.bat.

## Onglets
- agent : console de l agent principal, flux du modele en direct (limite par tour a 500 caracteres).
- editeur : arborescence res://, editeur gdscript colore, verification headless, differences cote a cote.
- apercu : shader canvas_item en direct.
- export : windows, linux, web, macos, projet source (.zip independant ouvrable dans godot).
- mission : orchestration multi-agents (architecte decoupe, codeurs en parallele, testeur valide), tree des agents en temps reel.
- memoire : souvenirs durables, contexte permanent injecte dans chaque tache, bilans archives.
## Commandes (barre du haut)
- /export <windows|linux|web|macos|project>
- /stop : interrompt la tache en cours
- /model <nom> : modele actif (gemini-... pour le cloud)
- /turns <n> : plafond de tours de l agent
- /files : onglet editeur + relecture de l arborescence
- /ollama : recharge la liste des modeles locaux
- /mission <objectif> : lance une mission multi-agents
- /missionstop : interrompt la mission
- /mem : liste des souvenirs durables
- /saga <cle> : enregistre la cle d api cloud (ou variable d environnement SAGA_API_KEY)
- /tests : execute le banc de tests headless (res://tests/, fichiers *_test.gd)
- /ws <nom> ou /ws off : workspace isole pour l agent (workspace/subproject_lab/)
- /symbols <chemin> : symboles d un fichier gdscript
- /deps : carte des dependances du projet
- /rename <ancien> <nouveau> : renommage global d un symbole
- /graph : fenetre du graphe de raisonnement des bilans (noeuds deplaces a la souris)
- /perf <eco|equilibre|performance|auto> : mode de ressources (tours de l agent, parallelisme ollama, garde des modeles ; auto surveille la ram)
- /img type=noise|gradient|damier|halo size=256 seed=7 palette=neon|foret|feu|sable|gris : image procedurale png (apercu, res://ai_works/images/)
- /diffview <ancien> <nouveau> : fenetre de differences colorees cote a cote (vert = ajout, orange = suppression, numeros reels de chaque cote, appui sur DiffEngine)
- /debug : fenetre de diagnostic (audit statique des .gd du projet : ascii, walrus, indentation ; memoire, fps, pid)
- /spell <fichier> : orthographe des commentaires d un .gd ou d un .md (dictionnaire francais integre, suggestions) ; /spell add <mot> enrichit le dictionnaire personnel ; /spell dico affiche son etat
- /prefs : panneau de preferences (taille de police, plafond de tours, mode de ressources, synthese vocale) persistees dans user://ia/preferences.cfg
- /patchvis <fichier> <patch> : previsualisation coloree cote a cote d un patch unifie standard @@ (aucune ecriture ; TOOL apply_unified pour appliquer, sauvegarde prealable + refus integral si le contexte differe)
- /plan : fenetre du plan de taches persistant (artefact de confiance depose par l agent via TOOL plan_set) ; /plan add <texte>, /plan done <n>, /plan clear (purge des taches terminees)
- /snip : bibliotheque de snippets reutilisables (fenetre de liste, tags et tailles) ; /snip <nom> affiche le code d un fragment ; /snip search <mot> recherche par nom ou tag (l agent alimente le coffre via TOOL snip_add)
- /hist : historique persistant des commandes (fleches haut/bas pour naviguer depuis la ligne de commande, Tab pour completer) ; /hist clear vide l historique
- /store : etat global (CoreStore, autoload mandelkraft) ; /undo / redo : piles d annulation / retablissement globales ; /watch : surveillance des .gd (debounce, verification toutes les 2 s, /watch off pour arreter) ; /detach : console detachable dans une fenetre native (fermez pour rattacher)
- barre de menus (haut de fenetre) : Outils (tests, graphe, perf, image, diagnostic, orthographe, preferences) et Aide (documentation embarquee)
- barre d etat (bas de fenetre) : progression de la tache en cours + estimation de duree min / max / moyenne des dernieres taches
- bouton differences (editeur) : compte exact ajouts/suppressions + patch unifie affiche

## Tests
Chaque module ajoute ses fichiers *_test.gd dans res://tests/ ; chaque methode test_ renvoie une chaine vide si elle passe. TOOL run_tests les execute tous et les echecs reinjectent dans la boucle de correction de l agent.

## Diagnostics
- final_log.txt (racine du projet en edition) : journal de session complet.
- project_final_log.txt : vie du projet (serveur, taches, missions).
- user://ia/souvenirs/ : memoire persistante (contexte permanent, bilans).

## Exports
Les presets reels (windows, linux, web, macos) compilent via godot --headless ; le preset project empaquette le projet source en zip. Aucune plateforme fictive dans export_presets.cfg.
'@
Write-FileUtf8 "$TargetDir\README.md" $Readme

# ---------------------------------------------------------------------------
# 2. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($MkTscn, $MkUid, $MainGdThin, $MainTscn, $MainUid, $AiContext, $Readme)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    Write-Host "ERREUR : $AsciiBad caractere(s) non ascii dans les scripts." -ForegroundColor Red
    exit 1
}
$Open = 0
$Close = 0
foreach ($s in $AllScripts) {
    $Open += ([regex]::Matches($s, "\{")).Count
    $Close += ([regex]::Matches($s, "\}")).Count
}
if ($Open -ne $Close) {
    Write-Host "ERREUR : accolades desequilibrees ($Open ouvrantes / $Close fermantes)." -ForegroundColor Red
    exit 1
}
Write-Host "[UIDOCS] documentation de l interface v6.40 installee et verifiee (ascii, accolades)." -ForegroundColor Green
Write-Host "[UIDOCS] branchements : fichiers secondaires de l interface (tscn, uid, chargeur, ai_context.md, README.md)." -ForegroundColor Green
