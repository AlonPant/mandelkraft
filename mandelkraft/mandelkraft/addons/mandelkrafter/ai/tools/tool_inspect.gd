# addons/mandelkrafter/ai/tools/tool_inspect.gd - classe ToolInspect - Kit 440 toolinspectkit - lot 44 - PROTOCOLE ET OUTILS V2 - v1-2
# inspecteur : dernier appel par TOOL, historique plafonne, replay hors effet.
class_name ToolInspect
extends RefCounted

const MARQUEUR: String = "toolinspectkit-v1-2"

const PLAFOND_HISTORIQUE: int = 128

var chemin_fichier: String = "user://ia/toolinspectkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var historique: Array = []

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

func _t_toolinspect_show(args: Dictionary) -> Dictionary:
	## affiche le dernier appel d un TOOL (arguments, resultat, duree).
	var tool: String = str(args.get("tool", "")).strip_edges()
	if tool == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "tool manquant"}
	for i: int in range(historique.size() - 1, -1, -1):
		var e: Dictionary = historique[i]
		if str(e.get("tool", "")) == tool:
			var lignes: Array = []
			lignes.append(tool + " (dernier appel " + str(e.get("horodatage", "")) + ")")
			lignes.append("arguments : " + str(e.get("arguments", {})))
			lignes.append("resultat : " + str(e.get("resultat", "")))
			lignes.append("duree : " + str(int(e.get("duree", 0))) + " ms")
			return {"ok": true, "resultat": "\n".join(lignes), "error": ""}
	return {"ok": false, "resultat": "", "error": "aucun appel enregistre pour " + tool}

func _t_toolinspect_replay(args: Dictionary) -> Dictionary:
	## rejoue le dernier appel d un TOOL hors effet : renvoie les arguments sans les executer.
	var tool: String = str(args.get("tool", "")).strip_edges()
	if tool == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "tool manquant"}
	for i: int in range(historique.size() - 1, -1, -1):
		var e: Dictionary = historique[i]
		if str(e.get("tool", "")) == tool:
			return {"ok": true, "resultat": "replay (hors effet) : " + str(e.get("tool", "")) + " " + str(e.get("arguments", {})), "error": "", "arguments": e.get("arguments", {})}
	return {"ok": false, "resultat": "", "error": "aucun appel a rejouer pour " + tool}

func enregistrer_appel(tool: String, arguments: Dictionary, resultat: String, duree: int) -> void:
	## API d instrumentation : appelee par le pont d observation.
	if tool == "":
		return
	if historique.size() >= PLAFOND_HISTORIQUE:
		historique.pop_front()
	historique.append({"tool": tool, "arguments": arguments, "resultat": resultat, "duree": duree, "horodatage": _horodatage()})
	_sauver()

const ACTIONS: Array = ["toolinspect_show", "toolinspect_replay", "toolinspect_export", "toolinspect_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"toolinspect_show": "_t_toolinspect_show", "toolinspect_replay": "_t_toolinspect_replay", "toolinspect_export": "_t_toolinspect_export", "toolinspect_import": "_t_toolinspect_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "toolinspectkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	historique.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ToolInspect v1-2")
	lignes.append("historique : " + str(historique.size()) + "/" + str(PLAFOND_HISTORIQUE))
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
	enregistrer_appel("patch", {"fichier": "a.txt"}, "OK: ecrit", 12)
	var r1: Dictionary = run({"action": "toolinspect_show", "tool": "patch"})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("OK: ecrit"):
		echecs += 1
		notes.append("show attendu")
	var r2: Dictionary = run({"action": "toolinspect_replay", "tool": "patch"})
	if not bool(r2.get("ok", false)) or not r2.has("arguments"):
		echecs += 1
		notes.append("replay attendu")
	var r3: Dictionary = run({"action": "toolinspect_show", "tool": "inconnu"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("tool sans appel accepte")
	var rex: Dictionary = run({"action": "toolinspect_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ToolInspect = ToolInspect.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "historique": historique, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("historique") and typeof(d["historique"]) == TYPE_ARRAY:
		historique = d["historique"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_toolinspect_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_toolinspect_import(args: Dictionary) -> Dictionary:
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
