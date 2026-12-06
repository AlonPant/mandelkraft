# addons/mandelkrafter/ai/core/policy.gd - classe Policy - Kit 414 policykit - lot 42 - AUTONOMIE V5 - v1-2
# politiques declaratives : domaines + conditions + actions, versionnees, journal des applications.
class_name Policy
extends RefCounted

const MARQUEUR: String = "policykit-v1-2"

const PLAFOND_POLITIQUES: int = 128
const PLAFOND_JOURNAL: int = 64
const VERSION_ETAT: int = 1

var chemin_fichier: String = "user://ia/policykit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var politiques: Dictionary = {}
var applications: Array = []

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

func _t_policy_add(args: Dictionary) -> Dictionary:
	## declare une politique : domaine + condition + action.
	var domaine: String = str(args.get("domaine", "")).strip_edges()
	var condition: String = str(args.get("condition", "")).strip_edges()
	var action: String = str(args.get("action_cible", args.get("action", ""))).strip_edges()
	if domaine == "" or condition == "" or action == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "domaine, condition et action requis"}
	var cle: String = domaine + ":" + condition
	var version: int = 1
	if politiques.has(cle):
		var ancienne: Dictionary = politiques[cle] as Dictionary
		version = int(ancienne.get("version", 1)) + 1
	if politiques.size() >= PLAFOND_POLITIQUES and not politiques.has(cle):
		return {"ok": false, "resultat": "", "error": "plafond politiques atteint"}
	politiques[cle] = {"domaine": domaine, "condition": condition, "action": action, "version": version}
	_sauver()
	return {"ok": true, "resultat": "politique " + cle + " v" + str(version), "error": ""}

func _t_policy_list(args: Dictionary) -> Dictionary:
	## liste les politiques, filtre par domaine optionnel.
	var filtre: String = str(args.get("domaine", ""))
	var lignes: Array = []
	var cles: Array = politiques.keys()
	cles.sort()
	for c: String in cles:
		var p: Dictionary = politiques[c] as Dictionary
		if filtre != "" and str(p.get("domaine", "")) != filtre:
			continue
		lignes.append(c + " -> " + str(p.get("action", "")) + " (v" + str(int(p.get("version", 1))) + ")")
	if lignes.is_empty():
		return {"ok": true, "resultat": "aucune politique" if filtre == "" else "aucune politique pour " + filtre, "error": ""}
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

func _t_policy_check(args: Dictionary) -> Dictionary:
	## verifie une decision : renvoie l action de la premiere politique du domaine dont la condition est contenue.
	var domaine: String = str(args.get("domaine", "")).strip_edges()
	var decision: String = str(args.get("decision", "")).strip_edges()
	if domaine == "" or decision == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "domaine et decision requis"}
	var cles: Array = politiques.keys()
	cles.sort()
	for c: String in cles:
		var p: Dictionary = politiques[c] as Dictionary
		if str(p.get("domaine", "")) != domaine:
			continue
		if decision.contains(str(p.get("condition", ""))):
			if applications.size() >= PLAFOND_JOURNAL:
				applications.pop_front()
			applications.append({"cle": c, "decision": decision, "horodatage": _horodatage()})
			_sauver()
			return {"ok": true, "resultat": "action : " + str(p.get("action", "")), "error": "", "action": str(p.get("action", ""))}
	return {"ok": true, "resultat": "aucune politique applicable", "error": ""}

func _t_policy_remove(args: Dictionary) -> Dictionary:
	## supprime une politique par cle domaine:condition.
	var cle: String = str(args.get("cle", "")).strip_edges()
	if cle == "" or not politiques.has(cle):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "cle inconnue : " + cle}
	politiques.erase(cle)
	_sauver()
	return {"ok": true, "resultat": "politique supprimee : " + cle, "error": ""}

const ACTIONS: Array = ["policy_add", "policy_list", "policy_check", "policy_remove", "policy_export", "policy_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"policy_add": "_t_policy_add", "policy_list": "_t_policy_list", "policy_check": "_t_policy_check", "policy_remove": "_t_policy_remove", "policy_export": "_t_policy_export", "policy_import": "_t_policy_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "policykit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	politiques.clear()
	applications.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Policy v1-2")
	lignes.append("politiques : " + str(politiques.size()) + "/" + str(PLAFOND_POLITIQUES))
	lignes.append("applications journalisees : " + str(applications.size()))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_policy_add({"domaine": "ecriture", "condition": "gros", "action": "demander"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("add en echec")
	var r2: Dictionary = _t_policy_check({"domaine": "ecriture", "decision": "patch gros fichier"})
	if not bool(r2.get("ok", false)) or str(r2.get("action", "")) != "demander":
		echecs += 1
		notes.append("check attendu demander")
	var r3: Dictionary = _t_policy_add({"domaine": "", "condition": "a", "action": "b"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("domaine vide accepte")
	var rex: Dictionary = _t_policy_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Policy = Policy.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "politiques": politiques, "applications": applications, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("politiques") and typeof(d["politiques"]) == TYPE_DICTIONARY:
		politiques = d["politiques"]
	if d.has("applications") and typeof(d["applications"]) == TYPE_ARRAY:
		applications = d["applications"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_policy_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_policy_import(args: Dictionary) -> Dictionary:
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

