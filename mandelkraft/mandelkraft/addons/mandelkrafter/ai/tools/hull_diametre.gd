extends RefCounted
## hull_diametre : plus grande distance de l enveloppe (module hullkit).
## v1.0 : calcule l enveloppe puis la paire de sommets les plus
## eloignes (parcours force sur l enveloppe seulement, plafond 1000
## points d entree). Calcul pur : aucune ecriture fichier. ascii pur,
## typage strict.

const PLAFOND_POINTS: int = 1000

func run(args: Dictionary) -> Dictionary:
	var points_bruts: Array = args.get("points", []) as Array
	if points_bruts.size() < 2:
		return {"ok": false, "error": "au moins 2 points requis"}
	if points_bruts.size() > PLAFOND_POINTS:
		return {"ok": false, "error": "plafond de " + str(PLAFOND_POINTS) + " points depasse"}
	var hull: Dictionary = {"ok": false}
	var hulleur: RefCounted = load("res://addons/mandelkrafter/ai/tools/hull_convexe.gd").new()
	if points_bruts.size() >= 3:
		hull = (hulleur as Object).call("run", {"points": points_bruts})
	var sommets: Array = []
	if bool(hull.get("ok", false)) and int(hull.get("sommets", 0)) >= 3:
		sommets = hull.get("enveloppe", []) as Array
	else:
		sommets = points_bruts
	var dmax: float = -1.0
	var ia: int = 0
	var ib: int = 0
	for i in range(sommets.size()):
		for j in range(i + 1, sommets.size()):
			var dx: float = float((sommets[i] as Array)[0]) - float((sommets[j] as Array)[0])
			var dy: float = float((sommets[i] as Array)[1]) - float((sommets[j] as Array)[1])
			var d: float = dx * dx + dy * dy
			if d > dmax:
				dmax = d
				ia = i
				ib = j
	if dmax < 0.0:
		return {"ok": false, "error": "aucune paire calculable"}
	return {"ok": true, "distance": snappedf(sqrt(dmax), 0.0001), "paire": [sommets[ia], sommets[ib]], "resultat": "diametre : " + str(snappedf(sqrt(dmax), 0.0001))}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"points": [[0, 0], [3, 4], [1, 1], [2, 2]]})
	if absf(float(r.get("distance", 0.0)) - 5.0) > 0.001:
		echecs += 1
		notes.append("diametre attendu 5.0 (0,0)-(3,4), obtenu " + str(r.get("distance")))
	var r2: Dictionary = run({"points": [[0, 0], [10, 0]]})
	if absf(float(r2.get("distance", 0.0)) - 10.0) > 0.001:
		echecs += 1
		notes.append("2 points : diametre attendu 10.0")
	var e1: Dictionary = run({"points": [[0, 0]]})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("1 point accepte (2 requis)")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
