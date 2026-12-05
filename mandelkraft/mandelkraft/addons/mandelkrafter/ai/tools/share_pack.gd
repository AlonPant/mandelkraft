class_name SharePack
extends RefCounted

## Paquet de configuration transportable entre installations : un manifest
## json (version, date, fichiers) + une empreinte SHA-256. Aucun reseau.

const VERSION: String = "1"

var dossier: String = "user://ia/share"

func _empreinte(texte: String) -> String:
	var ctx: HashingContext = HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(texte.to_utf8_buffer())
	return ctx.finish().hex_encode()

func exporter(nom: String, fichiers: Dictionary) -> Dictionary:
	var n: String = nom.strip_edges()
	if n == "" or n.find("/") >= 0 or n.find("..") >= 0:
		return {"ok": false, "erreur": "nom de paquet invalide"}
	if fichiers.is_empty():
		return {"ok": false, "erreur": "aucun fichier fourni"}
	var manifest: Dictionary = {"version": VERSION, "date": Time.get_date_string_from_system(), "fichiers": fichiers.keys()}
	var texte: String = JSON.stringify(manifest)
	DirAccess.make_dir_recursive_absolute(dossier)
	var f: FileAccess = FileAccess.open(dossier + "/" + n + ".json", FileAccess.WRITE)
	if f == null:
		return {"ok": false, "erreur": "ecriture impossible"}
	f.store_string(JSON.stringify({"manifest": texte, "sha": _empreinte(texte), "contenus": fichiers}))
	return {"ok": true, "erreur": "", "fichiers": fichiers.size()}

func verifier(nom: String) -> Dictionary:
	var p: String = dossier + "/" + nom.strip_edges() + ".json"
	if nom.strip_edges() == "" or nom.find("..") >= 0 or not FileAccess.file_exists(p):
		return {"ok": false, "erreur": "paquet introuvable"}
	var f: FileAccess = FileAccess.open(p, FileAccess.READ)
	if f == null:
		return {"ok": false, "erreur": "lecture impossible"}
	var donnees: Variant = JSON.parse_string(f.get_as_text())
	if typeof(donnees) != TYPE_DICTIONARY or not donnees.has("manifest") or not donnees.has("sha"):
		return {"ok": false, "erreur": "paquet illisible"}
	if _empreinte(str(donnees["manifest"])) != str(donnees["sha"]):
		return {"ok": false, "erreur": "empreinte invalide (paquet modifie)"}
	return {"ok": true, "erreur": "", "manifest": str(donnees["manifest"])}

func lister() -> PackedStringArray:
	var noms: PackedStringArray = []
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return noms
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		if not d.current_is_dir() and nom.ends_with(".json"):
			noms.append(nom.trim_suffix(".json"))
		nom = d.get_next()
	d.list_dir_end()
	noms.sort()
	return noms

func rapport() -> String:
	var noms: PackedStringArray = lister()
	if noms.is_empty():
		return "share : aucun paquet"
	return "share : " + str(noms.size()) + " paquet(s) : " + ", ".join(noms)
