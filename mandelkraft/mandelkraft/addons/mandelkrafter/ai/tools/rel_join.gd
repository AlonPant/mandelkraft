extends RefCounted
## rel_join : recomposition d un chemin absolu (module relpathkit).
## v1.0 : base (res:// ou user://, fichier ou dossier) + chemin
## relatif (avec ../) = chemin absolu lexical. Inverse de rel_path.
## ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var base: String = str(args.get("base", ""))
	var relatif: String = str(args.get("relatif", ""))
	if base == "" or relatif == "":
		return {"ok": false, "error": "arguments base et relatif requis"}
	var segs: PackedStringArray = _segments(base)
	if segs.is_empty():
		return {"ok": false, "error": "base invalide (res:// ou user:// attendue)"}
	if segs.size() > 1 and not base.ends_with("/"):
		segs.remove_at(segs.size() - 1)
	for partie in relatif.split("/", false):
		var p: String = str(partie)
		if p == ".":
			continue
		elif p == "..":
			if segs.size() <= 1:
				return {"ok": false, "error": "remontee au-dela de la racine " + str(segs[0])}
			segs.remove_at(segs.size() - 1)
		else:
			segs.append(p)
	var absolu: String = str(segs[0]) + "//" + "/".join(segs.slice(1))
	return {"ok": true, "absolu": absolu, "resultat": absolu}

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
		segs.append(s)
	return segs

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"base": "res://scenes/main.tscn", "relatif": "../scripts/main.gd"})
	if str(r.get("absolu", "")) != "res://scripts/main.gd":
		echecs += 1
		notes.append("attendu res://scripts/main.gd, obtenu " + str(r.get("absolu", "")))
	var r2: Dictionary = run({"base": "res://addons/mandelkrafter/", "relatif": "addons/mandelkrafter/ai/tools/x.gd"})
	if str(r2.get("absolu", "")) != "res://addons/mandelkrafter/ai/tools/x.gd":
		echecs += 1
		notes.append("base dossier : obtenu " + str(r2.get("absolu", "")))
	var e1: Dictionary = run({"base": "res://a.gd", "relatif": "../../../x.gd"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("remontee hors racine acceptee")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
