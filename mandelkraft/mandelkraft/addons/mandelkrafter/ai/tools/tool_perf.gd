# addons/mandelkrafter/ai/tools/tool_perf.gd - classe ToolPerf - Kit 433 toolperfkit - lot 44 - PROTOCOLE ET OUTILS V2 - v1-2
# durees par TOOL : moyenne, nombre d appels, top des TOOLs lents.
class_name ToolPerf
extends RefCounted

const MARQUEUR: String = "toolperfkit-v1-2"

const PLAFOND_MESURES: int = 512

var chemin_fichier: String = "user://ia/toolperfkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var mesures: Array = []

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

func _t_toolperf_record(args: Dictionary) -> Dictionary:
	## enregistre la duree d un appel de TOOL.
	var tool: String = str(args.get("tool", "")).strip_edges()
	var duree: int = int(args.get("duree", -1))
	if tool == "" or duree < 0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "tool et duree (>= 0) requis"}
	if mesures.size() >= PLAFOND_MESURES:
		mesures.pop_front()
	mesures.append({"tool": tool, "duree": duree, "horodatage": _horodatage()})
	_sauver()
	return {"ok": true, "resultat": "mesure enregistree : " + tool + " " + str(duree) + " ms", "error": ""}

func _t_toolperf_report(args: Dictionary) -> Dictionary:
	## moyenne par TOOL + top des TOOLs lents (moyenne decroissante).
	if mesures.is_empty():
		return {"ok": true, "resultat": "aucune mesure", "error": ""}
	var sommes: Dictionary = {}
	var comptes: Dictionary = {}
	for m: Dictionary in mesures:
		var t: String = str(m.get("tool", ""))
		sommes[t] = int(sommes.get(t, 0)) + int(m.get("duree", 0))
		comptes[t] = int(comptes.get(t, 0)) + 1
	var liste: Array = []
	var cles: Array = sommes.keys()
	cles.sort()
	for t: String in cles:
		liste.append({"tool": t, "moyenne": float(int(sommes[t])) / float(int(comptes[t])), "appels": int(comptes[t])})
	liste.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["moyenne"]) > float(b["moyenne"]))
	var lignes: Array = []
	for e: Dictionary in liste:
		lignes.append(str(e["tool"]) + " : " + str(snappedf(float(e["moyenne"]), 0.1)) + " ms (" + str(int(e["appels"])) + " appel(s))")
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["toolperf_record", "toolperf_report", "toolperf_export", "toolperf_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"toolperf_record": "_t_toolperf_record", "toolperf_report": "_t_toolperf_report", "toolperf_export": "_t_toolperf_export", "toolperf_import": "_t_toolperf_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "toolperfkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	mesures.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ToolPerf v1-2")
	lignes.append("mesures : " + str(mesures.size()) + "/" + str(PLAFOND_MESURES))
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
	var r1: Dictionary = run({"action": "toolperf_record", "tool": "patch", "duree": 120})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("record en echec")
	var r2: Dictionary = run({"action": "toolperf_record", "tool": "x", "duree": -1})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("duree negative acceptee")
	var r3: Dictionary = run({"action": "toolperf_report"})
	if not bool(r3.get("ok", false)):
		echecs += 1
		notes.append("report en echec")
	var rex: Dictionary = run({"action": "toolperf_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ToolPerf = ToolPerf.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "mesures": mesures, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("mesures") and typeof(d["mesures"]) == TYPE_ARRAY:
		mesures = d["mesures"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_toolperf_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_toolperf_import(args: Dictionary) -> Dictionary:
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
