extends RefCounted
## poisson_rand : tirages selon une loi de poisson (module poissonkit).
## v1.0 : algorithme de Knuth : produit U tant que L > exp(-lambda).
## lambda 0.0..100.0, nb tirages 1..1000, graine LCG famille rngkit.
## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

const PLAFOND_TIRAGES: int = 1000
var _graine: int = 0

func _suivant() -> int:
	_graine = (_graine * 1103515245 + 12345) & 0x7FFFFFFF
	return _graine

func _alea() -> float:
	return float(_suivant() & 0xFFFF) / 65536.0

## un tirage de poisson par la methode de Knuth.
func _tirage(lambda: float) -> int:
	var l: float = exp(-lambda)
	var k: int = 0
	var p: float = 1.0
	while p > l:
		k += 1
		p *= _alea()
	return k - 1

func run(args: Dictionary) -> Dictionary:
	var lambda: float = float(args.get("lambda", 3.0))
	var nb: int = clampi(int(args.get("nb", 10)), 1, PLAFOND_TIRAGES)
	if lambda < 0.0 or lambda > 100.0:
		return {"ok": false, "error": "lambda doit etre compris entre 0 et 100"}
	_graine = int(args.get("graine", 42)) & 0x7FFFFFFF
	if _graine == 0:
		_graine = 42
	var tirages: PackedInt32Array = PackedInt32Array()
	var somme: int = 0
	for i in range(nb):
		var v: int = _tirage(lambda)
		tirages.append(v)
		somme += v
	var moyenne: float = float(somme) / float(nb)
	return {"ok": true, "tirages": Array(tirages), "moyenne": snappedf(moyenne, 0.001), "resultat": str(nb) + " tirage(s), moyenne " + str(snappedf(moyenne, 0.001)) + " (lambda=" + str(lambda) + ")"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"lambda": 3.0, "nb": 200, "graine": 5})
	var t: Array = r.get("tirages", []) as Array
	if t.size() != 200:
		echecs += 1
		notes.append("200 tirages attendus")
	var moy: float = float(r.get("moyenne", -1.0))
	if moy < 1.5 or moy > 4.5:
		echecs += 1
		notes.append("moyenne loin de lambda=3 : " + str(moy))
	var r2: Dictionary = run({"lambda": 3.0, "nb": 200, "graine": 5})
	if str(r.get("tirages")) != str(r2.get("tirages")):
		echecs += 1
		notes.append("meme graine : tirages differents")
	var e1: Dictionary = run({"lambda": -1.0})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("lambda negatif accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
