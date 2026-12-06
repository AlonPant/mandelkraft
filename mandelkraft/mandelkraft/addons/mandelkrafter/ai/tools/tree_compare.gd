# addons/mandelkrafter/ai/tools/tree_compare.gd - classe TreeCompare - Kit 451 treecomparekit - lot 46 - FICHIERS ET ARBORESCENCE V3 - v1-2
# comparaison d arbres : dictionnaires chemin -> empreinte, ajouts, suppressions, modifications.
class_name TreeCompare
extends RefCounted

const MARQUEUR: String = "treecomparekit-v1-2"

const PLAFOND_RAPPORT: int = 256

var chemin_fichier: String = "user://ia/treecomparekit.json"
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

func _t_treecompare_run(args: Dictionary) -> Dictionary:
	## compare deux arbres declares (chemin -> empreinte) et classe les differences.
	var avant: Dictionary = args.get("avant", {})
	var apres: Dictionary = args.get("apres", {})
	if avant.is_empty() and apres.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "arbres manquants"}
	var ajoutes: Array = []
	var supprimes: Array = []
	var modifies: Array = []
	for c: String in apres:
		if not avant.has(c):
			ajoutes.append(c)
		elif str(avant[c]) != str(apres[c]):
			modifies.append(c)
	for c: String in avant:
		if not apres.has(c):
			supprimes.append(c)
	ajoutes.sort()
	supprimes.sort()
	modifies.sort()
	var lignes: Array = []
	lignes.append("ajoutes : " + str(ajoutes.size()))
	lignes.append("supprimes : " + str(supprimes.size()))
	lignes.append("modifies : " + str(modifies.size()))
	var total: int = ajoutes.size() + supprimes.size() + modifies.size()
	if total <= PLAFOND_RAPPORT:
		for c: String in ajoutes:
			lignes.append("+ " + c)
		for c: String in supprimes:
			lignes.append("- " + c)
		for c: String in modifies:
			lignes.append("~ " + c)
	else:
		lignes.append("rapport tronque (" + str(total) + " > " + str(PLAFOND_RAPPORT) + ")")
	dernier_rapport = "\n".join(lignes)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "ajoutes": ajoutes, "supprimes": supprimes, "modifies": modifies}

const ACTIONS: Array = ["treecompare_run", "treecompare_export", "treecompare_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"treecompare_run": "_t_treecompare_run", "treecompare_export": "_t_treecompare_export", "treecompare_import": "_t_treecompare_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "treecomparekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("TreeCompare v1-2")
	lignes.append("dernier rapport : " + ("disponible" if dernier_rapport != "" else "aucun"))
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
	var r1: Dictionary = run({"action": "treecompare_run", "avant": {"a.txt": "1", "b.txt": "2"}, "apres": {"a.txt": "1", "c.txt": "3"}})
	if not bool(r1.get("ok", false)) or int(r1.get("ajoutes", []).size()) != 1 or int(r1.get("supprimes", []).size()) != 1:
		echecs += 1
		notes.append("diff attendu : 1 ajoute, 1 supprime")
	var r2: Dictionary = run({"action": "treecompare_run"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("arbres vides acceptes")
	var r3: Dictionary = run({"action": "treecompare_run", "avant": {"x": "1"}, "apres": {"x": "1"}})
	if not bool(r3.get("ok", false)) or not r3.get("modifies", []).is_empty() == false:
		echecs += 1
		notes.append("arbres identiques : aucune difference attendue")
	var rex: Dictionary = run({"action": "treecompare_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: TreeCompare = TreeCompare.new()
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

func _t_treecompare_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_treecompare_import(args: Dictionary) -> Dictionary:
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
