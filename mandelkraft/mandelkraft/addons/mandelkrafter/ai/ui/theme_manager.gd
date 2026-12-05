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
		if str(d.get("nom", "")) == nom:
			return d
	return {}

func list_themes() -> Array:
	var out: Array = []
	for t in THEMES:
		out.append(str((t as Dictionary).get("nom", "")))
	for k in _customs:
		out.append(str(k))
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
		out["error"] = str(g.get("error", "theme introuvable"))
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
		out["error"] = str(save.get("error", "sauvegarde impossible"))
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
		var nom: String = str(d.get("nom", ""))
		if nom.is_empty() or _customs.size() >= MAX_CUSTOMS:
			continue
		var fond_s: String = str(d.get("fond", "#000000"))
		var texte_s: String = str(d.get("texte", "#ffffff"))
		var accent_s: String = str(d.get("accent", "#0000ff"))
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
