# ============================================================================
#  v6.37 : fusion du monolithe prefs (accord de Jules) : meme domaine
#  preferences de l interface (themes, raccourcis et preferences generales,
#  tous persistes dans user://ia/ et appliques au demarrage). Contenu du
#  module et des tests conserve a l identique ; TOOLs et commande /prefs
#  inchanges. L ancien build_mandelkraft_prefs.ps1 doit etre SUPPRIME du
#  dossier generateur.
#  v6.33 : fusion du monolithe keybindkit (accord de Jules) : meme domaine
#  preferences de l interface (themes et raccourcis clavier, tous deux
#  persistes dans user://ia/ et appliques au demarrage). Contenu du module
#  et des tests conserve a l identique ; chemin de shortcut_hub.gd inchange :
#  TOOLs keybind_set et keybind_list, commande /keys inchanges. L ancien
#  build_mandelkraft_keybindkit.ps1 doit etre SUPPRIME du dossier generateur.
#  build_mandelkraft_themekit.ps1 - MONOLITHE THEMES DE L INTERFACE v6.22
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/ui/theme_manager.gd : ThemeManager (class_name, RefCounted) :
#     themes de l interface (feuille de route : ergonomie et prise en main
#     immediate pour un client commercial) :
#     * 3 themes integres en constantes : sombre (defaut), clair, contraste
#       (accessibilite) ; chaque theme porte fond, texte, accent, erreur, ok ;
#     * get_theme(nom) / list_themes / set_current / current_name ;
#     * apply(control, nom) : construit un Theme (couleurs de police Label /
#       Button, couleur par defaut RichTextLabel, fond Panel en StyleBoxFlat)
#       et l assigne au control passe en argument ;
#     * register_custom(nom, fond, texte, accent) : theme personnalise
#       (couleurs html #rrggbb validees), plafond 8, persiste dans
#       user://ia/themes.json en ecriture atomique (tmp puis rename),
#       rechargement via load_customs ;
#     * instance partagee static shared() (motif telemetry), aucun reseau :
#       testable headless.
#   - tests/theme_manager_test.gd : 8 tests headless (dossier isole nettoye).
#  branche dans l IDE par build_mandelkraft_servers.ps1 v6.22 (TOOL
#  theme_list) et par build_mandelkraft_ui.ps1 v6.22 (commande /theme,
#  element de menu 35, theme applique au demarrage depuis les preferences).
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

Write-Host "[THEMEKIT] installation du module themes + raccourcis + preferences v6.37..." -ForegroundColor Cyan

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
# 1. theme_manager.gd : themes de l interface (class_name ThemeManager)
# ---------------------------------------------------------------------------
$ThemeManager = @'
class_name ThemeManager
extends RefCounted
## ThemeManager : themes de l interface de l IDE.
##  - 3 themes integres : sombre (defaut), clair, contraste (accessibilite) ;
##    chaque theme porte nom, fond, texte, accent, erreur, ok ;
##  - get_theme(nom) / list_themes / set_current / current_name ;
##  - apply(control, nom) : construit un Theme et l assigne au control ;
##  - register_custom(nom, fond, texte, accent) : theme personnalise
##    (couleurs html validees), plafond 8, persiste dans user://ia/themes.json
##    en ecriture atomique (tmp puis rename), rechargeable via load_customs.
## typage strict, ascii, aucun reseau, aucun arbre de scene.

var custom_path: String = "user://ia/themes.json"
var theme_name: String = "sombre"

const MAX_CUSTOMS: int = 8

const THEMES: Array = [
	{"nom": "sombre", "fond": Color(0.12, 0.13, 0.16), "texte": Color(0.92, 0.93, 0.95), "accent": Color(0.30, 0.55, 0.95), "erreur": Color(0.90, 0.30, 0.30), "ok": Color(0.30, 0.78, 0.40)},
	{"nom": "clair", "fond": Color(0.94, 0.94, 0.94), "texte": Color(0.10, 0.10, 0.12), "accent": Color(0.15, 0.40, 0.85), "erreur": Color(0.80, 0.15, 0.15), "ok": Color(0.10, 0.55, 0.20)},
	{"nom": "contraste", "fond": Color(0.0, 0.0, 0.0), "texte": Color(1.0, 1.0, 1.0), "accent": Color(1.0, 0.85, 0.0), "erreur": Color(1.0, 0.25, 0.25), "ok": Color(0.20, 1.0, 0.40)}
]

var _customs: Dictionary = {}

static var _shared_inst: RefCounted = null

static func shared() -> RefCounted:
	if _shared_inst == null:
		_shared_inst = load("res://addons/mandelkrafter/ai/ui/theme_manager.gd").new()
	return _shared_inst

func _theme_by_name(nom: String) -> Dictionary:
	for t in THEMES:
		var d: Dictionary = t
		if String(d.get("nom", "")) == nom:
			return d
	return {}

func list_themes() -> Array:
	var out: Array = []
	for t in THEMES:
		out.append(String((t as Dictionary).get("nom", "")))
	for k in _customs:
		out.append(String(k))
	out.sort()
	return out

