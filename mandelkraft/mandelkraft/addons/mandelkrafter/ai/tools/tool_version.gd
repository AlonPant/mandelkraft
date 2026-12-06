# addons/mandelkrafter/ai/tools/tool_version.gd - classe ToolVersion - Kit 435 toolversionkit - lot 44 - PROTOCOLE ET OUTILS V2 - v1-2
# versionnage : signature par TOOL, changelog, compatibilite entre versions.
class_name ToolVersion
extends RefCounted

const MARQUEUR: String = "toolversionkit-v1-2"

const PLAFOND_VERSIONS: int = 64
const VERSION_INITIALE: int = 1

var chemin_fichier: String = "user://ia/toolversionkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var versions: Dictionary = {}
var signatures: Dictionary = {}
var changelogs: Dictionary = {}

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

func _t_toolversion_show(args: Dictionary) -> Dictionary:
	## affiche version, signature et changelog d un TOOL.
	var tool: String = str(args.get("tool", "")).strip_edges()
	if tool == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "tool manquant"}
	if not versions.has(tool):
		return {"ok": false, "resultat": "", "error": "tool inconnu : " + tool}
	var lignes: Array = []
	lignes.append(tool + " v" + str(versions[tool]))
	lignes.append("signature : " + str(signatures.get(tool, "non declaree")))
	var log: Array = changelogs.get(tool, [])
	for e: String in log:
		lignes.append("  - " + e)
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

func _t_toolversion_bump(args: Dictionary) -> Dictionary:
	## incremente la version d un TOOL, enregistre signature et note de changelog.
	var tool: String = str(args.get("tool", "")).strip_edges()
	var signature: String = str(args.get("signature", "")).strip_edges()
	var note: String = str(args.get("note", "")).strip_edges()
	if tool == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "tool manquant"}
	if versions.size() >= PLAFOND_VERSIONS and not versions.has(tool):
		return {"ok": false, "resultat": "", "error": "plafond versions atteint"}
	var ancienne: int = int(versions.get(tool, VERSION_INITIALE - 1))
	versions[tool] = ancienne + 1
	if signature != "":
		signatures[tool] = signature
	if note != "":
		var log: Array = changelogs.get(tool, [])
		log.append("v" + str(versions[tool]) + " : " + note)
		changelogs[tool] = log
	_sauver()
	var compat: String = "compatible"
	if signature != "" and str(signatures.get(tool, "")) != signature and ancienne >= VERSION_INITIALE:
		compat = "signature modifiee, verifier compatibilite"
	return {"ok": true, "resultat": tool + " v" + str(ancienne) + " -> v" + str(versions[tool]) + " (" + compat + ")", "error": ""}

const ACTIONS: Array = ["toolversion_show", "toolversion_bump", "toolversion_export", "toolversion_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"toolversion_show": "_t_toolversion_show", "toolversion_bump": "_t_toolversion_bump", "toolversion_export": "_t_toolversion_export", "toolversion_import": "_t_toolversion_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "toolversionkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	versions.clear()
	signatures.clear()
	changelogs.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ToolVersion v1-2")
	lignes.append("tools versionnes : " + str(versions.size()) + "/" + str(PLAFOND_VERSIONS))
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
	var r1: Dictionary = run({"action": "toolversion_bump", "tool": "patch", "signature": "fichier:string", "note": "creation"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("bump en echec")
	var r2: Dictionary = run({"action": "toolversion_show", "tool": "patch"})
	if not bool(r2.get("ok", false)) or not str(r2.get("resultat", "")).contains("v2"):
		echecs += 1
		notes.append("show attendu en v2")
	var r3: Dictionary = run({"action": "toolversion_show", "tool": "inconnu"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("tool inconnu accepte")
	var rex: Dictionary = run({"action": "toolversion_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ToolVersion = ToolVersion.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "versions": versions, "signatures": signatures, "changelogs": changelogs, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("versions") and typeof(d["versions"]) == TYPE_DICTIONARY:
		versions = d["versions"]
	if d.has("signatures") and typeof(d["signatures"]) == TYPE_DICTIONARY:
		signatures = d["signatures"]
	if d.has("changelogs") and typeof(d["changelogs"]) == TYPE_DICTIONARY:
		changelogs = d["changelogs"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_toolversion_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_toolversion_import(args: Dictionary) -> Dictionary:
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
