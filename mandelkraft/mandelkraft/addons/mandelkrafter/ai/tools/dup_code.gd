# addons/mandelkrafter/ai/tools/dup_code.gd - classe DupCode - Kit 457 dupcodekit - lot 46 - FICHIERS ET ARBORESCENCE V3 - v1-2
# duplication : blocs normalises (trim + suppression des lignes vides et de commentaires), paires identiques, lecture seule.
class_name DupCode
extends RefCounted

const MARQUEUR: String = "dupcodekit-v1-2"

const TAILLE_BLOC: int = 4
const PLAFOND_BLOCS: int = 512

var chemin_fichier: String = "user://ia/dupcodekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var dernier_rapport: String = ""

func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if chemin_surcharge != "":
		chemin_fichier = chemin_surcharge
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()

func _horodatage() -> String:
	if horloge.is_valid():
		return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)

func _normaliser(texte: String) -> Array:
	## ligne -> normalisee : trim, vides et commentaires supprimes.
	var sorties: Array = []
	for l: String in texte.split("\n"):
		var l2: String = l.strip_edges()
		if l2 == "" or l2.begins_with("#") or l2.begins_with("//"):
			continue
		sorties.append(l2)
	return sorties

func _t_dupcode_scan(args: Dictionary) -> Dictionary:
	## detecte des blocs de TAILLE_BLOC lignes normalisees identiques entre deux fichiers ou plus.
	var fichiers: Dictionary = args.get("fichiers", {})
	if fichiers.size() < 2:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "au moins deux fichiers requis"}
	var blocs: Dictionary = {}
	var nb: int = 0
	for f: String in fichiers:
		var lignes: Array = _normaliser(str(fichiers[f]))
		var i: int = 0
		while i + TAILLE_BLOC <= lignes.size() and nb < PLAFOND_BLOCS:
			var cle: String = "\n".join(lignes.slice(i, i + TAILLE_BLOC))
			if not blocs.has(cle):
				blocs[cle] = []
			if not blocs[cle].has(f):
				blocs[cle].append(f)
			i += 1
			nb += 1
	var paires: Array = []
	for cle: String in blocs:
		var fs: Array = blocs[cle]
		if fs.size() < 2:
			continue
		for a: int in range(fs.size()):
			for b: int in range(a + 1, fs.size()):
				paires.append(str(fs[a]) + " <-> " + str(fs[b]))
	paires.sort()
	var uniques: Array = []
	for p: String in paires:
		if not uniques.has(p):
			uniques.append(p)
	var lignes: Array = []
	lignes.append("blocs compares : " + str(nb) + "/" + str(PLAFOND_BLOCS))
	lignes.append("paires en duplication : " + str(uniques.size()))
	for p: String in uniques:
		lignes.append(p)
	lignes.append("lecture seule : aucune fusion automatique")
	dernier_rapport = "\n".join(lignes)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "paires": uniques}

const ACTIONS: Array = ["dupcode_scan", "dupcode_export", "dupcode_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"dupcode_scan": "_t_dupcode_scan", "dupcode_export": "_t_dupcode_export", "dupcode_import": "_t_dupcode_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

var journal: Array = []

func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action)
	else:
		_journaliser("refus " + action)
	return r


func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "dupcodekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("DupCode v1-2")
	lignes.append("bloc : " + str(TAILLE_BLOC) + " lignes")
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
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
	var r1: Dictionary = run({"action": "dupcode_scan", "fichiers": {"a": "func x():\n\tprint(1)\n\tprint(2)\n\tprint(3)\n\tprint(4)\n", "b": "func x():\n\tprint(1)\n\tprint(2)\n\tprint(3)\n\tprint(4)\n"}})
	if not bool(r1.get("ok", false)) or int(r1.get("paires", []).size()) != 1:
		echecs += 1
		notes.append("paire attendue")
	var r2: Dictionary = run({"action": "dupcode_scan", "fichiers": {"a": "x"}})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("un seul fichier accepte")
	var r3: Dictionary = run({"action": "dupcode_scan", "fichiers": {"a": "# commentaire\n\n\tcode\n", "b": "code\n"}})
	if not bool(r3.get("ok", false)) or int(r3.get("paires", []).size()) != 0:
		echecs += 1
		notes.append("normalisation attendue : bloc trop court")
	var rex: Dictionary = run({"action": "dupcode_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: DupCode = DupCode.new()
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

func _t_dupcode_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_dupcode_import(args: Dictionary) -> Dictionary:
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
