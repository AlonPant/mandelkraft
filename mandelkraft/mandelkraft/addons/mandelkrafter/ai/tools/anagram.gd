extends RefCounted
## anagram : detection d anagrammes (module wordplaykit).
## v1.0 : normalisation (minuscules, lettres seules, tri) puis
## comparaison. Sans "liste" : compare mot1 et mot2. Avec "liste"
## (plafond 200 mots) : retourne les mots de la liste anagrammes du mot.
## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

const PLAFOND: int = 200

func _normalise(s: String) -> String:
	var lettres: PackedStringArray = PackedStringArray()
	for c in s.to_lower():
		var cl: String = str(c)
		if cl >= "a" and cl <= "z":
			lettres.append(cl)
	lettres.sort()
	return "".join(lettres)

func run(args: Dictionary) -> Dictionary:
	var mot: String = str(args.get("mot1", str(args.get("mot", ""))))
	if mot == "":
		return {"ok": false, "error": "argument mot1 (ou mot) requis"}
	var norme: String = _normalise(mot)
	if args.has("liste"):
		var brut: Variant = args.get("liste", [])
		if not (brut is Array):
			return {"ok": false, "error": "liste doit etre un tableau de mots"}
		if (brut as Array).size() > PLAFOND:
			return {"ok": false, "error": "plafond de " + str(PLAFOND) + " mots depasse"}
	var trouve: PackedStringArray = PackedStringArray()
	if args.has("liste"):
		for m in args.get("liste", []) as Array:
			var mm: String = str(m).strip_edges()
			if mm == "" or mm == mot:
				continue
			if _normalise(mm) == norme:
				trouve.append(mm)
		return {"ok": true, "anagrammes": Array(trouve), "resultat": str(trouve.size()) + " anagramme(s) de " + mot}
	var mot2: String = str(args.get("mot2", ""))
	if mot2 == "":
		return {"ok": false, "error": "argument mot2 requis (ou liste=<tableau>)"}
	var est: bool = _normalise(mot2) == norme
	return {"ok": true, "anagrammes": est, "resultat": (mot + " et " + mot2 + " : " + ("anagrammes" if est else "non"))}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"mot1": "chien", "mot2": "niche"})
	if not bool(r.get("anagrammes", false)):
		echecs += 1
		notes.append("chien/niche : devrait etre anagrammes")
	var r2: Dictionary = run({"mot": "chien", "liste": ["niche", "chat", "ChIeN"]})
	var tr: Array = r2.get("anagrammes", []) as Array
	if tr.size() != 2 or str(tr[0]) != "niche" or str(tr[1]) != "ChIeN":
		echecs += 1
		notes.append("liste : attendu [niche, ChIeN], obtenu " + str(tr))
	var r3: Dictionary = run({"mot1": "chien", "mot2": "chat"})
	if bool(r3.get("anagrammes", true)):
		echecs += 1
		notes.append("chien/chat : ne devraient pas etre anagrammes")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
