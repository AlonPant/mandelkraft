# addons/mandelkrafter/ai/core/tool_result.gd - classe ToolResult - Kit 438 toolresultkit - lot 44 - PROTOCOLE ET OUTILS V2 - v1-2
# normes de resultat : champs requis par domaine, conformite, non-conformites comptees.
class_name ToolResult
extends RefCounted

const MARQUEUR: String = "toolresultkit-v1-2"

const PLAFOND_NORMES: int = 64
const CHAMPS_UNIVERSELS: Array = ["ok", "resultat", "error"]

var chemin_fichier: String = "user://ia/toolresultkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var normes: Dictionary = {}
var non_conformites: Array = []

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

func _t_toolresult_check(args: Dictionary) -> Dictionary:
	## verifie un resultat contre la norme du domaine (champs universels + champs requis du domaine).
	var domaine: String = str(args.get("domaine", "")).strip_edges()
	var resultat: Dictionary = args.get("resultat", {})
	if domaine == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "domaine manquant"}
	var requis: Array = normes.get(domaine, [])
	var manquants: Array = []
	for c: String in CHAMPS_UNIVERSELS:
		if not resultat.has(c):
			manquants.append(c)
	for c: String in requis:
		if not resultat.has(c):
			manquants.append(c)
	var conforme: bool = manquants.is_empty()
	if not conforme:
		if non_conformites.size() >= PLAFOND_NORMES:
			non_conformites.pop_front()
		non_conformites.append({"domaine": domaine, "manquants": manquants, "horodatage": _horodatage()})
		_sauver()
	var texte: String = "conforme" if conforme else "non conforme : manquants " + ", ".join(manquants)
	return {"ok": true, "resultat": texte, "error": "", "conforme": conforme, "manquants": manquants}

const ACTIONS: Array = ["toolresult_check", "toolresult_export", "toolresult_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"toolresult_check": "_t_toolresult_check", "toolresult_export": "_t_toolresult_export", "toolresult_import": "_t_toolresult_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "toolresultkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	non_conformites.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ToolResult v1-2")
	lignes.append("normes declarees : " + str(normes.size()) + "/" + str(PLAFOND_NORMES))
	lignes.append("non-conformites : " + str(non_conformites.size()))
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
	var r1: Dictionary = run({"action": "toolresult_check", "domaine": "fichiers", "resultat": {"ok": true, "resultat": "r", "error": ""}})
	if not bool(r1.get("ok", false)) or not bool(r1.get("conforme", false)):
		echecs += 1
		notes.append("resultat universel attendu conforme")
	var r2: Dictionary = run({"action": "toolresult_check", "domaine": "fichiers", "resultat": {"ok": true}})
	if bool(r2.get("conforme", true)):
		echecs += 1
		notes.append("champs manquants non detectes")
	var r3: Dictionary = run({"action": "toolresult_check", "domaine": "", "resultat": {}})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("domaine vide accepte")
	var rex: Dictionary = run({"action": "toolresult_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ToolResult = ToolResult.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "normes": normes, "non_conformites": non_conformites, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("normes") and typeof(d["normes"]) == TYPE_DICTIONARY:
		normes = d["normes"]
	if d.has("non_conformites") and typeof(d["non_conformites"]) == TYPE_ARRAY:
		non_conformites = d["non_conformites"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_toolresult_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_toolresult_import(args: Dictionary) -> Dictionary:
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
