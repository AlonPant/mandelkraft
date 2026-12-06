# addons/mandelkrafter/ai/tools/tool_error_code.gd - classe ToolErrorCode - Kit 439 toolerrorcodekit - lot 44 - PROTOCOLE ET OUTILS V2 - v1-2
# catalogue de codes : code, message fr/en, remede, par TOOL.
class_name ToolErrorCode
extends RefCounted

const MARQUEUR: String = "toolerrorcodekit-v1-2"

const PLAFOND_CODES: int = 256

var chemin_fichier: String = "user://ia/toolerrorcodekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var codes: Dictionary = {}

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

func _t_toolerrorcode_add(args: Dictionary) -> Dictionary:
	## declare un code d erreur : cle = TOOL + code, avec message fr/en et remede.
	var tool: String = str(args.get("tool", "")).strip_edges()
	var code: String = str(args.get("code", "")).strip_edges()
	var message_fr: String = str(args.get("message_fr", "")).strip_edges()
	var message_en: String = str(args.get("message_en", "")).strip_edges()
	var remede: String = str(args.get("remede", "")).strip_edges()
	if tool == "" or code == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "tool et code requis"}
	if codes.size() >= PLAFOND_CODES and not codes.has(tool + ":" + code):
		return {"ok": false, "resultat": "", "error": "plafond codes atteint"}
	codes[tool + ":" + code] = {"message_fr": message_fr, "message_en": message_en, "remede": remede}
	_sauver()
	return {"ok": true, "resultat": "code " + code + " declare pour " + tool, "error": ""}

func _t_toolerrorcode_lookup(args: Dictionary) -> Dictionary:
	## cherche un code declare pour un TOOL.
	var tool: String = str(args.get("tool", "")).strip_edges()
	var code: String = str(args.get("code", "")).strip_edges()
	if tool == "" or code == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "tool et code requis"}
	var cle: String = tool + ":" + code
	if not codes.has(cle):
		return {"ok": false, "resultat": "", "error": "code inconnu : " + cle}
	var e: Dictionary = codes[cle]
	var lignes: Array = []
	lignes.append(cle)
	lignes.append("fr : " + str(e.get("message_fr", "")))
	lignes.append("en : " + str(e.get("message_en", "")))
	lignes.append("remede : " + str(e.get("remede", "")))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["toolerrorcode_add", "toolerrorcode_lookup", "toolerrorcode_export", "toolerrorcode_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"toolerrorcode_add": "_t_toolerrorcode_add", "toolerrorcode_lookup": "_t_toolerrorcode_lookup", "toolerrorcode_export": "_t_toolerrorcode_export", "toolerrorcode_import": "_t_toolerrorcode_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "toolerrorcodekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	codes.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ToolErrorCode v1-2")
	lignes.append("codes : " + str(codes.size()) + "/" + str(PLAFOND_CODES))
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
	var r1: Dictionary = run({"action": "toolerrorcode_add", "tool": "patch", "code": "E1", "message_fr": "fichier absent", "message_en": "file missing", "remede": "verifier le chemin"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("add en echec")
	var r2: Dictionary = run({"action": "toolerrorcode_lookup", "tool": "patch", "code": "E1"})
	if not bool(r2.get("ok", false)) or not str(r2.get("resultat", "")).contains("file missing"):
		echecs += 1
		notes.append("lookup attendu")
	var r3: Dictionary = run({"action": "toolerrorcode_lookup", "tool": "patch", "code": "E9"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("code inconnu accepte")
	var rex: Dictionary = run({"action": "toolerrorcode_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ToolErrorCode = ToolErrorCode.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "codes": codes, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("codes") and typeof(d["codes"]) == TYPE_DICTIONARY:
		codes = d["codes"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_toolerrorcode_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_toolerrorcode_import(args: Dictionary) -> Dictionary:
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
