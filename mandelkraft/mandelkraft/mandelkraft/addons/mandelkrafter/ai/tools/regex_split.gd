extends RefCounted
## regex_split : decoupe selon un motif (module regextest).
## v1.0 : segmente un texte aux occurrences du motif, conserve les
## separateurs trouves. Plafond 200 segments. ascii pur, typage strict.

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
	var segments: PackedStringArray = PackedStringArray()
	var separateurs: PackedStringArray = PackedStringArray()
	var curseur: int = 0
	var tronque: bool = false
	for m in re.search_all(texte):
		if segments.size() >= PLAFOND:
			tronque = true
			break
		segments.append(texte.substr(curseur, m.get_start() - curseur))
		separateurs.append(m.get_string())
		curseur = m.get_end()
	if not tronque:
		segments.append(texte.substr(curseur))
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append(str(segments.size()) + " segment(s), " + str(separateurs.size()) + " separateur(s)" + (" (plafond atteint)" if tronque else ""))
	for i in range(segments.size()):
		lignes.append("  [" + str(i) + "] " + str(segments[i]))
	return {"ok": true, "segments": Array(segments), "separateurs": Array(separateurs), "tronque": tronque, "resultat": "\n".join(lignes)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"motif": ";", "texte": "a;b;;c"})
	if not bool(r.get("ok", false)) or (r.get("segments", []) as Array).size() != 4:
		echecs += 1
		notes.append("split : 4 segments attendus")
	elif (r.get("separateurs", []) as Array).size() != 3:
		echecs += 1
		notes.append("split : 3 separateurs attendus")
	var e1: Dictionary = run({"motif": "(", "texte": "x"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("motif invalide accepte")
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
