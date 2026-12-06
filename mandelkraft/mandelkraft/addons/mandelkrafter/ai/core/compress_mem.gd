# addons/mandelkrafter/ai/core/compress_mem.gd - classe CompressMem - Kit 403 compressmemkit - lot 41 - MEMOIRE V5 - COMPRESSION - v1-2
# compression en memoire des donnees froides internes : buffers
# compresses par un codage de longueur de course minimaliste, decompression
# a la demande plafonnee, statistiques de gains, plafonds.
class_name CompressMem
extends RefCounted

const MARQUEUR: String = "compressmemkit-v1-2"

const PLAFOND_BUFFERS: int = 256
const PLAFOND_TAILLE: int = 65536
const PLAFOND_DECOMPRESSION: int = 131072
const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/compressmemkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var buffers: Dictionary = {}
var octets_bruts: int = 0
var octets_compresses: int = 0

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

func compresser(donnees: String) -> String:
	## codage de longueur de course : caractere + compte en hexadecimal.
	if donnees.is_empty():
		return ""
	var sortie: String = ""
	var i: int = 0
	while i < donnees.length():
		var c: String = donnees[i]
		var n: int = 1
		while i + n < donnees.length() and donnees[i + n] == c and n < 255:
			n += 1
		sortie += c + "%02x" % n
		i += n
	return sortie

func decompresser(compresse: String) -> String:
	## inverse du codage de longueur de course, plafond de securite.
	if compresse.is_empty():
		return ""
	if compresse.length() % 3 != 0:
		return ""
	var sortie: String = ""
	var i: int = 0
	while i < compresse.length():
		if sortie.length() > PLAFOND_DECOMPRESSION:
			return ""
		var c: String = compresse[i]
		var n: int = ("0x" + compresse.substr(i + 1, 2)).hex_to_int()
		var j: int = 0
		while j < n:
			sortie += c
			j += 1
		i += 3
	return sortie

func _t_compressmem_stats(args: Dictionary) -> Dictionary:
	var texte: String = "buffers : " + str(buffers.size()) + "/" + str(PLAFOND_BUFFERS) + " - brut " + str(octets_bruts) + " - compresse " + str(octets_compresses)
	if octets_bruts > 0:
		var gain: float = 100.0 * (1.0 - float(octets_compresses) / float(octets_bruts))
		texte += " - gain " + str(snappedf(gain, 0.1)) + " pourcent"
	return {"ok": true, "resultat": texte, "error": "", "octets_bruts": octets_bruts, "octets_compresses": octets_compresses}

func _t_compressmem_set(args: Dictionary) -> Dictionary:
	var valeur: int = clampi(int(args.get("plafond_taille", PLAFOND_TAILLE)), 256, PLAFOND_TAILLE)
	config["plafond_taille"] = valeur
	_sauver()
	return {"ok": true, "resultat": "plafond_taille : " + str(valeur), "error": ""}

func _t_compressmem_store(args: Dictionary) -> Dictionary:
	var cle: String = str(args.get("cle", "")).strip_edges()
	var donnees: String = str(args.get("donnees", ""))
	if cle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "cle manquante"}
	if donnees.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "donnees vides"}
	var plafond: int = int(config.get("plafond_taille", PLAFOND_TAILLE))
	if donnees.length() > plafond:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "donnees au-dela du plafond"}
	if not buffers.has(cle) and buffers.size() >= PLAFOND_BUFFERS:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond de buffers atteint"}
	var compresse: String = compresser(donnees)
	if not buffers.has(cle):
		octets_bruts += donnees.length()
		octets_compresses += compresse.length()
	buffers[cle] = compresse
	_journaliser("store", cle)
	_sauver()
	return {"ok": true, "resultat": "buffer compresse : " + cle + " - " + str(donnees.length()) + " vers " + str(compresse.length()), "error": ""}

func _t_compressmem_load(args: Dictionary) -> Dictionary:
	var cle: String = str(args.get("cle", "")).strip_edges()
	if cle == "" or not buffers.has(cle):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "cle inconnue : " + cle}
	var donnees: String = decompresser(str(buffers[cle]))
	if donnees == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "decompression impossible ou plafond atteint"}
	return {"ok": true, "resultat": "decompresse : " + cle, "error": "", "donnees": donnees}

func _journaliser(operation: String, cle: String = "") -> void:
	entrees.append({"horodatage": _horodatage(), "operation": operation, "cle": cle})
	while entrees.size() > PLAFOND_JOURNAL:
		entrees.pop_front()

func _t_compressmem_purge(args: Dictionary) -> Dictionary:
	## supprime un buffer compresse, ou tous, en ajustant octets_compresses.
	var cle: String = str(args.get("cle", "")).strip_edges()
	var tout: bool = bool(args.get("tout", false))
	if not tout and cle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "cle manquante (ou tout : true)"}
	var purgees: Array = []
	if tout:
		for c: String in buffers.keys():
			octets_compresses -= str(buffers[c]).length()
			purgees.append(c)
		buffers.clear()
	elif buffers.has(cle):
		octets_compresses -= str(buffers[cle]).length()
		buffers.erase(cle)
		purgees.append(cle)
	else:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "cle inconnue : " + cle}
	if octets_compresses < 0:
		octets_compresses = 0
	_journaliser("purge", "tout" if tout else cle)
	_sauver()
	return {"ok": true, "resultat": "purge : " + str(purgees.size()) + " buffer(s)", "error": "", "purgees": purgees}

func _t_compressmem_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_compressmem_import(args: Dictionary) -> Dictionary:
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
	return {"marqueur": MARQUEUR, "buffers": buffers, "entrees": entrees, "octets_bruts": octets_bruts, "octets_compresses": octets_compresses}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("buffers") and typeof(d["buffers"]) == TYPE_DICTIONARY:
		buffers = d["buffers"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	if d.has("octets_bruts") and typeof(d["octets_bruts"]) == TYPE_INT:
		octets_bruts = int(d["octets_bruts"])
	if d.has("octets_compresses") and typeof(d["octets_compresses"]) == TYPE_INT:
		octets_compresses = int(d["octets_compresses"])
	return true
const ACTIONS: Array = ["compressmem_stats", "compressmem_set", "compressmem_store", "compressmem_load", "compressmem_purge", "compressmem_export", "compressmem_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"compressmem_stats": "_t_compressmem_stats", "compressmem_set": "_t_compressmem_set", "compressmem_store": "_t_compressmem_store", "compressmem_load": "_t_compressmem_load", "compressmem_purge": "_t_compressmem_purge", "compressmem_export": "_t_compressmem_export", "compressmem_import": "_t_compressmem_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "compressmemkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	buffers.clear()
	octets_bruts = 0
	octets_compresses = 0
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
	lignes.append("CompressMem v1-2")
	lignes.append("config : " + str(config))
	lignes.append("buffers : " + str(buffers.size()) + "/" + str(PLAFOND_BUFFERS))
	lignes.append("brut " + str(octets_bruts) + " - compresse " + str(octets_compresses))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var original: String = "aaaaaaaaaabbbcccccccdddddd"
	var compresse: String = compresser(original)
	if str(decompresser(compresse)) != original:
		echecs += 1
		notes.append("aller-retour RLE en echec")
	if decompresser("xyz") != "":
		echecs += 1
		notes.append("format invalide accepte")
	var r: Dictionary = run({"action": "compressmem_store", "cle": "t1", "donnees": original})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("store en echec")
	var rex: Dictionary = run({"action": "compressmem_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: CompressMem = CompressMem.new()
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
