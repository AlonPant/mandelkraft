# addons/mandelkrafter/ai/tools/signal_decl.gd - classe SignalDecl - Kit 470 signaldeclkit - lot 47 - GODOT SPECIFIQUE V2 - v1-2
# signaux : script -> declares et emis ; conventions snake_case, jamais emis, sans declaration ; lecture seule.
class_name SignalDecl
extends RefCounted

const MARQUEUR: String = "signaldeclkit-v1-2"

const PLAFOND_SCRIPTS: int = 128

var chemin_fichier: String = "user://ia/signaldeclkit.json"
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

func _est_snake_case(nom: String) -> bool:
	## convention : minuscules et underscores uniquement.
	if nom == "":
		return false
	for c: String in nom:
		var ok: bool = (c >= "a" and c <= "z") or (c >= "0" and c <= "9") or c == "_"
		if not ok:
			return false
	return true

func _t_signaldecl_scan(args: Dictionary) -> Dictionary:
	## scanne : declares : {script: [signaux]} ; emissions : {script: [signaux]}.
	var declares: Dictionary = args.get("declares", {})
	if declares.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "declarations manquantes"}
	var emissions: Dictionary = args.get("emissions", {})
	var conventions: Array = []
	var jamais_emis: Array = []
	var nb: int = 0
	for s: String in declares:
		if nb >= PLAFOND_SCRIPTS:
			break
		nb += 1
		for sig: String in declares[s]:
			if not _est_snake_case(str(sig)):
				conventions.append(s + " : " + str(sig) + " (snake_case attendu)")
		var em: Array = emissions.get(s, [])
		for sig: String in declares[s]:
			if not em.has(sig):
				jamais_emis.append(s + " : " + str(sig))
	var sans_declaration: Array = []
	for s: String in emissions:
		for sig: String in emissions[s]:
			var ds: Array = declares.get(s, [])
			if not ds.has(sig):
				sans_declaration.append(s + " : " + str(sig))
	var lignes: Array = []
	lignes.append("scripts : " + str(nb) + "/" + str(PLAFOND_SCRIPTS))
	lignes.append("conventions : " + str(conventions.size()))
	lignes.append("declares jamais emis : " + str(jamais_emis.size()))
	for j: String in jamais_emis:
		lignes.append(j)
	lignes.append("emissions sans declaration : " + str(sans_declaration.size()))
	for sd: String in sans_declaration:
		lignes.append(sd)
	dernier_rapport = "\n".join(lignes)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "jamais_emis": jamais_emis, "sans_declaration": sans_declaration}

const ACTIONS: Array = ["signaldecl_scan", "signaldecl_export", "signaldecl_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"signaldecl_scan": "_t_signaldecl_scan", "signaldecl_export": "_t_signaldecl_export", "signaldecl_import": "_t_signaldecl_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "signaldeclkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("SignalDecl v1-2")
	lignes.append("plafond scripts : " + str(PLAFOND_SCRIPTS))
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
	var r1: Dictionary = run({"action": "signaldecl_scan", "declares": {"a.gd": ["termine"]}, "emissions": {"a.gd": ["termine"]}})
	if not bool(r1.get("ok", false)) or int(r1.get("jamais_emis", []).size()) != 0 or int(r1.get("sans_declaration", []).size()) != 0:
		echecs += 1
		notes.append("signal coherent attendu")
	var r2: Dictionary = run({"action": "signaldecl_scan", "declares": {"a.gd": ["jamais"]}, "emissions": {"a.gd": []}})
	if not bool(r2.get("ok", false)) or int(r2.get("jamais_emis", []).size()) != 1:
		echecs += 1
		notes.append("signal jamais emis attendu")
	var r3: Dictionary = run({"action": "signaldecl_scan", "declares": {"a.gd": []}, "emissions": {"a.gd": ["Fantome"]}})
	if not bool(r3.get("ok", false)) or int(r3.get("sans_declaration", []).size()) != 1:
		echecs += 1
		notes.append("emission sans declaration attendue")
	var rex: Dictionary = run({"action": "signaldecl_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: SignalDecl = SignalDecl.new()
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

func _t_signaldecl_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_signaldecl_import(args: Dictionary) -> Dictionary:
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
