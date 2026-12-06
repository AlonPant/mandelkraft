# addons/mandelkrafter/ai/tools/tool_echo.gd - classe ToolEcho - Kit 432 toolechokit - lot 44 - PROTOCOLE ET OUTILS V2 - v1-2
# echo simule : arguments d exemple, cles attendues verifiees, reponse factice conforme, aucun effet reel.
class_name ToolEcho
extends RefCounted

const MARQUEUR: String = "toolechokit-v1-2"

const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/toolechokit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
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

func _t_toolecho_call(args: Dictionary) -> Dictionary:
	## simule un appel de TOOL : verifie les cles attendues des arguments, renvoie une reponse factice conforme, sans effet reel.
	var tool: String = str(args.get("tool", "")).strip_edges()
	var arguments: Dictionary = args.get("arguments", {}) as Dictionary
	var attendus: Array = args.get("attendus", []) as Array
	if tool == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "tool manquant"}
	if arguments == null:
		arguments = {}
	var manquants: Array = []
	for c: String in attendus:
		if not (arguments as Dictionary).has(c):
			manquants.append(c)
	var conforme: bool = manquants.is_empty()
	var reponse: Dictionary = {"ok": conforme, "resultat": ("echo de " + tool) if conforme else "", "error": ("arguments manquants : " + ", ".join(manquants)) if not conforme else ""}
	if journal.size() >= PLAFOND_JOURNAL:
		journal.pop_front()
	journal.append({"tool": tool, "conforme": conforme, "horodatage": _horodatage()})
	_sauver()
	var texte: String = ("reponse conforme : " + str(reponse["resultat"])) if conforme else ("reponse non conforme : " + str(reponse["error"]))
	return {"ok": true, "resultat": texte, "error": "", "reponse": reponse, "sans_effet": true}

const ACTIONS: Array = ["toolecho_call", "toolecho_export", "toolecho_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"toolecho_call": "_t_toolecho_call", "toolecho_export": "_t_toolecho_export", "toolecho_import": "_t_toolecho_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "toolechokit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	journal.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ToolEcho v1-2")
	lignes.append("echos journalises : " + str(journal.size()) + "/" + str(PLAFOND_JOURNAL))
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
	var r1: Dictionary = run({"action": "toolecho_call", "tool": "patch", "arguments": {"fichier": "a"}, "attendus": ["fichier"]})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("conforme"):
		echecs += 1
		notes.append("echo conforme attendu")
	var r2: Dictionary = run({"action": "toolecho_call", "tool": ""})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("tool vide accepte")
	var r3: Dictionary = run({"action": "toolecho_call", "tool": "x", "arguments": {}, "attendus": ["a"]})
	if str(r3.get("resultat", "")).contains("conforme"):
		echecs += 1
		notes.append("cle manquante non detectee")
	var rex: Dictionary = run({"action": "toolecho_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ToolEcho = ToolEcho.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "journal": journal, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("journal") and typeof(d["journal"]) == TYPE_ARRAY:
		journal = d["journal"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_toolecho_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_toolecho_import(args: Dictionary) -> Dictionary:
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
