# addons/mandelkrafter/ai/core/degrade_lib.gd - classe DegradeLib - Kit 416 degradelibkit - lot 42 - AUTONOMIE V5 - v1-2
# degradations : service + mode normal + mode degrade + etat courant.
class_name DegradeLib
extends RefCounted

const MARQUEUR: String = "degradelibkit-v1-2"

const PLAFOND_SERVICES: int = 64

var chemin_fichier: String = "user://ia/degradelibkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var services: Dictionary = {}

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

func _t_degradelib_declare(args: Dictionary) -> Dictionary:
	## declare un service : mode normal + mode degrade (fonctionnalite reduite ou alternative).
	var service: String = str(args.get("service", "")).strip_edges()
	var normal: String = str(args.get("normal", "")).strip_edges()
	var degrade: String = str(args.get("degrade", "")).strip_edges()
	if service == "" or normal == "" or degrade == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "service, normal et degrade requis"}
	if services.size() >= PLAFOND_SERVICES and not services.has(service):
		return {"ok": false, "resultat": "", "error": "plafond services atteint"}
	services[service] = {"normal": normal, "degrade": degrade, "etat": "normal", "declenchements": 0}
	_sauver()
	return {"ok": true, "resultat": "service declare : " + service, "error": ""}

func _t_degradelib_declencher(args: Dictionary) -> Dictionary:
	## bascule un service en mode degrade et annonce le changement.
	var service: String = str(args.get("service", "")).strip_edges()
	if service == "" or not services.has(service):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "service inconnu : " + service}
	var s: Dictionary = services[service] as Dictionary
	if str(s.get("etat", "normal")) == "degrade":
		return {"ok": true, "resultat": "service deja en mode degrade : " + service, "error": ""}
	s["etat"] = "degrade"
	s["declenchements"] = int(s.get("declenchements", 0)) + 1
	services[service] = s
	_sauver()
	var annonce: String = "ANNONCE : " + service + " passe en mode degrade (alternative : " + str(s.get("degrade", "")) + ")"
	return {"ok": true, "resultat": annonce, "error": ""}

func _t_degradelib_restaurer(args: Dictionary) -> Dictionary:
	## retour au mode normal pour un service.
	var service: String = str(args.get("service", "")).strip_edges()
	if service == "" or not services.has(service):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "service inconnu : " + service}
	var s: Dictionary = services[service] as Dictionary
	s["etat"] = "normal"
	services[service] = s
	_sauver()
	return {"ok": true, "resultat": "service restaure : " + service, "error": ""}

func _t_degradelib_status(args: Dictionary) -> Dictionary:
	## etat de tous les services, filtre optionnel par service.
	if services.is_empty():
		return {"ok": true, "resultat": "aucun service declare", "error": ""}
	var filtre: String = str(args.get("service", ""))
	var lignes: Array = []
	var cles: Array = services.keys()
	cles.sort()
	for c: String in cles:
		if filtre != "" and c != filtre:
			continue
		var s: Dictionary = services[c] as Dictionary
		lignes.append(c + " : " + str(s.get("etat", "?")) + " (degrade : " + str(s.get("degrade", "")) + ", declenchements : " + str(int(s.get("declenchements", 0))) + ")")
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["degradelib_declare", "degradelib_declencher", "degradelib_restaurer", "degradelib_status", "degradelib_export", "degradelib_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"degradelib_declare": "_t_degradelib_declare", "degradelib_declencher": "_t_degradelib_declencher", "degradelib_restaurer": "_t_degradelib_restaurer", "degradelib_status": "_t_degradelib_status", "degradelib_export": "_t_degradelib_export", "degradelib_import": "_t_degradelib_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "degradelibkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	services.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("DegradeLib v1-2")
	lignes.append("services : " + str(services.size()) + "/" + str(PLAFOND_SERVICES))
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
	var r1: Dictionary = run({"action": "degradelib_declare", "service": "recherche", "normal": "index complet", "degrade": "index partiel"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("declare en echec")
	var r2: Dictionary = run({"action": "degradelib_declencher", "service": "recherche"})
	if not bool(r2.get("ok", false)) or not str(r2.get("resultat", "")).begins_with("ANNONCE"):
		echecs += 1
		notes.append("annonce attendue")
	var r3: Dictionary = run({"action": "degradelib_declencher", "service": "inconnu"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("service inconnu accepte")
	var rex: Dictionary = run({"action": "degradelib_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: DegradeLib = DegradeLib.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "services": services, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("services") and typeof(d["services"]) == TYPE_DICTIONARY:
		services = d["services"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_degradelib_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_degradelib_import(args: Dictionary) -> Dictionary:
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
