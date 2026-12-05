#  v6.43 : tooltipkit absorbe (aide et infobulles).
# ============================================================================
#  build_mandelkraft_helpdockit.ps1 - MONOLITHE AIDE VIVANTE v6.41 (NOUVEAU)
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/core/help_doc.gd : HelpDoc (AUTOLOAD sans
#     class_name, Node) : aide vivante centralisee. Base integree (commandes
#     et concepts), persistance user://ia/helpdoc.json, enrichissement par
#     les agents : help(action=add, cle, texte). Recherche par mot-cle avec
#     score simple. Chemin surchargeable pour les tests.
#   - tests/help_doc_dockit_test.gd : 8 tests headless (dossier isole nettoye).
#   - patch idempotent project.godot : autoload HelpDoc ajoute apres
#     EnetHub si absent.
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[HELPDOCKIT] installation du monolithe aide vivante v6.41..." -ForegroundColor Cyan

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

$HelpDoc = @'
extends Node

## HelpDoc : aide vivante centralisee pour mandelkraft.
## base integree + enrichissement par les agents (action=add),
## persistance user://ia/helpdoc.json, recherche par mot-cle.
## typage strict, ascii sans accents. chemin surchargeable pour les tests.

var help_path: String = "user://ia/helpdoc.json"
var entrees: Dictionary = {}

const BASE_INTEGREE: Dictionary = {
	"tests": "banc headless : godot --headless -s res://servers/testing/test_harness.gd ; TOOL run_tests ou /tests.",
	"patch": "patchs unifies ==DEBUT== ... ==FIN==, segments --ANCIEN-- / --NOUVEAU-- / --FINPATCH--, refus integral si le contexte ne correspond pas.",
	"turns": "plafond de tours de l agent : /turns n (10 a 15250). a l arret : etat sauvegarde et rapport de cloture.",
	"saga": "client cloud Saga : /saga cle, /model gemini-2.0-flash ; streaming SSE.",
	"ollama": "serveur local : /ollama lance ou stop ; processus possede, pas d orphelins."
}

func _ready() -> void:
	charger()

func charger() -> bool:
	entrees = BASE_INTEGREE.duplicate()
	if FileAccess.file_exists(help_path):
		var f: FileAccess = FileAccess.open(help_path, FileAccess.READ)
		if f != null:
			var donnees: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if donnees is Dictionary:
				for k in (donnees as Dictionary).keys():
					var v: Variant = (donnees as Dictionary)[k]
					if v is String:
						entrees[String(k)] = String(v)
					elif v is Dictionary:
						var d: Dictionary = v
						entrees[String(k)] = String(d.get("texte", ""))
			return true
	return false

func sauver() -> bool:
	var parent: String = help_path.get_base_dir()
	DirAccess.make_dir_recursive_absolute(parent)
	var f: FileAccess = FileAccess.open(help_path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(entrees, "\t"))
	f.close()
	return true

func ajouter(cle: String, texte: String) -> String:
	if cle.is_empty() or texte.is_empty():
		return "cle ou texte vide"
	if cle.length() > 64 or texte.length() > 4000:
		return "cle ou texte trop long"
	entrees[cle.to_lower()] = texte
	return "ajoute : " + cle.to_lower() if sauver() else "ajoute en memoire (sauvegarde impossible)"

func retirer(cle: String) -> String:
	var k: String = cle.to_lower()
	if not entrees.has(k):
		return "cle inconnue : " + k
	if BASE_INTEGREE.has(k):
		return "cle integree, non supprimable"
	entrees.erase(k)
	sauver()
	return "retire : " + k

func voir(cle: String) -> String:
	return String(entrees.get(cle.to_lower(), "cle inconnue : " + cle))

func chercher(requete: String, limite: int = 5) -> Array:
	if requete.is_empty():
		return []
	var mots: PackedStringArray = requete.to_lower().to_lower().split(" ", false)
	var scores: Dictionary = {}
	for k in entrees.keys():
		var texte: String = (String(k) + " " + String(entrees[k])).to_lower()
		var score: int = 0
		for m in mots:
			if texte.contains(m):
				score += 1
		if score > 0:
			scores[k] = score
	var cles: Array = scores.keys()
	cles.sort_custom(func(a, b): return int(scores[a]) > int(scores[b]))
	if limite < 1:
		limite = 1
	if cles.size() > limite:
		cles = cles.slice(0, limite)
	return cles

func summary() -> String:
	return "aide : " + str(entrees.size()) + " entree(s) (" + str(BASE_INTEGREE.size()) + " integrees)"
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/help_doc.gd" $HelpDoc

$HelpDocTest = @'
extends RefCounted

## tests headless du module helpdockit (HelpDoc, dossier isole nettoye).

const DIR_TEST: String = "user://tmp_helpdoc_test/"

func _tool() -> RefCounted:
	var t: RefCounted = load("res://addons/mandelkrafter/ai/core/help_doc.gd").new()
	t.set("help_path", DIR_TEST + "helpdoc.json")
	return t

func _nettoyer() -> void:
	if DirAccess.dir_exists_absolute(DIR_TEST):
		for f in DirAccess.get_files_at(DIR_TEST):
			DirAccess.remove_absolute(DIR_TEST + String(f))
		DirAccess.remove_absolute(DIR_TEST)

func test_base_integree() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	if String(t.call("voir", "tests")).is_empty():
		return "base integree : entree tests attendue"
	return ""

func test_ajouter_voir() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	var r: String = t.call("ajouter", "MonConcept", "explication de test")
	if not r.begins_with("ajoute"):
		return "ajouter : " + r
	if String(t.call("voir", "monconcept")) != "explication de test":
		return "voir : texte attendu"
	return ""

func test_ajouter_vide() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	if not t.call("ajouter", "", "x").begins_with("cle ou texte"):
		return "cle vide : refus attendu"
	return ""

func test_persistance() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	t.call("ajouter", "persiste", "valeur")
	var t2: RefCounted = _tool()
	t2.call("charger")
	if String(t2.call("voir", "persiste")) != "valeur":
		return "persistance : entree attendue apres rechargement"
	return ""

func test_retirer() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	t.call("ajouter", "temporaire", "x")
	if not t.call("retirer", "temporaire").begins_with("retire"):
		return "retirer : succes attendu"
	if not t.call("retirer", "temporaire").begins_with("cle inconnue"):
		return "retirer deux fois : echec attendu"
	if not t.call("retirer", "tests").begins_with("cle integree"):
		return "retirer integree : refus attendu"
	return ""

func test_chercher() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	t.call("ajouter", "reseau", "enet hub serveur client port")
	var r: Array = t.call("chercher", "enet port", 5)
	if r.is_empty() or String(r[0]) != "reseau":
		return "chercher : entree reseau attendue en premier"
	return ""

func test_chercher_vide() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	if not t.call("chercher", "", 5).is_empty():
		return "chercher vide : liste vide attendue"
	if not t.call("chercher", "zzzzintrouvable", 5).is_empty():
		return "chercher inconnu : liste vide attendue"
	return ""

func test_summary() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	var s: String = t.call("summary")
	if not s.begins_with("aide : "):
		return "summary : " + s
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/help_doc_dockit_test.gd" $HelpDocTest

# patch idempotent project.godot : autoload HelpDoc apres EnetHub
$ProjPath = "$TargetDir/project.godot"
if (Test-Path -LiteralPath $ProjPath) {
    $Proj = [System.IO.File]::ReadAllText($ProjPath)
    if ($Proj -notmatch "HelpDoc=") {
        if ($Proj -match "EnetHub=\*res://[^\r\n]+") {
            $Proj = $Proj -replace "(EnetHub=\*res://[^\r\n]+)", "`$1`r`nHelpDoc=*res://addons/mandelkrafter/ai/core/help_doc.gd"
        } else {
            $Proj = $Proj -replace "(MissionControl=\*res://[^\r\n]+)", "`$1`r`nHelpDoc=*res://addons/mandelkrafter/ai/core/help_doc.gd"
        }
        $__DirE = Split-Path -Parent $ProjPath; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Proj -and -not $Proj.EndsWith("`n")) { $Proj = $Proj + "`n" }; [System.IO.File]::WriteAllText($ProjPath, $Proj, $Utf8NoBom)
        Write-Host "autoload HelpDoc ajoute a project.godot" -ForegroundColor Green
    } else {
        Write-Host "autoload HelpDoc deja declare" -ForegroundColor DarkGray
    }
}


