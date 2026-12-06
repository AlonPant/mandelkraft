# addons/mandelkrafter/ai/tools/file_class.gd - classe FileClass - Kit 452 fileclasskit - lot 46 - FICHIERS ET ARBORESCENCE V3 - v1-2
# classification : regles extension -> categorie, scan declare, rapport par categorie.
class_name FileClass
extends RefCounted

const MARQUEUR: String = "fileclasskit-v1-2"

const PLAFOND_FICHIERS: int = 512

var chemin_fichier: String = "user://ia/fileclasskit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var classes: Dictionary = {}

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

func _t_fileclass_scan(args: Dictionary) -> Dictionary:
	## classifie une liste de chemins declares selon les regles d extension.
	var chemins: Array = args.get("chemins", [])
	if chemins.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "chemins manquants"}
	var compteur: int = 0
	for c in chemins:
		if compteur >= PLAFOND_FICHIERS:
			break
		var chemin: String = str(c)
		var categorie: String = _classer(chemin)
		classes[chemin] = categorie
		compteur += 1
	_sauver()
	return {"ok": true, "resultat": str(compteur) + " fichier(s) classifie(s)", "error": ""}

func _classer(chemin: String) -> String:
	var base: String = chemin.get_file()
	var point: int = base.rfind(".")
	var ext: String = base.substr(point + 1).to_lower() if point >= 0 else ""
	if ext == "gd":
		return "code"
	if ext == "tscn" or ext == "tres":
		return "scene"
	if ext == "png" or ext == "jpg" or ext == "svg":
		return "asset"
	if ext == "md" or ext == "txt":
		return "doc"
	if ext == "json" or ext == "cfg" or ext == "ini":
		return "config"
	return "autre"

func _t_fileclass_report(args: Dictionary) -> Dictionary:
	## rapport par categorie (compteurs tries).
	if classes.is_empty():
		return {"ok": true, "resultat": "aucun fichier classifie", "error": ""}
	var compte: Dictionary = {}
	for c: String in classes:
		var cat: String = str(classes[c])
		compte[cat] = int(compte.get(cat, 0)) + 1
	var cles: Array = compte.keys()
	cles.sort()
	var lignes: Array = []
	for c: String in cles:
		lignes.append(c + " : " + str(compte[c]))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["fileclass_scan", "fileclass_report", "fileclass_export", "fileclass_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"fileclass_scan": "_t_fileclass_scan", "fileclass_report": "_t_fileclass_report", "fileclass_export": "_t_fileclass_export", "fileclass_import": "_t_fileclass_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "fileclasskit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	classes.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("FileClass v1-2")
	lignes.append("fichiers : " + str(classes.size()) + "/" + str(PLAFOND_FICHIERS))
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
	var r1: Dictionary = run({"action": "fileclass_scan", "chemins": ["a.gd", "b.tscn", "c.md"]})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("scan en echec")
	var r2: Dictionary = run({"action": "fileclass_scan", "chemins": []})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("scan vide accepte")
	var r3: Dictionary = run({"action": "fileclass_report"})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("code : 1"):
		echecs += 1
		notes.append("rapport attendu")
	var rex: Dictionary = run({"action": "fileclass_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: FileClass = FileClass.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "classes": classes, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("classes") and typeof(d["classes"]) == TYPE_DICTIONARY:
		classes = d["classes"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_fileclass_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_fileclass_import(args: Dictionary) -> Dictionary:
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
