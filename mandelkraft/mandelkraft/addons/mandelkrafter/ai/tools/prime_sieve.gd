extends RefCounted
## prime_sieve : crible d Eratosthene (module primekit).
## v1.0 : tous les nombres premiers <= limite (defaut 100, plafond
## 100000). Calcul pur : aucune ecriture fichier. ascii pur, typage
## strict.

const PLAFOND_LIMITE: int = 100000

func run(args: Dictionary) -> Dictionary:
	var limite: int = clampi(int(args.get("limite", 100)), 2, PLAFOND_LIMITE)
	var raye: PackedByteArray = PackedByteArray()
	raye.resize(limite + 1)
	var premiers: PackedInt32Array = PackedInt32Array()
	var i: int = 2
	while i <= limite:
		if raye[i] == 0:
			premiers.append(i)
			var j: int = i * i
			while j <= limite:
				raye[j] = 1
				j += i
		i += 1
	return {"ok": true, "premiers": Array(premiers), "compte": premiers.size(), "resultat": str(premiers.size()) + " premier(s) <= " + str(limite)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"limite": 30})
	var p: Array = r.get("premiers", []) as Array
	if p.size() != 10:
		echecs += 1
		notes.append("10 premiers attendus <= 30, obtenu " + str(p.size()))
	if p.size() >= 3 and (int(p[0]) != 2 or int(p[1]) != 3 or int(p[2]) != 5):
		echecs += 1
		notes.append("debut attendu 2, 3, 5")
	var r2: Dictionary = run({"limite": 30})
	if str(r.get("premiers")) != str(r2.get("premiers")):
		echecs += 1
		notes.append("crible non deterministe")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
