extends RefCounted
## int_to_roman : entier -> chiffres romains (module romankit).
## v1.0 : forme canonique, 1..3999. ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", 0))
	if n < 1 or n > 3999:
		return {"ok": false, "error": "n hors bornes (1..3999) : " + str(n)}
	var paires: Array = [[1000, "M"], [900, "CM"], [500, "D"], [400, "CD"], [100, "C"], [90, "XC"], [50, "L"], [40, "XL"], [10, "X"], [9, "IX"], [5, "V"], [4, "IV"], [1, "I"]]
	var s: String = ""
	var reste: int = n
	for paire in paires:
		var v: int = int(paire[0])
		while reste >= v:
			s += str(paire[1])
			reste -= v
	return {"ok": true, "romain": s, "resultat": str(n) + " = " + s}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"n": 1994})
	if str(r.get("romain", "")) != "MCMXCIV":
		echecs += 1
		notes.append("1994 : attendu MCMXCIV")
	var r2: Dictionary = run({"n": 3999})
	if str(r2.get("romain", "")) != "MMMCMXCIX":
		echecs += 1
		notes.append("3999 : attendu MMMCMXCIX")
	var e1: Dictionary = run({"n": 0})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("zero accepte")
	var e2: Dictionary = run({"n": 4000})
	if bool(e2.get("ok", true)):
		echecs += 1
		notes.append("4000 accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
