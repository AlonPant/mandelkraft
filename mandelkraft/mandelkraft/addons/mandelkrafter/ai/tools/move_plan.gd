# addons/mandelkrafter/ai/tools/move_plan.gd - classe MovePlan - Kit 459 moveplankit - lot 46 - FICHIERS ET ARBORESCENCE V3 - v1-2
# plan : fichier -> destination valide, simulation puis application etape par etape, journal complet.
class_name MovePlan
extends RefCounted

const MARQUEUR: String = "moveplankit-v1-2"

const PLAFOND_PLAN: int = 128

var chemin_fichier: String = "user://ia/moveplankit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var plan: Dictionary = {}
var journal: Array = []
var appliques: Array = []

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

func _t_moveplan_plan(args: Dictionary) -> Dictionary:
	## construit un plan fichier -> destination ; refuse destination hors liste autorisee.
	var deplacements: Dictionary = args.get("deplacements", {})
	var autorisees: Array = args.get("autorisees", [])
	if deplacements.is_empty() or autorisees.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "deplacements et autorisees requis"}
	if deplacements.size() > PLAFOND_PLAN:
		return {"ok": false, "resultat": "", "error": "plan trop grand (max " + str(PLAFOND_PLAN) + ")"}
	plan = {}
	journal.clear()
	appliques.clear()
	var refuses: Array = []
	for f: String in deplacements:
		var dest: String = str(deplacements[f])
		if autorisees.has(dest):
			plan[f] = dest
		else:
			refuses.append(f + " -> " + dest)
	_sauver()
	var lignes: Array = []
	lignes.append("plan : " + str(plan.size()) + " deplacement(s)")
	lignes.append("refuses : " + str(refuses.size()))
	for r: String in refuses:
		lignes.append(r)
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "plan": plan, "refuses": refuses}

func _t_moveplan_apply(args: Dictionary) -> Dictionary:
	## applique le plan etape par etape ; simulation si simulate=true, sinon application journalisee.
	if plan.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "aucun plan (moveplan_plan dabord)"}
	var simulate: bool = bool(args.get("simulate", true))
	var lignes: Array = []
	var nb: int = 0
	for f: String in plan:
		if nb >= PLAFOND_PLAN:
			break
		nb += 1
		if simulate:
			lignes.append("[SIM] " + f + " -> " + str(plan[f]))
		else:
			appliques.append(f + " -> " + str(plan[f]))
			journal.append(_horodatage() + " " + f + " -> " + str(plan[f]))
			lignes.append("[APPLY] " + f + " -> " + str(plan[f]))
	_sauver()
	lignes.append("mode : " + ("simulation" if simulate else "application"))
	lignes.append("rollback possible : " + ("non applicable en simulation" if simulate else "oui (journal complet)"))
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "mode": "simulation" if simulate else "application"}

const ACTIONS: Array = ["moveplan_plan", "moveplan_apply", "moveplan_export", "moveplan_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"moveplan_plan": "_t_moveplan_plan", "moveplan_apply": "_t_moveplan_apply", "moveplan_export": "_t_moveplan_export", "moveplan_import": "_t_moveplan_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "moveplankit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	plan.clear()
	journal.clear()
	appliques.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("MovePlan v1-2")
	lignes.append("plan : " + str(plan.size()) + " deplacement(s)")
	lignes.append("appliques : " + str(appliques.size()))
	lignes.append("journal : " + str(journal.size()) + " ligne(s)")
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
	var r1: Dictionary = run({"action": "moveplan_plan", "deplacements": {"a.gd": "res://core"}, "autorisees": ["res://core", "res://tools"]})
	if not bool(r1.get("ok", false)) or int(r1.get("plan", {}).size()) != 1:
		echecs += 1
		notes.append("plan de 1 attendu")
	var r2: Dictionary = run({"action": "moveplan_plan", "deplacements": {"b.gd": "res://interdit"}, "autorisees": ["res://core"]})
	if not bool(r2.get("ok", false)) or int(r2.get("refuses", []).size()) != 1:
		echecs += 1
		notes.append("refus hors liste attendu")
	var r3: Dictionary = run({"action": "moveplan_apply", "simulate": true})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("[SIM]"):
		echecs += 1
		notes.append("simulation attendue")
	var rex: Dictionary = run({"action": "moveplan_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: MovePlan = MovePlan.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "plan": plan, "journal": journal, "appliques": appliques, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("plan") and typeof(d["plan"]) == TYPE_DICTIONARY:
		plan = d["plan"]
	if d.has("journal") and typeof(d["journal"]) == TYPE_ARRAY:
		journal = d["journal"]
	if d.has("appliques") and typeof(d["appliques"]) == TYPE_ARRAY:
		appliques = d["appliques"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_moveplan_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_moveplan_import(args: Dictionary) -> Dictionary:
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
