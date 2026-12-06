# addons/mandelkrafter/ai/tools/uid_check.gd - classe UidCheck - Kit 463 uidcheckkit - lot 47 - GODOT SPECIFIQUE V2 - v1-2
# uids : fichiers declares avec leur uid, references declarees, doublons et orphelins, lecture seule.
class_name UidCheck
extends RefCounted

const MARQUEUR: String = "uidcheckkit-v1-2"

const PLAFOND_UIDS: int = 512

var chemin_fichier: String = "user://ia/uidcheckkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var dernier_rapport: String = ""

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

func _t_uidcheck_scan(args: Dictionary) -> Dictionary:
	## verifie des uids declares : fichiers -> {fichier: uid} ; references : [uid].
	var fichiers: Dictionary = args.get("fichiers", {})
	if fichiers.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "fichiers manquants"}
	var references: Array = args.get("references", [])
	var vus: Dictionary = {}
	var doublons: Array = []
	var invalides: Array = []
	var nb: int = 0
	for f: String in fichiers:
		var u: String = str(fichiers[f])
		if nb >= PLAFOND_UIDS:
			break
		nb += 1
		if not u.begins_with("uid://"):
			invalides.append(f + " : " + u)
			continue
		if vus.has(u):
			doublons.append(u + " (" + str(vus[u]) + " et " + f + ")")
		else:
			vus[u] = f
	var orphelins: Array = []
	for r: String in references:
		if not vus.has(str(r)):
			orphelins.append(str(r))
	var lignes: Array = []
	lignes.append("uids : " + str(nb) + "/" + str(PLAFOND_UIDS))
	lignes.append("doublons : " + str(doublons.size()))
	for d: String in doublons:
		lignes.append(d)
	lignes.append("invalides : " + str(invalides.size()))
	lignes.append("orphelins (references sans fichier) : " + str(orphelins.size()))
	for o: String in orphelins:
		lignes.append(o)
	dernier_rapport = "\n".join(lignes)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "doublons": doublons, "orphelins": orphelins}

const ACTIONS: Array = ["uidcheck_scan", "uidcheck_export", "uidcheck_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"uidcheck_scan": "_t_uidcheck_scan", "uidcheck_export": "_t_uidcheck_export", "uidcheck_import": "_t_uidcheck_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "uidcheckkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("UidCheck v1-2")
	lignes.append("plafond uids : " + str(PLAFOND_UIDS))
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
	var r1: Dictionary = run({"action": "uidcheck_scan", "fichiers": {"a.tscn": "uid://abc"}, "references": ["uid://abc"]})
	if not bool(r1.get("ok", false)) or int(r1.get("doublons", []).size()) != 0 or int(r1.get("orphelins", []).size()) != 0:
		echecs += 1
		notes.append("etat sain attendu")
	var r2: Dictionary = run({"action": "uidcheck_scan", "fichiers": {"a.tscn": "uid://abc", "b.tscn": "uid://abc"}})
	if not bool(r2.get("ok", false)) or int(r2.get("doublons", []).size()) != 1:
		echecs += 1
		notes.append("doublon attendu")
	var r3: Dictionary = run({"action": "uidcheck_scan", "fichiers": {"a.tscn": "abc"}})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("invalides : 1"):
		echecs += 1
		notes.append("uid invalide attendu")
	var rex: Dictionary = run({"action": "uidcheck_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: UidCheck = UidCheck.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "dernier_rapport": dernier_rapport, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_uidcheck_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_uidcheck_import(args: Dictionary) -> Dictionary:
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
