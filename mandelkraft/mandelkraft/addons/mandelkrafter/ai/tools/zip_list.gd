extends RefCounted
## zip_list : contenu d une archive ZIP (module unpackkit).
## v1.0 : liste les entrees (fichiers et dossiers), plafond 500.
## ascii pur, typage strict.

const PLAFOND: int = 500

func run(args: Dictionary) -> Dictionary:
	var chemin: String = str(args.get("path", ""))
	if chemin == "":
		return {"ok": false, "error": "argument path manquant"}
	if not FileAccess.file_exists(chemin):
		return {"ok": false, "error": "archive inexistante : " + chemin}
	var z: ZipReader = ZipReader.new()
	var err: int = z.open(chemin)
	if err != OK:
		return {"ok": false, "error": "archive illisible (code " + str(err) + ") : " + chemin}
	var entrees: PackedStringArray = z.get_files()
	z.close()
	var fichiers: PackedStringArray = PackedStringArray()
	var dossiers: PackedStringArray = PackedStringArray()
	var tronque: bool = false
	for i in range(entrees.size()):
		if i >= PLAFOND:
			tronque = true
			break
		var nom: String = str(entrees[i])
		if nom.ends_with("/"):
			dossiers.append(nom)
		else:
			fichiers.append(nom)
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append(str(fichiers.size()) + " fichier(s), " + str(dossiers.size()) + " dossier(s)" + (" (plafond atteint)" if tronque else ""))
	for v in fichiers:
		lignes.append("  " + str(v))
	return {"ok": true, "fichiers": Array(fichiers), "dossiers": Array(dossiers), "tronque": tronque, "resultat": "\n".join(lignes)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var tmp_zip: String = "user://zk_zip_list_test.zip"
	DirAccess.remove_absolute(tmp_zip)
	var z: ZIPPacker = ZIPPacker.new()
	if z.open(tmp_zip, ZIPPacker.APPEND_CREATE) != OK:
		return {"ok": false, "tests": 2, "echecs": 1, "notes": PackedStringArray(["creation archive impossible"]), "resultat": "ECHEC : ZIPPacker indisponible"}
	z.start_file("dossier/a.txt")
	z.store_bytes("contenu test".to_utf8_buffer())
	z.close_file()
	z.close()
	var r: Dictionary = run({"path": tmp_zip})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("list : echec")
	elif (r.get("fichiers", []) as Array).size() != 1:
		echecs += 1
		notes.append("list : 1 fichier attendu")
	var e1: Dictionary = run({"path": "user://zk_absent.zip"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("archive absente acceptee")
	DirAccess.remove_absolute(tmp_zip)
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
