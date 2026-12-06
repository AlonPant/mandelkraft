extends RefCounted
## regex_test : banc d essai de motifs regex (module regextest).
## v1.0 : compile un motif, l applique a un echantillon, liste les
## matches avec groupes et positions. Plafond 200 matches.
## ascii pur, typage strict.

const PLAFOND: int = 200

func run(args: Dictionary) -> Dictionary:
	var motif: String = str(args.get("motif", ""))
	var texte: String = str(args.get("texte", ""))
	if motif == "":
		return {"ok": false, "error": "argument motif manquant"}
	var re: RegEx = RegEx.new()
	var err: int = re.compile(motif)
	if err != OK:
		return {"ok": false, "error": "motif invalide (code " + str(err) + ") : " + motif}
	var matches: Array = []
	for m in re.search_all(texte):
		if matches.size() >= PLAFOND:
			break
		var groupes: PackedStringArray = PackedStringArray()
		for i in range(m.get_group_count()):
			groupes.append(str(m.get_string(i + 1)))
		matches.append({"texte": m.get_string(), "debut": m.get_start(), "groupes": Array(groupes)})
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append(str(matches.size()) + " match(es) pour " + motif)
	for i in range(matches.size()):
		var match_i: Dictionary = matches[i]
		var ligne: String = "  [" + str(match_i.get("debut", 0)) + "] " + str(match_i.get("texte", ""))
		groupes = match_i.get("groupes", [])
		if not groupes.is_empty():
			ligne += "  groupes : " + ", ".join(groupes)
		lignes.append(ligne)
	return {"ok": true, "matches": matches, "resultat": "\n".join(lignes)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"motif": "(\\w+)=(\\d+)", "texte": "a=1 b=22 c=333"})
	if not bool(r.get("ok", false)) or (r.get("matches", []) as Array).size() != 3:
		echecs += 1
		notes.append("test : 3 matches attendus")
	else:
		var premier: Dictionary = (r.get("matches", []) as Array)[0]
		if (premier.get("groupes", []) as Array).size() != 2:
			echecs += 1
			notes.append("test : 2 groupes attendus")
	var e1: Dictionary = run({"motif": "([", "texte": "x"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("motif invalide accepte")
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
