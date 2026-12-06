extends RefCounted
## nato_encode : epelage OCSAN (module natokit).
## v1.0 : A-Z -> Alfa..Zulu, 0-9 -> Zero..Niner, autres caracteres
## ignores (compteur retourne). Plafond 500 caracteres. Calcul pur :
## aucune ecriture fichier. ascii pur, typage strict.

const PLAFOND: int = 500
const LETTRES: PackedStringArray = ["Alfa", "Bravo", "Charlie", "Delta", "Echo", "Foxtrot", "Golf", "Hotel", "India", "Juliett", "Kilo", "Lima", "Mike", "November", "Oscar", "Papa", "Quebec", "Romeo", "Sierra", "Tango", "Uniform", "Victor", "Whiskey", "X-ray", "Yankee", "Zulu"]
const CHIFFRES: PackedStringArray = ["Zero", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Niner"]

func run(args: Dictionary) -> Dictionary:
	var texte: String = str(args.get("texte", "")).to_upper()
	if texte == "":
		return {"ok": false, "error": "argument texte requis"}
	if texte.length() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " caracteres depasse"}
	var mots: PackedStringArray = PackedStringArray()
	var ignores: int = 0
	for c in texte:
		var code: int = c.unicode_at(0)
		if code >= 65 and code <= 90:
			mots.append(LETTRES[code - 65])
		elif code >= 48 and code <= 57:
			mots.append(CHIFFRES[code - 48])
		else:
			ignores += 1
	if mots.is_empty():
		return {"ok": false, "error": "aucun caractere encodable"}
	var rendu: String = " ".join(mots)
	return {"ok": true, "mots": Array(mots), "ignores": ignores, "resultat": rendu}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"texte": "AB"})
	if str(r.get("resultat", "")) != "Alfa Bravo":
		echecs += 1
		notes.append("AB : attendu 'Alfa Bravo'")
	var r2: Dictionary = run({"texte": "Z9"})
	if str(r2.get("resultat", "")) != "Zulu Niner":
		echecs += 1
		notes.append("Z9 : attendu 'Zulu Niner'")
	var r3: Dictionary = run({"texte": "a-1"})
	if int(r3.get("ignores", -1)) != 1:
		echecs += 1
		notes.append("tiret : devrait etre compte comme ignore")
	var e1: Dictionary = run({"texte": "!!!"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("texte non encodable accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
