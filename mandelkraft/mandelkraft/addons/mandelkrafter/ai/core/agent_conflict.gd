# addons/mandelkrafter/ai/core/agent_conflict.gd - classe AgentConflict - Kit 479 agentconflictkit - lot 48 - EXPERIENCE DES AGENTS V2 - v1-2
# conflits : deux agents visent le meme fichier ; arbitrage par priorite puis ordre ; verrous et journal.
class_name AgentConflict
extends RefCounted

const MARQUEUR: String = "agentconflictkit-v1-2"

const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/agentconflictkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var verrous: Dictionary = {}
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

func _t_agentconflict_check(args: Dictionary) -> Dictionary:
	## declare un verrou : agent, fichier, priorite ; signale le conflit si le fichier est deja verrouille.
	var agent: String = str(args.get("agent", ""))
	var fichier: String = str(args.get("fichier", ""))
	if agent == "" or fichier == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "agent ou fichier manquant"}
	var priorite: int = int(args.get("priorite", 1))
	var conflit: bool = verrous.has(fichier) and str(verrous[fichier].get("agent", "")) != agent
	verrous[fichier] = {"agent": agent, "priorite": priorite, "ordre": entrees.size()}
	entrees.append({"agent": agent, "fichier": fichier, "priorite": priorite})
	_sauver()
	if conflit:
		journal.append(_horodatage() + " conflit sur " + fichier)
		return {"ok": true, "resultat": "CONFLIT : " + fichier + " deja vise", "error": "", "conflit": true}
	return {"ok": true, "resultat": "verrou pose sur " + fichier + " par " + agent, "error": "", "conflit": false}

func _t_agentconflict_resolve(args: Dictionary) -> Dictionary:
	## arbitre un fichier : gagnant = priorite la plus haute, puis premier arrive.
	var fichier: String = str(args.get("fichier", ""))
	if fichier == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "fichier manquant"}
	var candidats: Array = []
	for e: Dictionary in entrees:
		if str(e.get("fichier", "")) == fichier:
			candidats.append(e)
	if candidats.is_empty():
		return {"ok": false, "resultat": "", "error": "aucun verrou sur ce fichier"}
	var gagnant: Dictionary = candidats[0]
	for c: Dictionary in candidats:
		if int(c.get("priorite", 0)) > int(gagnant.get("priorite", 0)):
			gagnant = c
	if int(gagnant.get("priorite", 0)) >= 1:
		for c: Dictionary in candidats:
			if int(c.get("priorite", 0)) == int(gagnant.get("priorite", 0)) and entrees.find(c) < entrees.find(gagnant):
				gagnant = c
	journal.append(_horodatage() + " arbitrage " + fichier + " -> " + str(gagnant.get("agent", "")))
	verrous.erase(fichier)
	_sauver()
	return {"ok": true, "resultat": "gagnant : " + str(gagnant.get("agent", "")) + " sur " + fichier, "error": "", "gagnant": gagnant}

const ACTIONS: Array = ["agentconflict_check", "agentconflict_resolve", "agentconflict_export", "agentconflict_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"agentconflict_check": "_t_agentconflict_check", "agentconflict_resolve": "_t_agentconflict_resolve", "agentconflict_export": "_t_agentconflict_export", "agentconflict_import": "_t_agentconflict_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "agentconflictkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	verrous.clear()
	journal.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("AgentConflict v1-2")
	lignes.append("verrous : " + str(verrous.size()))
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
	var r1: Dictionary = run({"action": "agentconflict_check", "agent": "a", "fichier": "f.gd", "priorite": 1})
	if not bool(r1.get("ok", false)) or bool(r1.get("conflit", true)):
		echecs += 1
		notes.append("premier verrou sans conflit attendu")
	var r2: Dictionary = run({"action": "agentconflict_check", "agent": "b", "fichier": "f.gd", "priorite": 2})
	if not bool(r2.get("ok", false)) or not bool(r2.get("conflit", false)):
		echecs += 1
		notes.append("conflit attendu")
	var r3: Dictionary = run({"action": "agentconflict_check", "agent": "", "fichier": ""})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("agent vide accepte")
	var rex: Dictionary = run({"action": "agentconflict_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: AgentConflict = AgentConflict.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "verrous": verrous, "journal": journal, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("verrous") and typeof(d["verrous"]) == TYPE_DICTIONARY:
		verrous = d["verrous"]
	if d.has("journal") and typeof(d["journal"]) == TYPE_ARRAY:
		journal = d["journal"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_agentconflict_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_agentconflict_import(args: Dictionary) -> Dictionary:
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
