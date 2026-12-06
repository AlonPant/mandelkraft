# blobstorekit - magasin de blobs : deduplication par empreinte, compteur de references, ramasse-miettes, lecture defensive, plafonds.
# v6-66 lot 36 - DONNEES V3 - BLOBS
class_name BlobStore
extends RefCounted

const PLAFOND: int = 32
var chemin_fichier: String = "user://ia/blobstorekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"runs": 0, "refus": 0}

func _t_blobstore_put(args: Dictionary) -> Dictionary:
	var texte: String = str(args.get("texte", ""))
	if texte.strip_edges() == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "texte requis"}
	if texte.length() > 8192:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "blob trop gros (8192 max)"}
	var empreinte: String = str(texte.hash())
	var blobs: Dictionary = config.get("blobs", {})
	var refs: Dictionary = config.get("refs", {})
	if blobs.has(empreinte):
		refs[empreinte] = int(refs.get(empreinte, 0)) + 1
		config["refs"] = refs
		_sauver()
		return {"ok": true, "resultat": "blob deduplique (" + empreinte + "), references : " + str(int(refs[empreinte])), "error": ""}
	blobs[empreinte] = texte
	refs[empreinte] = 1
	config["blobs"] = blobs
	config["refs"] = refs
	_sauver()
	return {"ok": true, "resultat": "blob stocke (" + empreinte + ")", "error": ""}

func _t_blobstore_get(args: Dictionary) -> Dictionary:
	var texte: String = str(args.get("texte", "")).strip_edges()
	if texte == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "texte requis (empreinte recalculee)"}
	var empreinte: String = str(texte.hash())
	var blobs: Dictionary = config.get("blobs", {})
	if not blobs.has(empreinte):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "blob absent : " + empreinte}
	return {"ok": true, "resultat": "contenu (" + empreinte + ") : " + str(blobs[empreinte]), "error": ""}

func _t_blobstore_gc(args: Dictionary) -> Dictionary:
	var blobs: Dictionary = config.get("blobs", {})
	var refs: Dictionary = config.get("refs", {})
	var purges: int = 0
	for empreinte: String in blobs.keys():
		if int(refs.get(empreinte, 0)) <= 0:
			blobs.erase(empreinte)
			purges += 1
	config["blobs"] = blobs
	_sauver()
	return {"ok": true, "resultat": "gc : " + str(purges) + " blob(s) purge(s), restants : " + str(blobs.size()), "error": ""}

func version() -> String:
	return "blobstorekit v6-66"

func capacites() -> String:
	return version() + " - " + aide() + " - plafond: " + str(PLAFOND) + " - refus : " + str(int(stats.get("refus", 0))) + " - taux : " + str(taux_refus()) + "%"

func taux_refus() -> int:
	return int(float(int(stats.get("refus", 0))) * 100.0 / float(int(stats.get("runs", 0)))) if int(stats.get("runs", 0)) > 0 else 0

func formate_liste(texte: String, format: String) -> String:
	var morceaux: PackedStringArray = texte.split(char(10))
	var sortie: PackedStringArray = PackedStringArray()
	var idx: int = 0
	for m: String in morceaux:
		idx = idx + 1
		if format == "puce":
			sortie.append("- " + m)
		elif format == "json":
			sortie.append(m)
		else:
			sortie.append(str(idx) + ". " + m)
	if format == "json":
		return JSON.stringify(sortie)
	return char(10).join(sortie)


func aide() -> String:
	return "outils : " + ", ".join(["blobstore_put", "blobstore_get", "blobstore_gc", "aide", "reset"])

func reset_etat() -> String:
	config.clear()
	entrees.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"

func run(tool_name: String, args: Dictionary) -> Dictionary:
	if tool_name.contains(";"):
		var inline_args: PackedStringArray = tool_name.split(";", true)
		tool_name = inline_args[0].strip_edges()
		for idw in range(1, inline_args.size()):
			var paire: PackedStringArray = inline_args[idw].split("=", true, 1)
			if paire.size() == 2 and not args.has(paire[0]):
				args[paire[0]] = paire[1]
	stats["runs"] = int(stats["runs"]) + 1
	return _dispatch(tool_name, args)

func _dispatch(tool_name: String, args: Dictionary) -> Dictionary:
	match tool_name:
		"blobstore_put":
			return _t_blobstore_put(args)
		"blobstore_get":
			return _t_blobstore_get(args)
		"blobstore_gc":
			return _t_blobstore_gc(args)
		"version":
			return {"ok": true, "resultat": version(), "error": ""}

		"formats":
			return {"ok": true, "resultat": formate_liste(str(args.get("texte", "")), str(args.get("format", "num"))), "error": ""}

		"capacites":
			return {"ok": true, "resultat": capacites(), "error": ""}

		"aide":
			return {"ok": true, "resultat": aide(), "error": ""}
		"reset":
			return {"ok": true, "resultat": reset_etat(), "error": ""}
		_:
			stats["refus"] = int(stats["refus"]) + 1
			return {"ok": false, "resultat": "", "error": "outil inconnu : " + tool_name}

func _liste_texte() -> String:
	if entrees.is_empty():
		return "liste vide"
	var lignes: Array = []
	var i: int = 1
	for e: Dictionary in entrees:
		lignes.append(str(i) + ". " + JSON.stringify(e))
		i += 1
	return char(10).join(lignes)

func rapport() -> String:
	return "BlobStore v6-66 lot 36 - runs : " + str(int(stats.get("runs", 0))) + ", refus : " + str(int(stats.get("refus", 0)))

func detail_rapport() -> String:
	return "entrees : " + str(entrees.size()) + ", cles config : " + str(config.size())

func self_test() -> String:
	var r1: Dictionary = run("outil_inexistant", {})
	if bool(r1.get("ok", true)):
		return "echec : outil inconnu accepte"
	return ""

func _horodatage() -> String:
	if horloge.is_valid():
		return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)

func _charger() -> void:
	if not FileAccess.file_exists(chemin_fichier):
		return
	var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
	if f == null:
		return
	var texte: String = f.get_as_text()
	f.close()
	var data: Variant = JSON.parse_string(texte)
	if typeof(data) != TYPE_DICTIONARY:
		return
	var cfg: Variant = data.get("config", {})
	if typeof(cfg) == TYPE_DICTIONARY:
		config = cfg
	var ent: Variant = data.get("entrees", [])
	if typeof(ent) == TYPE_ARRAY:
		entrees = ent

func _sauver() -> void:
	var dir: String = chemin_fichier.get_base_dir()
	DirAccess.make_dir_recursive_absolute(dir)
	var tmp: String = chemin_fichier + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"config": config, "entrees": entrees}))
	f.close()
	DirAccess.remove_absolute(chemin_fichier)
	DirAccess.rename_absolute(tmp, chemin_fichier)

func _init() -> void:
	_charger()

