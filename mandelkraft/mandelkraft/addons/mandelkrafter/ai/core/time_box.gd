# addons/mandelkrafter/ai/core/time_box.gd - classe TimeBox - Kit 489 timeboxkit - lot 49 - UTILITAIRES V2 - v1-2
# boites de temps : budget par tache (minutes), consomme declare, alerte, bilan.
class_name TimeBox
extends RefCounted

const MARQUEUR: String = "timeboxkit-v1-2"

const BUDGET_DEFAUT: int = 30

var chemin_fichier: String = "user://ia/timeboxkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var boites: Dictionary = {}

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

func _t_timebox_set(args: Dictionary) -> Dictionary:
	## declare ou met a jour une boite : tache, budget (minutes), consomme optionnel.
	var tache: String = str(args.get("tache", ""))
	if tache == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "tache manquante"}
	var budget: int = int(args.get("budget", BUDGET_DEFAUT))
	if budget <= 0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "budget doit etre positif"}
	var boite: Dictionary = {"budget": budget, "consomme": int(args.get("consomme", 0))}
	if boites.has(tache) and not args.has("budget"):
		boite["budget"] = int(boites[tache].get("budget", budget))
	boites[tache] = boite
	_sauver()
	return {"ok": true, "resultat": "boite " + tache + " : " + str(boite["consomme"]) + "/" + str(boite["budget"]) + " min", "error": ""}

func _t_timebox_status(args: Dictionary) -> Dictionary:
	## bilan des boites : restant, alerte si consomme >= budget.
	var tache: String = str(args.get("tache", ""))
	var cibles: Array = []
	if tache == "":
		for t: String in boites.keys():
			cibles.append(t)
	elif boites.has(tache):
		cibles.append(tache)
	else:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "tache inconnue"}
	var lignes: Array = []
	var alertes: int = 0
	for t: String in cibles:
		var b: Dictionary = boites[t]
		var restant: int = int(b.get("budget", 0)) - int(b.get("consomme", 0))
		var alerte: bool = int(b.get("consomme", 0)) >= int(b.get("budget", 1))
		if alerte:
			alertes += 1
		lignes.append(t + " : " + str(b.get("consomme", 0)) + "/" + str(b.get("budget", 0)) + " min, restant " + str(restant) + (" ALERTE" if alerte else ""))
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "alertes": alertes}

const ACTIONS: Array = ["timebox_set", "timebox_status", "timebox_export", "timebox_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"timebox_set": "_t_timebox_set", "timebox_status": "_t_timebox_status", "timebox_export": "_t_timebox_export", "timebox_import": "_t_timebox_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "timeboxkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	boites.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("TimeBox v1-2")
	lignes.append("boites : " + str(boites.size()))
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
	var r1: Dictionary = run({"action": "timebox_set", "tache": "tri", "budget": 20, "consomme": 5})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("5/20"):
		echecs += 1
		notes.append("boite attendue")
	var r2: Dictionary = run({"action": "timebox_set", "tache": "x", "budget": 0})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("budget nul accepte")
	var r3: Dictionary = run({"action": "timebox_status", "tache": "inconnue"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("tache inconnue acceptee")
	var rex: Dictionary = run({"action": "timebox_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: TimeBox = TimeBox.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "boites": boites, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("boites") and typeof(d["boites"]) == TYPE_DICTIONARY:
		boites = d["boites"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_timebox_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_timebox_import(args: Dictionary) -> Dictionary:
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
