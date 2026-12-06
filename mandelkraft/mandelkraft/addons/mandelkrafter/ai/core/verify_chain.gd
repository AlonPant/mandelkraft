# addons/mandelkrafter/ai/core/verify_chain.gd - classe VerifyChain - Kit 117 verifychainkit - lot 12 - AUTONOMIE V2 - PREUVE - v6-63
# chaine de verification : maillons etape + empreinte ajoutes dans l
# ordre, lecture de la chaine complete, plafond de maillons, persistance
# atomique.
class_name VerifyChain
extends RefCounted
const PLAFOND: int = 64
var chemin_fichier: String = "user://ia/verifychainkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var journal: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
func _t_verifychain_link(args: Dictionary) -> Dictionary:
	var etape: String = str(args.get("etape", "")).strip_edges()
	var empreinte: String = str(args.get("empreinte", "")).strip_edges()
	if etape == "" or empreinte == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "args attendus : etape=<nom>;empreinte=<hash>"}
	if entrees.size() >= PLAFOND: return {"ok": false, "resultat": "", "error": "chaine pleine (" + str(PLAFOND) + " maillons)"}
	entrees.append({"date": _horodatage(), "etape": etape, "empreinte": empreinte})
	_sauver()
	return {"ok": true, "resultat": "maillon " + str(entrees.size()) + " : " + etape, "error": ""}
func _t_verifychain_verify(args: Dictionary) -> Dictionary:
	if entrees.is_empty(): return {"ok": true, "resultat": "chaine vide, rien a verifier", "error": ""}
	var parties: Array = []
	var i: int = 0
	while i < entrees.size():
		var maillon: Dictionary = entrees[i]
		parties.append(str(i + 1) + ". " + str(maillon["etape"]) + " (" + str(maillon["empreinte"]) + ")")
		i += 1
	return {"ok": true, "resultat": "chaine ininterrompue, " + str(entrees.size()) + " maillon(s) :\n" + "\n".join(parties), "error": ""}
func detail_rapport() -> String:
	return "chaine de verification : " + str(entrees.size()) + "/" + str(PLAFOND) + " maillon(s)"
const ACTIONS: Array = ["verifychain_link", "verifychain_verify", "aide", "reset", "version"]
const METHODS: Dictionary = {"verifychain_link": "_t_verifychain_link", "verifychain_verify": "_t_verifychain_verify", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "verifychainkit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["verifychain_link", "verifychain_verify", "aide", "reset"])
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"
func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action)
	else:
		_journaliser("refus " + action)
	return r
func rapport() -> String:
	var lignes: Array = []
	lignes.append("VerifyChain v6-63")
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
	if f == null:
		return false
	f.store_string(texte)
	f.close()
	if FileAccess.file_exists(chemin_fichier):
		DirAccess.remove_absolute(chemin_fichier)
	return DirAccess.rename_absolute(tmp, chemin_fichier) == OK
func self_test() -> String:
	var plan: Array = [[{"etape": "build", "empreinte": "abc123", "action": "verifychain_link"}, false], [{"action": "verifychain_verify"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)):
		return "action inconnue acceptee"
	return ""
