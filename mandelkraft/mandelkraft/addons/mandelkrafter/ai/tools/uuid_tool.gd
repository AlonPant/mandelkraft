class_name UuidTool
extends RefCounted
## UuidTool : identifiants uniques DETERMINISTES par graine (derivee LCG).
## genere(graine) : format canonique 8-4-4-4-12 (variante 4 au 3e groupe :
## chiffre 4, deux bits de tete 10 au 4e groupe). genere_lot(graine, n)
## : n identifiants distincts (plafond 64). court(graine) : 8 caracteres.
## est_uuid(u) : validation de format. pur calcul : aucun fichier, aucun
## reseau. typage strict, ascii, tabs, aucun walrus.

const A: int = 1103515245
const C: int = 12345
const M: int = 2147483648
const HEXES: String = "0123456789abcdef"
const MAX_LOT: int = 64

func _hexa(etat: int, n: int, graine: int) -> String:
	var out: String = ""
	var e: int = (etat * A + C) % M
	for i: int in range(n):
		out += HEXES[e % 16]
		e = (e * A + C) % M
	return out

func genere(graine: int) -> String:
	var g1: String = _hexa(graine, 8, graine)
	var g2: String = _hexa(graine + 1, 4, graine)
	var g3: String = "4" + _hexa(graine + 2, 3, graine)
	var g4: String = HEXES[8 + (graine % 4)] + _hexa(graine + 3, 3, graine)
	var g5: String = _hexa(graine + 4, 12, graine)
	return g1 + "-" + g2 + "-" + g3 + "-" + g4 + "-" + g5

func genere_lot(graine: int, n: int) -> Dictionary:
	if n < 1 or n > MAX_LOT:
		return {"ok": false, "uuids": [], "error": "lot hors bornes (1 a 64)"}
	var out: Array = []
	var vus: Dictionary = {}
	var i: int = 0
	while out.size() < n:
		var u: String = genere(graine + i * 7919)
		if not vus.has(u):
			vus[u] = true
			out.append(u)
		i += 1
	return {"ok": true, "uuids": out, "error": ""}

func court(graine: int) -> String:
	return _hexa(graine, 8, graine)

func est_uuid(u: String) -> bool:
	var parties: PackedStringArray = u.to_lower().split("-", false)
	if parties.size() != 5:
		return false
	var tailles: Array = [8, 4, 4, 4, 12]
	for i: int in range(5):
		if parties[i].length() != int(tailles[i]):
			return false
		for c: String in parties[i]:
			if HEXES.find(c) == -1:
				return false
	if parties[2].substr(0, 1) != "4":
		return false
	return true

func report(r: Dictionary) -> String:
	if not bool(r.get("ok", false)):
		return "uuid : ERREUR : " + str(r.get("error", ""))
	return "uuid : " + str(r.get("uuids"))
