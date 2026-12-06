# addons/mandelkrafter/ai/core/escalation.gd - classe Escalation - Kit 418 escalationkit - lot 42 - AUTONOMIE V5 - v1-2
# escalade : niveaux 1 a 5 (agent vers humain), montee par echecs repetes, journal.
class_name Escalation
extends RefCounted

const MARQUEUR: String = "escalationkit-v1-2"

const NIVEAU_MAX: int = 5
const PLAFOND_NIVEAUX: int = 64
const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/escalationkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var niveaux: Dictionary = {}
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

func _t_escalation_define(args: Dictionary) -> Dictionary:
	## declare une regle d escalade : domaine + niveau maximal + echecs requis pour monter.
	var domaine: String = str(args.get("domaine", "")).strip_edges()
	var niveau_max: int = int(args.get("niveau_max", NIVEAU_MAX))
	var echecs_requis: int = int(args.get("echecs_requis", 2))
	if domaine == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "domaine manquant"}
	if niveau_max < 1 or niveau_max > NIVEAU_MAX:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "niveau_max hors bornes (1 - " + str(NIVEAU_MAX) + ")"}
	if echecs_requis < 1 or echecs_requis > 10:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "echecs_requis hors bornes (1 - 10)"}
	if niveaux.size() >= PLAFOND_NIVEAUX and not niveaux.has(domaine):
		return {"ok": false, "resultat": "", "error": "plafond niveaux atteint"}
	niveaux[domaine] = {"niveau": 1, "niveau_max": niveau_max, "echecs_requis": echecs_requis, "echecs_courants": 0}
	_sauver()
	return {"ok": true, "resultat": "escalade declaree : " + domaine + " (max " + str(niveau_max) + ", " + str(echecs_requis) + " echec(s) requis)", "error": ""}

func _t_escalation_raise(args: Dictionary) -> Dictionary:
	## signale un echec : monte d un niveau quand les echecs repetes atteignent le seuil.
	var domaine: String = str(args.get("domaine", "")).strip_edges()
	if domaine == "" or not niveaux.has(domaine):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "domaine inconnu : " + domaine}
	var n: Dictionary = niveaux[domaine] as Dictionary
	n["echecs_courants"] = int(n.get("echecs_courants", 0)) + 1
	var monte: bool = false
	if int(n["echecs_courants"]) >= int(n.get("echecs_requis", 2)):
		if int(n["niveau"]) < int(n.get("niveau_max", NIVEAU_MAX)):
			n["niveau"] = int(n["niveau"]) + 1
			monte = true
		n["echecs_courants"] = 0
	niveaux[domaine] = n
	if journal.size() >= PLAFOND_JOURNAL:
		journal.pop_front()
	journal.append({"domaine": domaine, "niveau": int(n["niveau"]), "montee": monte, "horodatage": _horodatage()})
	_sauver()
	var texte: String = domaine + " : niveau " + str(int(n["niveau"])) + ("/" + str(int(n.get("niveau_max", NIVEAU_MAX)))) + (" - montee" if monte else " - sans montee")
	return {"ok": true, "resultat": texte, "error": "", "niveau": int(n["niveau"]), "montee": monte}

func _t_escalation_status(args: Dictionary) -> Dictionary:
	## etat des escalades par domaine.
	if niveaux.is_empty():
		return {"ok": true, "resultat": "aucune escalade declaree", "error": ""}
	var lignes: Array = []
	var cles: Array = niveaux.keys()
	cles.sort()
	for c: String in cles:
		var n: Dictionary = niveaux[c] as Dictionary
		lignes.append(c + " : niveau " + str(int(n.get("niveau", 1))) + "/" + str(int(n.get("niveau_max", NIVEAU_MAX))) + " (echecs courants : " + str(int(n.get("echecs_courants", 0))) + ")")
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["escalation_define", "escalation_raise", "escalation_status", "escalation_export", "escalation_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"escalation_define": "_t_escalation_define", "escalation_raise": "_t_escalation_raise", "escalation_status": "_t_escalation_status", "escalation_export": "_t_escalation_export", "escalation_import": "_t_escalation_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "escalationkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	niveaux.clear()
	journal.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Escalation v1-2")
	lignes.append("domaines : " + str(niveaux.size()) + "/" + str(PLAFOND_NIVEAUX))
	lignes.append("journal : " + str(journal.size()) + "/" + str(PLAFOND_JOURNAL))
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
	var r1: Dictionary = run({"action": "escalation_define", "domaine": "patch", "niveau_max": 3, "echecs_requis": 2})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("define en echec")
	var r2: Dictionary = run({"action": "escalation_define", "domaine": "x", "niveau_max": NIVEAU_MAX + 1})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("niveau_max hors bornes accepte")
	var r3: Dictionary = run({"action": "escalation_raise", "domaine": "inconnu"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("domaine inconnu accepte")
	var rex: Dictionary = run({"action": "escalation_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Escalation = Escalation.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "niveaux": niveaux, "journal": journal, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("niveaux") and typeof(d["niveaux"]) == TYPE_DICTIONARY:
		niveaux = d["niveaux"]
	if d.has("journal") and typeof(d["journal"]) == TYPE_ARRAY:
		journal = d["journal"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_escalation_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_escalation_import(args: Dictionary) -> Dictionary:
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
