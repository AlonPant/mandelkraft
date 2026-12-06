# addons/mandelkrafter/ai/tools/protocol_sim.gd - classe ProtocolSim - Kit 436 protocolsimkit - lot 44 - PROTOCOLE ET OUTILS V2 - v1-2
# simulation de session : scenarios declares, etapes joue, conformite du protocole.
class_name ProtocolSim
extends RefCounted

const MARQUEUR: String = "protocolsimkit-v1-2"

const PLAFOND_SCENARIOS: int = 32
const ETAPES_VALIDES: Array = ["connexion", "tool", "verdict", "arret"]

var chemin_fichier: String = "user://ia/protocolsimkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var scenarios: Dictionary = {}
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

func _t_protocolsim_run(args: Dictionary) -> Dictionary:
	## joue un scenario declare : liste d etapes (type + nom), verifie la conformite du protocole.
	var nom: String = str(args.get("scenario", "")).strip_edges()
	if nom == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "scenario manquant"}
	var etapes: Array = scenarios.get(nom, [])
	if etapes.is_empty() and args.has("etapes"):
		etapes = args.get("etapes", [])
		if scenarios.size() >= PLAFOND_SCENARIOS:
			return {"ok": false, "resultat": "", "error": "plafond scenarios atteint"}
		scenarios[nom] = etapes
		_sauver()
	if etapes.is_empty():
		return {"ok": false, "resultat": "", "error": "scenario inconnu et sans etapes : " + nom}
	if not bool(_connexion_premiere(etapes)):
		return {"ok": false, "resultat": "", "error": "conformite : la session doit commencer par connexion"}
	if not bool(_arret_dernier(etapes)):
		return {"ok": false, "resultat": "", "error": "conformite : la session doit finir par arret"}
	var lignes: Array = []
	var conforme: bool = true
	for i: int in range(etapes.size()):
		var etape: Dictionary = etapes[i]
		var type: String = str(etape.get("type", ""))
		var valide: bool = ETAPES_VALIDES.has(type)
		if not valide:
			conforme = false
		lignes.append(str(i + 1) + ". " + type + " " + str(etape.get("nom", "")) + " : " + ("ok" if valide else "type inconnu"))
	var verdict: String = "conforme" if conforme else "non conforme"
	dernier_rapport = "session " + nom + " : " + verdict + " (" + str(etapes.size()) + " etapes)"
	lignes.append(verdict)
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "conforme": conforme}

func _connexion_premiere(etapes: Array) -> bool:
	if etapes.is_empty():
		return false
	return str(etapes[0].get("type", "")) == "connexion"

func _arret_dernier(etapes: Array) -> bool:
	if etapes.is_empty():
		return false
	return str(etapes[etapes.size() - 1].get("type", "")) == "arret"

const ACTIONS: Array = ["protocolsim_run", "protocolsim_export", "protocolsim_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"protocolsim_run": "_t_protocolsim_run", "protocolsim_export": "_t_protocolsim_export", "protocolsim_import": "_t_protocolsim_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "protocolsimkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	scenarios.clear()
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ProtocolSim v1-2")
	lignes.append("scenarios : " + str(scenarios.size()) + "/" + str(PLAFOND_SCENARIOS))
	lignes.append("dernier rapport : " + dernier_rapport)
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
	var r1: Dictionary = run({"action": "protocolsim_run", "scenario": "base", "etapes": [{"type": "connexion", "nom": "c1"}, {"type": "tool", "nom": "aide"}, {"type": "verdict", "nom": "v1"}, {"type": "arret", "nom": "a1"}]})
	if not bool(r1.get("ok", false)) or not bool(r1.get("conforme", false)):
		echecs += 1
		notes.append("scenario conforme attendu")
	var r2: Dictionary = run({"action": "protocolsim_run", "scenario": "mauvais", "etapes": [{"type": "tool", "nom": "aide"}]})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("session sans connexion acceptee")
	var r3: Dictionary = run({"action": "protocolsim_run", "scenario": ""})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("scenario vide accepte")
	var rex: Dictionary = run({"action": "protocolsim_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ProtocolSim = ProtocolSim.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "scenarios": scenarios, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("scenarios") and typeof(d["scenarios"]) == TYPE_DICTIONARY:
		scenarios = d["scenarios"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_protocolsim_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_protocolsim_import(args: Dictionary) -> Dictionary:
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
