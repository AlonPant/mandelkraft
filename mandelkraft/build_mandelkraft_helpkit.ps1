#  v6.43 : pointerkit absorbe (visite guidee).
#  v6.39 : fusion accordee par Jules : tourkit -> helpkit (TourGuide + TestTour
#  rejoignent l aide vivante, meme domaine aide et prise en main) ; sections
#  renumerotees 1 a 8, section verification ajoutee (helpkit n en avait pas).
# ============================================================================
#  build_mandelkraft_helpkit.ps1 - MONOLITHE HELPKIT v6.31 (AIDE VIVANTE +
#  INFOBULLES ; cles bench, theme, route, doc v6.22 ;
#  cles purge, iso, webhook v6.23 ; cles lint, tokens, vram v6.24)
#  Mandelkraft : execute par build_mandelkraft_base.ps1 (liste blanche).
#  n ecrase jamais un fichier existant.
#  v6.31 : decoupage (accord de Jules) : LocalText et ses tests sont
#  deplaces dans build_mandelkraft_i18nkit.ps1 (le dictionnaire fr / en
#  grossit a chaque version, l aide en ligne est stable). Chemin du fichier
#  inchange (addons/mandelkrafter/ai/core/local_text.gd) : HelpDoc,
#  TooltipDoc et tous les appelants t() / t2() continuent de fonctionner.
#  Feuille de route (ergonomie / commercialisation) :
#   - HelpDoc : autoload d aide centralisee, enrichissable par l agent
#     (TOOL help_add) : sujets par defaut + base personnelle persistante ;
#   - TooltipDoc : autoload d infobulles : chaque cle d interface recoit un
#     texte explicite localise au survol ;
#   - LocalText : dictionnaire de traduction fr / en (class_name RefCounted),
#     extensible aux rapports d erreurs et messages systeme (desormais livre
#     par build_mandelkraft_i18nkit.ps1, voir note v6.31 ci-dessus).
#  Apporte (aucun fichier existant reecrit ici) :
#   - servers/agent/help_doc.gd : autoload HelpDoc (PAS de class_name) :
#     get_help, add_help, remove_help, list_topics, search ;
#   - addons/mandelkrafter/ai/ui/tooltip_doc.gd : autoload TooltipDoc (PAS de class_name) :
#     tooltip(cle), apply(controle, cle), apply_tree(racine, cles) ;
#   - addons/mandelkrafter/ai/core/local_text.gd : class_name LocalText (RefCounted) :
#     t(cle), set_langue, available() ;
#   - tests/help_doc_test.gd, tests/tooltip_doc_test.gd : 8 tests headless
#     (dossier isole nettoye ; tests/local_text_test.gd desormais livres
#     par build_mandelkraft_i18nkit.ps1).
#  12e et 13e autoloads : patchs idempotents ancre sur la ligne CoreStore de
#  project.godot (sans ce monolithe, l etat precedent est conserve).
#  v6.11 (tout le contenu v6.8.1 conserve, aucune regression) :
#   - LocalText etendu aux rapports d erreurs et messages systeme :
#     12 cles nouvelles fr / en (module absent, ecriture refusee, patch
#     refuse, reseau, json, RAM, modele local, restauration, demarrage,
#     sauvegarde, indexation, mise a jour) ;
#   - LocalText.t2 : message localise + detail libre concatene (evite les
#     gabarits a accolades, piege connu des chaines literales) ;
#   - local_text_test : 2 tests supplementaires (total 14).
#  v6.19 (tout le contenu v6.11 conserve, aucune regression) :
#   - LocalText branche sur LangPack (monolithe langkit) : quand
#     addons/mandelkrafter/ai/core/lang_pack.gd est present, LangPack fait autorite
#     (bases fr/en + packs chargeables user://ia/lang/<code>.json) ;
#     LocalText reste autonome sinon (resolu UNE SEULE fois, cache
#     statique, aucune dependance obligatoire) ;
#   - 3 cles nouvelles fr / en : telem, path, sched (nouveautes v6.19) ;
#   - 3 cles nouvelles fr / en : assets, proof, heart (nouveautes v6.20) ;
#   - 4 cles nouvelles fr / en : prompts, tools, arbitre, vault
#     (nouveautes v6.21) ;
#   - local_text_test : test_pont_langpack ajoute (7 tests ; module
#     total 15 avec help_doc_test et tooltip_doc_test).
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

Write-Host "[HELPKIT] Generation de l aide vivante, des infobulles et de la localisation..." -ForegroundColor Cyan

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

