extends RefCounted
## rel_path : chemin relatif lexical entre deux chemins (module relpathkit).
## v1.0 : purement lexical (aucun access disque). Les deux chemins
## doivent partager le meme scheme (res:// ou user://). Retourne un
## chemin relatif type "../scripts/main.gd". ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var depuis: String = str(args.get("depuis", ""))
	var vers: String = str(args.get("vers", ""))
	if depuis == "" or vers == "":
		return {"ok": false, "error": "arguments depuis et vers requis"}
	var d: PackedStringArray = _segments(depuis)
	var v: PackedStringArray = _segments(vers)
	if d.is_empty() or v.is_empty():
		return {"ok": false, "error": "chemins invalides (res:// ou user:// attendus)"}
	if d[0] != v[0]:
		return {"ok": false, "error": "schemes differents : " + str(d[0]) + " vs " + str(v[0])}
	# le dernier segment de "depuis" est traite comme fichier : on part de son dossier.
	var dd: PackedStringArray = PackedStringArray(d)
	if dd.size() > 1:
		dd.remove_at(dd.size() - 1)
	var commun: int = 0
	while commun < dd.size() and commun < v.size() and str(dd[commun]) == str(v[commun]):
		commun += 1
	var parties: PackedStringArray = PackedStringArray()
	for i in range(dd.size() - commun):
		parties.append("..")
	for i in range(commun, v.size()):
		parties.append(str(v[i]))
	var relatif: String = "./" if parties.is_empty() else "/".join(parties)
	return {"ok": true, "relatif": relatif, "resultat": relatif}

func _segments(chemin: String) -> PackedStringArray:
	var scheme: String = ""
	var reste: String = chemin
	if chemin.begins_with("res://"):
		scheme = "res:"
		reste = chemin.substr(6)
	elif chemin.begins_with("user://"):
		scheme = "user:"
		reste = chemin.substr(7)
	else:
		return PackedStringArray()
	var segs: PackedStringArray = PackedStringArray()
	segs.append(scheme)
	for s in reste.split("/", false):
		if str(s) == "." :
			continue
		segs.append(s)
	return segs

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"depuis": "res://scenes/main.tscn", "vers": "res://scripts/main.gd"})
	if str(r.get("relatif", "")) != "../scripts/main.gd":
		echecs += 1
		notes.append("attendu ../scripts/main.gd, obtenu " + str(r.get("relatif", "")))
	var r2: Dictionary = run({"depuis": "res://scripts/a.gd", "vers": "res://scripts/b.gd"})
	if str(r2.get("relatif", "")) != "b.gd":
		echecs += 1
		notes.append("meme dossier : attendu b.gd, obtenu " + str(r2.get("relatif", "")))
	var e1: Dictionary = run({"depuis": "res://a.gd", "vers": "user://b.gd"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("schemes differents acceptes")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
