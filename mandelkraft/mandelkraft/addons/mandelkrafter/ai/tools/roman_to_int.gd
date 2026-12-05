extends RefCounted
## roman_to_int : conversion chiffres romains -> entier (module romankit).
## v1.0 : conversion puis verification par re-encodage canonique : toute
## forme non canonique (IIII, VX, IC...) est refusee. ascii pur,
## typage strict.

const VALEURS: Dictionary = {"I": 1, "V": 5, "X": 10, "L": 50, "C": 100, "D": 500, "M": 1000}

func run(args: Dictionary) -> Dictionary:
	var s: String = str(args.get("romain", "")).to_upper().strip_edges()
	if s == "":
		return {"ok": false, "error": "argument romain requis"}
	for c in s:
		if not VALEURS.has(str(c)):
			return {"ok": false, "error": "caractere invalide : " + str(c)}
	var total: int = 0
	for i in range(s.length()):
		var v: int = int(VALEURS[str(s[i])])
		if i + 1 < s.length() and int(VALEURS[str(s[i + 1])]) > v:
			total -= v
		else:
			total += v
	if total < 1 or total > 3999:
		return {"ok": false, "error": "valeur hors bornes (1..3999) : " + str(total)}
	var canon: String = _encoder(total)
	if canon != s:
		return {"ok": false, "error": "forme non canonique : " + s + " (canonique : " + canon + ")"}
	return {"ok": true, "entier": total, "resultat": s + " = " + str(total)}

func _encoder(n: int) -> String:
	var paires: Array = [[1000, "M"], [900, "CM"], [500, "D"], [400, "CD"], [100, "C"], [90, "XC"], [50, "L"], [40, "XL"], [10, "X"], [9, "IX"], [5, "V"], [4, "IV"], [1, "I"]]
	var s: String = ""
	var reste: int = n
	for paire in paires:
		var v: int = int(paire[0])
		while reste >= v:
			s += str(paire[1])
			reste -= v
	return s

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"romain": "MCMXCIV"})
	if int(r.get("entier", -1)) != 1994:
		echecs += 1
		notes.append("MCMXCIV : attendu 1994")
	var r2: Dictionary = run({"romain": "xiv"})
	if int(r2.get("entier", -1)) != 14:
		echecs += 1
		notes.append("xiv (minuscules) : attendu 14")
	var e1: Dictionary = run({"romain": "IIII"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("forme non canonique acceptee")
	var e2: Dictionary = run({"romain": "IC"})
	if bool(e2.get("ok", true)):
		echecs += 1
		notes.append("soustraction illegale acceptee")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
