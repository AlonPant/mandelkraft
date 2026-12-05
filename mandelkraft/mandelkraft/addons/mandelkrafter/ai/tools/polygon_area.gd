extends RefCounted
## polygon_area : aire, perimetre, point dans polygone (module geomkit).
## v1.0 : formule du lacet (aire absolue), perimetre euclidien, test
## point-dans-polygone par ray casting. Polygone simple (non croise).
## Plafond 1000 sommets. Calcul pur : aucune ecriture fichier.
## ascii pur, typage strict.

const PLAFOND: int = 1000

func run(args: Dictionary) -> Dictionary:
	var brut: Variant = args.get("points", [])
	if not (brut is Array) or (brut as Array).size() < 3:
		return {"ok": false, "error": "au moins 3 points requis"}
	if (brut as Array).size() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " sommets depasse"}
	var pts: Array = []
	for p in brut as Array:
		if not (p is Array) or (p as Array).size() != 2:
			return {"ok": false, "error": "point invalide (format [x, y] attendu)"}
		pts.append([float((p as Array)[0]), float((p as Array)[1])])
	var n: int = pts.size()
	var aire2: float = 0.0
	var perimetre: float = 0.0
	for i in range(n):
		var a: Array = pts[i]
		var b: Array = pts[(i + 1) % n]
		aire2 += float(a[0]) * float(b[1]) - float(b[0]) * float(a[1])
		perimetre += sqrt(pow(float(b[0]) - float(a[0]), 2.0) + pow(float(b[1]) - float(a[1]), 2.0))
	var aire: float = absf(aire2) / 2.0
	var res: Dictionary = {"ok": true, "aire": snappedf(aire, 0.001), "perimetre": snappedf(perimetre, 0.001), "sommets": n}
	if args.has("px") and args.has("py"):
		var px: float = float(args.get("px", 0.0))
		var py: float = float(args.get("py", 0.0))
		var dedans: bool = false
		for i in range(n):
			var a: Array = pts[i]
			var b: Array = pts[(i + 1) % n]
			if (float(a[1]) > py) != (float(b[1]) > py):
				var x_inter: float = float(a[0]) + (py - float(a[1])) / (float(b[1]) - float(a[1])) * (float(b[0]) - float(a[0]))
				if px < x_inter:
					dedans = not dedans
		res["point_dedans"] = dedans
	res["resultat"] = "aire=" + str(res["aire"]) + "  perimetre=" + str(res["perimetre"]) + "  sommets=" + str(n)
	return res

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"points": [[0, 0], [4, 0], [4, 3], [0, 3]], "px": 2, "py": 1})
	if float(r.get("aire", -1.0)) != 12.0 or float(r.get("perimetre", -1.0)) != 14.0:
		echecs += 1
		notes.append("rectangle : aire/perimetre incorrects")
	if not bool(r.get("point_dedans", false)):
		echecs += 1
		notes.append("rectangle : point interieur refuse")
	var r2: Dictionary = run({"points": [[0, 0], [4, 0], [4, 3], [0, 3]], "px": 9, "py": 1})
	if bool(r2.get("point_dedans", true)):
		echecs += 1
		notes.append("rectangle : point exterieur accepte")
	var e1: Dictionary = run({"points": [[0, 0], [1, 1]]})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("polygone a 2 sommets accepte")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