func get_theme(nom: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "theme": {}}
	if nom.is_empty():
		out["error"] = "nom de theme vide"
		return out
	var integre: Dictionary = _theme_by_name(nom)
	if not integre.is_empty():
		out["ok"] = true
		out["theme"] = integre.duplicate(true)
		return out
	if _customs.has(nom):
		out["ok"] = true
		out["theme"] = (_customs[nom] as Dictionary).duplicate(true)
		return out
	out["error"] = "theme inconnu : " + nom
	return out

func set_current(nom: String) -> Dictionary:
	var g: Dictionary = get_theme(nom)
	if bool(g.get("ok", false)):
		theme_name = nom
	return g

func current_name() -> String:
	return theme_name

func apply(control: Control, nom: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var g: Dictionary = get_theme(nom)
	if not bool(g.get("ok", false)):
		out["error"] = String(g.get("error", "theme introuvable"))
		return out
	if control == null:
		out["error"] = "control nul"
		return out
	var th: Dictionary = g["theme"]
	var theme_res: Theme = Theme.new()
	var fond: Color = th.get("fond", Color(0, 0, 0))
	var texte: Color = th.get("texte", Color(1, 1, 1))
	theme_res.set_color("font_color", "Label", texte)
	theme_res.set_color("font_color", "Button", texte)
	theme_res.set_color("default_color", "RichTextLabel", texte)
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = fond
	theme_res.set_stylebox("panel", "Panel", sb)
	control.theme = theme_res
	theme_name = nom
	out["ok"] = true
	return out

func register_custom(nom: String, fond: String, texte: String, accent: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	if nom.is_empty() or nom.length() > 24:
		out["error"] = "nom de theme personnalise vide ou trop long (24 maximum)"
		return out
	if not _theme_by_name(nom).is_empty():
		out["error"] = "nom reserve a un theme integre : " + nom
		return out
	if _customs.has(nom):
		out["error"] = "theme personnalise deja enregistre : " + nom
		return out
	if _customs.size() >= MAX_CUSTOMS:
		out["error"] = "plafond de themes personnalises atteint (" + str(MAX_CUSTOMS) + ")"
		return out
	if not Color.html_is_valid(fond) or not Color.html_is_valid(texte) or not Color.html_is_valid(accent):
		out["error"] = "couleur html invalide (format attendu #rrggbb)"
		return out
	_customs[nom] = {"nom": nom, "fond": Color(fond), "texte": Color(texte), "accent": Color(accent), "erreur": Color(0.9, 0.3, 0.3), "ok": Color(0.3, 0.8, 0.4)}
	var save: Dictionary = _save_customs()
	if not bool(save.get("ok", false)):
		_customs.erase(nom)
		out["error"] = String(save.get("error", "sauvegarde impossible"))
		return out
	out["ok"] = true
	return out

func load_customs() -> Dictionary:
	var out: Dictionary = {"ok": true, "error": "", "themes": 0}
	if not FileAccess.file_exists(custom_path):
		return out
	var f: FileAccess = FileAccess.open(custom_path, FileAccess.READ)
	if f == null:
		out["ok"] = false
		out["error"] = "lecture des themes personnalises impossible"
		return out
	var texte_lu: String = f.get_as_text()
	f.close()
	var data: Variant = JSON.parse_string(texte_lu)
	if typeof(data) != TYPE_ARRAY:
		out["ok"] = false
		out["error"] = "structure de themes personnalises invalide"
		return out
	_customs.clear()
	for e in (data as Array):
		var d: Dictionary = e if typeof(e) == TYPE_DICTIONARY else {}
		var nom: String = String(d.get("nom", ""))
		if nom.is_empty() or _customs.size() >= MAX_CUSTOMS:
			continue
		var fond_s: String = String(d.get("fond", "#000000"))
		var texte_s: String = String(d.get("texte", "#ffffff"))
		var accent_s: String = String(d.get("accent", "#0000ff"))
		if not Color.html_is_valid(fond_s) or not Color.html_is_valid(texte_s) or not Color.html_is_valid(accent_s):
			continue
		_customs[nom] = {"nom": nom, "fond": Color(fond_s), "texte": Color(texte_s), "accent": Color(accent_s), "erreur": Color(0.9, 0.3, 0.3), "ok": Color(0.3, 0.8, 0.4)}
	out["themes"] = _customs.size()
	return out

func _save_customs() -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var arr: Array = []
	for k in _customs:
		var d: Dictionary = (_customs[k] as Dictionary).duplicate(true)
		d["fond"] = (d.get("fond", Color(0, 0, 0)) as Color).to_html(false)
		d["texte"] = (d.get("texte", Color(0, 0, 0)) as Color).to_html(false)
		d["accent"] = (d.get("accent", Color(0, 0, 0)) as Color).to_html(false)
		arr.append(d)
	var dir: String = custom_path.get_base_dir()
	DirAccess.make_dir_recursive_absolute(dir)
	var tmp: String = custom_path + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		out["error"] = "ecriture temporaire impossible"
		return out
	f.store_string(JSON.stringify(arr, "\t"))
	f.close()
	var err: int = DirAccess.rename_absolute(tmp, custom_path)
	if err != OK:
		DirAccess.remove_absolute(tmp)
		out["error"] = "renomme atomique impossible (" + str(err) + ")"
		return out
	out["ok"] = true
	return out
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/ui/theme_manager.gd" $ThemeManager

# ---------------------------------------------------------------------------
# 2. tests/theme_manager_test.gd : 8 tests headless (dossier isole nettoye).
# ---------------------------------------------------------------------------
$ThemeManagerTest = @'
extends RefCounted
## tests de ThemeManager : themes integres, application a un control,
## themes personnalises, persistance atomique, plafonds. aucun reseau.

const TMP_DIR: String = "user://mk_themekit_test"

func _tm() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/ui/theme_manager.gd").new()

func _wipe() -> void:
	if DirAccess.dir_exists_absolute(TMP_DIR):
		var d: DirAccess = DirAccess.open(TMP_DIR)
		if d != null:
			for f in d.get_files():
				d.remove(String(f))
		DirAccess.remove_absolute(TMP_DIR)

func test_themes_integres() -> String:
	var t: RefCounted = _tm()
	var noms: Array = t.call("list_themes")
	if (noms as Array).size() != 3:
		return "3 themes integres attendus"
	if String(noms[0]) != "clair" or String(noms[1]) != "contraste" or String(noms[2]) != "sombre":
		return "liste triee clair, contraste, sombre attendue"
	if String(t.call("current_name")) != "sombre":
		return "theme par defaut attendu : sombre"
	return ""

func test_get_theme_inconnu() -> String:
	var t: RefCounted = _tm()
	var g: Dictionary = t.call("get_theme", "inexistant")
	if bool(g.get("ok", true)):
		return "un theme inconnu devrait echouer"
	if String(g.get("error", "")).is_empty():
		return "un message d erreur est attendu"
	var vide: Dictionary = t.call("get_theme", "")
	if bool(vide.get("ok", true)):
		return "un nom vide devrait echouer"
	return ""

func test_get_theme_sombre() -> String:
	var t: RefCounted = _tm()
	var g: Dictionary = t.call("get_theme", "sombre")
	if not bool(g.get("ok", false)):
		return "le theme sombre devrait etre trouve"
	var th: Dictionary = g.get("theme", {})
	if (th as Dictionary).is_empty():
		return "les couleurs du theme sombre sont attendues"
	var fond: Color = th.get("fond", Color(1, 1, 1))
	if not fond.is_equal_approx(Color(0.12, 0.13, 0.16)):
		return "fond du theme sombre inattendu"
	return ""

func test_apply_construit_theme() -> String:
	var t: RefCounted = _tm()
	var c: Control = Control.new()
	var r: Dictionary = t.call("apply", c, "clair")
	if not bool(r.get("ok", false)):
		return "application attendue ok : " + String(r.get("error", ""))
	if c.theme == null:
		return "un Theme devrait etre assigne au control"
	var coul: Color = c.theme.get_color("font_color", "Label")
	if not coul.is_equal_approx(Color(0.10, 0.10, 0.12)):
		return "couleur de police du theme clair inattendue"
	if String(t.call("current_name")) != "clair":
		return "le theme courant devrait passer a clair"
	c.free()
	var nul: Dictionary = t.call("apply", null, "clair")
	if bool(nul.get("ok", true)):
		return "un control nul devrait etre refuse"
	return ""

func test_register_custom_ok() -> String:
	_wipe()
	var t: RefCounted = _tm()
	t.set("custom_path", TMP_DIR + "/themes.json")
	var r: Dictionary = t.call("register_custom", "ocean", "#0a2a43", "#e8f4ff", "#39a0ed")
	if not bool(r.get("ok", false)):
		return "theme personnalise attendu ok : " + String(r.get("error", ""))
	var noms: Array = t.call("list_themes")
	if (noms as Array).size() != 4:
		return "4 themes attendus apres enregistrement"
	var g: Dictionary = t.call("get_theme", "ocean")
	if not bool(g.get("ok", false)):
		return "le theme ocean devrait etre retrouvable"
	_wipe()
	return ""

func test_register_custom_refus() -> String:
	_wipe()
	var t: RefCounted = _tm()
	t.set("custom_path", TMP_DIR + "/themes.json")
	t.call("register_custom", "ocean", "#0a2a43", "#e8f4ff", "#39a0ed")
	var dbl: Dictionary = t.call("register_custom", "ocean", "#112233", "#ffffff", "#0000ff")
	if bool(dbl.get("ok", true)):
		return "un doublon de theme personnalise devrait etre refuse"
	var reserve: Dictionary = t.call("register_custom", "sombre", "#112233", "#ffffff", "#0000ff")
	if bool(reserve.get("ok", true)):
		return "un nom de theme integre devrait etre refuse"
	var hex: Dictionary = t.call("register_custom", "mauvais", "zzzzzz", "#ffffff", "#0000ff")
	if bool(hex.get("ok", true)):
		return "une couleur html invalide devrait etre refusee"
	_wipe()
	return ""

func test_persistance_customs() -> String:
	_wipe()
	var t: RefCounted = _tm()
	var chemin: String = TMP_DIR + "/themes.json"
	t.set("custom_path", chemin)
	t.call("register_custom", "ocean", "#0a2a43", "#e8f4ff", "#39a0ed")
	var t2: RefCounted = _tm()
	t2.set("custom_path", chemin)
	var charg: Dictionary = t2.call("load_customs")
	if not bool(charg.get("ok", false)):
		return "rechargement attendu ok : " + String(charg.get("error", ""))
	if int(charg.get("themes", 0)) != 1:
		return "1 theme personnalise recharge attendu"
	var g: Dictionary = t2.call("get_theme", "ocean")
	if not bool(g.get("ok", false)):
		return "le theme ocean devrait survivre a la persistance"
	_wipe()
	return ""

func test_plafond_customs_et_shared() -> String:
	_wipe()
	var t: RefCounted = _tm()
	t.set("custom_path", TMP_DIR + "/themes.json")
	var i: int = 0
	while i < 8:
		var r: Dictionary = t.call("register_custom", "perso_" + str(i), "#101010", "#f0f0f0", "#ff8800")
		if not bool(r.get("ok", false)):
			return "les 8 premiers themes devraient passer : " + String(r.get("error", ""))
		i += 1
	var trop: Dictionary = t.call("register_custom", "perso_en_trop", "#101010", "#f0f0f0", "#ff8800")
	if bool(trop.get("ok", true)):
		return "le 9e theme personnalise devrait etre refuse (plafond 8)"
	var s1: RefCounted = t.call("shared")
	var s2: RefCounted = t.call("shared")
	if s1 != s2:
		return "shared() devrait retourner la meme instance"
	_wipe()
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/theme_manager_test.gd" $ThemeManagerTest

# ---------------------------------------------------------------------------
# 3. shortcut_hub.gd : raccourcis reassignables (class_name ShortcutHub)
# ---------------------------------------------------------------------------
$ShortcutHub = @'
class_name ShortcutHub
extends RefCounted
## ShortcutHub : raccourcis clavier de l IDE, reassignables avec refus de
## conflit et persistance. bind(action, raccourci) normalise le raccourci
## (modificateurs remis dans l ordre canonique Ctrl + Alt + Shift + Meta,
## touche unique valide), refuse tout conflit avec une autre action et
## remplace le raccourci si l action etait deja liee. persistance
## user://ia/keybinds.json atomique tmp/rename (fichier absent ou
## corrompu = defauts). ascii pur, typage strict, testable headless.

const NOM_MAX: int = 32
const FICHIER_DEFAUT: String = "user://ia/keybinds.json"

const MODIFICATEURS: Array = ["ctrl", "alt", "shift", "meta"]
const TOUCHE_NOMS: Array = ["enter", "space", "tab", "escape", "delete", "insert", "backspace", "home", "end", "pageup", "pagedown", "up", "down", "left", "right"]

const DEFAULT_BINDINGS: Dictionary = {
	"executer": "Ctrl+Enter",
	"sauver": "Ctrl+S",
	"tests": "Ctrl+T",
	"rechercher": "Ctrl+F",
	"annuler": "Ctrl+Z",
	"retablir": "Ctrl+Y"
}

var chemin_fichier: String = FICHIER_DEFAUT

var _bindings: Dictionary = {}

func _init() -> void:
	reset_defaults()
	load_user()

func _nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > NOM_MAX:
		return false
	for i: int in range(nom.length()):
		var c: int = nom.unicode_at(i)
		var est_chiffre: bool = c >= 48 and c <= 57
		var est_min: bool = c >= 97 and c <= 122
		var est_bas: bool = c == 95
		if not (est_chiffre or est_min or est_bas):
			return false
	return true

func _touche_valide(t: String) -> bool:
	if t.length() == 1:
		var c: int = t.unicode_at(0)
		return (c >= 97 and c <= 122) or (c >= 48 and c <= 57)
	if t.begins_with("f") and t.length() >= 2:
		var n: String = t.substr(1)
		if not n.is_valid_int():
			return false
		var v: int = int(n)
		return v >= 1 and v <= 12
	return TOUCHE_NOMS.has(t)

func _nom_touche(t: String) -> String:
	if t.length() == 1:
		return t.to_upper()
	if t.begins_with("f") and t.length() >= 2:
		return "F" + t.substr(1)
	var caps: Dictionary = {"enter": "Enter", "space": "Space", "tab": "Tab", "escape": "Escape", "delete": "Delete", "insert": "Insert", "backspace": "Backspace", "home": "Home", "end": "End", "pageup": "PageUp", "pagedown": "PageDown", "up": "Up", "down": "Down", "left": "Left", "right": "Right"}
	return String(caps.get(t, t))

func normalize(raccourci: String) -> Dictionary:
	## normalise "shift+ctrl+a" en "Ctrl+Shift+A" ; {ok, raccourci, error}.
	var out: Dictionary = {"ok": false, "raccourci": "", "error": ""}
	var parts: PackedStringArray = raccourci.strip_edges().to_lower().split("+")
	var mods: Dictionary = {}
	var touches: Array = []
	for p in parts:
		var frag: String = p.strip_edges()
		if frag == "":
			continue
		if MODIFICATEURS.has(frag):
			mods[frag] = true
		else:
			touches.append(frag)
	if touches.size() != 1:
		out["error"] = "exactement une touche attendue"
		return out
	if not _touche_valide(String(touches[0])):
		out["error"] = "touche inconnue : " + String(touches[0])
		return out
	var n: String = ""
	if mods.has("ctrl"):
		n += "Ctrl+"
	if mods.has("alt"):
		n += "Alt+"
	if mods.has("shift"):
		n += "Shift+"
	if mods.has("meta"):
		n += "Meta+"
	n += _nom_touche(String(touches[0]))
	out["ok"] = true
	out["raccourci"] = n
	return out

func _action_de(raccourci_normalise: String) -> String:
	for k in _bindings:
		if String(_bindings[k]) == raccourci_normalise:
			return String(k)
	return ""

func bind(action: String, raccourci: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "raccourci": ""}
	if not _nom_valide(action):
		out["error"] = "action invalide ([a-z0-9_] " + str(NOM_MAX) + " caracteres)"
		return out
	var n: Dictionary = normalize(raccourci)
	if not bool(n.get("ok", false)):
		out["error"] = String(n.get("error", ""))
		return out
	var r: String = String(n.get("raccourci", ""))
	var occupant: String = _action_de(r)
	if occupant != "" and occupant != action:
		out["error"] = "conflit : " + r + " est deja affecte a " + occupant
		return out
	_bindings[action] = r
	out["ok"] = true
	out["raccourci"] = r
	if not _save():
		out["error"] = "persistance impossible (binding actif en memoire)"
	return out

func unbind(action: String) -> bool:
	if not _bindings.has(action):
		return false
	_bindings.erase(action)
	return _save()

func binding(action: String) -> String:
	return String(_bindings.get(action, ""))

func has_binding(action: String) -> bool:
	return _bindings.has(action)

func conflit(raccourci: String) -> String:
	var n: Dictionary = normalize(raccourci)
	if not bool(n.get("ok", false)):
		return ""
	return _action_de(String(n.get("raccourci", "")))

func bindings() -> Dictionary:
	var out: Dictionary = {}
	var ks: Array = _bindings.keys()
	ks.sort()
	for k in ks:
		out[String(k)] = String(_bindings[k])
	return out

func reset_defaults() -> void:
	_bindings = {}
	for k in DEFAULT_BINDINGS:
		_bindings[String(k)] = String(DEFAULT_BINDINGS[k])

func load_user() -> void:
	## relit les raccourcis personnalises ; fichier absent ou corrompu =
	## defauts conserves (jamais de crash).
	if not FileAccess.file_exists(chemin_fichier):
		return
	var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
	if f == null:
		return
	var data: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(data) != TYPE_DICTIONARY:
		return
	for k in (data as Dictionary).keys():
		var action: String = String(k)
		var r: String = String((data as Dictionary)[k])
		if _nom_valide(action):
			var n: Dictionary = normalize(r)
			if bool(n.get("ok", false)):
				_bindings[action] = String(n.get("raccourci", ""))

func _save() -> bool:
	var parent: String = chemin_fichier.get_base_dir()
	if not DirAccess.dir_exists_absolute(parent):
		DirAccess.make_dir_recursive_absolute(parent)
	var tmp: String = chemin_fichier + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(_bindings))
	f.close()
	DirAccess.remove_absolute(chemin_fichier)
	return DirAccess.rename_absolute(tmp, chemin_fichier) == OK

func count() -> int:
	return _bindings.size()

func report() -> String:
	var lignes: Array = []
	var ks: Array = _bindings.keys()
	ks.sort()
	for k in ks:
		lignes.append(String(k) + " = " + String(_bindings[k]))
	return "raccourcis (" + str(_bindings.size()) + ") : " + ", ".join(lignes)
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/ui/shortcut_hub.gd" $ShortcutHub

# ---------------------------------------------------------------------------
# 4. tests/shortcut_hub_test.gd : 8 tests headless
# ---------------------------------------------------------------------------
$ShortcutHubTest = @'
extends RefCounted
## tests headless de ShortcutHub (keybindkit). dossier d essai
## user://mk_keybindkit_test/ nettoye recursivement.

const TMP: String = "user://mk_keybindkit_test"

func _rmpath(chemin: String) -> void:
	var d: DirAccess = DirAccess.open(chemin)
	if d == null:
		return
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		var plein: String = chemin + "/" + nom
		if d.current_is_dir():
			_rmpath(plein)
		else:
			d.remove(nom)
		nom = d.get_next()
	d.list_dir_end()
	DirAccess.remove_absolute(chemin)

func _wipe() -> void:
	_rmpath(TMP)
	DirAccess.make_dir_recursive_absolute(TMP)

func _sh() -> RefCounted:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/ui/shortcut_hub.gd").new()
	s.set("chemin_fichier", TMP + "/keybinds.json")
	s.call("reset_defaults")
	return s

func test_defauts() -> String:
	var s: RefCounted = _sh()
	if int(s.call("count")) != 6:
		return "6 raccourcis par defaut attendus"
	if String(s.call("binding", "executer")) != "Ctrl+Enter":
		return "le defaut executer devrait etre Ctrl+Enter"
	if String(s.call("binding", "sauver")) != "Ctrl+S":
		return "le defaut sauver devrait etre Ctrl+S"
	return ""

func test_normalisation() -> String:
	var s: RefCounted = _sh()
	var n: Dictionary = s.call("normalize", "shift+ctrl+a")
	if not bool(n.get("ok", false)):
		return "normalisation refusee : " + String(n.get("error", ""))
	if String(n.get("raccourci", "")) != "Ctrl+Shift+A":
		return "ordre canonique attendu Ctrl+Shift+A, obtenu : " + String(n.get("raccourci", ""))
	var n2: Dictionary = s.call("normalize", "F5")
	if String(n2.get("raccourci", "")) != "F5":
		return "F5 devrait rester F5"
	var n3: Dictionary = s.call("normalize", "ctrl+pageup")
	if String(n3.get("raccourci", "")) != "Ctrl+PageUp":
		return "PageUp devrait etre reconnu"
	return ""

func test_bind_et_replacement() -> String:
	var s: RefCounted = _sh()
	var r: Dictionary = s.call("bind", "exporter", "Ctrl+E")
	if not bool(r.get("ok", false)):
		return "bind refuse : " + String(r.get("error", ""))
	if String(s.call("binding", "exporter")) != "Ctrl+E":
		return "le binding devrait etre actif"
	var r2: Dictionary = s.call("bind", "exporter", "F6")
	if not bool(r2.get("ok", false)):
		return "re-binder la meme action devrait etre un remplacement"
	if String(s.call("binding", "exporter")) != "F6":
		return "le remplacement devrait etre pris en compte"
	var r3: Dictionary = s.call("bind", "autre_action", "Ctrl+E")
	if not bool(r3.get("ok", false)):
		return "l ancien raccourci libere par le remplacement devrait etre reprisable : " + String(r3.get("error", ""))
	return ""

func test_conflit_refuse() -> String:
	var s: RefCounted = _sh()
	var r: Dictionary = s.call("bind", "nouvelle_action", "Ctrl+S")
	if bool(r.get("ok", true)):
		return "le conflit avec sauver (Ctrl+S) devrait etre refuse"
	if not String(r.get("error", "")).contains("conflit"):
		return "le message devrait signaler le conflit : " + String(r.get("error", ""))
	if String(s.call("binding", "sauver")) != "Ctrl+S":
		return "le binding existant ne devrait pas etre modifie"
	if String(s.call("conflit", "Ctrl+S")) != "sauver":
		return "conflit() devrait rendre l action occupante"
	if String(s.call("conflit", "Ctrl+X")) != "":
		return "un raccourci libre ne devrait avoir aucun occupant"
	return ""

func test_gardes() -> String:
	var s: RefCounted = _sh()
	var r1: Dictionary = s.call("bind", "MAUVAIS Nom", "Ctrl+P")
	if bool(r1.get("ok", true)):
		return "une action invalide devrait etre refusee"
	var r2: Dictionary = s.call("bind", "action_ok", "ctrl+alt+shift+meta+x+y")
	if bool(r2.get("ok", true)):
		return "deux touches devraient etre refusees"
	var r3: Dictionary = s.call("bind", "action_ok", "ctrl+touche_zzz")
	if bool(r3.get("ok", true)):
		return "une touche inconnue devrait etre refusee"
	if not bool(s.call("unbind", "tests")):
		return "unbind devrait reussir"
	if bool(s.call("unbind", "tests")):
		return "unbind d une action deja deliee devrait echouer"
	if String(s.call("binding", "tests")) != "":
		return "l action deliee ne devrait plus avoir de raccourci"
	return ""

func test_persistence() -> String:
	_wipe()
	var s: RefCounted = _sh()
	s.call("bind", "exporter", "Ctrl+E")
	var s2: RefCounted = load("res://addons/mandelkrafter/ai/ui/shortcut_hub.gd").new()
	s2.set("chemin_fichier", TMP + "/keybinds.json")
	if String(s2.call("binding", "exporter")) != "Ctrl+E":
		return "le binding devrait survivre a un rechargement"
	if String(s2.call("binding", "sauver")) != "Ctrl+S":
		return "les defauts non personnalises devraient rester"
	return ""

func test_corrompu() -> String:
	_wipe()
	var s: RefCounted = _sh()
	s.call("bind", "exporter", "Ctrl+E")
	var f: FileAccess = FileAccess.open(TMP + "/keybinds.json", FileAccess.WRITE)
	f.store_string("pas du json ]]")
	f.close()
	var s2: RefCounted = load("res://addons/mandelkrafter/ai/ui/shortcut_hub.gd").new()
	s2.set("chemin_fichier", TMP + "/keybinds.json")
	if int(s2.call("count")) != 6:
		return "un fichier corrompu devrait laisser les defauts (6 raccourcis)"
	if String(s2.call("binding", "exporter")) != "Ctrl+Enter":
		return "un fichier corrompu devrait rendre le defaut executer"
	return ""

func test_report_et_liste() -> String:
	var s: RefCounted = _sh()
	s.call("bind", "exporter", "Ctrl+E")
	var b: Dictionary = s.call("bindings")
	if not b.has("exporter") or not b.has("executer"):
		return "bindings devrait inclure defauts et personnalisations"
	var ks: Array = b.keys()
	if String(ks[0]) != "annuler":
		return "bindings devrait etre trie par action"
	var rep: String = String(s.call("report"))
	if not rep.contains("exporter = Ctrl+E"):
		return "le report devrait lister les raccourcis"
	s.call("reset_defaults")
	if String(s.call("binding", "exporter")) != "Ctrl+Enter":
		return "reset_defaults devrait restaurer les defauts"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/shortcut_hub_test.gd" $ShortcutHubTest
# ---------------------------------------------------------------------------
# 5. PrefsKit (addons/mandelkrafter/ai/core/prefs_kit.gd)
#    class_name extends RefCounted (pas un autoload). typage strict, ascii,
#    tabs. le chemin du fichier est une variable surchargeable pour les
#    tests (aucun disque reel en test).
# ---------------------------------------------------------------------------
$PrefsKit = @'
class_name PrefsKit
extends RefCounted
## PrefsKit : preferences persistantes de l IDE + estimations de duree.
##  - fichier user://ia/preferences.cfg (ConfigFile, section
##    [preferences]) : taille_police (10-28), tts_active (bool),
##    mode_perf (eco | equilibre | performance), tours_defaut (10-15250),
##    theme (sombre | clair | contraste, nouveaute v6.22).
##    les valeurs sont validees et bornees a chaque lecture / ecriture ;
##    un fichier absent ou corrompu retombe sur les valeurs par defaut
##    (aucun blocage du developpement).
##  - record_turn(duree_s) : memorise la duree d une tache (les 10
##    dernieres mesures seulement).
##  - estimate() : {min, max, moyenne, echantillons} en secondes pour la
##    barre d etat de l interface.
## le chemin du fichier est une variable surchargeable pour les tests.
## typage strict, ascii.

var cfg_path: String = "user://ia/preferences.cfg"
var _durations: PackedFloat64Array = PackedFloat64Array()

const MAX_SAMPLES: int = 10
const DEFAULTS: Dictionary = {"taille_police": 14, "tts_active": false, "mode_perf": "equilibre", "tours_defaut": 60, "theme": "sombre"}

func load_prefs() -> Dictionary:
	var out: Dictionary = {}
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(cfg_path) != OK:
		for k in DEFAULTS:
			out[String(k)] = DEFAULTS[k]
		return out
	for k in DEFAULTS:
		var key: String = String(k)
		out[key] = cfg.get_value("preferences", key, DEFAULTS[key])
	return _validated(out)

func save_prefs(prefs: Dictionary) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var v: Dictionary = _validated(prefs)
	var cfg: ConfigFile = ConfigFile.new()
	for k in v:
		cfg.set_value("preferences", String(k), v[k])
	var err: int = cfg.save(cfg_path)
	if err != OK:
		out["error"] = "sauvegarde des preferences impossible (" + str(err) + ")"
		return out
	out["ok"] = true
	return out

func _validated(prefs: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k in DEFAULTS:
		var key: String = String(k)
		var val: Variant = prefs.get(key, DEFAULTS[key])
		if key == "taille_police":
			out[key] = clampi(int(val), 10, 28)
		elif key == "tours_defaut":
			out[key] = clampi(int(val), 10, 15250)
		elif key == "tts_active":
			out[key] = bool(val)
		elif key == "mode_perf":
			var m: String = String(val).to_lower()
			if m != "eco" and m != "equilibre" and m != "performance":
				m = "equilibre"
			out[key] = m
		elif key == "theme":
			var th: String = String(val).to_lower()
			if th != "sombre" and th != "clair" and th != "contraste":
				th = "sombre"
			out[key] = th
	return out

func record_turn(duree_s: float) -> void:
	_durations.append(maxf(0.0, duree_s))
	while _durations.size() > MAX_SAMPLES:
		_durations.remove_at(0)

func estimate() -> Dictionary:
	var out: Dictionary = {"min": 0.0, "max": 0.0, "moyenne": 0.0, "echantillons": _durations.size()}
	if _durations.is_empty():
		return out
	var mn: float = _durations[0]
	var mx: float = _durations[0]
	var total: float = 0.0
	for d in _durations:
		var dv: float = float(d)
		if dv < mn:
			mn = dv
		if dv > mx:
			mx = dv
		total += dv
	out["min"] = mn
	out["max"] = mx
	out["moyenne"] = total / float(_durations.size())
	return out
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/prefs_kit.gd" $PrefsKit

# ---------------------------------------------------------------------------
# 6. tests/prefs_kit_test.gd : 4 tests headless (aucun autoload, fichier
#    temporaire user:// nettoye).
# ---------------------------------------------------------------------------
$PrefsKitTest = @'
extends RefCounted
## tests de PrefsKit : valeurs par defaut, aller-retour de sauvegarde,
## bornage des valeurs, estimations min / max / moyenne. aucun reseau.

const TMP_CFG: String = "user://tmp_prefs_test.cfg"

func _fresh() -> RefCounted:
	var p: RefCounted = load("res://addons/mandelkrafter/ai/core/prefs_kit.gd").new()
	p.set("cfg_path", TMP_CFG)
	return p

func _clean() -> void:
	DirAccess.remove_absolute(TMP_CFG)

func test_defauts_sans_fichier() -> String:
	_clean()
	var p: RefCounted = _fresh()
	var r: Dictionary = p.call("load_prefs")
	_clean()
	if int(r.get("taille_police", 0)) != 14:
		return "taille de police par defaut attendue : 14"
	if int(r.get("tours_defaut", 0)) != 60:
		return "tours par defaut attendus : 60"
	if String(r.get("mode_perf", "")) != "equilibre":
		return "mode perf par defaut attendu : equilibre"
	if bool(r.get("tts_active", true)):
		return "tts desactive par defaut"
	if String(r.get("theme", "")) != "sombre":
		return "theme par defaut attendu : sombre"
	return ""

func test_sauvegarde_lecture() -> String:
	_clean()
	var p: RefCounted = _fresh()
	var s: Dictionary = p.call("save_prefs", {"taille_police": 18, "tours_defaut": 120, "mode_perf": "eco", "tts_active": true})
	if not bool(s.get("ok", false)):
		_clean()
		return "sauvegarde attendue ok : " + String(s.get("error", ""))
	var p2: RefCounted = _fresh()
	var r: Dictionary = p2.call("load_prefs")
	_clean()
	if int(r.get("taille_police", 0)) != 18 or int(r.get("tours_defaut", 0)) != 120:
		return "les valeurs sauvegardees devraient etre relues"
	if String(r.get("mode_perf", "")) != "eco" or not bool(r.get("tts_active", false)):
		return "mode perf et tts sauvegardes devraient etre relus"
	return ""

func test_bornage_valeurs() -> String:
	var p: RefCounted = _fresh()
	var r: Dictionary = p.call("_validated", {"taille_police": 99, "tours_defaut": 99999, "mode_perf": "inconnu", "theme": "arc-en-ciel"})
	if int(r.get("taille_police", 0)) != 28:
		return "la taille de police devrait etre bornee a 28"
	if int(r.get("tours_defaut", 0)) != 15250:
		return "les tours devraient etre bornes a 15250"
	if String(r.get("mode_perf", "")) != "equilibre":
		return "un mode perf inconnu devrait retomber sur equilibre"
	if String(r.get("theme", "")) != "sombre":
		return "un theme inconnu devrait retomber sur sombre"
	return ""

func test_estimations() -> String:
	var p: RefCounted = _fresh()
	var vide: Dictionary = p.call("estimate")
	if int(vide.get("echantillons", 1)) != 0:
		return "aucun echantillon attendu au depart"
	p.call("record_turn", 10.0)
	p.call("record_turn", 30.0)
	p.call("record_turn", 20.0)
	var e: Dictionary = p.call("estimate")
	_clean()
	if float(e.get("min", -1.0)) != 10.0 or float(e.get("max", -1.0)) != 30.0:
		return "min 10 et max 30 attendus, obtenu : " + str(e)
	if float(e.get("moyenne", -1.0)) != 20.0:
		return "moyenne 20 attendue, obtenu : " + str(e)
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/prefs_kit_test.gd" $PrefsKitTest
# ---------------------------------------------------------------------------
# 7. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($ThemeManager, $ThemeManagerTest, $ShortcutHub, $ShortcutHubTest, $PrefsKit, $PrefsKitTest)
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
        Write-Host "ERREUR : operateur walrus := detecte (interdit, typage strict)." -ForegroundColor Red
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
Write-Host "[THEMEKIT] modules themes + raccourcis + preferences v6.37 installes et verifies (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[THEMEKIT] branchements : TOOL theme_list (servers v6.22), TOOLs keybind_set et keybind_list (servers v6.29), commandes /theme (ui v6.22) et /keys (ui v6.29)." -ForegroundColor Green
