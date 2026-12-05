extends RefCounted
## poisson_disk : echantillonnage de disque de poisson (module poissonkit).
## v1.0 : N points dans un rectangle [0,largeur] x [0,hauteur] avec
## distance minimale r. Methode candidats multiples : pour chaque
## point, on garde le candidat le plus eloigne des points deja places
## (approximation de blue noise). Plafonds 2000 points, 20000 essais.
## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

const PLAFOND_POINTS: int = 2000
const PLAFOND_ESSAIS: int = 20000
const CANDIDATS: int = 10
var _graine: int = 0

func _suivant() -> int:
	_graine = (_graine * 1103515245 + 12345) & 0x7FFFFFFF
	return _graine

func _alea() -> float:
	return float(_suivant() & 0xFFFF) / 65536.0

## distance minimale du candidat aux points deja places.
func _distance_min(px: float, py: float, points: Array) -> float:
	var dmin: float = INF
	for p in points:
		var dx: float = px - float((p as Array)[0])
		var dy: float = py - float((p as Array)[1])
		var d: float = sqrt(dx * dx + dy * dy)
		if d < dmin:
			dmin = d
	return dmin

func run(args: Dictionary) -> Dictionary:
	var n: int = clampi(int(args.get("n", 20)), 1, PLAFOND_POINTS)
	var largeur: float = float(args.get("largeur", 100.0))
	var hauteur: float = float(args.get("hauteur", 100.0))
	var r: float = float(args.get("r_min", 0.0))
	if largeur <= 0.0 or hauteur <= 0.0:
		return {"ok": false, "error": "largeur et hauteur doivent etre positives"}
	if r < 0.0:
		return {"ok": false, "error": "r_min doit etre positif ou nul"}
	_graine = int(args.get("graine", 42)) & 0x7FFFFFFF
	if _graine == 0:
		_graine = 42
	var points: Array = []
	var essais: int = 0
	while points.size() < n and essais < PLAFOND_ESSAIS:
		essais += 1
		var meilleur: Array = []
		var dmeilleur: float = -1.0
		for c in range(CANDIDATS):
			if essais >= PLAFOND_ESSAIS:
				break
			essais += 1
			var cx: float = _alea() * largeur
			var cy: float = _alea() * hauteur
			var d: float = _distance_min(cx, cy, points)
			if d > dmeilleur:
				dmeilleur = d
				meilleur = [snappedf(cx, 0.001), snappedf(cy, 0.001)]
		if r > 0.0 and dmeilleur < r:
			continue
		points.append(meilleur)
	return {"ok": true, "points": points, "essais": essais, "resultat": str(points.size()) + " point(s) places en " + str(essais) + " essai(s)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"n": 10, "largeur": 100.0, "hauteur": 100.0, "graine": 3})
	var pts: Array = r.get("points", []) as Array
	if pts.size() != 10:
		echecs += 1
		notes.append("10 points attendus, obtenu " + str(pts.size()))
	var r2: Dictionary = run({"n": 10, "largeur": 100.0, "hauteur": 100.0, "graine": 3})
	if str(r.get("points")) != str(r2.get("points")):
		echecs += 1
		notes.append("meme graine : points differents")
	var r3: Dictionary = run({"n": 5, "largeur": 100.0, "hauteur": 100.0, "r_min": 30.0, "graine": 3})
	var ok_dist: bool = true
	var p3: Array = r3.get("points", []) as Array
	for i in range(p3.size()):
		for j in range(i + 1, p3.size()):
			var dx: float = float((p3[i] as Array)[0]) - float((p3[j] as Array)[0])
			var dy: float = float((p3[i] as Array)[1]) - float((p3[j] as Array)[1])
			if sqrt(dx * dx + dy * dy) < 30.0:
				ok_dist = false
	if not ok_dist:
		echecs += 1
		notes.append("distance minimale r_min=30 non respectee")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
