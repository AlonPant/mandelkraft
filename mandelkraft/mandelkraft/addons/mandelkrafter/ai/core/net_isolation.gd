# addons/mandelkrafter/ai/core/net_isolation.gd - classe NetIsolation - Kit 445 netisolationkit - lot 45 - RESEAU LOCAL V3 - v1-2
# mode isole : points d appel declares autorises ou non, fuites detectees, rapport.
class_name NetIsolation
extends RefCounted

const MARQUEUR: String = "netisolationkit-v1-2"

const PLAFOND_POINTS: int = 64
const PLAFOND_FUITES: int = 128

var chemin_fichier: String = "user://ia/netisolationkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var points: Dictionary = {}
var fuites: Array = []
var mode_isole: bool = false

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

func _t_netisolation_check(args: Dictionary) -> Dictionary:
	## declare un point d appel (autorise ou non) ou verifie l etat d isolation.
	var point: String = str(args.get("point", "")).strip_edges()
	if point == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "point manquant"}
	if args.has("autorise"):
		if points.size() >= PLAFOND_POINTS and not points.has(point):
			return {"ok": false, "resultat": "", "error": "plafond points atteint"}
		points[point] = bool(args.get("autorise", false))
		_sauver()
		return {"ok": true, "resultat": "point " + point + " : " + ("autorise" if bool(points[point]) else "interdit"), "error": ""}
	if not points.has(point):
		return {"ok": false, "resultat": "", "error": "point inconnu : " + point}
	var autorise: bool = bool(points[point])
	if mode_isole and not autorise:
		if fuites.size() >= PLAFOND_FUITES:
			fuites.pop_front()
		fuites.append({"point": point, "horodatage": _horodatage()})
		_sauver()
		return {"ok": true, "resultat": "FUITE detectee : " + point + " (mode isole)", "error": "", "fuite": true}
	return {"ok": true, "resultat": point + " : conforme", "error": "", "fuite": false}

const ACTIONS: Array = ["netisolation_check", "netisolation_export", "netisolation_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"netisolation_check": "_t_netisolation_check", "netisolation_export": "_t_netisolation_export", "netisolation_import": "_t_netisolation_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "netisolationkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	points.clear()
	fuites.clear()
	mode_isole = false
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("NetIsolation v1-2")
	lignes.append("mode isole : " + ("oui" if mode_isole else "non"))
	lignes.append("points declares : " + str(points.size()) + "/" + str(PLAFOND_POINTS))
	lignes.append("fuites : " + str(fuites.size()))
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
	run({"action": "netisolation_check", "point": "ollama_local", "autorise": true})
	run({"action": "netisolation_check", "point": "web", "autorise": false})
	mode_isole = true
	var r1: Dictionary = run({"action": "netisolation_check", "point": "ollama_local"})
	if bool(r1.get("fuite", true)):
		echecs += 1
		notes.append("point autorise signale comme fuite")
	var r2: Dictionary = run({"action": "netisolation_check", "point": "web"})
	if not bool(r2.get("fuite", false)):
		echecs += 1
		notes.append("fuite non detectee")
	var r3: Dictionary = run({"action": "netisolation_check", "point": "inconnu"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("point inconnu accepte")
	var rex: Dictionary = run({"action": "netisolation_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: NetIsolation = NetIsolation.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "points": points, "fuites": fuites, "mode_isole": mode_isole, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("points") and typeof(d["points"]) == TYPE_DICTIONARY:
		points = d["points"]
	if d.has("fuites") and typeof(d["fuites"]) == TYPE_ARRAY:
		fuites = d["fuites"]
	if d.has("mode_isole") and typeof(d["mode_isole"]) == TYPE_INT:
		mode_isole = int(d["mode_isole"])
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_netisolation_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_netisolation_import(args: Dictionary) -> Dictionary:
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
