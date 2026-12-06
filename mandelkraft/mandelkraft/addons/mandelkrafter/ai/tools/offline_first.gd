# addons/mandelkrafter/ai/tools/offline_first.gd - classe OfflineFirst - Kit 450 offlinefirstkit - lot 45 - RESEAU LOCAL V3 - v1-2
# audit hors ligne : chemin declare par fonctionnalite (local, degrade, refuse), couverture.
class_name OfflineFirst
extends RefCounted

const MARQUEUR: String = "offlinefirstkit-v1-2"

const PLAFOND_FONCTIONNALITES: int = 128
const CHEMINS_VALIDES: Array = ["local", "degrade", "refuse"]

var chemin_fichier: String = "user://ia/offlinefirstkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var fonctionnalites: Dictionary = {}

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

func _t_offlinefirst_audit(args: Dictionary) -> Dictionary:
	## declare le chemin hors ligne d une fonctionnalite, ou audite la couverture si aucune declaration.
	var nom: String = str(args.get("fonctionnalite", "")).strip_edges()
	if nom == "":
		return _audit_couverture()
	var chemin: String = str(args.get("chemin", "")).strip_edges()
	if not CHEMINS_VALIDES.has(chemin):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "chemin invalide (valides : " + ", ".join(CHEMINS_VALIDES) + ")"}
	if fonctionnalites.size() >= PLAFOND_FONCTIONNALITES and not fonctionnalites.has(nom):
		return {"ok": false, "resultat": "", "error": "plafond fonctionnalites atteint"}
	fonctionnalites[nom] = chemin
	_sauver()
	return {"ok": true, "resultat": nom + " : " + chemin, "error": ""}

func _audit_couverture() -> Dictionary:
	if fonctionnalites.is_empty():
		return {"ok": true, "resultat": "aucune fonctionnalite declaree", "error": ""}
	var local: int = 0
	var degrade: int = 0
	var refuse: int = 0
	for n: String in fonctionnalites:
		var c: String = str(fonctionnalites[n])
		if c == "local":
			local += 1
		elif c == "degrade":
			degrade += 1
		else:
			refuse += 1
	var total: int = fonctionnalites.size()
	var couverture: float = float(local + degrade) / float(total) * 100.0
	var lignes: Array = []
	lignes.append("fonctionnalites : " + str(total))
	lignes.append("local : " + str(local) + ", degrade : " + str(degrade) + ", refuse : " + str(refuse))
	lignes.append("couverture hors ligne : " + str(snappedf(couverture, 0.1)) + "%")
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "couverture": couverture}

const ACTIONS: Array = ["offlinefirst_audit", "offlinefirst_export", "offlinefirst_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"offlinefirst_audit": "_t_offlinefirst_audit", "offlinefirst_export": "_t_offlinefirst_export", "offlinefirst_import": "_t_offlinefirst_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "offlinefirstkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	fonctionnalites.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("OfflineFirst v1-2")
	lignes.append("fonctionnalites : " + str(fonctionnalites.size()) + "/" + str(PLAFOND_FONCTIONNALITES))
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
	var r1: Dictionary = run({"action": "offlinefirst_audit", "fonctionnalite": "chat", "chemin": "local"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("declaration en echec")
	var r2: Dictionary = run({"action": "offlinefirst_audit", "fonctionnalite": "surf", "chemin": "magie"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("chemin invalide accepte")
	var r3: Dictionary = run({"action": "offlinefirst_audit"})
	if not bool(r3.get("ok", false)) or not r3.has("couverture"):
		echecs += 1
		notes.append("audit attendu")
	var rex: Dictionary = run({"action": "offlinefirst_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: OfflineFirst = OfflineFirst.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "fonctionnalites": fonctionnalites, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("fonctionnalites") and typeof(d["fonctionnalites"]) == TYPE_DICTIONARY:
		fonctionnalites = d["fonctionnalites"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_offlinefirst_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_offlinefirst_import(args: Dictionary) -> Dictionary:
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