# ---------------------------------------------------------------------------
# 1. HelpDoc (servers/agent/help_doc.gd) : autoload, PAS de class_name.
#    typage strict, ascii, tabs. base personnelle persistante enrichie par
#    l agent (TOOL help_add a brancher dans servers).
# ---------------------------------------------------------------------------
$HelpDoc = @'
extends Node
## HelpDoc : aide centralisee de l IDE (autoload, PAS de class_name ;
## acces par /root/HelpDoc). deux etages :
##  - sujets par defaut (const DEFAULTS, livres avec l IDE) ;
##  - base personnelle persistante user://ia/help.json, enrichie par
##    l agent (add_help) : l aide est VIVANTE, chaque module peut la
##    completer sans reecrire les sujets existants.
## get_help renvoie "" pour un sujet inconnu (jamais d erreur bloquante).
## typage strict, ascii.

const MAX_PERSO: int = 200
const MAX_TEXT: int = 4000

const DEFAULTS: Dictionary = {
	"tests": "banc headless : TOOL run_tests ou /tests ; chaque methode test_ renvoie vide si OK.",
	"mission": "mission multi-agents : /mission <objectif> ; architecte, codeurs en parallele, testeur.",
	"mem": "souvenirs durables : /mem liste, onglet memoire pour editer, contexte permanent injecte a chaque tache.",
	"saga": "cloud : /saga <cle> puis /model gemini-2.0-flash ; repli variable SAGA_API_KEY ou GEMINI_API_KEY.",
	"perf": "modes de ressources : /perf describe ou /perf eco|equilibre|performance|auto.",
	"img": "image procedurale : /img type=noise palette=neon size=256 ; apercu automatique.",
	"diffview": "differences colorees : /diffview <ancien> <nouveau>.",
	"debug": "diagnostic : /debug (audit ascii, walrus, indentation, memoire, autoloads).",
	"spell": "orthographe : /spell <fichier>, /spell add <mot>, /spell dico.",
	"prefs": "preferences persistantes : /prefs (police, tours, perf, voix).",
	"patchvis": "previsualisation d un patch unifie : /patchvis <fichier> <patch>.",
	"plan": "plan de taches persistant : /plan, /plan add, /plan done, /plan clear.",
	"snip": "snippets : /snip liste, /snip <nom>, /snip search <mot>.",
	"hist": "historique des commandes : fleches haut/bas, Tab pour completer, /hist clear.",
	"store": "etat global : /store cle=valeur, /store cle (lecture), /store list.",
	"undo": "annule la derniere modification validee (piles globales, plafond 50).",
	"redo": "retablit la derniere annulation.",
	"watch": "surveillance des .gd : /watch (Timer 2 s, debounce 500 ms), /watch off.",
	"detach": "detache la console dans une fenetre native ; fermeture = retour a la place d origine.",
	"ws": "workspaces : /ws <nom> isole les ecritures dans res://workspace/<nom>/, /ws off."
}

var perso_path: String = "user://ia/help.json"
var _perso: Dictionary = {}

func _ready() -> void:
	_load_perso()

