extends RefCounted
## nqueens_count : nombre de solutions des n reines (module nqueenskit).
## v1.0 : retour arriere complet, n 1..12. Colonnes et diagonales
## suivies par tableaux boolean (rapide). Calcul pur : aucune
## ecriture fichier. ascii pur, typage strict.

const PLAFOND_N: int = 12
var compte: int = 0
var colonnes: PackedByteArray = PackedByteArray()
var diag1: PackedByteArray = PackedByteArray()
var diag2: PackedByteArray = PackedByteArray()

func _compte(r: int, n: int) -> void:
	if r == n:
		compte += 1
		return
	for c in range(n):
		var d1: int = r - c + n - 1
		var d2: int = r + c
		if colonnes[c] == 0 and diag1[d1] == 0 and diag2[d2] == 0:
			colonnes[c] = 1
			diag1[d1] = 1
			diag2[d2] = 1
			_compte(r + 1, n)
			colonnes[c] = 0
			diag1[d1] = 0
			diag2[d2] = 0

func run(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", 8))
	if n < 1 or n > PLAFOND_N:
		return {"ok": false, "error": "n doit etre compris entre 1 et " + str(PLAFOND_N) + " (temps de calcul)"}
	compte = 0
	colonnes = PackedByteArray()
	colonnes.resize(n)
	diag1 = PackedByteArray()
	diag1.resize(2 * n - 1)
	diag2 = PackedByteArray()
	diag2.resize(2 * n - 1)
	_compte(0, n)
	return {"ok": true, "solutions": compte, "resultat": "n=" + str(n) + " : " + str(compte) + " solution(s)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	if int(run({"n": 8}).get("solutions", -1)) != 92:
		echecs += 1
		notes.append("n=8 attendu 92 solutions")
	if int(run({"n": 10}).get("solutions", -1)) != 724:
		echecs += 1
		notes.append("n=10 attendu 724 solutions")
	if int(run({"n": 1}).get("solutions", -1)) != 1:
		echecs += 1
		notes.append("n=1 attendu 1 solution")
	var e1: Dictionary = run({"n": 13})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("n=13 accepte (plafond 12)")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
