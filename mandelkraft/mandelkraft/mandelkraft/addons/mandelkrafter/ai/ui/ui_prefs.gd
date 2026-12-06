class_name UiPrefs
extends RefCounted
## UiPrefs : preferences de l interface persistees dans
## user://ia/ui_prefs.json (dimensions de fenetre, panneau ouvert,
## langue, theme). set_pref/get_pref typees (bool, int, float, String),
## save_prefs/load_prefs, plafond MAX_CLES cles, cles bornees
## ([a-z0-9_]). ascii pur, typage strict, tabs, aucun reseau :
## testable headless.

const CHEMIN: String = "user://ia/ui_prefs.json"
const MAX_CLES: int = 64
const CLE_MAX: int = 32

var _valeurs: Dictionary = {}

func _cle_valide(cle: String) -> bool:
	if cle.length() < 1 or cle.length() > CLE_MAX:
		return false
	for i: int in range(cle.length()):
		var c: int = cle.unicode_at(i)
		var est_chiffre: bool = c >= 48 and c <= 57
		var est_min: bool = c >= 97 and c <= 122
		var est_soul: bool = c == 95
		if not (est_chiffre or est_min or est_soul):
			return false
	return true

func set_pref(cle: String, valeur: Variant) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	if not _cle_valide(cle):
		out["error"] = "cle invalide ([a-z0-9_] " + str(CLE_MAX) + " caracteres max)"
		return out
	var t: int = typeof(valeur)
	if t != TYPE_BOOL and t != TYPE_INT and t != TYPE_FLOAT and t != TYPE_STRING:
		out["error"] = "type non persistable (bool, int, float ou String attendu)"
		return out
	if _valeurs.size() >= MAX_CLES and not _valeurs.has(cle):
		out["error"] = "plafond de cles atteint (" + str(MAX_CLES) + ")"
		return out
	_valeurs[cle] = valeur
	out["ok"] = true
	return out

func get_pref(cle: String, defaut: Variant = null) -> Variant:
	if _valeurs.has(cle):
		return _valeurs[cle]
	return defaut

func save_prefs() -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "cles": 0}
	var dir: DirAccess = DirAccess.open("user://")
	if dir != null and not dir.dir_exists("ia"):
		dir.make_dir("ia")
	var f: FileAccess = FileAccess.open(CHEMIN, FileAccess.WRITE)
	if f == null:
		out["error"] = "ecriture impossible : " + CHEMIN
		return out
	f.store_string(JSON.stringify(_valeurs))
	f.close()
	out["ok"] = true
	out["cles"] = _valeurs.size()
	return out

func load_prefs() -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "cles": 0}
	if not FileAccess.file_exists(CHEMIN):
		out["error"] = "aucune preference sauvegardee"
		return out
	var f: FileAccess = FileAccess.open(CHEMIN, FileAccess.READ)
	if f == null:
		out["error"] = "lecture impossible : " + CHEMIN
		return out
	var donnees: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(donnees) != TYPE_DICTIONARY:
		out["error"] = "fichier de preferences corrompu"
		return out
	_valeurs = donnees as Dictionary
	out["ok"] = true
	out["cles"] = _valeurs.size()
	return out

func count() -> int:
	return _valeurs.size()

func clear_prefs() -> void:
	_valeurs.clear()
