# formatlockkit - verrou de format : gabarit verrouille par contexte, ecart detecte et signale, re-prompt structure plafonne, statistiques d ecarts.
# v6-66 lot 34 - IA V4 PETITS MODELES - FORMAT
class_name FormatLock
extends RefCounted

const PLAFOND: int = 32
const CONTEXTES: Array = ["verdict", "tool", "rapport"]
var chemin_fichier: String = "user://ia/formatlockkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"runs": 0, "refus": 0}

func _t_formatlock_set(args: Dictionary) -> Dictionary:
	var contexte: String = str(args.get("contexte", "")).strip_edges()
	var gabarit: String = str(args.get("gabarit", "")).strip_edges()
	if not CONTEXTES.has(contexte):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "contexte inconnu : " + contexte + " (contextes : " + ", ".join(CONTEXTES) + ")"}
	if gabarit == "" or gabarit.length() > 40:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "gabarit requis (40 car max)"}
	var gabarits: Dictionary = config.get("gabarits", {})
	gabarits[contexte] = gabarit
	config["gabarits"] = gabarits
	_sauver()
	return {"ok": true, "resultat": "gabarit verrouille (" + contexte + ") : " + gabarit, "error": ""}

func _t_formatlock_check(args: Dictionary) -> Dictionary:
	var contexte: String = str(args.get("contexte", "")).strip_edges()
	var texte: String = str(args.get("texte", ""))
	if not CONTEXTES.has(contexte):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "contexte inconnu : " + contexte}
	var gabarits: Dictionary = config.get("gabarits", {})
	if not gabarits.has(contexte):
		return {"ok": true, "resultat": "aucun gabarit verrouille pour : " + contexte, "error": ""}
	var attendu: String = str(gabarits[contexte])
	if texte.strip_edges() == attendu:
		return {"ok": true, "resultat": "conforme au gabarit verrouille", "error": ""}
	config["ecarts"] = int(config.get("ecarts", 0)) + 1
	_sauver()
	return {"ok": true, "resultat": "ecart de format : attendu [" + attendu + "], recu [" + texte.substr(0, 40) + "] - re-prompt structure plafonne", "error": ""}

func version() -> String:
	return "formatlockkit v6-66"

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
	return "outils : " + ", ".join(["formatlock_set", "formatlock_check", "aide", "reset"])

func reset_etat() -> String:
	config.clear()
	entrees.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"

func run(tool_name: String, args: Dictionary) -> Dictionary:
	if tool_name.contains(";"):
		var inline_args: PackedStringArray = tool_name.split(";", true)
		tool_name = inline_args[0].strip_edges()
		for idw in range(1, inline_args.size()):
			var paire: PackedStringArray = inline_args[idw].split("=", true, 1)
			if paire.size() == 2 and not args.has(paire[0]):
				args[paire[0]] = paire[1]
	stats["runs"] = int(stats["runs"]) + 1
	return _dispatch(tool_name, args)

func _dispatch(tool_name: String, args: Dictionary) -> Dictionary:
	match tool_name:
		"formatlock_set":
			return _t_formatlock_set(args)
		"formatlock_check":
			return _t_formatlock_check(args)
		"version":
			return {"ok": true, "resultat": version(), "error": ""}

		"formats":
			return {"ok": true, "resultat": formate_liste(str(args.get("texte", "")), str(args.get("format", "num"))), "error": ""}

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
	return "FormatLock v6-66 lot 34 - runs : " + str(int(stats.get("runs", 0))) + ", refus : " + str(int(stats.get("refus", 0)))

func detail_rapport() -> String:
	return "entrees : " + str(entrees.size()) + ", cles config : " + str(config.size())

func self_test() -> String:
	var r1: Dictionary = run("outil_inexistant", {})
	if bool(r1.get("ok", true)):
		return "echec : outil inconnu accepte"
	return ""

func _horodatage() -> String:
	if horloge.is_valid():
		return str(horloge.call())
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

