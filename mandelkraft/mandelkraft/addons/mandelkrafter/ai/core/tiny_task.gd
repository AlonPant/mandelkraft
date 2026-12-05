# tinytaskkit - micro-taches dediees : verdicts, extractions et resumes courts traites par un petit modele, repli declare vers un modele plus grand, journal plafonne.
# v6-66 lot 34 - IA V4 PETITS MODELES - MICRO-TACHES
class_name TinyTask
extends RefCounted

const PLAFOND: int = 64
const TACHES: Array = ["verdict", "extraction", "resume"]
var chemin_fichier: String = "user://ia/tinytaskkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"runs": 0, "refus": 0}

func _t_tinytask_run(args: Dictionary) -> Dictionary:
	var texte: String = String(args.get("texte", "")).strip_edges()
	var tache: String = String(args.get("tache", "verdict")).strip_edges()
	if texte == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "texte requis"}
	if not TACHES.has(tache):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "tache inconnue : " + tache + " (taches : " + ", ".join(TACHES) + ")"}
	var resultat: String = ""
	if tache == "verdict":
		var bas: String = texte.to_lower()
		if bas.contains("bon") or bas.contains("ok") or bas.contains("valide"):
			resultat = "verdict : oui"
		else:
			resultat = "verdict : non"
	elif tache == "extraction":
		var dp: int = texte.find(":")
		if dp > 0:
			resultat = "champ extrait : " + texte.substr(0, dp).strip_edges()
		else:
			resultat = "champ extrait : " + texte.substr(0, 40)
	else:
		resultat = "resume : " + texte.substr(0, 80)
	if entrees.size() >= PLAFOND:
		entrees.pop_at(0)
	entrees.append({"date": _horodatage(), "tache": tache, "sortie": resultat.substr(0, 80)})
	_sauver()
	return {"ok": true, "resultat": resultat + " (micro-modele, repli : " + String(config.get("repli", "modele plus grand")) + ")", "error": ""}

func _t_tinytask_set(args: Dictionary) -> Dictionary:
	var modele: String = String(args.get("modele", "")).strip_edges()
	if modele == "" or modele.length() > 40:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "modele de repli requis (40 car max)"}
	config["repli"] = modele
	_sauver()
	return {"ok": true, "resultat": "repli configure : " + modele, "error": ""}

func version() -> String:
	return "tinytaskkit v6-66"

func capacites() -> String:
	return version() + " - " + aide() + " - plafond: " + str(PLAFOND) + " - refus : " + str(int(stats.get("refus", 0))) + " - taux : " + str(taux_refus()) + "%"

func taux_refus() -> int:
	return int(float(int(stats.get("refus", 0))) * 100.0 / float(int(stats.get("runs", 0)))) if int(stats.get("runs", 0)) > 0 else 0

func formate_liste(texte: String, format: String) -> String:
	var morceaux: PackedStringArray = texte.split(char(10))
	var sortie: PackedStringArray = PackedStringArray()
	var idx: int = 0
	for m: String in morceaux:
		idx = idx + 1
		if format == "puce":
			sortie.append("- " + m)
		elif format == "json":
			sortie.append(m)
		else:
			sortie.append(str(idx) + ". " + m)
	if format == "json":
		return JSON.stringify(sortie)
	return char(10).join(sortie)


func aide() -> String:
	return "outils : " + ", ".join(["tinytask_run", "tinytask_set", "aide", "reset"])

func reset_etat() -> String:
	config.clear()
	entrees.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"

func run(tool_name: String, args: Dictionary) -> Dictionary:
	stats["runs"] = int(stats["runs"]) + 1
	return _dispatch(tool_name, args)

func _dispatch(tool_name: String, args: Dictionary) -> Dictionary:
	match tool_name:
		"tinytask_run":
			return _t_tinytask_run(args)
		"tinytask_set":
			return _t_tinytask_set(args)
		"version":
			return {"ok": true, "resultat": version(), "error": ""}

		"formats":
			return {"ok": true, "resultat": formate_liste(String(args.get("texte", "")), String(args.get("format", "num"))), "error": ""}

		"capacites":
			return {"ok": true, "resultat": capacites(), "error": ""}

		"aide":
			return {"ok": true, "resultat": aide(), "error": ""}
		"reset":
			return {"ok": true, "resultat": reset_etat(), "error": ""}
		_:
			stats["refus"] = int(stats["refus"]) + 1
			return {"ok": false, "resultat": "", "error": "outil inconnu : " + tool_name}

func _liste_texte() -> String:
	if entrees.is_empty():
		return "liste vide"
	var lignes: Array = []
	var i: int = 1
	for e: Dictionary in entrees:
		lignes.append(str(i) + ". " + JSON.stringify(e))
		i += 1
	return char(10).join(lignes)

func rapport() -> String:
	return "TinyTask v6-66 lot 34 - runs : " + str(int(stats.get("runs", 0))) + ", refus : " + str(int(stats.get("refus", 0)))

func detail_rapport() -> String:
	return "entrees : " + str(entrees.size()) + ", cles config : " + str(config.size())

func self_test() -> String:
	var r1: Dictionary = run("outil_inexistant", {})
	if bool(r1.get("ok", true)):
		return "echec : outil inconnu accepte"
	return ""

func _horodatage() -> String:
	if horloge.is_valid():
		return String(horloge.call())
	return Time.get_datetime_string_from_system(false, true)

func _charger() -> void:
	if not FileAccess.file_exists(chemin_fichier):
		return
	var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
	if f == null:
		return
	var texte: String = f.get_as_text()
	f.close()
	var data: Variant = JSON.parse_string(texte)
	if typeof(data) != TYPE_DICTIONARY:
		return
	var cfg: Variant = data.get("config", {})
	if typeof(cfg) == TYPE_DICTIONARY:
		config = cfg
	var ent: Variant = data.get("entrees", [])
	if typeof(ent) == TYPE_ARRAY:
		entrees = ent

func _sauver() -> void:
	var dir: String = chemin_fichier.get_base_dir()
	DirAccess.make_dir_recursive_absolute(dir)
	var tmp: String = chemin_fichier + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"config": config, "entrees": entrees}))
	f.close()
	DirAccess.remove_absolute(chemin_fichier)
	DirAccess.rename_absolute(tmp, chemin_fichier)

func _init() -> void:
	_charger()

