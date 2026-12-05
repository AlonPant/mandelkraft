extends RefCounted
## bresenham : points d un segment sur grille d entiers (module geomkit).
## v1.0 : algorithme de Bresenham classique, toutes directions.
## Plafond 4096 par axe, 10000 points. Calcul pur : aucune ecriture
## fichier. ascii pur, typage strict.

const PLAFOND_AXE: int = 4096
const PLAFOND_POINTS: int = 10000

func run(args: Dictionary) -> Dictionary:
	var x0: int = int(args.get("x0", 0))
	var y0: int = int(args.get("y0", 0))
	var x1: int = int(args.get("x1", 0))
	var y1: int = int(args.get("y1", 0))
	if absi(x1 - x0) > PLAFOND_AXE or absi(y1 - y0) > PLAFOND_AXE:
		return {"ok": false, "error": "plafond de " + str(PLAFOND_AXE) + " par axe depasse"}
	var points: Array = []
	var dx: int = absi(x1 - x0)
	var dy: int = -absi(y1 - y0)
	var sx: int = 1 if x0 < x1 else -1
	var sy: int = 1 if y0 < y1 else -1
	var err: int = dx + dy
	var x: int = x0
	var y: int = y0
	while true:
		if points.size() >= PLAFOND_POINTS:
			return {"ok": false, "error": "plafond de " + str(PLAFOND_POINTS) + " points depasse"}
		points.append({"x": x, "y": y})
		if x == x1 and y == y1:
			break
		var e2: int = 2 * err
		if e2 >= dy:
			err += dy
			x += sx
		if e2 <= dx:
			err += dx
			y += sy
	return {"ok": true, "points": points, "n": points.size(), "resultat": str(points.size()) + " point(s) de (" + str(x0) + "," + str(y0) + ") a (" + str(x1) + "," + str(y1) + ")"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"x0": 0, "y0": 0, "x1": 3, "y1": 3})
	var pts: Array = r.get("points", []) as Array
	if pts.size() != 4 or (pts[0] as Dictionary).get("x", -1) != 0 or (pts[3] as Dictionary).get("y", -1) != 3:
		echecs += 1
		notes.append("diagonale : points incorrects")
	var r2: Dictionary = run({"x0": 5, "y0": 2, "x1": 1, "y1": 2})
	if int(r2.get("n", 0)) != 5:
		echecs += 1
		notes.append("horizontale inverse : n incorrect")
	var e1: Dictionary = run({"x0": 0, "y0": 0, "x1": 5000, "y1": 0})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("plafond d axe non applique")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
