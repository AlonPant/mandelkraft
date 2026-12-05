extends RefCounted
## weighted_sample : echantillon pondere sans remise (module pickkit).
## v1.0 : tire n elements distincts, le poids du tire est retire a
## chaque pas. Plafond 1000 elements, n <= nombre d elements. Calcul
## pur : aucune ecriture fichier. ascii pur, typage strict.

const PLAFOND: int = 1000

func run(args: Dictionary) -> Dictionary:
	var cles: Variant = args.get("cles", [])
	var poids: Variant = args.get("poids", [])
	var n: int = int(args.get("n", 1))
	var graine: int = int(args.get("graine", 1))
	if not (cles is Array) or not (poids is Array):
		return {"ok": false, "error": "cles et poids doivent etre des tableaux"}
	if (cles as Array).is_empty() or (cles as Array).size() != (poids as Array).size():
		return {"ok": false, "error": "cles et poids doivent etre de meme taille non vide"}
	if (cles as Array).size() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " elements depasse"}
	if n < 1 or n > (cles as Array).size():
		return {"ok": false, "error": "n hors bornes (1.." + str((cles as Array).size()) + ") : " + str(n)}
	if graine < 0:
		return {"ok": false, "error": "graine negative refusee"}
	var restants: Array = []
	for i in range((cles as Array).size()):
		restants.append({"cle": str((cles as Array)[i]), "poids": int((poids as Array)[i])})
	var etat: int = graine + 1
	var tirage: Array = []
	for tour in range(n):
		var total: int = 0
		for e in restants:
			total += int((e as Dictionary)["poids"])
		if total <= 0:
			break
		etat = (etat * 6364136223846793005 + 1442695040888963407) & 0x7FFFFFFFFFFFFFFF
		var objectif: int = int(etat >> 33) % total
		var cumul: int = 0
		for i in range(restants.size()):
			cumul += int((restants[i] as Dictionary)["poids"])
			if objectif < cumul:
				tirage.append(str((restants[i] as Dictionary)["cle"]))
				restants.remove_at(i)
				break
	return {"ok": true, "tirage": tirage, "resultat": str(tirage.size()) + " tire(s) : " + ", ".join(PackedStringArray(tirage))}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"cles": ["a", "b", "c"], "poids": [1, 1, 1], "n": 3, "graine": 4})
	var t: Array = r.get("tirage", []) as Array
	if t.size() != 3:
		echecs += 1
		notes.append("n=3 : attendu 3 tires")
	else:
		var vus: Dictionary = {}
		for e in t:
			if vus.has(str(e)):
				echecs += 1
				notes.append("doublon dans le tirage : " + str(e))
			vus[str(e)] = true
	var r2: Dictionary = run({"cles": ["a", "b", "c"], "poids": [9, 1, 1], "n": 1, "graine": 2})
	if not bool(r2.get("ok", false)):
		echecs += 1
		notes.append("pick unique : echec")
	var e1: Dictionary = run({"cles": ["a"], "poids": [1], "n": 2})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("n superieur a la taille accepte")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
