extends RefCounted
## nqueens_solve : premiere solution des n reines (module nqueenskit).
## v1.0 : placements[rangee] = colonne, retour arriere par colonnes
## testees dans l ordre. n 1..14. Calcul pur : aucune ecriture
## fichier. ascii pur, typage strict.

const PLAFOND_N: int = 14
var placements: PackedInt32Array = PackedInt32Array()
var trouve: bool = false

## la colonne c en rangee r est-elle sure ? (colonnes + 2 diagonales)
func _sur(r: int, c: int) -> bool:
	for i in range(r):
		var pc: int = placements[i]
		if pc == c or pc - i == c - r or pc + i == c + r:
			return false
	return true

func _placer(r: int, n: int) -> void:
	if r == n:
		trouve = true
		return
	for c in range(n):
		if _sur(r, c):
			placements[r] = c
			_placer(r + 1, n)
			if trouve:
				return

func run(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", 8))
	if n < 1 or n > PLAFOND_N:
		return {"ok": false, "error": "n doit etre compris entre 1 et " + str(PLAFOND_N)}
	placements = PackedInt32Array()
	placements.resize(n)
	trouve = false
	_placer(0, n)
	if not trouve:
		return {"ok": true, "solution": [], "resultat": "aucune solution pour n=" + str(n)}
	var dessin: String = _dessiner(n)
	return {"ok": true, "solution": Array(placements), "dessin": dessin, "resultat": "solution pour n=" + str(n) + " : " + str(Array(placements))}

func _dessiner(n: int) -> String:
	var lignes: PackedStringArray = PackedStringArray()
	for r in range(n):
		var l: String = ""
		for c in range(n):
			l += "Q " if placements[r] == c else ". "
		lignes.append(l)
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"n": 8})
	var s: Array = r.get("solution", []) as Array
	if s.size() != 8:
		echecs += 1
		notes.append("8 placements attendus")
	else:
		for i in range(8):
			if not _sur(i, int(s[i])):
				echecs += 1
				notes.append("placement en conflit rangee " + str(i))
	var r6: Dictionary = run({"n": 6})
	if (r6.get("solution", []) as Array) != [1, 3, 5, 0, 2, 4]:
		echecs += 1
		notes.append("n=6 : premiere solution attendue [1,3,5,0,2,4]")
	var e1: Dictionary = run({"n": 15})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("n=15 accepte (plafond 14)")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