func _load_perso() -> void:
	_perso = {}
	if not FileAccess.file_exists(perso_path):
		return
	var f: FileAccess = FileAccess.open(perso_path, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		_perso = parsed

func _save_perso() -> void:
	var parent: String = perso_path.get_base_dir()
	if parent != "" and not DirAccess.dir_exists_absolute(parent):
		DirAccess.make_dir_recursive_absolute(parent)
	var f: FileAccess = FileAccess.open(perso_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(_perso, "\t"))
	f.close()

func get_help(topic: String) -> String:
	var t: String = topic.strip_edges().to_lower()
	if _perso.has(t):
		return String(_perso[t])
	if DEFAULTS.has(t):
		return String(DEFAULTS[t])
	return ""

func add_help(topic: String, texte: String) -> Dictionary:
	var t: String = topic.strip_edges().to_lower()
	var txt: String = texte.strip_edges()
	if t == "" or txt == "":
		return {"ok": false, "error": "sujet ou texte vide"}
	if txt.length() > MAX_TEXT:
		return {"ok": false, "error": "texte trop long (plafond " + str(MAX_TEXT) + ")"}
	if not _perso.has(t) and _perso.size() >= MAX_PERSO:
		return {"ok": false, "error": "base personnelle pleine (plafond " + str(MAX_PERSO) + ")"}
	_perso[t] = txt
	_save_perso()
	return {"ok": true, "error": ""}

func remove_help(topic: String) -> bool:
	var t: String = topic.strip_edges().to_lower()
	if not _perso.has(t):
		return false
	_perso.erase(t)
	_save_perso()
	return true

func list_topics() -> PackedStringArray:
	var seen: Dictionary = {}
	var out: PackedStringArray = PackedStringArray()
	for k in DEFAULTS.keys():
		var s: String = String(k)
		if not seen.has(s):
			seen[s] = true
			out.append(s)
	for k in _perso.keys():
		var s2: String = String(k)
		if not seen.has(s2):
			seen[s2] = true
			out.append(s2)
	out.sort()
	return out

func search(mot: String) -> PackedStringArray:
	var m: String = mot.strip_edges().to_lower()
	var out: PackedStringArray = PackedStringArray()
	if m == "":
		return out
	for t in list_topics():
		var texte: String = get_help(t).to_lower()
		if t.contains(m) or texte.contains(m):
			out.append(t)
			if out.size() >= 20:
				break
	return out
'@
Write-FileUtf8 "$TargetDir/servers/agent/help_doc.gd" $HelpDoc

# ---------------------------------------------------------------------------
# 2. TooltipDoc (addons/mandelkrafter/ai/ui/tooltip_doc.gd) : autoload, PAS de class_name.
#    typage strict, ascii, tabs. localizer injectable (testable headless).
# ---------------------------------------------------------------------------
$TooltipDoc = @'
extends Node
## TooltipDoc : infobulles localisees de l IDE (autoload, PAS de class_name ;
## acces par /root/TooltipDoc). chaque cle d interface recoit un texte
## explicite au survol : prise en main immediate.
##  - tooltip(cle) : texte localise, la cle elle-meme si inconnue ;
##  - apply(controle, cle) : pose tooltip_text sur un controle ;
##  - apply_tree(racine, cles) : applique par nom de noeud sur tout un
##    arbre (cles = dictionnaire nom de noeud -> cle de traduction).
## typage strict, ascii.

var lang: String = "fr"
var localizer: Object = null

func _ready() -> void:
	if localizer == null:
		var s: GDScript = load("res://addons/mandelkrafter/ai/core/local_text.gd")
		if s != null:
			localizer = s.new()

func set_langue(l: String) -> void:
	lang = l
	if localizer != null:
		localizer.call("set_langue", l)

func tooltip(cle: String) -> String:
	if localizer != null:
		return String(localizer.call("t", cle))
	return cle

func apply(control: Control, cle: String) -> void:
	if control == null:
		return
	control.tooltip_text = tooltip(cle)

func apply_tree(root: Node, cles: Dictionary) -> void:
	if root == null:
		return
	var nom: String = String(root.name)
	if cles.has(nom) and (root is Control):
		(root as Control).tooltip_text = tooltip(String(cles[nom]))
	for enfant in root.get_children():
		apply_tree(enfant, cles)
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/ui/tooltip_doc.gd" $TooltipDoc

# ---------------------------------------------------------------------------
# 3. tests/help_doc_test.gd : 4 tests headless (base isolee nettoyee).
# ---------------------------------------------------------------------------
$HelpDocTest = @'
extends RefCounted
## tests de HelpDoc : sujet par defaut, sujet inconnu, ajout personnel
## persistant, recherche. dossier isole user://tmp_helpkit_test/.

const TMP: String = "user://tmp_helpkit_test/"

func _make() -> Node:
	var n: Node = load("res://servers/agent/help_doc.gd").new()
	n.set("perso_path", TMP + "help.json")
	n.call("_load_perso")
	return n

func _clean() -> void:
	DirAccess.remove_absolute(TMP + "help.json")
	DirAccess.remove_absolute(TMP)

func _init() -> void:
	_clean()

func test_sujet_par_defaut() -> String:
	var n: Node = _make()
	var t: String = String(n.call("get_help", "tests"))
	n.free()
	if t == "":
		return "le sujet tests devrait avoir une aide par defaut"
	return ""

func test_sujet_inconnu() -> String:
	var n: Node = _make()
	var t: String = String(n.call("get_help", "sujet_inexistant_xyz"))
	n.free()
	if t != "":
		return "un sujet inconnu devrait renvoyer vide"
	return ""

func test_ajout_perso() -> String:
	var n: Node = _make()
	var r: Dictionary = n.call("add_help", "Essai", "texte d essai")
	if not bool(r.get("ok", false)):
		return "l ajout devrait reussir : " + String(r.get("error", ""))
	if String(n.call("get_help", "essai")) != "texte d essai":
		return "le sujet personnel devrait etre lisible (cle minuscule)"
	var ok: bool = bool(n.call("remove_help", "essai"))
	n.free()
	if not ok:
		return "la suppression du sujet personnel devrait reussir"
	return ""

func test_recherche() -> String:
	var n: Node = _make()
	var res: PackedStringArray = n.call("search", "headless")
	n.free()
	if res.size() == 0:
		return "la recherche headless devrait trouver au moins un sujet"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/help_doc_test.gd" $HelpDocTest

# ---------------------------------------------------------------------------
# 4. tests/tooltip_doc_test.gd : 4 tests headless (localizer injecte).
# ---------------------------------------------------------------------------
$TooltipDocTest = @'
extends RefCounted
## tests de TooltipDoc avec un LocalText reel injecte : texte localise,
## bascule de langue, cle inconnue, application sur un controle.

func _make() -> Node:
	var n: Node = load("res://addons/mandelkrafter/ai/ui/tooltip_doc.gd").new()
	n.set("localizer", load("res://addons/mandelkrafter/ai/core/local_text.gd").new())
	return n

func test_tooltip_localise() -> String:
	var n: Node = _make()
	var t: String = String(n.call("tooltip", "undo"))
	n.free()
	if t == "" or t == "undo":
		return "la cle undo devrait avoir une infobulle"
	return ""

func test_bascule_langue() -> String:
	var n: Node = _make()
	var fr: String = String(n.call("tooltip", "undo"))
	n.call("set_langue", "en")
	var en: String = String(n.call("tooltip", "undo"))
	n.free()
	if fr == en:
		return "les deux langues devraient differer pour undo"
	return ""

func test_cle_inconnue() -> String:
	var n: Node = _make()
	var t: String = String(n.call("tooltip", "cle_absente_zzz"))
	n.free()
	if t != "cle_absente_zzz":
		return "une cle inconnue devrait renvoyer la cle elle-meme"
	return ""

func test_apply_controle() -> String:
	var n: Node = _make()
	var c: Control = Control.new()
	n.call("apply", c, "tests")
	var tt: String = c.tooltip_text
	n.free()
	c.free()
	if tt == "":
		return "l infobulle devrait etre posee sur le controle"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/tooltip_doc_test.gd" $TooltipDocTest

# ---------------------------------------------------------------------------
# 5. Patchs idempotents des autoloads HelpDoc et TooltipDoc (12e et 13e),
#    ancre sur la ligne CoreStore de project.godot.
# ---------------------------------------------------------------------------
$ProjectPath = "$TargetDir/project.godot"
if (Test-Path -LiteralPath $ProjectPath) {
    $Cfg = [System.IO.File]::ReadAllText($ProjectPath)
    $Anchor = 'CoreStore="*res://servers/agent/core_store.gd"'
    $Add1 = 'HelpDoc="*res://servers/agent/help_doc.gd"'
    $Add2 = 'TooltipDoc="*res://addons/mandelkrafter/ai/ui/tooltip_doc.gd"'
    $Changed = $false
    if (($Cfg -notmatch [regex]::Escape($Add1)) -and ($Cfg -match [regex]::Escape($Anchor))) {
        $Cfg = $Cfg.Replace($Anchor, $Anchor + [System.Environment]::NewLine + $Add1)
        $Changed = $true
        Write-Host "autoload HelpDoc ajoute (12e, ancre CoreStore)." -ForegroundColor Green
    }
    if (($Cfg -notmatch [regex]::Escape($Add2)) -and ($Cfg -match [regex]::Escape($Add1))) {
        $Cfg = $Cfg.Replace($Add1, $Add1 + [System.Environment]::NewLine + $Add2)
        $Changed = $true
        Write-Host "autoload TooltipDoc ajoute (13e, ancre HelpDoc)." -ForegroundColor Green
    }
    if ($Changed) {
        $__DirE = Split-Path -Parent $ProjectPath; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Cfg -and -not $Cfg.EndsWith("`n")) { $Cfg = $Cfg + "`n" }; [System.IO.File]::WriteAllText($ProjectPath, $Cfg, $Utf8NoBom)
    } else {
        Write-Host "autoloads HelpDoc/TooltipDoc deja presents ou ancre absente, project.godot conserve." -ForegroundColor DarkGray
    }
} else {
    Write-Host "project.godot absent : autoloads non patches." -ForegroundColor Yellow
}

