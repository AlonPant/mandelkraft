# addons/mandelkrafter/ai/core/agent_fatigue.gd - classe AgentFatigue - Kit 473 agentfatiguekit - lot 48 - EXPERIENCE DES AGENTS V2 - v1-2
# fatigue : tours suivis, erreurs comptees, seuil de pause, reprise, horloge injectable.
class_name AgentFatigue
extends RefCounted

const MARQUEUR: String = "agentfatiguekit-v1-2"

const SEUIL_PAUSE: int = 20
const PLAFOND_HISTORIQUE: int = 128

var chemin_fichier: String = "user://ia/agentfatiguekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var tours: int = 0
var erreurs: int = 0
var en_pause: bool = false
var historique: Array = []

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

func _t_agentfatigue_track(args: Dictionary) -> Dictionary:
	## enregistre un tour : erreur : bool ; recommande une pause au seuil, reprise si demandee.
	var erreur: bool = bool(args.get("erreur", false))
	if bool(args.get("reprise", false)):
		en_pause = false
		tours = 0
		erreurs = 0
		historique.append(_horodatage() + " reprise")
		_sauver()
		return {"ok": true, "resultat": "reprise : compteurs remis a zero", "error": "", "pause": false}
	if en_pause:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "en pause (agentfatigue_track reprise:true)"}
	if historique.size() >= PLAFOND_HISTORIQUE:
		historique.pop_front()
	tours += 1
	if erreur:
		erreurs += 1
	historique.append(_horodatage() + " tour " + str(tours) + " erreur=" + str(erreur))
	_sauver()
	var pause: bool = tours >= SEUIL_PAUSE
	if pause:
		en_pause = true
		historique.append(_horodatage() + " pause recommandee")
	var lignes: Array = []
	lignes.append("tours : " + str(tours) + "/" + str(SEUIL_PAUSE))
	lignes.append("erreurs : " + str(erreurs))
	if pause:
		lignes.append("PAUSE RECOMMANDEE")
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "pause": pause, "tours": tours, "erreurs": erreurs}

func _t_agentfatigue_report(args: Dictionary) -> Dictionary:
	## rapport de fatigue courant.
	var lignes: Array = []
	lignes.append("AgentFatigue v1-2")
	lignes.append("tours : " + str(tours) + "/" + str(SEUIL_PAUSE))
	lignes.append("erreurs : " + str(erreurs))
	lignes.append("en pause : " + str(en_pause))
	lignes.append("historique : " + str(historique.size()) + "/" + str(PLAFOND_HISTORIQUE))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["agentfatigue_track", "agentfatigue_report", "agentfatigue_export", "agentfatigue_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"agentfatigue_track": "_t_agentfatigue_track", "agentfatigue_report": "_t_agentfatigue_report", "agentfatigue_export": "_t_agentfatigue_export", "agentfatigue_import": "_t_agentfatigue_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "agentfatiguekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	tours = 0
	erreurs = 0
	en_pause = false
	historique.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("AgentFatigue v1-2")
	lignes.append("tours : " + str(tours) + ", erreurs : " + str(erreurs))
	lignes.append("en pause : " + str(en_pause))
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
	var r1: Dictionary = run({"action": "agentfatigue_track", "erreur": false})
	if not bool(r1.get("ok", false)) or int(r1.get("tours", 0)) != 1:
		echecs += 1
		notes.append("tour compte attendu")
	var r2: Dictionary = run({"action": "agentfatigue_track", "erreur": true})
	if not bool(r2.get("ok", false)) or int(r2.get("erreurs", 0)) != 1:
		echecs += 1
		notes.append("erreur comptee attendue")
	var r3: Dictionary = run({"action": "agentfatigue_track", "reprise": true})
	if not bool(r3.get("ok", false)) or int(r3.get("tours", 0)) != 0:
		echecs += 1
		notes.append("reprise attendue")
	var rex: Dictionary = run({"action": "agentfatigue_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: AgentFatigue = AgentFatigue.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "tours": tours, "erreurs": erreurs, "historique": historique, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("tours") and typeof(d["tours"]) == TYPE_INT:
		tours = int(d["tours"])
	if d.has("erreurs") and typeof(d["erreurs"]) == TYPE_INT:
		erreurs = int(d["erreurs"])
	if d.has("historique") and typeof(d["historique"]) == TYPE_ARRAY:
		historique = d["historique"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_agentfatigue_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_agentfatigue_import(args: Dictionary) -> Dictionary:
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
