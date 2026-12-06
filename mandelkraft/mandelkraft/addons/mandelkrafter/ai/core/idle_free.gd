# addons/mandelkrafter/ai/core/idle_free.gd - classe IdleFree - Kit 406 idlefreekit - lot 41 - MEMOIRE V5 - TEMPS MORTS - v1-2
# liberation pendant les temps morts : file d operations de purge
# (caches, index, tampons) executees quand l interface est inactive,
# plafond par frame, horloge injectable.
class_name IdleFree
extends RefCounted

const MARQUEUR: String = "idlefreekit-v1-2"

const PLAFOND_FILE: int = 128
const PLAFOND_PAR_FRAME: int = 8
const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/idlefreekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var file: Array = []
var purges: int = 0

func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if chemin_surcharge != "":
		chemin_fichier = chemin_surcharge
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()

func _horodatage() -> String:
	if horloge.is_valid():
		return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)

func _t_idlefree_enqueue(args: Dictionary) -> Dictionary:
	var nom: String = str(args.get("nom", "")).strip_edges()
	if nom == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "nom manquant"}
	if file.size() >= PLAFOND_FILE:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "file pleine"}
	file.append({"nom": nom, "cible": str(args.get("cible", "cache")), "prioritaire": bool(args.get("prioritaire", false)), "soumise": _horodatage()})
	_sauver()
	return {"ok": true, "resultat": "purge en file : " + nom, "error": ""}

func _t_idlefree_tick(args: Dictionary) -> Dictionary:
	## execute les purges seulement si l interface est inactive, plafond par frame.
	var inactif: bool = bool(args.get("inactif", false))
	if not inactif:
		return {"ok": true, "resultat": "interface active : aucune purge", "error": "", "purgees": 0}
	var plafond: int = clampi(int(config.get("plafond_par_frame", PLAFOND_PAR_FRAME)), 1, PLAFOND_PAR_FRAME)
	var purgees: Array = []
	while purgees.size() < plafond and file.size() > 0:
		var op: Dictionary = _pop_prioritaire()
		purgees.append(str(op.get("nom", "")))
		purges += 1
	if purgees.size() > 0:
		_journaliser("tick", str(purgees.size()))
		_sauver()
	return {"ok": true, "resultat": "purgees : " + str(purgees.size()) + " - restantes : " + str(file.size()), "error": "", "purgees": purgees}

func _t_idlefree_stats(args: Dictionary) -> Dictionary:
	var texte: String = "file : " + str(file.size()) + "/" + str(PLAFOND_FILE) + " - purges " + str(purges) + " - plafond/frame " + str(int(config.get("plafond_par_frame", PLAFOND_PAR_FRAME)))
	return {"ok": true, "resultat": texte, "error": ""}

func _t_idlefree_set(args: Dictionary) -> Dictionary:
	var valeur: int = clampi(int(args.get("plafond_par_frame", PLAFOND_PAR_FRAME)), 1, PLAFOND_PAR_FRAME)
	config["plafond_par_frame"] = valeur
	_sauver()
	return {"ok": true, "resultat": "plafond_par_frame : " + str(valeur), "error": ""}

func _journaliser(operation: String, cle: String = "") -> void:
	entrees.append({"horodatage": _horodatage(), "operation": operation, "cle": cle})
	while entrees.size() > PLAFOND_JOURNAL:
		entrees.pop_front()

func _pop_prioritaire() -> Dictionary:
	for i: int in range(file.size()):
		if bool((file[i] as Dictionary).get("prioritaire", false)):
			return file.pop_at(i) as Dictionary
	return file.pop_front() as Dictionary

func _t_idlefree_flush(args: Dictionary) -> Dictionary:
	## vide toute la file immediatement : taches prioritaires d abord.
	var purgees: Array = []
	while file.size() > 0:
		var op: Dictionary = _pop_prioritaire()
		purgees.append(str(op.get("nom", "")))
		purges += 1
	if purgees.size() > 0:
		_journaliser("flush", str(purgees.size()))
		_sauver()
	return {"ok": true, "resultat": "flush : " + str(purgees.size()) + " purge(s) - restantes : " + str(file.size()), "error": "", "purgees": purgees}

func _t_idlefree_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_idlefree_import(args: Dictionary) -> Dictionary:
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

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "file": file, "entrees": entrees, "purges": purges}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("file") and typeof(d["file"]) == TYPE_ARRAY:
		file = d["file"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	if d.has("purges") and typeof(d["purges"]) == TYPE_INT:
		purges = int(d["purges"])
	return true
const ACTIONS: Array = ["idlefree_enqueue", "idlefree_tick", "idlefree_flush", "idlefree_stats", "idlefree_set", "idlefree_export", "idlefree_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"idlefree_enqueue": "_t_idlefree_enqueue", "idlefree_tick": "_t_idlefree_tick", "idlefree_flush": "_t_idlefree_flush", "idlefree_stats": "_t_idlefree_stats", "idlefree_set": "_t_idlefree_set", "idlefree_export": "_t_idlefree_export", "idlefree_import": "_t_idlefree_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "idlefreekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	file.clear()
	purges = 0
	_sauver()
	return "etat reinitialise"

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action, "")
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action, "")
	else:
		_journaliser("refus " + action, "")
	return r

func rapport() -> String:
	var lignes: Array = []
	lignes.append("IdleFree v1-2")
	lignes.append("config : " + str(config))
	lignes.append("file : " + str(file.size()) + "/" + str(PLAFOND_FILE))
	lignes.append("purges : " + str(purges))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"action": "idlefree_enqueue", "nom": "cache1"})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("enqueue en echec")
	var r2: Dictionary = run({"action": "idlefree_tick", "inactif": false})
	if int(r2.get("purgees", 1)) != 0:
		echecs += 1
		notes.append("purge pendant interface active")
	var rex: Dictionary = run({"action": "idlefree_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: IdleFree = IdleFree.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}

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
