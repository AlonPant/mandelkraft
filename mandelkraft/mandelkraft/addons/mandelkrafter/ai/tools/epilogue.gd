# addons/mandelkrafter/ai/tools/epilogue.gd - classe Epilogue - Kit 500 epiloguekit - lot 50 - GOUVERNANCE FINALE ET EPILOGUE - v1-2
# epilogue : bilan par volet (livres/total), verdict, lecons, plafonds.
class_name Epilogue
extends RefCounted

const MARQUEUR: String = "epiloguekit-v1-2"

const VOLETS: Array = ["volet1", "volet2", "volet3", "volet4", "volet5"]

var chemin_fichier: String = "user://ia/epiloguekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var bilans: Dictionary = {}
var lecons: Array = []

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

func _t_epilogue_build(args: Dictionary) -> Dictionary:
	## declare le bilan d un volet : volet, livres (nb), total (nb) ; ou une lecon.
	var volet: String = str(args.get("volet", ""))
	if volet != "":
		if not VOLETS.has(volet):
			stats["refus"] = int(stats["refus"]) + 1
			return {"ok": false, "resultat": "", "error": "volet inconnu (volet1..volet5)"}
		bilans[volet] = {"livres": int(args.get("livres", 0)), "total": int(args.get("total", 100))}
		_sauver()
		var b: Dictionary = bilans[volet]
		var complet: bool = int(b["livres"]) >= int(b["total"])
		return {"ok": true, "resultat": volet + " : " + str(b["livres"]) + "/" + str(b["total"]) + (" COMPLETE" if complet else " EN COURS"), "error": ""}
	var lecon: String = str(args.get("lecon", ""))
	if lecon != "":
		if lecons.size() >= 64:
			return {"ok": false, "resultat": "", "error": "plafond de lecons atteint"}
		lecons.append(lecon)
		_sauver()
		return {"ok": true, "resultat": "lecon enregistree : " + lecon, "error": ""}
	stats["refus"] = int(stats["refus"]) + 1
	return {"ok": false, "resultat": "", "error": "volet ou lecon requis"}

const ACTIONS: Array = ["epilogue_build", "epilogue_export", "epilogue_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"epilogue_build": "_t_epilogue_build", "epilogue_export": "_t_epilogue_export", "epilogue_import": "_t_epilogue_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "epiloguekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	bilans.clear()
	lecons.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Epilogue v1-2 - bilan des cinq volets")
	for v: String in VOLETS:
		if bilans.has(v):
			var b: Dictionary = bilans[v]
			lignes.append(v + " : " + str(b["livres"]) + "/" + str(b["total"]))
		else:
			lignes.append(v + " : non declare")
	lignes.append("lecons : " + str(lecons.size()))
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
	var r1: Dictionary = run({"action": "epilogue_build", "volet": "volet5", "livres": 100, "total": 100})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("COMPLETE"):
		echecs += 1
		notes.append("volet complet attendu")
	var r2: Dictionary = run({"action": "epilogue_build", "volet": "volet9", "livres": 1})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("volet inconnu accepte")
	var r3: Dictionary = run({"action": "epilogue_build", "lecon": "plafonds partout"})
	if not bool(r3.get("ok", false)) or lecons.size() != 1:
		echecs += 1
		notes.append("lecon attendue")
	var rex: Dictionary = run({"action": "epilogue_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Epilogue = Epilogue.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "bilans": bilans, "lecons": lecons, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("bilans") and typeof(d["bilans"]) == TYPE_DICTIONARY:
		bilans = d["bilans"]
	if d.has("lecons") and typeof(d["lecons"]) == TYPE_ARRAY:
		lecons = d["lecons"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_epilogue_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_epilogue_import(args: Dictionary) -> Dictionary:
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
