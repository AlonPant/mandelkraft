# addons/mandelkrafter/ai/net/payload_compact.gd - classe PayloadCompact - Kit 444 payloadcompactkit - lot 45 - RESEAU LOCAL V3 - v1-2
# compactage : deduplication des blocs repetes, gain mesure en octets, stats cumulees.
class_name PayloadCompact
extends RefCounted

const MARQUEUR: String = "payloadcompactkit-v1-2"

const PLAFOND_HISTORIQUE: int = 128
const BLOC_MIN: int = 16

var chemin_fichier: String = "user://ia/payloadcompactkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var historique: Array = []
var octets_avant: int = 0
var octets_apres: int = 0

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

func _t_payloadcompact_pack(args: Dictionary) -> Dictionary:
	## compacte une charge : blocs (lignes) repetes remplaces par un marqueur de repetition.
	var charge: String = str(args.get("charge", ""))
	if charge == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "charge manquante"}
	var lignes: PackedStringArray = charge.split("\n")
	var vus: Dictionary = {}
	var sortie: Array = []
	for l: String in lignes:
		if l.length() >= BLOC_MIN and vus.has(l):
			sortie.append("[repete]")
		else:
			if l.length() >= BLOC_MIN:
				vus[l] = true
			sortie.append(l)
	var texte: String = "\n".join(sortie)
	var avant: int = charge.length()
	var apres: int = texte.length()
	octets_avant += avant
	octets_apres += apres
	if historique.size() >= PLAFOND_HISTORIQUE:
		historique.pop_front()
	historique.append({"avant": avant, "apres": apres, "horodatage": _horodatage()})
	_sauver()
	return {"ok": true, "resultat": texte, "error": "", "gain": avant - apres}

func _t_payloadcompact_stats(args: Dictionary) -> Dictionary:
	## stats cumulees : octets avant, apres, gain total.
	if octets_avant == 0:
		return {"ok": true, "resultat": "aucun compactage", "error": ""}
	var gain: int = octets_avant - octets_apres
	var pct: float = float(gain) / float(octets_avant) * 100.0
	return {"ok": true, "resultat": str(historique.size()) + " charge(s), " + str(octets_avant) + " -> " + str(octets_apres) + " octets (gain " + str(gain) + ", " + str(snappedf(pct, 0.1)) + "%)", "error": ""}

const ACTIONS: Array = ["payloadcompact_pack", "payloadcompact_stats", "payloadcompact_export", "payloadcompact_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"payloadcompact_pack": "_t_payloadcompact_pack", "payloadcompact_stats": "_t_payloadcompact_stats", "payloadcompact_export": "_t_payloadcompact_export", "payloadcompact_import": "_t_payloadcompact_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "payloadcompactkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	historique.clear()
	octets_avant = 0
	octets_apres = 0
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("PayloadCompact v1-2")
	lignes.append("compactages : " + str(historique.size()) + "/" + str(PLAFOND_HISTORIQUE))
	lignes.append("octets : " + str(octets_avant) + " -> " + str(octets_apres))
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
	var r1: Dictionary = run({"action": "payloadcompact_pack", "charge": "ligne longue numero un\nligne longue numero un\nautre"})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("[repete]"):
		echecs += 1
		notes.append("deduplication attendue")
	var r2: Dictionary = run({"action": "payloadcompact_pack", "charge": ""})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("charge vide acceptee")
	var r3: Dictionary = run({"action": "payloadcompact_stats"})
	if not bool(r3.get("ok", false)):
		echecs += 1
		notes.append("stats attendues")
	var rex: Dictionary = run({"action": "payloadcompact_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: PayloadCompact = PayloadCompact.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "historique": historique, "octets_avant": octets_avant, "octets_apres": octets_apres, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("historique") and typeof(d["historique"]) == TYPE_ARRAY:
		historique = d["historique"]
	if d.has("octets_avant") and typeof(d["octets_avant"]) == TYPE_INT:
		octets_avant = int(d["octets_avant"])
	if d.has("octets_apres") and typeof(d["octets_apres"]) == TYPE_INT:
		octets_apres = int(d["octets_apres"])
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_payloadcompact_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_payloadcompact_import(args: Dictionary) -> Dictionary:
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
