# addons/mandelkrafter/ai/core/agent_etiquette.gd - classe AgentEtiquette - Kit 472 agentetiquettekit - lot 48 - EXPERIENCE DES AGENTS V2 - v1-2
# etiquettes : regles declarees (longueur max, langue), verification des messages, rapport.
class_name AgentEtiquette
extends RefCounted

const MARQUEUR: String = "agentetiquettekit-v1-2"

const LONGUEUR_MAX_DEFAUT: int = 500

var chemin_fichier: String = "user://ia/agentetiquettekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var regles: Dictionary = {"longueur_max": LONGUEUR_MAX_DEFAUT, "langue": "fr"}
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

func _t_agentetiquette_set(args: Dictionary) -> Dictionary:
	## definit une regle : longueur_max ou langue.
	var cle: String = str(args.get("regle", ""))
	var valeur: String = str(args.get("valeur", ""))
	if cle != "longueur_max" and cle != "langue":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "regle inconnue (longueur_max ou langue)"}
	if cle == "longueur_max":
		var n: int = int(valeur)
		if n < 10:
			return {"ok": false, "resultat": "", "error": "longueur_max trop petite"}
		regles["longueur_max"] = n
	else:
		if valeur == "":
			return {"ok": false, "resultat": "", "error": "langue vide"}
		regles["langue"] = valeur
	_sauver()
	return {"ok": true, "resultat": "regle " + cle + " = " + str(regles[cle]), "error": ""}

func _t_agentetiquette_check(args: Dictionary) -> Dictionary:
	## verifie un message : longueur et langue declarees.
	var message: String = str(args.get("message", ""))
	if message == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "message manquant"}
	var max: int = int(regles.get("longueur_max", LONGUEUR_MAX_DEFAUT))
	var violations: Array = []
	if message.length() > max:
		violations.append("longueur " + str(message.length()) + " > " + str(max))
	var langue: String = str(regles.get("langue", "fr"))
	if args.has("langue") and str(args["langue"]) != langue:
		violations.append("langue " + str(args["langue"]) + " != " + langue)
	dernier_rapport = "message : " + str(message.length()) + " caracteres, violations : " + str(violations.size())
	return {"ok": true, "resultat": dernier_rapport, "error": "", "violations": violations}

const ACTIONS: Array = ["agentetiquette_check", "agentetiquette_set", "agentetiquette_export", "agentetiquette_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"agentetiquette_check": "_t_agentetiquette_check", "agentetiquette_set": "_t_agentetiquette_set", "agentetiquette_export": "_t_agentetiquette_export", "agentetiquette_import": "_t_agentetiquette_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "agentetiquettekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	regles = {"longueur_max": LONGUEUR_MAX_DEFAUT, "langue": "fr"}
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("AgentEtiquette v1-2")
	lignes.append("regles : " + str(regles))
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
	var r1: Dictionary = run({"action": "agentetiquette_check", "message": "bonjour"})
	if not bool(r1.get("ok", false)) or int(r1.get("violations", []).size()) != 0:
		echecs += 1
		notes.append("message conforme attendu")
	var r2: Dictionary = run({"action": "agentetiquette_set", "regle": "longueur_max", "valeur": "10"})
	var r4: Dictionary = run({"action": "agentetiquette_check", "message": "message beaucoup trop long pour la regle"})
	if not bool(r4.get("ok", false)) or int(r4.get("violations", []).size()) != 1:
		echecs += 1
		notes.append("violation de longueur attendue")
	var r3: Dictionary = run({"action": "agentetiquette_set", "regle": "inconnue", "valeur": "x"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("regle inconnue acceptee")
	var rex: Dictionary = run({"action": "agentetiquette_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: AgentEtiquette = AgentEtiquette.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "regles": regles, "dernier_rapport": dernier_rapport, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("regles") and typeof(d["regles"]) == TYPE_DICTIONARY:
		regles = d["regles"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_agentetiquette_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_agentetiquette_import(args: Dictionary) -> Dictionary:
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
