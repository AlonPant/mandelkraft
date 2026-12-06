# addons/mandelkrafter/ai/tools/stats_center.gd - classe StatsCenter - Kit 497 statscenterkit - lot 50 - GOUVERNANCE FINALE ET EPILOGUE - v1-2
# stats : compteurs par source, tableau de bord texte trie, plafonds.
class_name StatsCenter
extends RefCounted

const MARQUEUR: String = "statscenterkit-v1-2"

const PLAFOND_SOURCES: int = 64

var chemin_fichier: String = "user://ia/statscenterkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var compteurs: Dictionary = {}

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

func _t_statscenter_record(args: Dictionary) -> Dictionary:
	## enregistre un compteur : source (nom de kit), valeur ajoutee.
	var source: String = str(args.get("source", ""))
	if source == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "source manquante"}
	if compteurs.size() >= PLAFOND_SOURCES and not compteurs.has(source):
		return {"ok": false, "resultat": "", "error": "plafond de sources atteint"}
	compteurs[source] = int(compteurs.get(source, 0)) + int(args.get("valeur", 1))
	_sauver()
	return {"ok": true, "resultat": source + " = " + str(compteurs[source]), "error": ""}

func _t_statscenter_show(args: Dictionary) -> Dictionary:
	## tableau de bord texte : compteurs tries par valeur decroissante.
	if compteurs.is_empty():
		return {"ok": true, "resultat": "aucune statistique", "error": ""}
	var paires: Array = []
	for s: String in compteurs.keys():
		paires.append({"source": s, "valeur": int(compteurs[s])})
	var lignes: Array = []
	var restantes: Array = paires.duplicate(true)
	while restantes.size() > 0:
		var meilleure: Dictionary = restantes[0]
		for p: Dictionary in restantes:
			if int(p["valeur"]) > int(meilleure["valeur"]):
				meilleure = p
		restantes.erase(meilleure)
		lignes.append(str(meilleure["source"]) + " : " + str(meilleure["valeur"]))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["statscenter_show", "statscenter_record", "statscenter_export", "statscenter_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"statscenter_show": "_t_statscenter_show", "statscenter_record": "_t_statscenter_record", "statscenter_export": "_t_statscenter_export", "statscenter_import": "_t_statscenter_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "statscenterkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	compteurs.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("StatsCenter v1-2")
	lignes.append("sources : " + str(compteurs.size()) + "/" + str(PLAFOND_SOURCES))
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
	var r1: Dictionary = run({"action": "statscenter_record", "source": "toolperfkit", "valeur": 3})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("= 3"):
		echecs += 1
		notes.append("compteur attendu")
	var r2: Dictionary = run({"action": "statscenter_record", "source": "", "valeur": 1})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("source vide acceptee")
	var r3: Dictionary = run({"action": "statscenter_show"})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("toolperfkit : 3"):
		echecs += 1
		notes.append("tableau attendu")
	var rex: Dictionary = run({"action": "statscenter_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: StatsCenter = StatsCenter.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "compteurs": compteurs, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("compteurs") and typeof(d["compteurs"]) == TYPE_DICTIONARY:
		compteurs = d["compteurs"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_statscenter_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_statscenter_import(args: Dictionary) -> Dictionary:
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
