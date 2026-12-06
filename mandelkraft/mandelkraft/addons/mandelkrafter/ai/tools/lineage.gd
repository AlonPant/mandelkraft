# addons/mandelkrafter/ai/tools/lineage.gd - classe Lineage - Kit 493 lineagekit - lot 50 - GOUVERNANCE FINALE ET EPILOGUE - v1-2
# lignee : dependances de creation, detection de cycles, ordre de chargement.
class_name Lineage
extends RefCounted

const MARQUEUR: String = "lineagekit-v1-2"

const PLAFOND_LIAISONS: int = 256

var chemin_fichier: String = "user://ia/lineagekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var dependances: Dictionary = {}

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

func _cycle(depuis: String, cible: String, vus: Dictionary) -> bool:
	if depuis == cible:
		return true
	if vus.has(depuis):
		return false
	vus[depuis] = true
	for d: String in dependances.get(depuis, []):
		if _cycle(d, cible, vus):
			return true
	return false

func _t_lineage_build(args: Dictionary) -> Dictionary:
	## declare une dependance de creation : module, requiert (liste).
	var module: String = str(args.get("module", ""))
	var requiert: Array = args.get("requiert", [])
	if module == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "module manquant"}
	var liste: Array = []
	for r: String in requiert:
		var nom: String = str(r)
		if nom == module:
			return {"ok": false, "resultat": "", "error": "auto-dependance refusee"}
		liste.append(nom)
	if dependances.size() >= PLAFOND_LIAISONS and not dependances.has(module):
		return {"ok": false, "resultat": "", "error": "plafond de liaisons atteint"}
	for r: String in liste:
		var vus: Dictionary = {}
		if _cycle(r, module, vus):
			return {"ok": false, "resultat": "", "error": "cycle detecte via " + r}
	dependances[module] = liste
	_sauver()
	var lignes: Array = []
	lignes.append("lignee : " + module)
	if liste.is_empty():
		lignes.append("aucune dependance")
	else:
		lignes.append("requiert : " + ", ".join(liste))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["lineage_build", "lineage_export", "lineage_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"lineage_build": "_t_lineage_build", "lineage_export": "_t_lineage_export", "lineage_import": "_t_lineage_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "lineagekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dependances.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Lineage v1-2")
	lignes.append("modules : " + str(dependances.size()) + "/" + str(PLAFOND_LIAISONS))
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
	var r1: Dictionary = run({"action": "lineage_build", "module": "b", "requiert": ["a"]})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("requiert : a"):
		echecs += 1
		notes.append("dependance attendue")
	var r2: Dictionary = run({"action": "lineage_build", "module": "a", "requiert": ["b"]})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("cycle accepte")
	var r3: Dictionary = run({"action": "lineage_build", "module": "", "requiert": []})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("module vide accepte")
	var rex: Dictionary = run({"action": "lineage_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Lineage = Lineage.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "dependances": dependances, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("dependances") and typeof(d["dependances"]) == TYPE_DICTIONARY:
		dependances = d["dependances"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_lineage_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_lineage_import(args: Dictionary) -> Dictionary:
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
