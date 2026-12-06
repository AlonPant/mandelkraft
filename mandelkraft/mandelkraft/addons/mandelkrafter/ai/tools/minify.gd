# addons/mandelkrafter/ai/tools/minify.gd - classe Minify - Kit 482 minifykit - lot 49 - UTILITAIRES V2 - v1-2
# minification : espaces reduits, commentaires retires sur demande, gains mesures, jamais par defaut.
class_name Minify
extends RefCounted

const MARQUEUR: String = "minifykit-v1-2"

const PLAFOND_TAILLE: int = 200000

var chemin_fichier: String = "user://ia/minifykit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var gains: Array = []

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

func _t_minify_run(args: Dictionary) -> Dictionary:
	## minifie un texte : espaces multiples, indentation, commentaires si retire_commentaires.
	var texte: String = str(args.get("texte", ""))
	if texte == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "texte manquant"}
	if texte.length() > PLAFOND_TAILLE:
		return {"ok": false, "resultat": "", "error": "texte trop long (plafond " + str(PLAFOND_TAILLE) + ")"}
	var avant: int = texte.length()
	var lignes: Array = []
	var retirer: bool = bool(args.get("retire_commentaires", false))
	for l: String in texte.split("\n"):
		var l2: String = l.strip_edges()
		if retirer and l2.begins_with("#"):
			continue
		while l2.contains("  "):
			l2 = l2.replace("  ", " ")
		if l2 != "":
			lignes.append(l2)
	var apres: String = "\n".join(lignes)
	var gain: int = avant - apres.length()
	gains.append({"avant": avant, "apres": apres.length(), "gain": gain})
	_sauver()
	return {"ok": true, "resultat": "gain : " + str(gain) + " caracteres (" + str(avant) + " -> " + str(apres.length()) + ")", "error": "", "texte": apres, "gain": gain}

const ACTIONS: Array = ["minify_run", "minify_export", "minify_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"minify_run": "_t_minify_run", "minify_export": "_t_minify_export", "minify_import": "_t_minify_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "minifykit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	gains.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Minify v1-2")
	lignes.append("minifications : " + str(gains.size()))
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
	var r1: Dictionary = run({"action": "minify_run", "texte": "var a = 1  \n\n# commentaire\nvar b = 2"})
	if not bool(r1.get("ok", false)) or int(r1.get("gain", -1)) <= 0:
		echecs += 1
		notes.append("gain attendu")
	var r2: Dictionary = run({"action": "minify_run", "texte": ""})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("texte vide accepte")
	var r3: Dictionary = run({"action": "minify_run", "texte": "var a = 1", "retire_commentaires": true})
	if not bool(r3.get("ok", false)):
		echecs += 1
		notes.append("option commentaires attendue")
	var rex: Dictionary = run({"action": "minify_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Minify = Minify.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "gains": gains, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("gains") and typeof(d["gains"]) == TYPE_ARRAY:
		gains = d["gains"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_minify_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_minify_import(args: Dictionary) -> Dictionary:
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