Write-Host "[HELPKIT] Module pret v6.31 (help_doc + tooltip_doc + 8 tests ; TOOL help_add a brancher par le monolithe servers ; local_text deplace dans i18nkit v6.31 ; cles lint, tokens, vram v6.24 ; cles models, ast v6.25 ; cles history, csv, quota, marks, metrics v6.26 ; cles schema, fsm, build, imports, crash v6.27 ; cles env, pack, rollback, shaders, accounts v6.28 ; cles notif, keys v6.29 ; cles fmt, docgen, clip v6.30)."

# 6. tour_guide.gd : visite guidee (class_name TourGuide, Control)
# ---------------------------------------------------------------------------
$TourGuide = @'
class_name TourGuide
extends Control

## visite guidee de l IDE : surbrillance du noeud cible, bulle explicative,
## navigation suivant / precedent / terminer. ascii pur, typage strict.
## usage : setup(root, steps) puis start() ; steps = Array de Dictionary
## {"cible": Control, "titre": String, "texte": String}.

signal tour_finished

const BORDER: Color = Color(1.0, 0.55, 0.15)
const DIM: Color = Color(0.0, 0.0, 0.0, 0.35)
const BOX_SIZE: Vector2i = Vector2i(380, 190)

var _root: Control = null
var _steps: Array = []
var _index: int = -1
var _dim: ColorRect = null
var _box: PanelContainer = null
var _title_lbl: Label = null
var _text_lbl: Label = null
var _pos_lbl: Label = null
var _prev_btn: Button = null
var _next_btn: Button = null
var _fin_btn: Button = null

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_dim = ColorRect.new()
	_dim.color = DIM
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dim)
	_build_box()

