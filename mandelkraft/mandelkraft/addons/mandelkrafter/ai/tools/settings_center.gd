# addons/mandelkrafter/ai/tools/settings_center.gd - classe SettingsCenter - Kit 498 settingscenterkit - lot 50 - GOUVERNANCE FINALE ET EPILOGUE - v1-2
# reglages : inventaire, recherche, modification validee (valide:true requis), journal.
class_name SettingsCenter
extends RefCounted

const MARQUEUR: String = "settingscenterkit-v1-2"

const PLAFOND_REGLAGES: int = 128
const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/settingscenterkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var reglages: Dictionary = {}
var journal: Array = []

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

func _t_settingscenter_list(args: Dictionary) -> Dictionary:
	## inventaire : tous les reglages, ou recherche par sous-chaine.
	var filtre: String = str(args.get("filtre", ""))
	var lignes: Array = []
	for r: String in reglages.keys():
		if filtre == "" or r.contains(filtre):
			lignes.append(r + " = " + str(reglages[r]))
	if lignes.is_empty():
		return {"ok": true, "resultat": "aucun reglage" if filtre == "" else "aucun reglage pour ce filtre", "error": ""}
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

func _t_settingscenter_set(args: Dictionary) -> Dictionary:
	## modifie un reglage : cle, valeur, valide:true obligatoire (modification validee par l utilisateur).
	var cle: String = str(args.get("cle", ""))
	if cle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "cle manquante"}
	if not bool(args.get("valide", false)):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "modification non validee par l utilisateur (valide:true requis)"}
	if reglages.size() >= PLAFOND_REGLAGES and not reglages.has(cle):
		return {"ok": false, "resultat": "", "error": "plafond de reglages atteint"}
	var ancienne: String = str(reglages.get(cle, ""))
	reglages[cle] = str(args.get("valeur", ""))
	if journal.size() >= PLAFOND_JOURNAL:
		journal.pop_front()
	journal.append(_horodatage() + " " + cle + " : " + ancienne + " -> " + str(reglages[cle]))
	_sauver()
	return {"ok": true, "resultat": cle + " = " + str(reglages[cle]), "error": ""}

const ACTIONS: Array = ["settingscenter_list", "settingscenter_set", "settingscenter_export", "settingscenter_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"settingscenter_list": "_t_settingscenter_list", "settingscenter_set": "_t_settingscenter_set", "settingscenter_export": "_t_settingscenter_export", "settingscenter_import": "_t_settingscenter_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "settingscenterkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	reglages.clear()
	journal.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("SettingsCenter v1-2")
	lignes.append("reglages : " + str(reglages.size()) + "/" + str(PLAFOND_REGLAGES))
	lignes.append("journal : " + str(journal.size()) + "/" + str(PLAFOND_JOURNAL))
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
	var r1: Dictionary = run({"action": "settingscenter_set", "cle": "delai", "valeur": "30", "valide": true})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("delai = 30"):
		echecs += 1
		notes.append("reglage attendu")
	var r2: Dictionary = run({"action": "settingscenter_set", "cle": "delai", "valeur": "60"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("modification non validee acceptee")
	var r3: Dictionary = run({"action": "settingscenter_list"})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("delai = 30"):
		echecs += 1
		notes.append("inventaire attendu")
	var rex: Dictionary = run({"action": "settingscenter_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: SettingsCenter = SettingsCenter.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "reglages": reglages, "journal": journal, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("reglages") and typeof(d["reglages"]) == TYPE_DICTIONARY:
		reglages = d["reglages"]
	if d.has("journal") and typeof(d["journal"]) == TYPE_ARRAY:
		journal = d["journal"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_settingscenter_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_settingscenter_import(args: Dictionary) -> Dictionary:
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
