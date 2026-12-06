# addons/mandelkrafter/ai/tools/agent_metrics.gd - classe AgentMetrics - Kit 476 agentmetricskit - lot 48 - EXPERIENCE DES AGENTS V2 - v1-2
# metriques : agent -> {tours, outils, erreurs, succes, duree_ms} ; comparaison et rapport.
class_name AgentMetrics
extends RefCounted

const MARQUEUR: String = "agentmetricskit-v1-2"

const PLAFOND_AGENTS: int = 32

var chemin_fichier: String = "user://ia/agentmetricskit.json"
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

func _t_agentmetrics_report(args: Dictionary) -> Dictionary:
	## rapport : metriques : {agent: {tours: n, outils: n, erreurs: n, succes: n, duree_ms: n}}.
	var metriques: Dictionary = args.get("metriques", {})
	if metriques.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "metriques manquantes"}
	var lignes: Array = []
	var meilleur: String = ""
	var meilleur_score: int = -1
	var nb: int = 0
	for a: String in metriques:
		if nb >= PLAFOND_AGENTS:
			break
		nb += 1
		var m: Dictionary = metriques[a]
		var tours: int = int(m.get("tours", 0))
		var erreurs: int = int(m.get("erreurs", 0))
		var succes: int = int(m.get("succes", 0))
		var outils: int = int(m.get("outils", 0))
		var duree: int = int(m.get("duree_ms", 0))
		var score: int = succes - erreurs
		lignes.append(a + " : " + str(tours) + " tours, " + str(outils) + " outils, " + str(succes) + " succes, " + str(erreurs) + " erreurs, " + str(duree) + " ms, score " + str(score))
		if score > meilleur_score:
			meilleur_score = score
			meilleur = a
	var res: Array = []
	res.append("agents : " + str(nb) + "/" + str(PLAFOND_AGENTS))
	for l: String in lignes:
		res.append(l)
	if meilleur != "":
		res.append("meilleur score : " + meilleur + " (" + str(meilleur_score) + ")")
	dernier_rapport = "\n".join(res)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "meilleur": meilleur}

const ACTIONS: Array = ["agentmetrics_report", "agentmetrics_export", "agentmetrics_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"agentmetrics_report": "_t_agentmetrics_report", "agentmetrics_export": "_t_agentmetrics_export", "agentmetrics_import": "_t_agentmetrics_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "agentmetricskit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("AgentMetrics v1-2")
	lignes.append("plafond agents : " + str(PLAFOND_AGENTS))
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
	var r1: Dictionary = run({"action": "agentmetrics_report", "metriques": {"a1": {"tours": 5, "outils": 3, "erreurs": 1, "succes": 4, "duree_ms": 900}}})
	if not bool(r1.get("ok", false)) or str(r1.get("meilleur", "")) != "a1":
		echecs += 1
		notes.append("meilleur agent attendu")
	var r2: Dictionary = run({"action": "agentmetrics_report", "metriques": {}})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("rapport vide accepte")
	var r3: Dictionary = run({"action": "agentmetrics_report", "metriques": {"a": {"succes": 2, "erreurs": 0}, "b": {"succes": 1, "erreurs": 3}}})
	if not bool(r3.get("ok", false)) or str(r3.get("meilleur", "")) != "a":
		echecs += 1
		notes.append("comparaison attendue : a devant b")
	var rex: Dictionary = run({"action": "agentmetrics_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: AgentMetrics = AgentMetrics.new()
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

func _t_agentmetrics_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_agentmetrics_import(args: Dictionary) -> Dictionary:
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
