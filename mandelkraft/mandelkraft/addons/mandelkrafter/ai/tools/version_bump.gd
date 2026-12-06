# addons/mandelkrafter/ai/tools/version_bump.gd - classe VersionBump - Kit 198 versionbumpkit - lot 20 - FINALISATION - v6-63
# increment de version : semver parse et incremente majeur, mineur ou
# patch, historique des bumps plafonne, persistance.
class_name VersionBump
extends RefCounted
const PLAFOND: int = 64
var chemin_fichier: String = "user://ia/versionbumpkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_versionbump_bump(args: Dictionary) -> Dictionary:
	var version: String = str(args.get("version", "")).strip_edges()
	var niveau: String = str(args.get("niveau", "")).strip_edges().to_lower()
	if version == "" or (niveau != "majeur" and niveau != "mineur" and niveau != "patch"):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "args attendus : version=<semver>;niveau=majeur|mineur|patch"}
	var parties: PackedStringArray = version.split(".")
	if parties.size() != 3:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "semver attendu : majeur.mineur.patch"}
	var majeur: int = int(parties[0])
	var mineur: int = int(parties[1])
	var patch: int = int(parties[2])
	if niveau == "majeur":
		majeur += 1
		mineur = 0
		patch = 0
	elif niveau == "mineur":
		mineur += 1
		patch = 0
	else:
		patch += 1
	var nouvelle: String = str(majeur) + "." + str(mineur) + "." + str(patch)
	if entrees.size() >= PLAFOND:
		entrees.pop_at(0)
	entrees.append({"date": _horodatage(), "avant": version, "apres": nouvelle})
	_sauver()
	return {"ok": true, "resultat": version + " -> " + nouvelle, "error": ""}
func detail_rapport() -> String:
	return "bumps : " + str(entrees.size()) + "/" + str(PLAFOND)
func _t_versionbump_history(args: Dictionary) -> Dictionary:
	var limite: int = clampi(int(args.get("limite", 20)), 1, 100)
	var parties: Array = []
	var i: int = maxi(0, entrees.size() - limite)
	while i < entrees.size():
		parties.append(str(i + 1) + ". " + str(entrees[i]))
		i += 1
	if parties.is_empty(): return {"ok": true, "resultat": "(vide)", "error": ""}
	return {"ok": true, "resultat": "\n".join(parties), "error": ""}
const ACTIONS: Array = ["versionbump_bump", "versionbump_history", "aide", "reset", "version"]
const METHODS: Dictionary = {"versionbump_bump": "_t_versionbump_bump", "versionbump_history": "_t_versionbump_history", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "versionbumpkit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["versionbump_bump", "versionbump_history", "aide", "reset"])
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"
func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
	return r
func rapport() -> String:
	var lignes: Array = []
	lignes.append("VersionBump v6-63")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if chemin_surcharge != "":
		chemin_fichier = chemin_surcharge
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()
func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func _horodatage() -> String:
	if horloge.is_valid(): return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	if chemin_fichier == "":
		return
	if not FileAccess.file_exists(chemin_fichier):
		return
	var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
	if f == null:
		return
	var texte: String = f.get_as_text()
	f.close()
	var donnees: Variant = JSON.parse_string(texte)
	if typeof(donnees) != TYPE_DICTIONARY:
		return
	var d: Dictionary = donnees
	if d.has("config") and typeof(d["config"]) == TYPE_DICTIONARY:
		config = d["config"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
func _sauver() -> bool:
	if chemin_fichier == "": return true
	var donnees: Dictionary = {"config": config, "entrees": entrees}
	var texte: String = JSON.stringify(donnees)
	var dossier: String = chemin_fichier.get_base_dir()
	if dossier != "" and not DirAccess.dir_exists_absolute(dossier):
		DirAccess.make_dir_recursive_absolute(dossier)
	var tmp: String = chemin_fichier + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: return false
	f.store_string(texte)
	f.close()
	if FileAccess.file_exists(chemin_fichier):
		DirAccess.remove_absolute(chemin_fichier)
	return DirAccess.rename_absolute(tmp, chemin_fichier) == OK
func self_test() -> String:
	var plan: Array = [[{"version": "1.2.3", "niveau": "patch", "action": "versionbump_bump"}, false], [{"action": "versionbump_history"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)):
		return "action inconnue acceptee"
	return ""
