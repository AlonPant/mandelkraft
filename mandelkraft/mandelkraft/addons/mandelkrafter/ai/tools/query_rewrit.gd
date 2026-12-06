# addons/mandelkrafter/ai/tools/query_rewrit.gd - classe QueryRewrit - Kit 429 queryrewritkit - lot 43 - IA V5 - v1-2
# reformulations declarees : expansion, simplification, correction ; adoption mesuree par type.
class_name QueryRewrit
extends RefCounted

const MARQUEUR: String = "queryrewritkit-v1-2"

const PLAFOND_REFORMULATIONS: int = 16

var chemin_fichier: String = "user://ia/queryrewritkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var reformulations: Dictionary = {"expansion": true, "simplification": true, "correction": true}
var stats_adoption: Dictionary = {}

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

func _t_queryrewrit_rewrite(args: Dictionary) -> Dictionary:
	## reecrit une requete selon une reformulation declaree et compte l adoption.
	var requete: String = str(args.get("requete", "")).strip_edges()
	var type: String = str(args.get("type", "")).strip_edges()
	var adopte: bool = bool(args.get("adopte", false))
	if requete == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "requete manquante"}
	if not reformulations.has(type):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "reformulation inconnue : " + type + " (declarees : " + ", ".join(reformulations.keys()) + ")"}
	var reecrite: String = requete
	if type == "expansion":
		reecrite = requete + " details exemples"
	elif type == "simplification":
		var mots: PackedStringArray = requete.split(" ")
		if mots.size() > 3:
			reecrite = " ".join(mots.slice(0, 3))
	else:
		var parties: PackedStringArray = requete.split(" ")
		var propres: PackedStringArray = PackedStringArray()
		for m: String in parties:
			if m != "":
				propres.append(m)
		reecrite = " ".join(propres)
	if stats_adoption.size() < PLAFOND_REFORMULATIONS or stats_adoption.has(type):
		var s: Dictionary = stats_adoption.get(type, {"proposes": 0, "adoptes": 0}) as Dictionary
		if s == null:
			s = {"proposes": 0, "adoptes": 0}
		s["proposes"] = int(s.get("proposes", 0)) + 1
		if adopte:
			s["adoptes"] = int(s.get("adoptes", 0)) + 1
		stats_adoption[type] = s
		_sauver()
	return {"ok": true, "resultat": reecrite, "error": "", "reecrite": reecrite}

func _t_queryrewrit_stats(args: Dictionary) -> Dictionary:
	## taux d adoption par type de reformulation.
	if stats_adoption.is_empty():
		return {"ok": true, "resultat": "aucune reecriture mesuree", "error": ""}
	var lignes: Array = []
	var cles: Array = stats_adoption.keys()
	cles.sort()
	for c: String in cles:
		var s: Dictionary = stats_adoption[c] as Dictionary
		var proposes: int = int(s.get("proposes", 0))
		var adoptes: int = int(s.get("adoptes", 0))
		var taux: float = 0.0
		if proposes > 0:
			taux = float(adoptes) / float(proposes) * 100.0
		lignes.append(c + " : " + str(adoptes) + "/" + str(proposes) + " (" + str(snappedf(taux, 0.1)) + " pourcent)")
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["queryrewrit_rewrite", "queryrewrit_stats", "queryrewrit_export", "queryrewrit_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"queryrewrit_rewrite": "_t_queryrewrit_rewrite", "queryrewrit_stats": "_t_queryrewrit_stats", "queryrewrit_export": "_t_queryrewrit_export", "queryrewrit_import": "_t_queryrewrit_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "queryrewritkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	stats_adoption.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("QueryRewrit v1-2")
	lignes.append("reformulations declarees : " + ", ".join(reformulations.keys()))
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
	var r1: Dictionary = run({"action": "queryrewrit_rewrite", "requete": "bug rendu", "type": "expansion"})
	if not bool(r1.get("ok", false)) or not str(r1.get("reecrite", "")).contains("details"):
		echecs += 1
		notes.append("expansion attendue")
	var r2: Dictionary = run({"action": "queryrewrit_rewrite", "requete": "x", "type": "magie"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("type inconnu accepte")
	var r3: Dictionary = run({"action": "queryrewrit_stats"})
	if not bool(r3.get("ok", false)):
		echecs += 1
		notes.append("stats en echec")
	var rex: Dictionary = run({"action": "queryrewrit_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: QueryRewrit = QueryRewrit.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "reformulations": reformulations, "stats_adoption": stats_adoption, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("reformulations") and typeof(d["reformulations"]) == TYPE_DICTIONARY:
		reformulations = d["reformulations"]
	if d.has("stats_adoption") and typeof(d["stats_adoption"]) == TYPE_DICTIONARY:
		stats_adoption = d["stats_adoption"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_queryrewrit_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_queryrewrit_import(args: Dictionary) -> Dictionary:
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
