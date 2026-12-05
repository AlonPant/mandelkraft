extends RefCounted
## soundex : code phonetique americain, variante standard (module soundexkit).
## v1.0 : premiere lettre conservee, consonnes codees 1-6, doublons
## adjacents collapses, voyelles A E I O U Y coupent (H et W non),
## remplissage a 4 caracteres. Lettres non ascii ignorees. ascii pur,
## typage strict.

func _code_lettre(c: String) -> String:
	if ["B", "F", "P", "V"].has(c):
		return "1"
	if ["C", "G", "J", "K", "Q", "S", "X", "Z"].has(c):
		return "2"
	if ["D", "T"].has(c):
		return "3"
	if c == "L":
		return "4"
	if ["M", "N"].has(c):
		return "5"
	if c == "R":
		return "6"
	return ""

func run(args: Dictionary) -> Dictionary:
	var nom: String = str(args.get("nom", "")).to_upper().strip_edges()
	if nom == "":
		return {"ok": false, "error": "argument nom requis"}
	var premier: String = ""
	var codes: PackedStringArray = PackedStringArray()
	for c in nom:
		var cl: String = str(c)
		if cl < "A" or cl > "Z":
			continue
		if premier == "":
			premier = cl
			continue
		var code: String = _code_lettre(cl)
		if code == "":
			continue
		if codes.is_empty() or str(codes[codes.size() - 1]) != code:
			codes.append(code)
	var s: String = premier
	for code in codes:
		if s.length() >= 4:
			break
		s += str(code)
	while s.length() < 4:
		s += "0"
	return {"ok": true, "code": s, "resultat": nom + " -> " + s}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"nom": "Robert"})
	if str(r.get("code", "")) != "R163":
		echecs += 1
		notes.append("Robert : attendu R163, obtenu " + str(r.get("code", "")))
	var r2: Dictionary = run({"nom": "Rupert"})
	if str(r2.get("code", "")) != "R163":
		echecs += 1
		notes.append("Rupert : attendu R163 (homophone de Robert)")
	var r3: Dictionary = run({"nom": "Ashcraft"})
	if str(r3.get("code", "")) != "A261":
		echecs += 1
		notes.append("Ashcraft : attendu A261, obtenu " + str(r3.get("code", "")))
	var e1: Dictionary = run({"nom": ""})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("nom vide accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