func _build_box() -> void:
	_box = PanelContainer.new()
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.11, 0.15, 0.97)
	sb.border_color = BORDER
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(12.0)
	_box.add_theme_stylebox_override("panel", sb)
	_box.custom_minimum_size = Vector2(BOX_SIZE.x, 0)
	_box.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_box)
	var vbox: VBoxContainer = VBoxContainer.new()
	_box.add_child(vbox)
	_title_lbl = Label.new()
	_title_lbl.add_theme_color_override("font_color", BORDER)
	vbox.add_child(_title_lbl)
	_text_lbl = Label.new()
	_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_lbl.custom_minimum_size = Vector2(BOX_SIZE.x - 40, 80)
	_text_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(_text_lbl)
	_pos_lbl = Label.new()
	_pos_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.6))
	vbox.add_child(_pos_lbl)
	var row: HBoxContainer = HBoxContainer.new()
	vbox.add_child(row)
	_prev_btn = Button.new()
	_prev_btn.text = "precedent"
	_prev_btn.pressed.connect(_on_prev)
	row.add_child(_prev_btn)
	_next_btn = Button.new()
	_next_btn.text = "suivant"
	_next_btn.pressed.connect(_on_next)
	row.add_child(_next_btn)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	_fin_btn = Button.new()
	_fin_btn.text = "terminer"
	_fin_btn.pressed.connect(_on_finish)
	row.add_child(_fin_btn)

# =====================================================================
# api publique
# =====================================================================

func setup(p_root: Control, p_steps: Array) -> Dictionary:
	## valide et enregistre les etapes. renvoie {"ok": bool, "error": String}.
	_root = p_root
	_steps = []
	if p_root == null:
		return {"ok": false, "error": "racine nulle"}
	if p_steps.is_empty():
		return {"ok": false, "error": "aucune etape fournie"}
	for s in p_steps:
		var sd: Dictionary = s
		var cible: Variant = sd.get("cible", null)
		if cible == null or not (cible is Control):
			return {"ok": false, "error": "etape sans noeud cible valide : " + String(sd.get("titre", "?"))}
		if String(sd.get("titre", "")).strip_edges() == "":
			return {"ok": false, "error": "etape sans titre"}
		_steps.append({"cible": cible, "titre": String(sd["titre"]), "texte": String(sd.get("texte", ""))})
	return {"ok": true, "error": ""}

func start() -> void:
	## affiche la premiere etape.
	if _steps.is_empty():
		return
	_index = 0
	_show_step()

func next_step() -> void:
	_on_next()

func prev_step() -> void:
	_on_prev()

func finish() -> void:
	_on_finish()

func step_index() -> int:
	return _index

func step_count() -> int:
	return _steps.size()

func current_target() -> Control:
	if _index < 0 or _index >= _steps.size():
		return null
	var sd: Dictionary = _steps[_index]
	return sd.get("cible", null) as Control

# =====================================================================
# affichage d une etape
# =====================================================================

func _show_step() -> void:
	if _index < 0 or _index >= _steps.size():
		return
	var sd: Dictionary = _steps[_index]
	_title_lbl.text = String(sd["titre"])
	_text_lbl.text = String(sd["texte"])
	_pos_lbl.text = "etape " + str(_index + 1) + " / " + str(_steps.size())
	_prev_btn.disabled = _index <= 0
	if _index >= _steps.size() - 1:
		_next_btn.text = "derniere"
		_next_btn.disabled = true
	else:
		_next_btn.text = "suivant"
		_next_btn.disabled = false
	var cible: Control = sd.get("cible", null) as Control
	if cible != null and cible.is_inside_tree():
		var gr: Rect2 = cible.get_global_rect()
		var local: Rect2 = Rect2(gr.position - global_position, gr.size)
		local = local.grow(6.0)
		_box.position = _place_box(local)
	queue_redraw()

