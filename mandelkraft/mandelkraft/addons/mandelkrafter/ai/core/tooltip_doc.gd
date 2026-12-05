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
		var t: String = str(d.get(langue, ""))
		if t.is_empty():
			t = str(d.get("fr", d.get("en", "")))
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
	var t: String = texte_pour(str(racine.get_path()))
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
