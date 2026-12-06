# addons/mandelkrafter/ai/core/trust_score.gd - classe TrustScore - Kit 412 trustscorekit - lot 42 - AUTONOMIE V5 - v1-2
# score de confiance utilisateur : approbation des decisions, corrections humaines, tendance par moitie de serie.
class_name TrustScore
extends RefCounted

const MARQUEUR: String = "trustscorekit-v1-2"

const PLAFOND_DECISIONS: int = 256
const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/trustscorekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var decisions: Array = []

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

func _taux(donnees: Array) -> float:
	if donnees.is_empty():
		return 0.0
	var somme: int = 0
	for d: Dictionary in donnees:
		if bool(d.get("approuvee", false)):
			somme += 1
	return float(somme) / float(donnees.size()) * 100.0

func _t_trustscore_record(args: Dictionary) -> Dictionary:
	## enregistre une decision de l agent et son sort (approuvee, corrigee).
	var action_faite: String = str(args.get("action_faite", "")).strip_edges()
	var approuvee: bool = bool(args.get("approuvee", false))
	var corrigee: bool = bool(args.get("corrigee", false))
	if action_faite == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "action manquante"}
	if decisions.size() >= PLAFOND_DECISIONS:
		decisions.pop_front()
	decisions.append({"action_faite": action_faite, "approuvee": approuvee, "corrigee": corrigee, "horodatage": _horodatage()})
	_sauver()
	return {"ok": true, "resultat": "decision enregistree : " + action_faite, "error": ""}

func _t_trustscore_report(args: Dictionary) -> Dictionary:
	## taux d approbation, corrections humaines, tendance par moitie.
	if decisions.is_empty():
		return {"ok": true, "resultat": "aucune decision enregistree", "error": ""}
	var corrections: int = 0
	for d: Dictionary in decisions:
		if bool(d.get("corrigee", false)):
			corrections += 1
	var moitie: int = decisions.size() / 2
	var taux_1: float = _taux(decisions.slice(0, moitie))
	var taux_2: float = _taux(decisions.slice(decisions.size() - moitie))
	var texte: String = "decisions : " + str(decisions.size()) + " - approbation " + str(snappedf(_taux(decisions), 0.1)) + " pourcent - corrections " + str(corrections) + " - tendance " + str(snappedf(taux_1, 0.1)) + " vers " + str(snappedf(taux_2, 0.1))
	return {"ok": true, "resultat": texte, "error": "", "taux": snappedf(_taux(decisions), 0.1), "corrections": corrections}

func _t_trustscore_tendance(args: Dictionary) -> Dictionary:
	## compare le taux d approbation : 1ere moitie vs 2e moitie de la serie.
	if decisions.size() < 4:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "au moins 4 decisions requises (actuelles : " + str(decisions.size()) + ")"}
	var moitie: int = decisions.size() / 2
	var ecart: float = _taux(decisions.slice(decisions.size() - moitie)) - _taux(decisions.slice(0, moitie))
	var texte: String = "tendance : " + ("hausse " if ecart >= 0.0 else "baisse ") + str(snappedf(absf(ecart), 0.1)) + " point(s)"
	return {"ok": true, "resultat": texte, "error": "", "ecart": snappedf(ecart, 0.1)}

const ACTIONS: Array = ["trustscore_record", "trustscore_report", "trustscore_tendance", "trustscore_export", "trustscore_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"trustscore_record": "_t_trustscore_record", "trustscore_report": "_t_trustscore_report", "trustscore_tendance": "_t_trustscore_tendance", "trustscore_export": "_t_trustscore_export", "trustscore_import": "_t_trustscore_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "trustscorekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	decisions.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("TrustScore v1-2")
	lignes.append("decisions : " + str(decisions.size()) + "/" + str(PLAFOND_DECISIONS))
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
	var r1: Dictionary = run({"action": "trustscore_record", "action_faite": "patch", "approuvee": true})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("record en echec")
	var r2: Dictionary = run({"action": "trustscore_report"})
	if not bool(r2.get("ok", false)) or absf(float(r2.get("taux", 0.0)) - 100.0) > 0.01:
		echecs += 1
		notes.append("taux approbation attendu")
	var r3: Dictionary = run({"action": "trustscore_record", "action_faite": ""})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("action vide acceptee")
	var rex: Dictionary = run({"action": "trustscore_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: TrustScore = TrustScore.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "decisions": decisions, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("decisions") and typeof(d["decisions"]) == TYPE_ARRAY:
		decisions = d["decisions"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_trustscore_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_trustscore_import(args: Dictionary) -> Dictionary:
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
