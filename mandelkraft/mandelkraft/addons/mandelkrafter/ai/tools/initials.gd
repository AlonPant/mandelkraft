extends RefCounted
## initials : sigle depuis un nom compose (module wordskit).
## v1.0 : premiere lettre de chaque mot, majuscule, accents replis
## (E->E etc. via table), plafond 20 mots, sigle 12 caracteres max.
## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

const ACCENTS: Dictionary = {"A": "A", "C": "C", "E": "E", "I": "I", "N": "N", "O": "O", "U": "U", "Y": "Y"}

func _replie(c: String) -> String:
	if ACCENTS.has(c):
		return str(ACCENTS[c])
	return c

func run(args: Dictionary) -> Dictionary:
	var phrase: String = str(args.get("phrase", "")).strip_edges()
	if phrase == "":
		return {"ok": false, "error": "argument phrase requis"}
	var mots: PackedStringArray = phrase.split(" ", false)
	if mots.size() > 20:
		return {"ok": false, "error": "plafond de 20 mots depasse"}
	var sigle: String = ""
	for mot in mots:
		var m: String = str(mot)
		var c: String = m.substr(0, 1).to_upper()
		sigle += _replie(c)
	if sigle.length() > 12:
		sigle = sigle.substr(0, 12)
	return {"ok": true, "sigle": sigle, "resultat": phrase + " -> " + sigle}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"phrase": "jules man"})
	if str(r.get("sigle", "")) != "JM":
		echecs += 1
		notes.append("attendu JM, obtenu " + str(r.get("sigle", "")))
	var r2: Dictionary = run({"phrase": "Mandelkraft Outil Interne"})
	if str(r2.get("sigle", "")) != "MOI":
		echecs += 1
		notes.append("attendu MOI, obtenu " + str(r2.get("sigle", "")))
	var e1: Dictionary = run({"phrase": ""})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("phrase vide acceptee")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
