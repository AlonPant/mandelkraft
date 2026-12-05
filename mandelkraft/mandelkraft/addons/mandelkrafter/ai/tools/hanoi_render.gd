extends RefCounted
## hanoi_render : rendu ascii des tours de hanoi (module hanoikit).
## v1.0 : rejoue les k premiers coups de la sequence optimale et
## dessine les 3 tours (largeur max 15 disques, 15 lignes + 1 pied).
## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

const PLAFOND_DISQUES: int = 15

## largeur du disque d (1..n) : 2*d+1 caracteres.
func _ligne(d: int, n: int) -> String:
	if d == 0:
		var vide: String = ""
		for i in range(n):
			vide += " "
		return vide + "|" + vide
	var s: String = ""
	for i in range(n - d + 1):
		s += " "
	for i in range(2 * d - 1):
		s += "="
	for i in range(n - d + 1):
		s += " "
	return s

func run(args: Dictionary) -> Dictionary:
	var n: int = clampi(int(args.get("disques", 3)), 1, PLAFOND_DISQUES)
	var k: int = clampi(int(args.get("etape", 0)), 0, (1 << n) - 1)
	var tours: Array = [[], [], []]
	for d in range(n, 0, -1):
		(tours[0] as Array).append(d)
	var src: String = "A"
	var dst: String = "C"
	var aux: String = "B"
	for coup in range(k):
		_resoudre_coup(n, coup, src, aux, dst, tours)
	var lignes: PackedStringArray = PackedStringArray()
	for niveau in range(n, 0, -1):
		var l: String = ""
		for t in range(3):
			var pile: Array = tours[t] as Array
			var d: int = 0
			if pile.size() >= niveau:
				d = int(pile[pile.size() - niveau])
			l += _ligne(d, n) + " "
		lignes.append(l)
	var pied: String = ""
	for i in range(3 * (2 * n + 1) + 2):
		pied += "-"
	lignes.append(pied)
	lignes.append("   A" + _espaces(2 * n - 1) + "   B" + _espaces(2 * n - 1) + "   C")
	return {"ok": true, "dessin": "\n".join(lignes), "resultat": "tours a l etape " + str(k) + " sur " + str((1 << n) - 1)}

## applique le coup numero idx de la sequence optimale (n disques).
func _resoudre_coup(n: int, idx: int, src: String, aux: String, dst: String, tours: Array) -> void:
	if n == 0:
		return
	var moitie: int = (1 << (n - 1)) - 1
	if idx <= moitie:
		_resoudre_coup(n - 1, idx, src, dst, aux, tours)
	elif idx == moitie + 1:
		_deplacer(src, dst, tours)
	else:
		_resoudre_coup(n - 1, idx - moitie - 1, aux, src, dst, tours)

func _deplacer(src: String, dst: String, tours: Array) -> void:
	var si: int = src.unicode_at(0) - 65
	var di: int = dst.unicode_at(0) - 65
	var pile_s: Array = tours[si] as Array
	var pile_d: Array = tours[di] as Array
	if pile_s.is_empty():
		return
	var d: int = int(pile_s[pile_s.size() - 1])
	pile_s.remove_at(pile_s.size() - 1)
	pile_d.append(d)

func _espaces(nb: int) -> String:
	var s: String = ""
	for i in range(nb):
		s += " "
	return s

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"disques": 3, "etape": 0})
	var lignes: PackedStringArray = (r.get("dessin", "") as String).split("\n")
	if lignes.size() != 6:
		echecs += 1
		notes.append("attendu 3 lignes de tours + pied + legendes, obtenu " + str(lignes.size()))
	if not str(lignes[0]).contains("==="):
		echecs += 1
		notes.append("etape 0 : disque 3 attendu sur A")
	var r2: Dictionary = run({"disques": 3, "etape": 7})
	if not str((r2.get("dessin", "") as String).split("\n")[0]).contains("==="):
		echecs += 1
		notes.append("etape finale : disque 2 attendu sur C")
	var e1: Dictionary = run({"disques": 3, "etape": 99})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("etape hors bornes acceptee")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
