extends RefCounted
## prime_check : test de primalite (module primekit).
## v1.0 : division d essai jusqu a racine carree (isqrt), n entre 0
## et 9007199254740991 (2^53-1). Retourne le verdict et le plus petit
## facteur si compose. Calcul pur : aucune ecriture fichier. ascii
## pur, typage strict.

const PLAFOND_N: int = 9007199254740991

func run(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", -1))
	if n < 0 or n > PLAFOND_N:
		return {"ok": false, "error": "n doit etre compris entre 0 et " + str(PLAFOND_N)}
	if n < 2:
		return {"ok": true, "premier": false, "facteur": 0, "resultat": str(n) + " n est pas premier"}
	if n == 2 or n == 3:
		return {"ok": true, "premier": true, "facteur": 0, "resultat": str(n) + " est premier"}
	if n % 2 == 0:
		return {"ok": true, "premier": false, "facteur": 2, "resultat": str(n) + " = 2 * " + str(n / 2)}
	var d: int = 3
	while d * d <= n:
		if n % d == 0:
			return {"ok": true, "premier": false, "facteur": d, "resultat": str(n) + " = " + str(d) + " * " + str(n / d)}
		d += 2
	return {"ok": true, "premier": true, "facteur": 0, "resultat": str(n) + " est premier"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	if not bool(run({"n": 7919}).get("premier", false)):
		echecs += 1
		notes.append("7919 (1000e premier) rejete")
	if bool(run({"n": 7917}).get("premier", true)):
		echecs += 1
		notes.append("7917 = 3 * 2639 accepte")
	var r: Dictionary = run({"n": 104729})
	if not bool(r.get("premier", false)) or int(r.get("facteur", -1)) != 0:
		echecs += 1
		notes.append("104729 (10000e premier) rejete")
	var e1: Dictionary = run({"n": -5})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("n negatif accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
