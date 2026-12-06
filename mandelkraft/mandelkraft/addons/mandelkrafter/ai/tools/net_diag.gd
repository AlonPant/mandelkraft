# addons/mandelkrafter/ai/tools/net_diag.gd - classe NetDiag - Kit 441 netdiagkit - lot 45 - RESEAU LOCAL V3 - v1-2
# diagnostic : sondes par port (latence, perte), plafond d historique, rapport.
class_name NetDiag
extends RefCounted

const MARQUEUR: String = "netdiagkit-v1-2"

const PLAFOND_SONDES: int = 128
const LATENCE_MAX_MS: int = 60000

var chemin_fichier: String = "user://ia/netdiagkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var sondes: Array = []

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

func _t_netdiag_run(args: Dictionary) -> Dictionary:
	## enregistre une sonde : port, latence mesuree (ms), perte (0 ou 1), puis rapport.
	var port: int = int(args.get("port", 0))
	var latence: int = int(args.get("latence", -1))
	var perte: int = int(args.get("perte", 0))
	if port <= 0 or port > 65535:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "port invalide (1-65535)"}
	if latence < 0 or latence > LATENCE_MAX_MS:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "latence invalide (0-" + str(LATENCE_MAX_MS) + " ms)"}
	if sondes.size() >= PLAFOND_SONDES:
		sondes.pop_front()
	sondes.append({"port": port, "latence": latence, "perte": perte, "horodatage": _horodatage()})
	_sauver()
	var lignes: Array = []
	lignes.append("sonde : port " + str(port) + ", latence " + str(latence) + " ms, perte " + str(perte))
	lignes.append("sondes en memoire : " + str(sondes.size()) + "/" + str(PLAFOND_SONDES))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

func rapport() -> String:
	var lignes: Array = []
	lignes.append("NetDiag v1-2")
	var pertes: int = 0
	var somme: int = 0
	for s: Dictionary in sondes:
		somme += int(s.get("latence", 0))
		pertes += int(s.get("perte", 0))
	if sondes.is_empty():
		lignes.append("aucune sonde")
	else:
		lignes.append("latence moyenne : " + str(somme / sondes.size()) + " ms")
		lignes.append("pertes : " + str(pertes) + "/" + str(sondes.size()))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

const ACTIONS: Array = ["netdiag_run", "netdiag_export", "netdiag_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"netdiag_run": "_t_netdiag_run", "netdiag_export": "_t_netdiag_export", "netdiag_import": "_t_netdiag_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "netdiagkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	sondes.clear()
	_sauver()
	return "etat reinitialise"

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
	var r1: Dictionary = run({"action": "netdiag_run", "port": 11434, "latence": 12, "perte": 0})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("sonde valide refusee")
	var r2: Dictionary = run({"action": "netdiag_run", "port": 99999, "latence": 10})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("port invalide accepte")
	var r3: Dictionary = run({"action": "netdiag_run", "port": 80, "latence": -3})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("latence negative acceptee")
	var rex: Dictionary = run({"action": "netdiag_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: NetDiag = NetDiag.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "sondes": sondes, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("sondes") and typeof(d["sondes"]) == TYPE_ARRAY:
		sondes = d["sondes"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_netdiag_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_netdiag_import(args: Dictionary) -> Dictionary:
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
