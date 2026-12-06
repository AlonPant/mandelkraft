# addons/mandelkrafter/ai/tools/qualification.gd - classe Qualification - Kit 491 qualificationkit - lot 50 - GOUVERNANCE FINALE ET EPILOGUE - v1-2
# qualification : preuves par monolithe (tests, verdict, empreinte), dossier versionne, conformite.
class_name Qualification
extends RefCounted

const MARQUEUR: String = "qualificationkit-v1-2"

const PREUVES_REQUISES: int = 3
const PLAFOND_DOSSIERS: int = 64

var chemin_fichier: String = "user://ia/qualificationkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var dossiers: Dictionary = {}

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

func _t_qualification_build(args: Dictionary) -> Dictionary:
	## rassemble les preuves d un monolithe : nom, tests (nb), verdict, empreinte, jules (bool).
	var nom: String = str(args.get("monolithe", ""))
	if nom == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "monolithe manquant"}
	var dossier: Dictionary = {
		"tests": int(args.get("tests", 0)),
		"verdict": str(args.get("verdict", "")),
		"empreinte": str(args.get("empreinte", "")),
		"jules": bool(args.get("jules", false)),
		"date": _horodatage()
	}
	if dossiers.size() >= PLAFOND_DOSSIERS and not dossiers.has(nom):
		return {"ok": false, "resultat": "", "error": "plafond de dossiers atteint"}
	dossiers[nom] = dossier
	_sauver()
	return {"ok": true, "resultat": "dossier " + nom + " enregistre", "error": ""}

func _t_qualification_show(args: Dictionary) -> Dictionary:
	## rapport de conformite d un dossier : preuves presentes ou manquantes.
	var nom: String = str(args.get("monolithe", ""))
	if not dossiers.has(nom):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "dossier inconnu"}
	var d: Dictionary = dossiers[nom]
	var manquantes: Array = []
	if int(d.get("tests", 0)) <= 0:
		manquantes.append("tests")
	if str(d.get("verdict", "")) == "":
		manquantes.append("verdict")
	if str(d.get("empreinte", "")) == "":
		manquantes.append("empreinte")
	if not bool(d.get("jules", false)):
		manquantes.append("jules")
	var lignes: Array = []
	lignes.append("dossier : " + nom)
	lignes.append("preuves manquantes : " + (", ".join(manquantes) if manquantes.size() > 0 else "aucune"))
	var conforme: bool = manquantes.is_empty()
	lignes.append("conformite : " + ("OK" if conforme else "INCOMPLETE"))
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "conforme": conforme}

const ACTIONS: Array = ["qualification_build", "qualification_show", "qualification_export", "qualification_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"qualification_build": "_t_qualification_build", "qualification_show": "_t_qualification_show", "qualification_export": "_t_qualification_export", "qualification_import": "_t_qualification_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "qualificationkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dossiers.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Qualification v1-2")
	lignes.append("dossiers : " + str(dossiers.size()) + "/" + str(PLAFOND_DOSSIERS))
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
	var r1: Dictionary = run({"action": "qualification_build", "monolithe": "m1", "tests": 10, "verdict": "OK", "empreinte": "abc123", "jules": true})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("dossier attendu")
	var r2: Dictionary = run({"action": "qualification_show", "monolithe": "m1"})
	if not bool(r2.get("ok", false)) or not bool(r2.get("conforme", false)):
		echecs += 1
		notes.append("conformite attendue")
	var r3: Dictionary = run({"action": "qualification_show", "monolithe": "zz"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("dossier inconnu accepte")
	var rex: Dictionary = run({"action": "qualification_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Qualification = Qualification.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "dossiers": dossiers, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("dossiers") and typeof(d["dossiers"]) == TYPE_DICTIONARY:
		dossiers = d["dossiers"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_qualification_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_qualification_import(args: Dictionary) -> Dictionary:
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
