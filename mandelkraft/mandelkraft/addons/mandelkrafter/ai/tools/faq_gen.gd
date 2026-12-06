# addons/mandelkrafter/ai/tools/faq_gen.gd - classe FaqGen - Kit 494 faqgenkit - lot 50 - GOUVERNANCE FINALE ET EPILOGUE - v1-2
# FAQ : questions + reponses courtes, tri par frequence, plafonds.
class_name FaqGen
extends RefCounted

const MARQUEUR: String = "faqgenkit-v1-2"

const PLAFOND_ENTREES: int = 64
const PLAFOND_REPONSE: int = 200

var chemin_fichier: String = "user://ia/faqgenkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var faq: Dictionary = {}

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

func _t_faqgen_build(args: Dictionary) -> Dictionary:
	## ajoute ou renforce une entree : question, reponse ; la frequence monte si la question existe.
	var question: String = str(args.get("question", "")).to_lower()
	var reponse: String = str(args.get("reponse", ""))
	if question == "" or reponse == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "question ou reponse manquante"}
	if reponse.length() > PLAFOND_REPONSE:
		return {"ok": false, "resultat": "", "error": "reponse trop longue (plafond " + str(PLAFOND_REPONSE) + ")"}
	if faq.size() >= PLAFOND_ENTREES and not faq.has(question):
		return {"ok": false, "resultat": "", "error": "plafond d entrees atteint"}
	var frequence: int = 1
	if faq.has(question):
		frequence = int(faq[question].get("frequence", 0)) + 1
	faq[question] = {"reponse": reponse, "frequence": frequence}
	_sauver()
	return {"ok": true, "resultat": "Q: " + question + " (freq " + str(frequence) + ")", "error": ""}

const ACTIONS: Array = ["faqgen_build", "faqgen_export", "faqgen_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"faqgen_build": "_t_faqgen_build", "faqgen_export": "_t_faqgen_export", "faqgen_import": "_t_faqgen_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "faqgenkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	faq.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("FaqGen v1-2")
	lignes.append("entrees : " + str(faq.size()) + "/" + str(PLAFOND_ENTREES))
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
	var r1: Dictionary = run({"action": "faqgen_build", "question": "Comment trier ?", "reponse": "avec fileclasskit"})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("freq 1"):
		echecs += 1
		notes.append("entree attendue")
	var r2: Dictionary = run({"action": "faqgen_build", "question": "", "reponse": ""})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("entree vide acceptee")
	var r3: Dictionary = run({"action": "faqgen_build", "question": "Comment trier ?", "reponse": "avec fileclasskit"})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("freq 2"):
		echecs += 1
		notes.append("frequence attendue")
	var rex: Dictionary = run({"action": "faqgen_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: FaqGen = FaqGen.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "faq": faq, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("faq") and typeof(d["faq"]) == TYPE_DICTIONARY:
		faq = d["faq"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_faqgen_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_faqgen_import(args: Dictionary) -> Dictionary:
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
