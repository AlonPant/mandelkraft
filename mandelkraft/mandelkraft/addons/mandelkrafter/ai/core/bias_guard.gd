# addons/mandelkrafter/ai/core/bias_guard.gd - classe BiasGuard - Kit 430 biasguardkit - lot 43 - IA V5 - v1-2
# detection de biais : longueur, confiance excessive, repetitions consecutives, melange de langues.
class_name BiasGuard
extends RefCounted

const MARQUEUR: String = "biasguardkit-v1-2"

const LONGUEUR_MAX: int = 2000
const SEUIL_REPETITION: int = 3

var chemin_fichier: String = "user://ia/biasguardkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var alertes: Array = []
var compteur: int = 0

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

func _t_biasguard_check(args: Dictionary) -> Dictionary:
	## analyse un texte : renvoie la liste des biais detectes.
	var texte: String = str(args.get("texte", ""))
	if texte == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "texte manquant"}
	compteur += 1
	var biais: Array = []
	if texte.length() > LONGUEUR_MAX:
		biais.append("trop longue (" + str(texte.length()) + " > " + str(LONGUEUR_MAX) + ")")
	var bas: String = texte.to_lower()
	if bas.contains("certainement") or bas.contains("sans aucun doute"):
		biais.append("trop confiante")
	var mots: PackedStringArray = bas.split(" ")
	for i: int in range(mots.size() - SEUIL_REPETITION + 1):
		var mot: String = mots[i]
		if mot.length() > 3:
			var repetes: bool = true
			for j: int in range(1, SEUIL_REPETITION):
				if mots[i + j] != mot:
					repetes = false
					break
			if repetes:
				biais.append("repetitive (" + mot + " x" + str(SEUIL_REPETITION) + ")")
				break
	var anglais: bool = bas.contains(" the ") or bas.contains(" and ")
	var francais: bool = bas.contains(" le ") or bas.contains(" et ")
	if anglais and francais:
		biais.append("bilingue melange")
	if alertes.size() >= 64:
		alertes.pop_front()
	alertes.append({"biais": biais, "horodatage": _horodatage()})
	_sauver()
	if biais.is_empty():
		return {"ok": true, "resultat": "aucun biais detecte", "error": "", "biais": biais}
	return {"ok": true, "resultat": "biais detectes : " + ", ".join(biais), "error": "", "biais": biais}

func _t_biasguard_report(args: Dictionary) -> Dictionary:
	## rapport : alertes par type de biais.
	var comptes: Dictionary = {}
	for a: Dictionary in alertes:
		for b: String in a.get("biais", []):
			var cle: String = str(b).split(" ")[0]
			comptes[cle] = int(comptes.get(cle, 0)) + 1
	if comptes.is_empty():
		return {"ok": true, "resultat": "aucune alerte (" + str(compteur) + " texte(s) analyse(s))", "error": ""}
	var lignes: Array = []
	var cles: Array = comptes.keys()
	cles.sort()
	for c: String in cles:
		lignes.append(c + " : " + str(int(comptes[c])) + " alerte(s)")
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["biasguard_check", "biasguard_report", "biasguard_export", "biasguard_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"biasguard_check": "_t_biasguard_check", "biasguard_report": "_t_biasguard_report", "biasguard_export": "_t_biasguard_export", "biasguard_import": "_t_biasguard_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "biasguardkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	alertes.clear()
	compteur = 0
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("BiasGuard v1-2")
	lignes.append("textes analyses : " + str(compteur))
	lignes.append("alertes : " + str(alertes.size()))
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
	var r1: Dictionary = run({"action": "biasguard_check", "texte": "reponse normale et utile"})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("aucun biais"):
		echecs += 1
		notes.append("saine attendue")
	var r2: Dictionary = run({"action": "biasguard_check", "texte": ""})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("texte vide accepte")
	var r3: Dictionary = run({"action": "biasguard_check", "texte": "je pense certainement que c est bon"})
	if not str(r3.get("resultat", "")).contains("trop confiante"):
		echecs += 1
		notes.append("confiance attendue")
	var rex: Dictionary = run({"action": "biasguard_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: BiasGuard = BiasGuard.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "alertes": alertes, "compteur": compteur, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("alertes") and typeof(d["alertes"]) == TYPE_ARRAY:
		alertes = d["alertes"]
	if d.has("compteur") and typeof(d["compteur"]) == TYPE_INT:
		compteur = int(d["compteur"])
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_biasguard_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_biasguard_import(args: Dictionary) -> Dictionary:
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
