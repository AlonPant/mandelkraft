# addons/mandelkrafter/ai/tools/provenance.gd - classe Provenance - Kit 492 provenancekit - lot 50 - GOUVERNANCE FINALE ET EPILOGUE - v1-2
# provenance : registre fichier -> (monolithe, version, mission), historique conserve.
class_name Provenance
extends RefCounted

const MARQUEUR: String = "provenancekit-v1-2"

const PLAFOND_REGISTRE: int = 512

var chemin_fichier: String = "user://ia/provenancekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var registre: Dictionary = {}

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

func _t_provenance_lookup(args: Dictionary) -> Dictionary:
	## declare la provenance d un fichier : fichier, monolithe, version, mission.
	var fichier: String = str(args.get("fichier", ""))
	var monolithe: String = str(args.get("monolithe", ""))
	if fichier == "" or monolithe == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "fichier ou monolithe manquant"}
	if registre.size() >= PLAFOND_REGISTRE and not registre.has(fichier):
		return {"ok": false, "resultat": "", "error": "plafond de registre atteint"}
	var entree: Dictionary = {"monolithe": monolithe, "version": str(args.get("version", "v1-2")), "mission": str(args.get("mission", "")), "date": _horodatage()}
	if registre.has(fichier):
		(registre[fichier] as Array).append(entree)
	else:
		registre[fichier] = [entree]
	_sauver()
	return {"ok": true, "resultat": fichier + " <- " + monolithe + " (" + str(entree["version"]) + ")", "error": ""}

func _t_provenance_report(args: Dictionary) -> Dictionary:
	## rapport par fichier : derniere provenance connue.
	var fichier: String = str(args.get("fichier", ""))
	if fichier == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "fichier manquant"}
	if not registre.has(fichier):
		return {"ok": false, "resultat": "", "error": "fichier sans provenance"}
	var historique: Array = registre[fichier]
	var derniere: Dictionary = historique[historique.size() - 1]
	var lignes: Array = []
	lignes.append("fichier : " + fichier)
	lignes.append("monolithe : " + str(derniere.get("monolithe", "")))
	lignes.append("version : " + str(derniere.get("version", "")))
	lignes.append("mission : " + str(derniere.get("mission", "")))
	lignes.append("revisions : " + str(historique.size()))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["provenance_lookup", "provenance_report", "provenance_export", "provenance_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"provenance_lookup": "_t_provenance_lookup", "provenance_report": "_t_provenance_report", "provenance_export": "_t_provenance_export", "provenance_import": "_t_provenance_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "provenancekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	registre.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Provenance v1-2")
	lignes.append("fichiers suivis : " + str(registre.size()) + "/" + str(PLAFOND_REGISTRE))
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
	var r1: Dictionary = run({"action": "provenance_lookup", "fichier": "a.gd", "monolithe": "streamloadkit", "version": "v1-2", "mission": "m1"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("declaration attendue")
	var r2: Dictionary = run({"action": "provenance_report", "fichier": "a.gd"})
	if not bool(r2.get("ok", false)) or not str(r2.get("resultat", "")).contains("streamloadkit"):
		echecs += 1
		notes.append("rapport attendu")
	var r3: Dictionary = run({"action": "provenance_report", "fichier": "zz.gd"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("fichier sans provenance accepte")
	var rex: Dictionary = run({"action": "provenance_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Provenance = Provenance.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "registre": registre, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("registre") and typeof(d["registre"]) == TYPE_DICTIONARY:
		registre = d["registre"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_provenance_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_provenance_import(args: Dictionary) -> Dictionary:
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