# ============================================================================
#  build_mandelkraft_tooltipkit.ps1 - MONOLITHE INFOBULLES v6.41 (NOUVEAU)
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/core/tooltip_doc.gd : TooltipDoc (AUTOLOAD sans
#     class_name, Node) : infobulles dynamiques localisees. Dictionnaire
#     chemin de noeud -> {fr, en}, persistance user://ia/tooltips.json, langue
#     fr / en, application recursive a un arbre de scene (tooltip_text des
#     Control), jamais d infobulle permanente.
#   - tests/tooltip_doc_dockit_test.gd : 8 tests headless (dossier isole nettoye).
#   - patch idempotent project.godot : autoload TooltipDoc ajoute apres
#     HelpDoc si absent.
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[TOOLTIPKIT] installation du monolithe infobulles v6.41..." -ForegroundColor Cyan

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

$TooltipDoc = @'
extends Node

## TooltipDoc : infobulles dynamiques localisees de mandelkraft.
## dictionnaire chemin de noeud -> {fr, en}, persistance user://ia/tooltips.json,
## application recursive (tooltip_text des Control), jamais permanente.
## typage strict, ascii sans accents. chemin surchargeable pour les tests.

var tooltips_path: String = "user://ia/tooltips.json"
var langue: String = "fr"
var entrees: Dictionary = {}

func _ready() -> void:
	charger()

func charger() -> bool:
	entrees = {}
	if FileAccess.file_exists(tooltips_path):
		var f: FileAccess = FileAccess.open(tooltips_path, FileAccess.READ)
		if f != null:
			var donnees: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if donnees is Dictionary:
				entrees = donnees
			return true
	return false

func sauver() -> bool:
	var parent: String = tooltips_path.get_base_dir()
	DirAccess.make_dir_recursive_absolute(parent)
	var f: FileAccess = FileAccess.open(tooltips_path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(entrees, "\t"))
	f.close()
	return true

func definir(chemin: String, fr: String, en: String) -> String:
	if chemin.is_empty() or (fr.is_empty() and en.is_empty()):
		return "chemin ou textes vides"
	entrees[chemin] = {"fr": fr, "en": en}
	if sauver():
		return "defini : " + chemin
	return "defini en memoire (sauvegarde impossible)"

func texte_pour(chemin: String) -> String:
	var e: Variant = entrees.get(chemin, null)
	if e is Dictionary:
		var d: Dictionary = e
		var t: String = String(d.get(langue, ""))
		if t.is_empty():
			t = String(d.get("fr", d.get("en", "")))
		return t
	return ""

func retirer(chemin: String) -> String:
	if not entrees.has(chemin):
		return "chemin inconnu : " + chemin
	entrees.erase(chemin)
	sauver()
	return "retire : " + chemin

func appliquer(racine: Node) -> int:
	if racine == null:
		return 0
	var n: int = 0
	var t: String = texte_pour(String(racine.get_path()))
	if t != "" and racine is Control:
		(racine as Control).tooltip_text = t
		n += 1
	for enfant in racine.get_children():
		n += appliquer(enfant)
	return n

func set_langue(l: String) -> void:
	if l == "fr" or l == "en":
		langue = l

func summary() -> String:
	return "tooltips : " + str(entrees.size()) + " entree(s), langue " + langue
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/tooltip_doc.gd" $TooltipDoc

$TooltipDocTest = @'
extends RefCounted

## tests headless du module tooltipkit (TooltipDoc, dossier isole nettoye).

const DIR_TEST: String = "user://tmp_tooltip_test/"

func _tool() -> RefCounted:
	var t: RefCounted = load("res://addons/mandelkrafter/ai/core/tooltip_doc.gd").new()
	t.set("tooltips_path", DIR_TEST + "tooltips.json")
	return t

func _nettoyer() -> void:
	if DirAccess.dir_exists_absolute(DIR_TEST):
		for f in DirAccess.get_files_at(DIR_TEST):
			DirAccess.remove_absolute(DIR_TEST + String(f))
		DirAccess.remove_absolute(DIR_TEST)

func test_definir() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	var r: String = t.call("definir", "/root/Main/Bouton", "Lancer", "Run")
	if not r.begins_with("defini"):
		return "definir : " + r
	return ""

func test_definir_vide() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	if not t.call("definir", "", "x", "x").begins_with("chemin ou textes"):
		return "chemin vide : refus attendu"
	return ""

func test_texte_fr_en() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	t.call("definir", "/a/b", "Bonjour", "Hello")
	t.call("set_langue", "fr")
	if String(t.call("texte_pour", "/a/b")) != "Bonjour":
		return "fr attendu"
	t.call("set_langue", "en")
	if String(t.call("texte_pour", "/a/b")) != "Hello":
		return "en attendu"
	return ""

func test_repli() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	t.call("definir", "/a/c", "Seul", "")
	t.call("set_langue", "en")
	if String(t.call("texte_pour", "/a/c")) != "Seul":
		return "repli fr attendu quand en vide"
	return ""

func test_inconnu() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	if t.call("texte_pour", "/n/importe") != "":
		return "chemin inconnu : chaine vide attendue"
	return ""

func test_persistance() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	t.call("definir", "/p/q", "Per", "Keep")
	var t2: RefCounted = _tool()
	t2.call("charger")
	if String(t2.call("texte_pour", "/p/q")) != "Per":
		return "persistance : entree attendue"
	return ""

func test_retirer() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	t.call("definir", "/r", "x", "y")
	if not t.call("retirer", "/r").begins_with("retire"):
		return "retirer : succes attendu"
	if not t.call("retirer", "/r").begins_with("chemin inconnu"):
		return "retirer deux fois : echec attendu"
	return ""

func test_langue_invalide() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	t.call("set_langue", "de")
	if String(t.get("langue")) == "de":
		return "langue invalide : refus attendu"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/tooltip_doc_dockit_test.gd" $TooltipDocTest

# patch idempotent project.godot : autoload TooltipDoc apres HelpDoc
$ProjPath = "$TargetDir/project.godot"
if (Test-Path -LiteralPath $ProjPath) {
    $Proj = [System.IO.File]::ReadAllText($ProjPath)
    if ($Proj -notmatch "TooltipDoc=") {
        if ($Proj -match "HelpDoc=\*res://[^\r\n]+") {
            $Proj = $Proj -replace "(HelpDoc=\*res://[^\r\n]+)", "`$1`r`nTooltipDoc=*res://addons/mandelkrafter/ai/core/tooltip_doc.gd"
        } else {
            $Proj = $Proj -replace "(MissionControl=\*res://[^\r\n]+)", "`$1`r`nTooltipDoc=*res://addons/mandelkrafter/ai/core/tooltip_doc.gd"
        }
        $__DirE = Split-Path -Parent $ProjPath; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Proj -and -not $Proj.EndsWith("`n")) { $Proj = $Proj + "`n" }; [System.IO.File]::WriteAllText($ProjPath, $Proj, $Utf8NoBom)
        Write-Host "autoload TooltipDoc ajoute a project.godot" -ForegroundColor Green
    } else {
        Write-Host "autoload TooltipDoc deja declare" -ForegroundColor DarkGray
    }
}

# verification du monolithe
$AllScripts = @($HelpDoc, $HelpDocTest, $TooltipDoc, $TooltipDocTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    Write-Host "ERREUR : $AsciiBad caractere(s) non ascii dans les scripts." -ForegroundColor Red
    exit 1
}
foreach ($s in $AllScripts) {
    if ($s -match ':=') {
        Write-Host "ERREUR : operateur walrus detecte (interdit, typage strict)." -ForegroundColor Red
        exit 1
    }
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
Write-Host "[HELPDOCKIT] aide vivante v6.41 installee et verifiee (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[HELPDOCKIT] autoload HelpDoc ; TOOL help_query (agentcorekit), commande /helpdoc (ui)." -ForegroundColor Green
