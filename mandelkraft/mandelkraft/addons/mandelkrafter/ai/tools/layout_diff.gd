extends RefCounted
## layout_diff : comparaison de dispositions (module panelayoutkit).
## v1.0 : compare deux dictionnaires de disposition (a vs b) : cles
## ajoutees, supprimees, modifiees (representation JSON des valeurs).
## ascii pur, typage strict.

func _en_json(v: Variant) -> String:
	return JSON.stringify(v)

func run(args: Dictionary) -> Dictionary:
	var a: Variant = args.get("a", null)
	var b: Variant = args.get("b", null)
	if a == null or b == null or not (a is Dictionary) or not (b is Dictionary):
		return {"ok": false, "error": "arguments a et b (dictionnaires) requis"}
	var da: Dictionary = a
	var db: Dictionary = b
	var ajoutees: PackedStringArray = PackedStringArray()
	var supprimees: PackedStringArray = PackedStringArray()
	var modifiees: PackedStringArray = PackedStringArray()
	for cle in da.keys():
		var c: String = str(cle)
		if not db.has(c):
			supprimees.append(c)
		elif _en_json(da[c]) != _en_json(db[c]):
			modifiees.append(c)
	for cle in db.keys():
		if not da.has(str(cle)):
			ajoutees.append(str(cle))
	ajoutees.sort()
	supprimees.sort()
	modifiees.sort()
	var identiques: bool = ajoutees.is_empty() and supprimees.is_empty() and modifiees.is_empty()
	var lignes: PackedStringArray = PackedStringArray()
	if identiques:
		lignes.append("dispositions identiques")
	else:
		if not ajoutees.is_empty():
			lignes.append("ajoutees : " + ", ".join(ajoutees))
		if not supprimees.is_empty():
			lignes.append("supprimees : " + ", ".join(supprimees))
		if not modifiees.is_empty():
			lignes.append("modifiees : " + ", ".join(modifiees))
	return {"ok": true, "identiques": identiques, "ajoutees": Array(ajoutees), "supprimees": Array(supprimees), "modifiees": Array(modifiees), "resultat": "\n".join(lignes)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var a: Dictionary = {"pan": "explorateur", "zoom": 1.0, "vieux": true}
	var b: Dictionary = {"pan": "recherche", "zoom": 1.0, "nouveau": 3}
	var r: Dictionary = run({"a": a, "b": b})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("diff : echec")
	else:
		if (r.get("ajoutees", []) as Array) != ["nouveau"] or (r.get("supprimees", []) as Array) != ["vieux"] or (r.get("modifiees", []) as Array) != ["pan"]:
			echecs += 1
			notes.append("diff : categories incorrectes")
	var r2: Dictionary = run({"a": a, "b": a})
	if not bool(r2.get("identiques", false)):
		echecs += 1
		notes.append("diff : identiques attendu")
	var e1: Dictionary = run({"a": a})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("argument b manquant accepte")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
