# addons/mandelkrafter/ai/tools/tool_alias.gd - classe ToolAlias - Kit 434 toolaliaskit - lot 44 - PROTOCOLE ET OUTILS V2 - v1-2
# alias : nom court vers nom canonique, ambiguite refusee, resolution.
class_name ToolAlias
extends RefCounted

const MARQUEUR: String = "toolaliaskit-v1-2"

const PLAFOND_ALIAS: int = 128

var chemin_fichier: String = "user://ia/toolaliaskit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var alias: Dictionary = {}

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

func _t_toolalias_add(args: Dictionary) -> Dictionary:
	## declare un alias vers un nom canonique ; refuse l ambiguite (alias deja mappe autre part).
	var nom: String = str(args.get("alias", "")).strip_edges()
	var canonique: String = str(args.get("canonique", "")).strip_edges()
	if nom == "" or canonique == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "alias et canonique requis"}
	if alias.size() >= PLAFOND_ALIAS and not alias.has(nom):
		return {"ok": false, "resultat": "", "error": "plafond alias atteint"}
	if alias.has(nom) and str(alias[nom]) != canonique:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "ambiguite : " + nom + " deja mappe vers " + str(alias[nom])}
	alias[nom] = canonique
	_sauver()
	return {"ok": true, "resultat": "alias " + nom + " -> " + canonique, "error": ""}

func _t_toolalias_resolve(args: Dictionary) -> Dictionary:
	## resolve un alias vers son nom canonique.
	var nom: String = str(args.get("alias", "")).strip_edges()
	if nom == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "alias manquant"}
	if not alias.has(nom):
		return {"ok": true, "resultat": "pas d alias pour " + nom, "error": "", "canonique": nom}
	return {"ok": true, "resultat": nom + " -> " + str(alias[nom]), "error": "", "canonique": str(alias[nom])}

const ACTIONS: Array = ["toolalias_add", "toolalias_resolve", "toolalias_export", "toolalias_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"toolalias_add": "_t_toolalias_add", "toolalias_resolve": "_t_toolalias_resolve", "toolalias_export": "_t_toolalias_export", "toolalias_import": "_t_toolalias_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "toolaliaskit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	alias.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ToolAlias v1-2")
	lignes.append("alias : " + str(alias.size()) + "/" + str(PLAFOND_ALIAS))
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
	var r1: Dictionary = run({"action": "toolalias_add", "alias": "pk", "canonique": "patchkit"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("add en echec")
	var r2: Dictionary = run({"action": "toolalias_add", "alias": "pk", "canonique": "autre"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("ambiguite acceptee")
	var r3: Dictionary = run({"action": "toolalias_resolve", "alias": "pk"})
	if not bool(r3.get("ok", false)) or str(r3.get("canonique", "")) != "patchkit":
		echecs += 1
		notes.append("resolution attendue")
	var rex: Dictionary = run({"action": "toolalias_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ToolAlias = ToolAlias.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "alias": alias, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("alias") and typeof(d["alias"]) == TYPE_DICTIONARY:
		alias = d["alias"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_toolalias_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_toolalias_import(args: Dictionary) -> Dictionary:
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
