extends RefCounted
## palindrome : test de palindrome (module wordplaykit).
## v1.0 : normalisation (minuscules, lettres et chiffres seulement),
## puis lecture miroir. Plafond 10000 caracteres. Calcul pur : aucune
## ecriture fichier. ascii pur, typage strict.

const PLAFOND: int = 10000

func run(args: Dictionary) -> Dictionary:
	var texte: String = str(args.get("texte", ""))
	if texte == "":
		return {"ok": false, "error": "argument texte requis"}
	if texte.length() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " caracteres depasse"}
	var epure: String = ""
	for c in texte.to_lower():
		var cl: String = str(c)
		if (cl >= "a" and cl <= "z") or (cl >= "0" and cl <= "9"):
			epure += cl
	if epure.length() < 2:
		return {"ok": false, "error": "au moins 2 lettres ou chiffres requis"}
	var inverse: String = ""
	for i in range(epure.length() - 1, -1, -1):
		inverse += str(epure[i])
	var est: bool = epure == inverse
	return {"ok": true, "palindrome": est, "epure": epure, "resultat": texte + " : " + ("palindrome" if est else "non")}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"texte": "Esope reste ici et se repose"})
	if not bool(r.get("palindrome", false)):
		echecs += 1
		notes.append("Esope : devrait etre palindrome")
	var r2: Dictionary = run({"texte": "1-2-1"})
	if not bool(r2.get("palindrome", false)):
		echecs += 1
		notes.append("121 : devrait etre palindrome")
	var r3: Dictionary = run({"texte": "bonjour"})
	if bool(r3.get("palindrome", true)):
		echecs += 1
		notes.append("bonjour : ne devrait pas etre palindrome")
	var e1: Dictionary = run({"texte": "!!"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("texte sans lettres accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
