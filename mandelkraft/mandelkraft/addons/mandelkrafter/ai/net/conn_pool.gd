# addons/mandelkrafter/ai/net/conn_pool.gd - classe ConnPool - Kit 449 connpoolkit - lot 45 - RESEAU LOCAL V3 - v1-2
# pool : connexions par hote (plafond), acquisitions, creations evitees, stats.
class_name ConnPool
extends RefCounted

const MARQUEUR: String = "connpoolkit-v1-2"

const PLAFOND_PAR_HOTE: int = 4

var chemin_fichier: String = "user://ia/connpoolkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var pool: Dictionary = {}
var acquisitions: int = 0
var creations: int = 0
var refus_pool: int = 0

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
	if horloge.is_valid():
		return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)

func _t_connpool_set(args: Dictionary) -> Dictionary:
	## configure le plafond de connexions par hote (1-16).
	var plafond: int = int(args.get("plafond", 0))
	if plafond < 1 or plafond > 16:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond invalide (1-16)"}
	config["plafond_par_hote"] = plafond
	_sauver()
	return {"ok": true, "resultat": "plafond par hote : " + str(plafond), "error": ""}

func _t_connpool_stats(args: Dictionary) -> Dictionary:
	## statistiques du pool : hotes, connexions actives, acquisitions, creations evitees.
	var actives: int = 0
	for h: String in pool:
		actives += int(pool[h])
	var evitees: int = acquisitions - creations
	var lignes: Array = []
	lignes.append("hotes : " + str(pool.size()))
	lignes.append("connexions actives : " + str(actives))
	lignes.append("acquisitions : " + str(acquisitions))
	lignes.append("creations : " + str(creations) + " (evitees : " + str(evitees) + ")")
	lignes.append("refus : " + str(refus_pool))
	var plafond: int = int(config.get("plafond_par_hote", PLAFOND_PAR_HOTE))
	lignes.append("plafond par hote : " + str(plafond))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

func acquisition(hote: String) -> Dictionary:
	## API d instrumentation : acquire une connexion du pool (factice pour tests).
	if hote == "":
		refus_pool += 1
		return {"ok": false}
	var plafond: int = int(config.get("plafond_par_hote", PLAFOND_PAR_HOTE))
	var actuelles: int = int(pool.get(hote, 0))
	acquisitions += 1
	if actuelles >= plafond:
		refus_pool += 1
		return {"ok": false, "error": "plafond atteint pour " + hote}
	if actuelles > 0:
		pool[hote] = actuelles
	else:
		pool[hote] = 1
		creations += 1
	_sauver()
	return {"ok": true}

const ACTIONS: Array = ["connpool_stats", "connpool_set", "connpool_export", "connpool_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"connpool_stats": "_t_connpool_stats", "connpool_set": "_t_connpool_set", "connpool_export": "_t_connpool_export", "connpool_import": "_t_connpool_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "connpoolkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	pool.clear()
	acquisitions = 0
	creations = 0
	refus_pool = 0
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ConnPool v1-2")
	lignes.append("hotes : " + str(pool.size()))
	lignes.append("acquisitions : " + str(acquisitions))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
	else:
		stats["refus"] = int(stats["refus"]) + 1
	return r

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = run({"action": "connpool_set", "plafond": 2})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("set plafond en echec")
	var r2: Dictionary = run({"action": "connpool_set", "plafond": 0})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("plafond nul accepte")
	var r3: Dictionary = run({"action": "connpool_stats"})
	if not bool(r3.get("ok", false)):
		echecs += 1
		notes.append("stats en echec")
	var rex: Dictionary = run({"action": "connpool_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ConnPool = ConnPool.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "pool": pool, "acquisitions": acquisitions, "creations": creations, "refus_pool": refus_pool, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("pool") and typeof(d["pool"]) == TYPE_DICTIONARY:
		pool = d["pool"]
	if d.has("acquisitions") and typeof(d["acquisitions"]) == TYPE_INT:
		acquisitions = int(d["acquisitions"])
	if d.has("creations") and typeof(d["creations"]) == TYPE_INT:
		creations = int(d["creations"])
	if d.has("refus_pool") and typeof(d["refus_pool"]) == TYPE_INT:
		refus_pool = int(d["refus_pool"])
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_connpool_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_connpool_import(args: Dictionary) -> Dictionary:
	## restaure un instantane : refuse le json invalide et le marqueur etranger.
	var texte: String = str(args.get("instantane", ""))
	if texte == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane manquant"}
	var donnees: Variant = JSON.parse_string(texte)
	if typeof(donnees) != TYPE_DICTIONARY:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane invalide : json attendu"}
	if not charger_dico(donnees):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane refuse : marqueur etranger ou types invalides"}
	_sauver()
	return {"ok": true, "resultat": "instantane importe", "error": ""}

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
	charger_dico(d)

func _sauver() -> bool:
	if chemin_fichier == "":
		return true
	var donnees: Dictionary = vers_dico()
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
