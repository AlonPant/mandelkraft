# addons/mandelkrafter/ai/tools/scene_metrics.gd - classe SceneMetrics - Kit 465 scenemetricskit - lot 47 - GODOT SPECIFIQUE V2 - v1-2
# metriques : noeuds, ressources embarquees, taille, profondeur ; seuils declares ; lecture seule.
class_name SceneMetrics
extends RefCounted

const MARQUEUR: String = "scenemetricskit-v1-2"

const SEUIL_NOEUDS: int = 100
const SEUIL_TAILLE: int = 200000
const PLAFOND_SCENES: int = 64

var chemin_fichier: String = "user://ia/scenemetricskit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var dernier_rapport: String = ""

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

func _t_scenemetrics_report(args: Dictionary) -> Dictionary:
	## rapport par scene : scene -> {noeuds: n, ressources: n, taille: o, profondeur: n}.
	var scenes: Dictionary = args.get("scenes", {})
	if scenes.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "scenes manquantes"}
	var depassements: Array = []
	var lignes: Array = []
	var nb: int = 0
	for s: String in scenes:
		if nb >= PLAFOND_SCENES:
			break
		nb += 1
		var d: Dictionary = scenes[s]
		var noeuds: int = int(d.get("noeuds", 0))
		var ressources: int = int(d.get("ressources", 0))
		var taille: int = int(d.get("taille", 0))
		var profondeur: int = int(d.get("profondeur", 0))
		lignes.append(s + " : " + str(noeuds) + " noeuds, " + str(ressources) + " ressources, " + str(taille) + " o, profondeur " + str(profondeur))
		if noeuds > SEUIL_NOEUDS:
			depassements.append(s + " : noeuds > " + str(SEUIL_NOEUDS))
		if taille > SEUIL_TAILLE:
			depassements.append(s + " : taille > " + str(SEUIL_TAILLE) + " o")
	var res: Array = []
	res.append("scenes : " + str(nb) + "/" + str(PLAFOND_SCENES))
	for l: String in lignes:
		res.append(l)
	res.append("depassements : " + str(depassements.size()))
	for d: String in depassements:
		res.append(d)
	dernier_rapport = "\n".join(res)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "depassements": depassements}

const ACTIONS: Array = ["scenemetrics_report", "scenemetrics_export", "scenemetrics_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"scenemetrics_report": "_t_scenemetrics_report", "scenemetrics_export": "_t_scenemetrics_export", "scenemetrics_import": "_t_scenemetrics_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "scenemetricskit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("SceneMetrics v1-2")
	lignes.append("seuils : " + str(SEUIL_NOEUDS) + " noeuds, " + str(SEUIL_TAILLE) + " o")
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
	var r1: Dictionary = run({"action": "scenemetrics_report", "scenes": {"a.tscn": {"noeuds": 10, "ressources": 2, "taille": 1000, "profondeur": 3}}})
	if not bool(r1.get("ok", false)) or int(r1.get("depassements", []).size()) != 0:
		echecs += 1
		notes.append("scene sous les seuils attendue")
	var r2: Dictionary = run({"action": "scenemetrics_report", "scenes": {"a.tscn": {"noeuds": 500, "ressources": 2, "taille": 900000, "profondeur": 3}}})
	if not bool(r2.get("ok", false)) or int(r2.get("depassements", []).size()) != 2:
		echecs += 1
		notes.append("2 depassements attendus")
	var r3: Dictionary = run({"action": "scenemetrics_report", "scenes": {}})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("rapport vide accepte")
	var rex: Dictionary = run({"action": "scenemetrics_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: SceneMetrics = SceneMetrics.new()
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

func _t_scenemetrics_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_scenemetrics_import(args: Dictionary) -> Dictionary:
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
