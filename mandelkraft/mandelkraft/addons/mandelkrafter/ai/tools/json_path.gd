# addons/mandelkrafter/ai/tools/json_path.gd - classe JsonPath - Kit 486 jsonpathkit - lot 49 - UTILITAIRES V2 - v1-2
# chemins : cle.indice, etoile = joker, extraction plafonnee, erreurs explicites.
class_name JsonPath
extends RefCounted

const MARQUEUR: String = "jsonpathkit-v1-2"

const PLAFOND_RESULTATS: int = 64

var chemin_fichier: String = "user://ia/jsonpathkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var requetes: Array = []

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

func _chemin_vers_etapes(chemin: String) -> Array:
	var etapes: Array = []
	for morceau: String in chemin.split("."):
		if morceau == "*":
			etapes.append({"type": "joker", "valeur": ""})
		elif morceau.is_valid_int():
			etapes.append({"type": "indice", "valeur": int(morceau)})
		else:
			etapes.append({"type": "cle", "valeur": morceau})
	return etapes

func _t_jsonpath_query(args: Dictionary) -> Dictionary:
	## interroge un document : chemin "a.b.0.*", document Dictionary/Array.
	var chemin: String = str(args.get("chemin", ""))
	var document: Variant = args.get("document", null)
	if chemin == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "chemin manquant"}
	if document == null:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "document manquant"}
	var courants: Array = [document]
	for etape: Dictionary in _chemin_vers_etapes(chemin):
		var suivants: Array = []
		for c: Variant in courants:
			match str(etape["type"]):
				"cle":
					if c is Dictionary and (c as Dictionary).has(str(etape["valeur"])):
						suivants.append((c as Dictionary)[str(etape["valeur"])])
				"indice":
					if c is Array and int(etape["valeur"]) < (c as Array).size():
						suivants.append((c as Array)[int(etape["valeur"])])
				"joker":
					if c is Dictionary:
						for v: Variant in (c as Dictionary).values():
							suivants.append(v)
					elif c is Array:
						for v: Variant in (c as Array):
							suivants.append(v)
		courants = suivants
		if courants.is_empty():
			break
	if courants.size() > PLAFOND_RESULTATS:
		courants = courants.slice(0, PLAFOND_RESULTATS)
	requetes.append(chemin)
	_sauver()
	if courants.is_empty():
		return {"ok": false, "resultat": "", "error": "aucun resultat pour ce chemin"}
	var lignes: Array = []
	for r: Variant in courants:
		lignes.append(str(r))
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "nb": courants.size()}

const ACTIONS: Array = ["jsonpath_query", "jsonpath_export", "jsonpath_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"jsonpath_query": "_t_jsonpath_query", "jsonpath_export": "_t_jsonpath_export", "jsonpath_import": "_t_jsonpath_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "jsonpathkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	requetes.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("JsonPath v1-2")
	lignes.append("requetes : " + str(requetes.size()))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var doc: Dictionary = {"a": {"b": [10, 20, 30]}}
	var r1: Dictionary = _t_jsonpath_query({"chemin": "a.b.1", "document": doc})
	if not bool(r1.get("ok", false)) or str(r1.get("resultat", "")) != "20":
		echecs += 1
		notes.append("extraction par indice attendue")
	var r2: Dictionary = _t_jsonpath_query({"chemin": "a.z", "document": doc})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("chemin absent accepte")
	var r3: Dictionary = _t_jsonpath_query({"chemin": "", "document": doc})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("chemin vide accepte")
	var rex: Dictionary = _t_jsonpath_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: JsonPath = JsonPath.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "requetes": requetes, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("requetes") and typeof(d["requetes"]) == TYPE_ARRAY:
		requetes = d["requetes"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_jsonpath_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_jsonpath_import(args: Dictionary) -> Dictionary:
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

