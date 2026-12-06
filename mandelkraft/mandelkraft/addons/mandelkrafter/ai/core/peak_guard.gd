# addons/mandelkrafter/ai/core/peak_guard.gd - classe PeakGuard - Kit 405 peakguardkit - lot 41 - MEMOIRE V5 - GARDE DE PIC - v1-2
# garde de pic : detection des grosses operations d allocation, lissage
# par tranches dans le temps, report des operations non urgentes,
# rapport des pics evites. Horloge injectable.
class_name PeakGuard
extends RefCounted

const MARQUEUR: String = "peakguardkit-v1-2"

const BUDGET_DEFAUT: int = 1000
const BUDGET_MAX: int = 100000
const PLAFOND_FILE: int = 256
const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/peakguardkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var file: Array = []
var pics_evites: int = 0
var unites_traitees: int = 0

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

func _t_peakguard_submit(args: Dictionary) -> Dictionary:
	var nom: String = str(args.get("nom", "")).strip_edges()
	var cout: int = int(args.get("cout", 0))
	var urgente: bool = bool(args.get("urgente", false))
	if nom == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "nom manquant"}
	if cout <= 0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "cout invalide"}
	if file.size() >= PLAFOND_FILE:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "file pleine"}
	file.append({"nom": nom, "cout": cout, "urgente": urgente, "soumise": _horodatage()})
	_sauver()
	return {"ok": true, "resultat": "operation soumise : " + nom + " - cout " + str(cout), "error": ""}

func _t_peakguard_tick(args: Dictionary) -> Dictionary:
	## consomme le budget du tick : urgentes d abord, puis non urgentes.
	var budget: int = int(config.get("budget_tick", BUDGET_DEFAUT))
	var consomme: int = 0
	var traitees: Array = []
	var restantes: Array = []
	var urgentes: Array = []
	var normales: Array = []
	for op: Dictionary in file:
		if bool(op.get("urgente", false)):
			urgentes.append(op)
		else:
			normales.append(op)
	for op: Dictionary in urgentes + normales:
		var cout: int = int(op.get("cout", 0))
		if consomme + cout <= budget:
			consomme += cout
			traitees.append(op)
		else:
			restantes.append(op)
	file = restantes
	unites_traitees += consomme
	if file.size() > 0:
		pics_evites += 1
	_journaliser("tick", str(consomme))
	_sauver()
	return {"ok": true, "resultat": "tick : " + str(consomme) + " unite(s) traitee(s), " + str(file.size()) + " en attente", "error": "", "traitees": traitees.size(), "consomme": consomme}

func _t_peakguard_status(args: Dictionary) -> Dictionary:
	var texte: String = "file : " + str(file.size()) + "/" + str(PLAFOND_FILE) + " - budget/tick " + str(int(config.get("budget_tick", BUDGET_DEFAUT))) + " - pics evites " + str(pics_evites) + " - unites traitees " + str(unites_traitees)
	return {"ok": true, "resultat": texte, "error": ""}

func _t_peakguard_set(args: Dictionary) -> Dictionary:
	var valeur: int = clampi(int(args.get("budget_tick", BUDGET_DEFAUT)), 1, BUDGET_MAX)
	config["budget_tick"] = valeur
	_sauver()
	return {"ok": true, "resultat": "budget_tick : " + str(valeur), "error": ""}

func _journaliser(operation: String, cle: String = "") -> void:
	entrees.append({"horodatage": _horodatage(), "operation": operation, "cle": cle})
	while entrees.size() > PLAFOND_JOURNAL:
		entrees.pop_front()

func _t_peakguard_drain(args: Dictionary) -> Dictionary:
	## vide toute la file en une passe : urgentes d abord, sans plafond de budget.
	var consomme: int = 0
	var traitees: Array = []
	var urgentes: Array = []
	var normales: Array = []
	for op: Dictionary in file:
		if bool(op.get("urgente", false)):
			urgentes.append(op)
		else:
			normales.append(op)
	for op: Dictionary in urgentes + normales:
		consomme += int(op.get("cout", 0))
		traitees.append(str(op.get("nom", "")))
	file = []
	unites_traitees += consomme
	_journaliser("drain", str(consomme))
	_sauver()
	return {"ok": true, "resultat": "drain : " + str(traitees.size()) + " operation(s) - " + str(consomme) + " unite(s)", "error": "", "traitees": traitees, "consomme": consomme}

func _t_peakguard_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_peakguard_import(args: Dictionary) -> Dictionary:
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

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "file": file, "entrees": entrees, "pics_evites": pics_evites, "unites_traitees": unites_traitees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("file") and typeof(d["file"]) == TYPE_ARRAY:
		file = d["file"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	if d.has("pics_evites") and typeof(d["pics_evites"]) == TYPE_INT:
		pics_evites = int(d["pics_evites"])
	if d.has("unites_traitees") and typeof(d["unites_traitees"]) == TYPE_INT:
		unites_traitees = int(d["unites_traitees"])
	return true
const ACTIONS: Array = ["peakguard_submit", "peakguard_tick", "peakguard_drain", "peakguard_status", "peakguard_set", "peakguard_export", "peakguard_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"peakguard_submit": "_t_peakguard_submit", "peakguard_tick": "_t_peakguard_tick", "peakguard_drain": "_t_peakguard_drain", "peakguard_status": "_t_peakguard_status", "peakguard_set": "_t_peakguard_set", "peakguard_export": "_t_peakguard_export", "peakguard_import": "_t_peakguard_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "peakguardkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	file.clear()
	pics_evites = 0
	unites_traitees = 0
	_sauver()
	return "etat reinitialise"

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action, "")
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action, "")
	else:
		_journaliser("refus " + action, "")
	return r

func rapport() -> String:
	var lignes: Array = []
	lignes.append("PeakGuard v1-2")
	lignes.append("config : " + str(config))
	lignes.append("file : " + str(file.size()) + "/" + str(PLAFOND_FILE))
	lignes.append("pics evites : " + str(pics_evites))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"action": "peakguard_submit", "nom": "op", "cout": 10})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("soumission en echec")
	var r2: Dictionary = run({"action": "peakguard_submit", "nom": "mauvais", "cout": 0})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("cout nul accepte")
	var rex: Dictionary = run({"action": "peakguard_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: PeakGuard = PeakGuard.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}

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
