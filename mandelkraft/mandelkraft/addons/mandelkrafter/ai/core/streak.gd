# addons/mandelkrafter/ai/core/streak.gd - classe Streak - Kit 413 streakkit - lot 42 - AUTONOMIE V5 - v1-2
# series de fiabilite : serie courante, meilleure serie, taux par type de tache.
class_name Streak
extends RefCounted

const MARQUEUR: String = "streakkit-v1-2"

const PLAFOND_HISTORIQUE: int = 256
const PLAFOND_TYPES: int = 32

var chemin_fichier: String = "user://ia/streakkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var serie_courante: int = 0
var meilleure_serie: int = 0
var interruptions: int = 0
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

func _t_streak_record(args: Dictionary) -> Dictionary:
	## enregistre le resultat d une mission (reussie ou non) et son type.
	var type_tache: String = str(args.get("type_tache", "")).strip_edges()
	var reussie: bool = bool(args.get("reussie", false))
	if type_tache == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "type de tache manquant"}
	if reussie:
		serie_courante += 1
		if serie_courante > meilleure_serie:
			meilleure_serie = serie_courante
	else:
		if serie_courante > 0:
			interruptions += 1
		serie_courante = 0
	if historique.size() >= PLAFOND_HISTORIQUE:
		historique.pop_front()
	historique.append({"type_tache": type_tache, "reussie": reussie, "horodatage": _horodatage()})
	_sauver()
	return {"ok": true, "resultat": "serie courante : " + str(serie_courante), "error": ""}

func _t_streak_report(args: Dictionary) -> Dictionary:
	## serie courante, meilleure serie, interruptions, taux par type.
	var par_type: Dictionary = {}
	for h: Dictionary in historique:
		var t: String = str(h.get("type_tache", "?"))
		if not par_type.has(t):
			par_type[t] = {"total": 0, "ok": 0}
		par_type[t]["total"] = int(par_type[t]["total"]) + 1
		if bool(h.get("reussie", false)):
			par_type[t]["ok"] = int(par_type[t]["ok"]) + 1
	var lignes: Array = []
	lignes.append("serie courante : " + str(serie_courante) + " - meilleure : " + str(meilleure_serie) + " - interruptions : " + str(interruptions))
	for t: String in par_type.keys():
		var total: int = int(par_type[t]["total"])
		var ok_count: int = int(par_type[t]["ok"])
		lignes.append(t + " : " + str(ok_count) + "/" + str(total))
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "serie": serie_courante, "meilleure": meilleure_serie}

func _t_streak_reset(args: Dictionary) -> Dictionary:
	## remet la serie courante a zero (interruption manuelle declaree).
	if serie_courante > 0:
		interruptions += 1
	serie_courante = 0
	_sauver()
	return {"ok": true, "resultat": "serie remise a zero", "error": ""}

const ACTIONS: Array = ["streak_record", "streak_report", "streak_reset", "streak_export", "streak_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"streak_record": "_t_streak_record", "streak_report": "_t_streak_report", "streak_reset": "_t_streak_reset", "streak_export": "_t_streak_export", "streak_import": "_t_streak_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "streakkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	serie_courante = 0
	meilleure_serie = 0
	interruptions = 0
	historique.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Streak v1-2")
	lignes.append("serie : " + str(serie_courante) + " - meilleure : " + str(meilleure_serie))
	lignes.append("historique : " + str(historique.size()) + "/" + str(PLAFOND_HISTORIQUE))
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
	var r1: Dictionary = run({"action": "streak_record", "type_tache": "patch", "reussie": true})
	if not bool(r1.get("ok", false)) or int(r1.get("resultat", "-1").split(": ")[1]) != 1:
		echecs += 1
		notes.append("serie attendue a 1")
	var r2: Dictionary = run({"action": "streak_record", "type_tache": "patch", "reussie": false})
	if not bool(r2.get("ok", false)):
		echecs += 1
		notes.append("echec non enregistre")
	var r3: Dictionary = run({"action": "streak_record", "type_tache": ""})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("type vide accepte")
	var rex: Dictionary = run({"action": "streak_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Streak = Streak.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "serie_courante": serie_courante, "meilleure_serie": meilleure_serie, "interruptions": interruptions, "historique": historique, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("serie_courante") and typeof(d["serie_courante"]) == TYPE_INT:
		serie_courante = int(d["serie_courante"])
	if d.has("meilleure_serie") and typeof(d["meilleure_serie"]) == TYPE_INT:
		meilleure_serie = int(d["meilleure_serie"])
	if d.has("interruptions") and typeof(d["interruptions"]) == TYPE_INT:
		interruptions = int(d["interruptions"])
	if d.has("historique") and typeof(d["historique"]) == TYPE_ARRAY:
		historique = d["historique"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_streak_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_streak_import(args: Dictionary) -> Dictionary:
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
