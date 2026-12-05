extends RefCounted
## hanoi_solve : sequence optimale des tours de hanoi (module hanoikit).
## v1.0 : 1..15 disques de A vers C via B, recursion classique, coups
## "A->C". Plafond 15 disques (32767 coups). Calcul pur : aucune
## ecriture fichier. ascii pur, typage strict.

const PLAFOND_DISQUES: int = 15
var coups: PackedStringArray = PackedStringArray()

## deplace n disques de src vers dst via aux.
func _resoudre(n: int, src: String, aux: String, dst: String) -> void:
	if n == 0:
		return
	_resoudre(n - 1, src, dst, aux)
	coups.append(src + "->" + dst)
	_resoudre(n - 1, aux, src, dst)

func run(args: Dictionary) -> Dictionary:
	var n: int = clampi(int(args.get("disques", 3)), 1, PLAFOND_DISQUES)
	coups = PackedStringArray()
	_resoudre(n, "A", "B", "C")
	return {"ok": true, "coups": Array(coups), "nb_coups": coups.size(), "resultat": str(n) + " disque(s) : " + str(coups.size()) + " coups (optimal = 2^" + str(n) + " - 1)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"disques": 3})
	var c: Array = r.get("coups", []) as Array
	var attendu: Array = ["A->C", "A->B", "C->B", "A->C", "B->A", "B->C", "A->C"]
	if str(c) != str(attendu):
		echecs += 1
		notes.append("sequence a 3 disques incorrecte : " + str(c))
	var r2: Dictionary = run({"disques": 10})
	if int(r2.get("nb_coups", 0)) != 1023:
		echecs += 1
		notes.append("10 disques attendu 1023 coups")
	var e1: Dictionary = run({"disques": 16})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("16 disques accepte (plafond 15)")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