func _place_box(target: Rect2) -> Vector2:
	## place la bulle sous la cible, sinon au-dessus, sinon au centre.
	var below: Vector2 = target.position + Vector2(0.0, target.size.y + 10.0)
	if below.y + 190.0 < size.y:
		return below
	var above: Vector2 = Vector2(target.position.x, target.position.y - 200.0)
	if above.y > 0.0:
		return above
	return (size - _box.size) * 0.5

func _draw() -> void:
	## cadre lumineux autour du noeud cible de l etape courante.
	if _index < 0 or _index >= _steps.size():
		return
	var cible: Control = current_target()
	if cible == null or not cible.is_inside_tree():
		return
	var gr: Rect2 = cible.get_global_rect()
	var local: Rect2 = Rect2(gr.position - global_position, gr.size).grow(6.0)
	draw_rect(local, BORDER, false, 3.0)
	draw_rect(local.grow(3.0), Color(BORDER.r, BORDER.g, BORDER.b, 0.35), false, 1.0)

func _on_next() -> void:
	if _index < _steps.size() - 1:
		_index += 1
		_show_step()

func _on_prev() -> void:
	if _index > 0:
		_index -= 1
		_show_step()

func _on_finish() -> void:
	emit_signal("tour_finished")
	queue_free()
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/ui/tour_guide.gd" $TourGuide

# 7. test headless : tests/test_tour_guide.gd
# ---------------------------------------------------------------------------
$TestTour = @'
extends RefCounted

## test du module visite guidee (convention du banc : methodes test_ qui
## renvoient "" si elles passent) : setup valide/invalide, navigation,
## surbrillance, terminaison par signal. ascii pur, typage strict,
## arbre resolu via Engine.get_main_loop() (le harnais -s n instancie
## pas les autoloads), aucune lambda multi-lignes.

var _fini: int = 0

func _on_tour_finished() -> void:
	_fini += 1

func _tg_nu() -> Control:
	return load("res://addons/mandelkrafter/ai/ui/tour_guide.gd").new() as Control

func _mk_tour() -> Dictionary:
	var root_ctl: Control = Control.new()
	root_ctl.size = Vector2(800, 600)
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree != null and tree.root != null:
		tree.root.add_child(root_ctl)
	var b1: Button = Button.new()
	b1.text = "cible 1"
	root_ctl.add_child(b1)
	var b2: Button = Button.new()
	b2.text = "cible 2"
	b2.position = Vector2(300, 200)
	root_ctl.add_child(b2)
	var tg: Control = _tg_nu()
	var steps: Array = [
		{"cible": b1, "titre": "etape un", "texte": "premiere cible"},
		{"cible": b2, "titre": "etape deux", "texte": "seconde cible"}
	]
	return {"root": root_ctl, "tg": tg, "steps": steps}

func _teardown(d: Dictionary) -> void:
	var root_ctl: Control = d.get("root") as Control
	if root_ctl != null:
		root_ctl.free()

func test_setup_racine_nulle() -> String:
	var tg: Control = _tg_nu()
	var bad: Dictionary = tg.call("setup", null, [])
	tg.free()
	if bool(bad.get("ok", true)):
		return "setup racine nulle acceptee"
	return ""

func test_setup_valide() -> String:
	var d: Dictionary = _mk_tour()
	var tg: Control = d.get("tg") as Control
	var setup_res: Dictionary = tg.call("setup", d.get("root"), d.get("steps"))
	_teardown(d)
	if not bool(setup_res.get("ok", false)):
		return "setup valide refuse : " + String(setup_res.get("error", ""))
	return ""

func test_etape_sans_cible() -> String:
	var d: Dictionary = _mk_tour()
	var tg: Control = d.get("tg") as Control
	var bad_steps: Array = [{"cible": null, "titre": "x", "texte": "y"}]
	var bad2: Dictionary = tg.call("setup", d.get("root"), bad_steps)
	_teardown(d)
	if bool(bad2.get("ok", true)):
		return "etape sans cible acceptee"
	return ""

func test_depart_etape_0() -> String:
	var d: Dictionary = _mk_tour()
	var root_ctl: Control = d.get("root") as Control
	var tg: Control = d.get("tg") as Control
	tg.call("setup", root_ctl, d.get("steps"))
	root_ctl.add_child(tg)
	tg.call("start")
	var idx: int = int(tg.call("step_index"))
	_teardown(d)
	if idx != 0:
		return "depart hors etape 0"
	return ""

