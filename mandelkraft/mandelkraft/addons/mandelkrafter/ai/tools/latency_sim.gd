# addons/mandelkrafter/ai/tools/latency_sim.gd - classe LatencySim - Kit 446 latencysimkit - lot 45 - RESEAU LOCAL V3 - v1-2
# simulation deterministe : delai fixe ou variable (amplitude), coupures declarees, scenarios.
class_name LatencySim
extends RefCounted

const MARQUEUR: String = "latencysimkit-v1-2"

const PLAFOND_ETAPES: int = 64
const DELAI_MAX_MS: int = 600000

var chemin_fichier: String = "user://ia/latencysimkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var dernier_resultat: String = ""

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

func _t_latencysim_run(args: Dictionary) -> Dictionary:
	## joue un scenario deterministe : etapes avec delai fixe, variable (base +/- amplitude) ou coupure.
	var etapes: Array = args.get("etapes", [])
	if etapes.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "etapes manquantes"}
	if etapes.size() > PLAFOND_ETAPES:
		return {"ok": false, "resultat": "", "error": "trop d etapes (" + str(etapes.size()) + " > " + str(PLAFOND_ETAPES) + ")"}
	var lignes: Array = []
	var total: int = 0
	var coupures: int = 0
	for i: int in range(etapes.size()):
		var e: Dictionary = etapes[i]
		var type: String = str(e.get("type", "fixe"))
		if type == "coupure":
			coupures += 1
			lignes.append(str(i + 1) + ". coupure")
			continue
		var base: int = int(e.get("delai", 0))
		if base < 0 or base > DELAI_MAX_MS:
			stats["refus"] = int(stats["refus"]) + 1
			return {"ok": false, "resultat": "", "error": "delai invalide a l etape " + str(i + 1)}
		var effectif: int = base
		if type == "variable":
			var amplitude: int = int(e.get("amplitude", 0))
			effectif = base + (i * amplitude) % (amplitude + 1) if amplitude > 0 else base
		total += effectif
		lignes.append(str(i + 1) + ". " + type + " " + str(effectif) + " ms")
	dernier_resultat = "total " + str(total) + " ms, " + str(coupures) + " coupure(s)"
	lignes.append(dernier_resultat)
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "total": total, "coupures": coupures}

const ACTIONS: Array = ["latencysim_run", "latencysim_export", "latencysim_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"latencysim_run": "_t_latencysim_run", "latencysim_export": "_t_latencysim_export", "latencysim_import": "_t_latencysim_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "latencysimkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_resultat = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("LatencySim v1-2")
	lignes.append("dernier : " + dernier_resultat)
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
	var r1: Dictionary = run({"action": "latencysim_run", "etapes": [{"type": "fixe", "delai": 100}, {"type": "coupure"}]})
	if not bool(r1.get("ok", false)) or int(r1.get("coupures", 0)) != 1 or int(r1.get("total", 0)) != 100:
		echecs += 1
		notes.append("scenario simple attendu")
	var r2: Dictionary = run({"action": "latencysim_run", "etapes": []})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("etapes vides acceptees")
	var r3: Dictionary = run({"action": "latencysim_run", "etapes": [{"type": "fixe", "delai": -1}]})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("delai negatif accepte")
	var rex: Dictionary = run({"action": "latencysim_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: LatencySim = LatencySim.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "dernier_resultat": dernier_resultat, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_latencysim_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_latencysim_import(args: Dictionary) -> Dictionary:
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
