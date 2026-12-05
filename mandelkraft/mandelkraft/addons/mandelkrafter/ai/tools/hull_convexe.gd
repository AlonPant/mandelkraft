extends RefCounted
## hull_convexe : enveloppe convexe (module hullkit).
## v1.0 : chaine monotone d Andrew. points = [[x, y], ...], plafond
## 1000 points, coordonnees -1000000..1000000. Retourne les sommets
## de l enveloppe en sens antihoraire (doublons de surface exclus).
## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

const PLAFOND_POINTS: int = 1000
const PLAFOND_COORD: float = 1000000.0

## produit vectoriel (b-a) x (c-a) : > 0 = tourne a gauche.
func _croise(a: Array, b: Array, c: Array) -> float:
	return (float(b[0]) - float(a[0])) * (float(c[1]) - float(a[1])) - (float(b[1]) - float(a[1])) * (float(c[0]) - float(a[0]))

## tri : x croissant, puis y croissant (comparateur nomme, pas de lambda).
func _cmp_points(p: Array, q: Array) -> bool:
	var px: float = float(p[0])
	var qx: float = float(q[0])
	if px != qx:
		return px < qx
	return float(p[1]) < float(q[1])

func _tri_points(points: Array) -> Array:
	var copies: Array = points.duplicate(true)
	var n: int = copies.size()
	for i in range(1, n):
		var cle: Array = copies[i]
		var j: int = i - 1
		while j >= 0 and _cmp_points(cle, copies[j]):
			copies[j + 1] = copies[j]
			j -= 1
		copies[j + 1] = cle
	return copies

func run(args: Dictionary) -> Dictionary:
	var points_bruts: Array = args.get("points", []) as Array
	if points_bruts.size() < 3:
		return {"ok": false, "error": "au moins 3 points requis"}
	if points_bruts.size() > PLAFOND_POINTS:
		return {"ok": false, "error": "plafond de " + str(PLAFOND_POINTS) + " points depasse"}
	for p in points_bruts:
		var pt: Array = p as Array
		if pt == null or pt.size() != 2:
			return {"ok": false, "error": "chaque point doit etre [x, y]"}
		if absf(float(pt[0])) > PLAFOND_COORD or absf(float(pt[1])) > PLAFOND_COORD:
			return {"ok": false, "error": "coordonnees hors bornes (+/-" + str(PLAFOND_COORD) + ")"}
	var tries: Array = _tri_points(points_bruts)
	var inferieure: Array = []
	for p in tries:
		while inferieure.size() >= 2 and _croise(inferieure[inferieure.size() - 2], inferieure[inferieure.size() - 1], p) <= 0.0:
			inferieure.remove_at(inferieure.size() - 1)
		inferieure.append(p)
	var superieure: Array = []
	var i: int = tries.size() - 1
	while i >= 0:
		var p2: Array = tries[i]
		while superieure.size() >= 2 and _croise(superieure[superieure.size() - 2], superieure[superieure.size() - 1], p2) <= 0.0:
			superieure.remove_at(superieure.size() - 1)
		superieure.append(p2)
		i -= 1
	inferieure.remove_at(inferieure.size() - 1)
	superieure.remove_at(superieure.size() - 1)
	var enveloppe: Array = []
	for p in inferieure:
		enveloppe.append(p)
	for p in superieure:
		enveloppe.append(p)
	if enveloppe.size() < 3:
		return {"ok": true, "enveloppe": enveloppe, "resultat": "points alignes : pas d enveloppe a 2 dimensions (" + str(enveloppe.size()) + " sommet(s) extreme(s))"}
	return {"ok": true, "enveloppe": enveloppe, "sommets": enveloppe.size(), "resultat": str(enveloppe.size()) + " sommet(s) en sens antihoraire"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"points": [[0, 0], [4, 0], [4, 4], [0, 4], [2, 2], [1, 3]]})
	var e: Array = r.get("enveloppe", []) as Array
	if e.size() != 4:
		echecs += 1
		notes.append("carre : 4 sommets attendus, obtenu " + str(e.size()))
	var r2: Dictionary = run({"points": [[0, 0], [1, 1], [2, 2]]})
	if int(r2.get("sommets", 3)) >= 3:
		echecs += 1
		notes.append("points alignes : enveloppe 2D refusee attendue")
	var e1: Dictionary = run({"points": [[0, 0], [1, 1]]})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("2 points acceptes (3 requis)")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
