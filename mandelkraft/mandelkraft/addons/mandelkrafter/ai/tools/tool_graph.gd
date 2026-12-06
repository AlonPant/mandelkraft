# addons/mandelkrafter/ai/tools/tool_graph.gd - classe ToolGraph - Kit 437 toolgraphkit - lot 44 - PROTOCOLE ET OUTILS V2 - v1-2
# graphe d appels : sequences observees, arretes (A -> B) comptes, rapport.
class_name ToolGraph
extends RefCounted

const MARQUEUR: String = "toolgraphkit-v1-2"

const PLAFOND_SEQUENCES: int = 256

var chemin_fichier: String = "user://ia/toolgraphkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var sequences: Array = []
var aretes: Dictionary = {}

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

func _t_toolgraph_build(args: Dictionary) -> Dictionary:
	## construit le graphe : ajoute une sequence observee (liste de TOOLs) et compte les arretes.
	var seq: Array = args.get("sequence", [])
	if seq.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "sequence manquante"}
	if sequences.size() >= PLAFOND_SEQUENCES:
		sequences.pop_front()
	var noms: Array = []
	for e in seq:
		noms.append(str(e))
	sequences.append(noms)
	for i: int in range(noms.size() - 1):
		var cle: String = noms[i] + " -> " + noms[i + 1]
		aretes[cle] = int(aretes.get(cle, 0)) + 1
	_sauver()
	var ensemble: Dictionary = {}
	for n: String in noms:
		ensemble[n] = true
	var lignes: Array = []
	lignes.append("sequence : " + " -> ".join(noms))
	lignes.append("appeles ensemble : " + ", ".join(ensemble.keys()))
	lignes.append("arretes : " + str(aretes.size()))
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "aretes": int(aretes.size())}

func _aretes_triees() -> Array:
	var cles: Array = aretes.keys()
	cles.sort()
	var lignes: Array = []
	for c: String in cles:
		lignes.append(c + " (" + str(aretes[c]) + "x)")
	return lignes

const ACTIONS: Array = ["toolgraph_build", "toolgraph_export", "toolgraph_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"toolgraph_build": "_t_toolgraph_build", "toolgraph_export": "_t_toolgraph_export", "toolgraph_import": "_t_toolgraph_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "toolgraphkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	sequences.clear()
	aretes.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ToolGraph v1-2")
	lignes.append("sequences : " + str(sequences.size()) + "/" + str(PLAFOND_SEQUENCES))
	for a: String in _aretes_triees():
		lignes.append("  " + a)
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
	var r1: Dictionary = run({"action": "toolgraph_build", "sequence": ["aide", "patch", "verdict"]})
	if not bool(r1.get("ok", false)) or int(r1.get("aretes", 0)) != 2:
		echecs += 1
		notes.append("arretes attendus : 2")
	var r2: Dictionary = run({"action": "toolgraph_build", "sequence": []})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("sequence vide acceptee")
	var r3: Dictionary = run({"action": "toolgraph_build", "sequence": ["aide"]})
	if not bool(r3.get("ok", false)) or int(r3.get("aretes", 0)) != 2:
		echecs += 1
		notes.append("sequence singleton sans arrete")
	var rex: Dictionary = run({"action": "toolgraph_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ToolGraph = ToolGraph.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "sequences": sequences, "aretes": aretes, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("sequences") and typeof(d["sequences"]) == TYPE_ARRAY:
		sequences = d["sequences"]
	if d.has("aretes") and typeof(d["aretes"]) == TYPE_DICTIONARY:
		aretes = d["aretes"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_toolgraph_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_toolgraph_import(args: Dictionary) -> Dictionary:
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
