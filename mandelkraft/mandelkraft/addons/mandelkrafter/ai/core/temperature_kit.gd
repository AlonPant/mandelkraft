# temperaturekit - profils de temperature : presets documentes (code, brainstorm, rapport), profils personnalises bornes, top_p coherent, plafonds.
# v6-66 lot 34 - IA V4 PETITS MODELES - TEMPERATURE
class_name TemperatureKit
extends RefCounted

const PLAFOND: int = 16
const PRESETS: Dictionary = {"code": 0.2, "brainstorm": 0.9, "rapport": 0.4}
var chemin_fichier: String = "user://ia/temperaturekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"runs": 0, "refus": 0}

func _t_temperature_set(args: Dictionary) -> Dictionary:
	var profil: String = str(args.get("profil", "")).strip_edges()
	if profil == "" or profil.length() > 24:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "profil requis (24 car max)"}
	var temperature: float = clampf(float(args.get("temperature", 0.2)), 0.0, 2.0)
	var profils: Dictionary = config.get("profils", {})
	profils[profil] = temperature
	config["profils"] = profils
	_sauver()
	return {"ok": true, "resultat": "profil : " + profil + " (temperature " + str(temperature) + ", top_p " + str(clampf(1.0 - temperature / 4.0, 0.1, 1.0)) + ")", "error": ""}

func _t_temperature_profile(args: Dictionary) -> Dictionary:
	var profil: String = str(args.get("profil", "")).strip_edges()
	if profil == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "profil requis"}
	var profils: Dictionary = config.get("profils", {})
	if profils.has(profil):
		return {"ok": true, "resultat": "profil " + profil + " : temperature " + str(float(profils[profil])), "error": ""}
	if PRESETS.has(profil):
		return {"ok": true, "resultat": "profil " + profil + " : preset " + str(float(PRESETS[profil])), "error": ""}
	return {"ok": true, "resultat": "profil inconnu : " + profil + " (presets : " + ", ".join(PRESETS.keys()) + ")", "error": ""}

func version() -> String:
	return "temperaturekit v6-66"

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
	return "outils : " + ", ".join(["temperature_set", "temperature_profile", "aide", "reset"])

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
		"temperature_set":
			return _t_temperature_set(args)
		"temperature_profile":
			return _t_temperature_profile(args)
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
	return "TemperatureKit v6-66 lot 34 - runs : " + str(int(stats.get("runs", 0))) + ", refus : " + str(int(stats.get("refus", 0)))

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