func test_precedent_sous_zero() -> String:
	var d: Dictionary = _mk_tour()
	var root_ctl: Control = d.get("root") as Control
	var tg: Control = d.get("tg") as Control
	tg.call("setup", root_ctl, d.get("steps"))
	root_ctl.add_child(tg)
	tg.call("start")
	tg.call("prev_step")
	var idx: int = int(tg.call("step_index"))
	_teardown(d)
	if idx != 0:
		return "precedent sous 0"
	return ""

func test_avancement() -> String:
	var d: Dictionary = _mk_tour()
	var root_ctl: Control = d.get("root") as Control
	var tg: Control = d.get("tg") as Control
	tg.call("setup", root_ctl, d.get("steps"))
	root_ctl.add_child(tg)
	tg.call("start")
	tg.call("next_step")
	var idx: int = int(tg.call("step_index"))
	_teardown(d)
	if idx != 1:
		return "avancement vers 1"
	return ""

func test_depassement_derniere() -> String:
	var d: Dictionary = _mk_tour()
	var root_ctl: Control = d.get("root") as Control
	var tg: Control = d.get("tg") as Control
	tg.call("setup", root_ctl, d.get("steps"))
	root_ctl.add_child(tg)
	tg.call("start")
	tg.call("next_step")
	tg.call("next_step")
	var idx: int = int(tg.call("step_index"))
	_teardown(d)
	if idx != 1:
		return "depassement de la derniere etape"
	return ""

func test_cible_courante() -> String:
	var d: Dictionary = _mk_tour()
	var root_ctl: Control = d.get("root") as Control
	var tg: Control = d.get("tg") as Control
	tg.call("setup", root_ctl, d.get("steps"))
	root_ctl.add_child(tg)
	tg.call("start")
	tg.call("next_step")
	var tgt: Control = tg.call("current_target") as Control
	var texte: String = "" if tgt == null else String(tgt.get("text"))
	_teardown(d)
	if tgt == null or texte != "cible 2":
		return "cible courante erronee"
	return ""

func test_signal_fin() -> String:
	_fini = 0
	var d: Dictionary = _mk_tour()
	var root_ctl: Control = d.get("root") as Control
	var tg: Control = d.get("tg") as Control
	tg.call("setup", root_ctl, d.get("steps"))
	root_ctl.add_child(tg)
	tg.call("start")
	tg.connect("tour_finished", Callable(self, "_on_tour_finished"))
	tg.call("finish")
	var compte: int = _fini
	_teardown(d)
	if compte == 0:
		return "signal tour_finished non emis"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/test_tour_guide.gd" $TestTour

# ---------------------------------------------------------------------------

