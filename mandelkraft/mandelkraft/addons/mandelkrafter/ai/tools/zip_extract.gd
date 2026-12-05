extends RefCounted
## zip_extract : extraction d une archive ZIP (module unpackkit).
## v1.0 : extraction vers un dossier avec garde-fous anti zip-bomb
## (plafond fichiers + octets cumules), ecriture atomique tmp + rename.
## ascii pur, typage strict.

const PLAFOND_FICHIERS: int = 100
const PLAFOND_OCTETS: int = 67108864

func run(args: Dictionary) -> Dictionary:
	var chemin: String = str(args.get("path", ""))
	if chemin == "":
		return {"ok": false, "error": "argument path manquant"}
	if not FileAccess.file_exists(chemin):
		return {"ok": false, "error": "archive inexistante : " + chemin}
	var dest: String = str(args.get("dest", ""))
	if dest == "":
		return {"ok": false, "error": "argument dest manquant"}
	var z: ZIPReader = ZIPReader.new()
	var err: int = z.open(chemin)
	if err != OK:
		return {"ok": false, "error": "archive illisible (code " + str(err) + ") : " + chemin}
	var entrees: PackedStringArray = z.get_files()
	var ecrits: PackedStringArray = PackedStringArray()
	var total: int = 0
	var tronque: bool = false
	for e in entrees:
		var nom: String = str(e)
		if nom.ends_with("/"):
			continue
		if ecrits.size() >= PLAFOND_FICHIERS:
			tronque = true
			break
		var donnees: PackedByteArray = z.read(nom)
		total += donnees.size()
		if total > PLAFOND_OCTETS:
			tronque = true
			break
		if nom.contains(".."):
			continue
		var cible: String = dest.path_join(nom)
		DirAccess.make_dir_recursive_absolute(cible.get_base_dir())
		if not _sauver(donnees, cible):
			z.close()
			return {"ok": false, "error": "ecriture impossible : " + cible}
		ecrits.append(cible)
	z.close()
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append(str(ecrits.size()) + " fichier(s) extrait(s) vers " + dest + (" (plafond atteint)" if tronque else ""))
	for v in ecrits:
		lignes.append("  " + str(v))
	return {"ok": true, "fichiers": Array(ecrits), "tronque": tronque, "resultat": "\n".join(lignes)}

## ecriture atomique : tmp puis rename.
func _sauver(donnees: PackedByteArray, cible: String) -> bool:
	var tmp: String = cible + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer(donnees)
	f.close()
	if not DirAccess.rename_absolute(tmp, cible):
		DirAccess.remove_absolute(tmp)
		return false
	return true

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var tmp_zip: String = "user://zk_zip_extract_test.zip"
	var dest: String = "user://zk_zip_extract_dest"
	DirAccess.remove_absolute(tmp_zip)
	DirAccess.remove_absolute(dest + "/dossier/a.txt")
	DirAccess.remove_absolute(dest + "/dossier")
	DirAccess.remove_absolute(dest)
	var z: ZIPPacker = ZIPPacker.new()
	if z.open(tmp_zip, ZIPPacker.APPEND_CREATE) != OK:
		return {"ok": false, "tests": 2, "echecs": 1, "notes": PackedStringArray(["creation archive impossible"]), "resultat": "ECHEC : ZIPPacker indisponible"}
	z.start_file("dossier/a.txt")
	z.store_bytes("contenu test".to_utf8_buffer())
	z.close_file()
	z.close()
	var r: Dictionary = run({"path": tmp_zip, "dest": dest})
	if not bool(r.get("ok", false)) or (r.get("fichiers", []) as Array).size() != 1:
		echecs += 1
		notes.append("extract : echec")
	elif not FileAccess.file_exists(dest + "/dossier/a.txt"):
		echecs += 1
		notes.append("extract : fichier non ecrit")
	var e1: Dictionary = run({"path": "user://zk_absent.zip", "dest": dest})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("archive absente acceptee")
	DirAccess.remove_absolute(tmp_zip)
	DirAccess.remove_absolute(dest + "/dossier/a.txt")
	DirAccess.remove_absolute(dest + "/dossier")
	DirAccess.remove_absolute(dest)
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
