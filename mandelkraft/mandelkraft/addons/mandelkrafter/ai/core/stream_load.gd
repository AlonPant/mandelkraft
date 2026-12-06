# addons/mandelkrafter/ai/core/stream_load.gd - classe StreamLoad - Kit 401 streamloadkit - lot 41 - MEMOIRE V5 - FLUX - v1-2
# chargement en flux des gros fichiers : lecture par tranches plafonnees,
# traitement tranche par tranche, jamais de chargement complet d un
# fichier depassant un seuil, rapport de consommation.
class_name StreamLoad
extends RefCounted

const MARQUEUR: String = "streamloadkit-v1-2"

const TAILLE_TRANCHE_DEFAUT: int = 4096
const TAILLE_TRANCHE_MAX: int = 65536
const APERCU_MAX: int = 64
const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/streamloadkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var journal: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var octets_lus_total: int = 0
var tranches_lues: int = 0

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

func _t_streamload_read(args: Dictionary) -> Dictionary:
	var chemin: String = str(args.get("chemin", "")).strip_edges()
	if chemin == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "chemin manquant"}
	if not FileAccess.file_exists(chemin):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "fichier absent : " + chemin}
	var offset: int = int(args.get("offset", 0))
	if offset < 0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "offset negatif refuse"}
	var taille_tranche: int = clampi(int(config.get("taille_tranche", TAILLE_TRANCHE_DEFAUT)), 1, TAILLE_TRANCHE_MAX)
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "ouverture impossible"}
	var longueur: int = f.get_length()
	f.seek(offset)
	var tranche: PackedByteArray = f.get_buffer(taille_tranche)
	f.close()
	octets_lus_total += tranche.size()
	tranches_lues += 1
	var suivant: int = -1
	if offset + tranche.size() < longueur:
		suivant = offset + tranche.size()
	entrees.append({"horodatage": _horodatage(), "chemin": chemin, "offset": offset, "octets": tranche.size()})
	while entrees.size() > PLAFOND_JOURNAL:
		entrees.pop_front()
	_sauver()
	var apercu: String = tranche.slice(0, mini(tranche.size(), APERCU_MAX)).get_string_from_utf8()
	var texte: String = "tranche : " + str(tranche.size()) + " octet(s) a partir de " + str(offset) + " sur " + str(longueur)
	if suivant >= 0:
		texte += " - tranche suivante a " + str(suivant)
	else:
		texte += " - fin de fichier atteinte"
	return {"ok": true, "resultat": texte, "error": "", "octets_lus": tranche.size(), "offset": offset, "suivant": suivant, "apercu": apercu}

func _t_streamload_set(args: Dictionary) -> Dictionary:
	var valeur: int = clampi(int(args.get("taille_tranche", TAILLE_TRANCHE_DEFAUT)), 1, TAILLE_TRANCHE_MAX)
	config["taille_tranche"] = valeur
	_sauver()
	return {"ok": true, "resultat": "taille_tranche : " + str(valeur), "error": ""}

func _t_streamload_somme(args: Dictionary) -> Dictionary:
	## somme modulo 65536 des octets du fichier, lu par tranches sans chargement complet.
	var chemin: String = str(args.get("chemin", "")).strip_edges()
	if chemin == "" or not FileAccess.file_exists(chemin):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "chemin manquant ou fichier absent"}
	var taille_tranche: int = clampi(int(config.get("taille_tranche", TAILLE_TRANCHE_DEFAUT)), 1, TAILLE_TRANCHE_MAX)
	var somme: int = 0
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "ouverture impossible"}
	while not f.eof_reached():
		var tranche: PackedByteArray = f.get_buffer(taille_tranche)
		if tranche.size() == 0:
			break
		for octet: int in tranche:
			somme = (somme + octet) % 65536
	f.close()
	tranches_lues += 1
	_sauver()
	return {"ok": true, "resultat": "somme modulo 65536 : " + str(somme), "error": "", "somme": somme}

func _t_streamload_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_streamload_import(args: Dictionary) -> Dictionary:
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
	return {"marqueur": MARQUEUR, "config": config, "entrees": entrees, "octets_lus_total": octets_lus_total, "tranches_lues": tranches_lues}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("config") and typeof(d["config"]) == TYPE_DICTIONARY:
		config = d["config"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	if d.has("octets_lus_total") and typeof(d["octets_lus_total"]) == TYPE_INT:
		octets_lus_total = int(d["octets_lus_total"])
	if d.has("tranches_lues") and typeof(d["tranches_lues"]) == TYPE_INT:
		tranches_lues = int(d["tranches_lues"])
	return true
const ACTIONS: Array = ["streamload_read", "streamload_set", "streamload_somme", "streamload_export", "streamload_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"streamload_read": "_t_streamload_read", "streamload_set": "_t_streamload_set", "streamload_somme": "_t_streamload_somme", "streamload_export": "_t_streamload_export", "streamload_import": "_t_streamload_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "streamloadkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	octets_lus_total = 0
	tranches_lues = 0
	_sauver()
	return "etat reinitialise"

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

func rapport() -> String:
	var lignes: Array = []
	lignes.append("StreamLoad v1-2")
	lignes.append("config : " + str(config))
	lignes.append("octets lus : " + str(octets_lus_total) + " en " + str(tranches_lues) + " tranche(s)")
	lignes.append("journal : " + str(entrees.size()) + "/" + str(PLAFOND_JOURNAL))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://t_streamloadkit/self_test.txt"
	var dossier: String = chemin.get_base_dir()
	if not DirAccess.dir_exists_absolute(dossier):
		DirAccess.make_dir_recursive_absolute(dossier)
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string("0123456789abcdef")
	f.close()
	var r1: Dictionary = run({"action": "streamload_read", "chemin": chemin})
	if not bool(r1.get("ok", false)) or int(r1.get("octets_lus", -1)) != 16:
		echecs += 1
		notes.append("lecture simple en echec")
	var r2: Dictionary = run({"action": "streamload_read", "chemin": chemin, "offset": -1})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("offset negatif accepte")
	var r3: Dictionary = run({"action": "action_inexistante"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("action inconnue acceptee")
	var rex: Dictionary = run({"action": "streamload_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: StreamLoad = StreamLoad.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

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