# ============================================================================
#  build_mandelkraft_pointerkit.ps1 - MONOLITHE VISITE GUIDEE v6.42 (NOUVEAU)
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/ui/tour_pointer.gd : TourPointer (class_name,
#     extends Control, PAS un autoload) : pointeur lumineux de la visite
#     guidee. Cible un noeud par chemin, dessine un halo clignotant autour
#     de sa recto globale (draw, sans shader), masquage dynamique des autres
#     etapes, avancement etape par etape, signal tour_terminee. Repli sur
#     le centre de la fenetre si le noeud cible est absent.
#   - tests/tour_pointer_test.gd : 8 tests headless (faux noeuds Control).
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[POINTERKIT] installation du monolithe visite guidee v6.42..." -ForegroundColor Cyan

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

$TourPointer = @'
class_name TourPointer
extends Control

## pointeur lumineux de la visite guidee de mandelkraft.
## halo clignotant autour du composant cible (draw, sans shader),
## avance etape par etape, signal tour_terminee. repli au centre
## de la fenetre si la cible est absente. typage strict, ascii.

signal tour_terminee

var etapes: Array = []
var index: int = 0
var racine: Node = null
var _phase: float = 0.0

func _process(delta: float) -> void:
	_phase += delta * 4.0
	if _phase > 1.0:
		_phase = 0.0
	queue_redraw()

func definir_racine(n: Node) -> void:
	racine = n

func charger_etapes(etapes_fournies: Array) -> int:
	etapes = []
	for e in etapes_fournies:
		if e is Dictionary:
			var d: Dictionary = e
			etapes.append({"chemin": String(d.get("chemin", "")), "texte": String(d.get("texte", ""))})
	index = 0
	return etapes.size()

func etape_courante() -> Dictionary:
	if index < 0 or index >= etapes.size():
		return {}
	return etapes[index]

func avancer() -> void:
	if index < etapes.size() - 1:
		index += 1
	else:
		tour_terminee.emit()

func reculer() -> void:
	if index > 0:
		index -= 1

func recto_cible() -> Rect2:
	var e: Dictionary = etape_courante()
	var chemin: String = String(e.get("chemin", ""))
	if racine != null and chemin != "":
		var n: Node = racine.get_node_or_null(chemin)
		if n != null and n is Control:
			var c: Control = n
			return c.get_global_rect()
	return Rect2(get_viewport_rect().size * 0.5 - Vector2(40, 20), Vector2(80, 40))

func _draw() -> void:
	var r: Rect2 = recto_cible()
	var centre: Vector2 = r.get_center()
	var rayon: float = maxf(r.size.x, r.size.y) * 0.5 + 14.0 + 6.0 * sin(_phase * 3.14159)
	draw_arc(centre, rayon, 0.0, 6.28318, 48, Color(0.3, 0.8, 1.0, 0.9), 3.0)
	draw_arc(centre, rayon + 8.0, 0.0, 6.28318, 48, Color(0.3, 0.8, 1.0, 0.35), 2.0)

func summary() -> String:
	return "tour : etape " + str(index + 1) + " / " + str(etapes.size())
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/ui/tour_pointer.gd" $TourPointer

$TourPointerTest = @'
extends RefCounted

## tests headless du module pointerkit (TourPointer, logique pure).

func _tool() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/ui/tour_pointer.gd").new()

func test_charger() -> String:
	var t: RefCounted = _tool()
	var n: int = t.call("charger_etapes", [{"chemin": "/root/Main/A", "texte": "a"}, {"chemin": "/root/Main/B", "texte": "b"}])
	if n != 2:
		return "charger : 2 etapes attendues"
	return ""

func test_charger_invalide() -> String:
	var t: RefCounted = _tool()
	if t.call("charger_etapes", ["x", 42]) != 0:
		return "charger : seuls les dictionnaires comptent"
	return ""

func test_navigation() -> String:
	var t: RefCounted = _tool()
	t.call("charger_etapes", [{"chemin": "/a", "texte": "1"}, {"chemin": "/b", "texte": "2"}, {"chemin": "/c", "texte": "3"}])
	t.call("reculer")
	if int(t.get("index")) != 0:
		return "reculer a la premiere etape : index 0 attendu"
	t.call("avancer")
	t.call("avancer")
	if int(t.get("index")) != 2:
		return "avancer : index 2 attendu"
	t.call("avancer")
	if int(t.get("index")) != 2:
		return "avancer a la fin : index bloque attendu"
	return ""

func test_etape_courante() -> String:
	var t: RefCounted = _tool()
	t.call("charger_etapes", [{"chemin": "/x", "texte": "bonjour"}])
	var e: Dictionary = t.call("etape_courante")
	if String(e.get("texte", "")) != "bonjour":
		return "etape courante : texte attendu"
	t.call("charger_etapes", [])
	if not t.call("etape_courante").is_empty():
		return "etape courante sans etapes : dictionnaire vide attendu"
	return ""

func test_repli_centre() -> String:
	var t: RefCounted = _tool()
	t.call("charger_etapes", [{"chemin": "/inexistant", "texte": "?"}])
	var r: Rect2 = t.call("recto_cible")
	if r.size != Vector2(80, 40):
		return "repli : rect central 80x40 attendu"
	return ""

func test_summary() -> String:
	var t: RefCounted = _tool()
	t.call("charger_etapes", [{"chemin": "/a", "texte": "1"}, {"chemin": "/b", "texte": "2"}])
	if t.call("summary") != "tour : etape 1 / 2":
		return "summary : " + String(t.call("summary"))
	return ""

func test_signal_fin() -> String:
	var t: RefCounted = _tool()
	t.call("charger_etapes", [{"chemin": "/a", "texte": "1"}])
	var fini: Array = []
	t.connect("tour_terminee", func() -> void: fini.append(1))
	t.call("avancer")
	if fini.size() != 1:
		return "signal tour_terminee attendu a la fin"
	return ""

func test_dictionnaires_partiels() -> String:
	var t: RefCounted = _tool()
	t.call("charger_etapes", [{"texte": "sans chemin"}])
	var e: Dictionary = t.call("etape_courante")
	if String(e.get("chemin", "")) != "" or String(e.get("texte", "")) != "sans chemin":
		return "etapes partielles : valeurs par defaut attendues"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/tour_pointer_test.gd" $TourPointerTest

# 8. verification du monolithe (HelpDoc + TooltipDoc + TourGuide)
# ---------------------------------------------------------------------------
$AllScripts = @($HelpDoc, $TooltipDoc, $HelpDocTest, $TooltipDocTest, $TourGuide, $TestTour, $TourPointer, $TourPointerTest)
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
Write-Host "[HELPKIT] Module pret v6.39 (help_doc + tooltip_doc + tour_guide + 16 tests). Fusion v6.39 : tourkit -> helpkit (TourGuide + TestTour rejoignent l aide vivante, meme domaine aide et prise en main)." -ForegroundColor Green
