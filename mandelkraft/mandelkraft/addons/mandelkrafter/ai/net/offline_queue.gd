# addons/mandelkrafter/ai/net/offline_queue.gd - classe OfflineQueue - Kit 442 offlinequeuekit - lot 45 - RESEAU LOCAL V3 - v1-2
# file hors ligne : enqueue avec priorite, flush par ordre de priorite puis arrivee.
class_name OfflineQueue
extends RefCounted

const MARQUEUR: String = "offlinequeuekit-v1-2"

const PLAFOND_FILE: int = 256
const PRIORITE_MAX: int = 9

var chemin_fichier: String = "user://ia/offlinequeuekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var file: Array = []
var journal: Array = []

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

func _t_offlinequeue_enqueue(args: Dictionary) -> Dictionary:
	## met une requete en attente : charge + priorite (0 = haute ... 9 = basse).
	var charge: String = str(args.get("charge", "")).strip_edges()
	var priorite: int = int(args.get("priorite", 5))
	if charge == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "charge manquante"}
	if priorite < 0 or priorite > PRIORITE_MAX:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "priorite invalide (0-" + str(PRIORITE_MAX) + ")"}
	if file.size() >= PLAFOND_FILE:
		return {"ok": false, "resultat": "", "error": "file pleine (" + str(PLAFOND_FILE) + ")"}
	file.append({"charge": charge, "priorite": priorite, "horodatage": _horodatage()})
	_sauver()
	return {"ok": true, "resultat": "en attente : " + charge + " (priorite " + str(priorite) + ")", "error": "", "taille": int(file.size())}

func _t_offlinequeue_flush(args: Dictionary) -> Dictionary:
	## vidange : renvoie les charges par priorite croissante puis ordre d arrivee.
	if file.is_empty():
		return {"ok": true, "resultat": "file vide", "error": "", "traitees": 0}
	var tri: Array = file.duplicate(true)
	tri.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var pa: int = int(a.get("priorite", 5))
		var pb: int = int(b.get("priorite", 5))
		if pa != pb:
			return pa < pb
		return str(a.get("horodatage", "")) < str(b.get("horodatage", "")))
	var charges: Array = []
	for e: Dictionary in tri:
		charges.append(str(e.get("charge", "")))
		journal.append("flush : " + str(e.get("charge", "")))
	file.clear()
	_sauver()
	return {"ok": true, "resultat": "vidange : " + ", ".join(charges), "error": "", "traitees": int(charges.size())}

const ACTIONS: Array = ["offlinequeue_enqueue", "offlinequeue_flush", "offlinequeue_export", "offlinequeue_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"offlinequeue_enqueue": "_t_offlinequeue_enqueue", "offlinequeue_flush": "_t_offlinequeue_flush", "offlinequeue_export": "_t_offlinequeue_export", "offlinequeue_import": "_t_offlinequeue_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "offlinequeuekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	file.clear()
	journal.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("OfflineQueue v1-2")
	lignes.append("file : " + str(file.size()) + "/" + str(PLAFOND_FILE))
	lignes.append("journal : " + str(journal.size()) + " entree(s)")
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
	var r1: Dictionary = run({"action": "offlinequeue_enqueue", "charge": "q1", "priorite": 2})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("enqueue en echec")
	var r2: Dictionary = run({"action": "offlinequeue_enqueue", "charge": "q2", "priorite": 12})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("priorite invalide acceptee")
	var r3: Dictionary = run({"action": "offlinequeue_flush"})
	if not bool(r3.get("ok", false)) or int(r3.get("traitees", 0)) != 1:
		echecs += 1
		notes.append("flush attendu : 1")
	var rex: Dictionary = run({"action": "offlinequeue_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: OfflineQueue = OfflineQueue.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "file": file, "journal": journal, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("file") and typeof(d["file"]) == TYPE_ARRAY:
		file = d["file"]
	if d.has("journal") and typeof(d["journal"]) == TYPE_ARRAY:
		journal = d["journal"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_offlinequeue_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_offlinequeue_import(args: Dictionary) -> Dictionary:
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
