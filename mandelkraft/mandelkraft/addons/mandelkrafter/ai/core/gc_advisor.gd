# addons/mandelkrafter/ai/core/gc_advisor.gd - classe GcAdvisor - Kit 109 gcadvisorkit - lot 11 - MEMOIRE V2 - GC - v6-63
# conseiller de collecte : sites d allocation instrumentes, top des
# sites chauds tries par allocations, recommandation de pooling ou de
# pre-allocation, rapport horodate plafonne.
class_name GcAdvisor
extends RefCounted
const PLAFOND: int = 32
var chemin_fichier: String = "user://ia/gcadvisorkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var journal: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var sites: Dictionary = {}
func noter_site(nom: String, allocations: int) -> void:
	sites[nom] = int(sites.get(nom, 0)) + allocations
func sites_chauds() -> Array:
	var paires: Array = []
	for cle: String in sites.keys():
		paires.append([int(sites[cle]), cle])
	paires.sort_custom(Callable(self, "_par_allocations_decroissantes"))
	var top: Array = []
	var i: int = 0
	while i < paires.size() and i < 10:
		top.append(str(paires[i][1]) + " : " + str(int(paires[i][0])))
		i += 1
	return top
func _par_allocations_decroissantes(a: Array, b: Array) -> bool:
	return int(a[0]) > int(b[0])
func _t_gcadvisor_report(args: Dictionary) -> Dictionary:
	var top: Array = sites_chauds()
	if entrees.size() >= PLAFOND:
		entrees.pop_at(0)
	entrees.append({"date": _horodatage(), "sites": sites.size()})
	_sauver()
	if top.is_empty(): return {"ok": true, "resultat": "aucun site instrumente (noter_site)", "error": ""}
	return {"ok": true, "resultat": "sites chauds : " + ", ".join(top) + " - recommandation : pooler ou pre-allouer", "error": ""}
func detail_rapport() -> String:
	return "sites instrumentes : " + str(sites.size())
func _t_gcadvisor_reset(args: Dictionary) -> Dictionary:
	var n: int = entrees.size()
	entrees.clear()
	_sauver()
	return {"ok": true, "resultat": str(n) + " entree(s) purgee(s)", "error": ""}
const ACTIONS: Array = ["gcadvisor_report", "gcadvisor_reset", "aide", "reset", "version"]
const METHODS: Dictionary = {"gcadvisor_report": "_t_gcadvisor_report", "gcadvisor_reset": "_t_gcadvisor_reset", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "gcadvisorkit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["gcadvisor_report", "gcadvisor_reset", "aide", "reset"])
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
	lignes.append("GcAdvisor v6-63")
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
	if f == null: return false
	f.store_string(texte)
	f.close()
	if FileAccess.file_exists(chemin_fichier):
		DirAccess.remove_absolute(chemin_fichier)
	return DirAccess.rename_absolute(tmp, chemin_fichier) == OK
func self_test() -> String:
	var plan: Array = [[{"action": "gcadvisor_report"}, false], [{"action": "gcadvisor_reset"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)):
		return "action inconnue acceptee"
	return ""
