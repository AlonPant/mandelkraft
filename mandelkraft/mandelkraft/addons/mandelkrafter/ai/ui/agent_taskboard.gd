# addons/mandelkrafter/ai/ui/agent_taskboard.gd - classe AgentTaskBoard - Kit 475 agenttaskboardkit - lot 48 - EXPERIENCE DES AGENTS V2 - v1-2
# tableau : taches declarees (titre, agent, statut, progres), affichage plafonne, lecture seule.
class_name AgentTaskBoard
extends RefCounted

const MARQUEUR: String = "agenttaskboardkit-v1-2"

const PLAFOND_AFFICHAGE: int = 32

var chemin_fichier: String = "user://ia/agenttaskboardkit.json"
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

func _t_agenttaskboard_show(args: Dictionary) -> Dictionary:
	## affiche le tableau : taches : [{titre, agent, statut, progres}] ; statuts : a_faire, en_cours, fait.
	var taches: Array = args.get("taches", [])
	if taches.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "taches manquantes"}
	var compteur: Dictionary = {"a_faire": 0, "en_cours": 0, "fait": 0, "inconnu": 0}
	var lignes: Array = []
	var nb: int = 0
	for t: Dictionary in taches:
		if nb >= PLAFOND_AFFICHAGE:
			break
		nb += 1
		var titre: String = str(t.get("titre", "?"))
		var agent: String = str(t.get("agent", "-"))
		var statut: String = str(t.get("statut", "inconnu"))
		var progres: int = int(t.get("progres", 0))
		if compteur.has(statut):
			compteur[statut] = int(compteur[statut]) + 1
		else:
			compteur["inconnu"] = int(compteur["inconnu"]) + 1
		lignes.append("[" + statut + "] " + titre + " (" + agent + ") : " + str(progres) + "%")
	var res: Array = []
	res.append("taches affichees : " + str(nb) + "/" + str(PLAFOND_AFFICHAGE))
	for l: String in lignes:
		res.append(l)
	res.append("a_faire : " + str(compteur["a_faire"]) + ", en_cours : " + str(compteur["en_cours"]) + ", fait : " + str(compteur["fait"]) + ", inconnu : " + str(compteur["inconnu"]))
	dernier_rapport = "\n".join(res)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "compteur": compteur}

const ACTIONS: Array = ["agenttaskboard_show", "agenttaskboard_export", "agenttaskboard_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"agenttaskboard_show": "_t_agenttaskboard_show", "agenttaskboard_export": "_t_agenttaskboard_export", "agenttaskboard_import": "_t_agenttaskboard_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "agenttaskboardkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("AgentTaskBoard v1-2")
	lignes.append("plafond affichage : " + str(PLAFOND_AFFICHAGE))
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
	var r1: Dictionary = run({"action": "agenttaskboard_show", "taches": [{"titre": "t1", "agent": "a1", "statut": "en_cours", "progres": 50}]})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("[en_cours] t1 (a1) : 50%"):
		echecs += 1
		notes.append("ligne de tache attendue")
	var r2: Dictionary = run({"action": "agenttaskboard_show", "taches": []})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("tableau vide accepte")
	var r3: Dictionary = run({"action": "agenttaskboard_show", "taches": [{"titre": "x", "statut": "bizarre"}]})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("inconnu : 1"):
		echecs += 1
		notes.append("statut inconnu compte attendu")
	var rex: Dictionary = run({"action": "agenttaskboard_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: AgentTaskBoard = AgentTaskBoard.new()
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

func _t_agenttaskboard_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_agenttaskboard_import(args: Dictionary) -> Dictionary:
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
