extends RefCounted
## gray_encode : binaire reflechi (module graykit).
## v1.0 : gray = n XOR (n >> 1). Plafond 0..2147483647. Retourne la
## valeur et sa representation binaire sur la largeur demandee (1..31).
## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", -1))
	if n < 0 or n > 2147483647:
		return {"ok": false, "error": "n hors bornes (0..2147483647) : " + str(n)}
	var bits: int = clampi(int(args.get("bits", 8)), 1, 31)
	var g: int = n ^ (n >> 1)
	var repr: String = ""
	for i in range(bits - 1, -1, -1):
		repr += "1" if ((g >> i) & 1) == 1 else "0"
	return {"ok": true, "gray": g, "binaire": repr, "resultat": str(n) + " -> " + str(g) + " (" + repr + ")"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"n": 0, "bits": 3})
	if int(r.get("gray", -1)) != 0 or str(r.get("binaire", "")) != "000":
		echecs += 1
		notes.append("0 : attendu 000")
	var r2: Dictionary = run({"n": 1, "bits": 3})
	if int(r2.get("gray", -1)) != 1 or str(r2.get("binaire", "")) != "001":
		echecs += 1
		notes.append("1 : attendu 001")
	var r3: Dictionary = run({"n": 2, "bits": 3})
	if int(r3.get("gray", -1)) != 3 or str(r3.get("binaire", "")) != "011":
		echecs += 1
		notes.append("2 : attendu 011")
	var e1: Dictionary = run({"n": -5})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("negatif accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
