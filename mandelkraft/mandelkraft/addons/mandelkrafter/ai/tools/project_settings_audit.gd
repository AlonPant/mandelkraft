# addons/mandelkrafter/ai/tools/project_settings_audit.gd - classe ProjectSettingsKit - Kit 467 projectsettingskit - lot 47 - GODOT SPECIFIQUE V2 - v1-2
# audit : cles declarees, cles connues, valeurs par defaut, sections ; inconnues, inutiles, orphelines ; lecture seule.
class_name ProjectSettingsKit
extends RefCounted

const MARQUEUR: String = "projectsettingskit-v1-2"

const PLAFOND_CLES: int = 256

var chemin_fichier: String = "user://ia/projectsettingskit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var dernier_rapport: String = ""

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

func _t_projectsettings_audit(args: Dictionary) -> Dictionary:
	## audite : cles : {cle: valeur} ; connues : [cles] ; defauts : {cle: valeur}.
	var cles: Dictionary = args.get("cles", {})
	if cles.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "cles manquantes"}
	var connues: Array = args.get("connues", [])
	var defauts: Dictionary = args.get("defauts", {})
	var inconnues: Array = []
	var inutiles: Array = []
	var nb: int = 0
	for c: String in cles:
		if nb >= PLAFOND_CLES:
			break
		nb += 1
		if not connues.has(c):
			inconnues.append(c)
		elif defauts.has(c) and str(defauts[c]) == str(cles[c]):
			inutiles.append(c)
	var sections: Dictionary = {}
	for c: String in cles:
		if c.contains("/"):
			var sec: String = c.split("/")[0]
			sections[sec] = true
	var orphelines: Array = []
	for sec: String in sections:
		var connue: bool = false
		for c: String in cles:
			if c.begins_with(sec + "/") and connues.has(c):
				connue = true
				break
		if not connue:
			orphelines.append(sec)
	var lignes: Array = []
	lignes.append("cles : " + str(nb) + "/" + str(PLAFOND_CLES))
	lignes.append("inconnues : " + str(inconnues.size()))
	for i: String in inconnues:
		lignes.append(i)
	lignes.append("valeurs par defaut inutiles : " + str(inutiles.size()))
	lignes.append("sections orphelines : " + str(orphelines.size()))
	for o: String in orphelines:
		lignes.append(o)
	dernier_rapport = "\n".join(lignes)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "inconnues": inconnues, "orphelines": orphelines}

const ACTIONS: Array = ["projectsettings_audit", "projectsettings_export", "projectsettings_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"projectsettings_audit": "_t_projectsettings_audit", "projectsettings_export": "_t_projectsettings_export", "projectsettings_import": "_t_projectsettings_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

var journal: Array = []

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


func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "projectsettingskit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ProjectSettingsKit v1-2")
	lignes.append("plafond cles : " + str(PLAFOND_CLES))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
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
	var r1: Dictionary = run({"action": "projectsettings_audit", "cles": {"application/run/main_scene": "res://main.tscn"}, "connues": ["application/run/main_scene"], "defauts": {}})
	if not bool(r1.get("ok", false)) or int(r1.get("inconnues", []).size()) != 0:
		echecs += 1
		notes.append("cle connue attendue")
	var r2: Dictionary = run({"action": "projectsettings_audit", "cles": {"inconnue/x": "1"}, "connues": [], "defauts": {}})
	if not bool(r2.get("ok", false)) or int(r2.get("inconnues", []).size()) != 1:
		echecs += 1
		notes.append("cle inconnue attendue")
	var r3: Dictionary = run({"action": "projectsettings_audit", "cles": {"a/b": "defaut"}, "connues": ["a/b"], "defauts": {"a/b": "defaut"}})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("defaut inutiles : 1"):
		echecs += 1
		notes.append("valeur par defaut inutile attendue")
	var rex: Dictionary = run({"action": "projectsettings_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ProjectSettingsKit = ProjectSettingsKit.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "dernier_rapport": dernier_rapport, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_projectsettings_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_projectsettings_import(args: Dictionary) -> Dictionary:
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
