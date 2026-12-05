extends RefCounted
## weighted_pick : choix pondere deterministe (module pickkit).
## v1.0 : cles = tableau d elements, poids = tableau d entiers positifs
## (meme taille). Tirage par somme cumulee avec LCG (graine). Plafond
## 1000 elements. Calcul pur : aucune ecriture fichier. ascii pur,
## typage strict.

const PLAFOND: int = 1000

func _lcg(etat: int) -> Array:
	var v: int = (etat * 6364136223846793005 + 1442695040888963407) & 0x7FFFFFFFFFFFFFFF
	return [v, int(v >> 33)]

func run(args: Dictionary) -> Dictionary:
	var cles: Variant = args.get("cles", [])
	var poids: Variant = args.get("poids", [])
	var graine: int = int(args.get("graine", 1))
	if not (cles is Array) or not (poids is Array):
		return {"ok": false, "error": "cles et poids doivent etre des tableaux"}
	if (cles as Array).is_empty() or (cles as Array).size() != (poids as Array).size():
		return {"ok": false, "error": "cles et poids doivent etre de meme taille non vide"}
	if (cles as Array).size() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " elements depasse"}
	if graine < 0:
		return {"ok": false, "error": "graine negative refusee"}
	var total: int = 0
	for p in poids as Array:
		var pv: int = int(p)
		if pv <= 0:
			return {"ok": false, "error": "poids doit etre un entier positif : " + str(p)}
		total += pv
	var tirage: Array = _lcg(graine + 1)
	var objectif: int = int(tirage[1]) % total
	var cumul: int = 0
	var cles_a: Array = cles as Array
	var poids_a: Array = poids as Array
	for i in range(cles_a.size()):
		cumul += int(poids_a[i])
		if objectif < cumul:
			return {"ok": true, "choix": str(str(cles_a[i])), "resultat": str(cles_a[i]) + " (poids " + str(poids_a[i]) + "/" + str(total) + ")"}
	return {"ok": true, "choix": str(str(cles_a[cles_a.size() - 1])), "resultat": str(cles_a[cles_a.size() - 1])}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"cles": ["a", "b"], "poids": [1, 0 + 1], "graine": 5})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("pick : echec")
	var r2: Dictionary = run({"cles": ["a"], "poids": [7], "graine": 99})
	if str(r2.get("choix", "")) != "a":
		echecs += 1
		notes.append("element unique : doit toujours etre choisi")
	var e1: Dictionary = run({"cles": ["a"], "poids": [0]})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("poids nul accepte")
	var e2: Dictionary = run({"cles": ["a", "b"], "poids": [1]})
	if bool(e2.get("ok", true)):
		echecs += 1
		notes.append("tailles differentes acceptees")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
