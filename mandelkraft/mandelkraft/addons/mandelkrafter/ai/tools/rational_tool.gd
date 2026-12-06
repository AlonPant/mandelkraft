class_name RationalTool
extends RefCounted

## Fractions exactes en Dictionary avec cles num et den (entiers).
## Le denominateur n est JAMAIS nul et toujours positif, le signe est
## porte par le numerateur, et toute fraction rendue est reduite par le
## pgcd d Euclide. Aucune perte de precision, aucun flottant intermediaire.

func fabriquer(num: int, den: int) -> Dictionary:
	## fraction reduite a partir de deux entiers (denominateur nul refuse).
	if den == 0:
		return {"ok": false, "erreur": "denominateur nul", "num": 0, "den": 1}
	return reduire({"num": num, "den": den})

func reduire(r: Dictionary) -> Dictionary:
	## fraction ramenee a sa forme irreductible canonique.
	if not _est_fraction(r):
		return {"ok": false, "erreur": "fraction invalide", "num": 0, "den": 1}
	var num: int = int(r["num"])
	var den: int = int(r["den"])
	if den == 0:
		return {"ok": false, "erreur": "denominateur nul", "num": 0, "den": 1}
	if den < 0:
		num = -num
		den = -den
	var g: int = _pgcd(num, den)
	if g > 1:
		num = num / g
		den = den / g
	return {"ok": true, "erreur": "", "num": num, "den": den}

func ajouter(a: Dictionary, b: Dictionary) -> Dictionary:
	## a sur b plus c sur d : (a x d + c x b) sur (b x d), reduite.
	if not _est_fraction(a) or not _est_fraction(b):
		return {"ok": false, "erreur": "fraction invalide", "num": 0, "den": 1}
	if int(a["den"]) == 0 or int(b["den"]) == 0:
		return {"ok": false, "erreur": "denominateur nul", "num": 0, "den": 1}
	var num: int = int(a["num"]) * int(b["den"]) + int(b["num"]) * int(a["den"])
	var den: int = int(a["den"]) * int(b["den"])
	return reduire({"num": num, "den": den})

func multiplier(a: Dictionary, b: Dictionary) -> Dictionary:
	## a sur b fois c sur d : (a x c) sur (b x d), reduite.
	if not _est_fraction(a) or not _est_fraction(b):
		return {"ok": false, "erreur": "fraction invalide", "num": 0, "den": 1}
	if int(a["den"]) == 0 or int(b["den"]) == 0:
		return {"ok": false, "erreur": "denominateur nul", "num": 0, "den": 1}
	var num: int = int(a["num"]) * int(b["num"])
	var den: int = int(a["den"]) * int(b["den"])
	return reduire({"num": num, "den": den})

func comparer(a: Dictionary, b: Dictionary) -> int:
	## -1 si a plus petit que b, 0 si egaux, 1 si a plus grand (-2 invalide).
	if not _est_fraction(a) or not _est_fraction(b):
		return -2
	if int(a["den"]) == 0 or int(b["den"]) == 0:
		return -2
	var gauche: int = int(a["num"]) * int(b["den"])
	var droite: int = int(b["num"]) * int(a["den"])
	if gauche < droite:
		return -1
	if gauche > droite:
		return 1
	return 0

func vers_flottant(r: Dictionary) -> float:
	## valeur decimale approchee (0.0 si invalide).
	if not _est_fraction(r):
		return 0.0
	if int(r["den"]) == 0:
		return 0.0
	return float(int(r["num"])) / float(int(r["den"]))

func rendre(r: Dictionary) -> String:
	## rendu lisible : 3/4, ou 5 si le denominateur vaut 1 (vide si invalide).
	var red: Dictionary = reduire(r)
	if not bool(red["ok"]):
		return ""
	if int(red["den"]) == 1:
		return str(int(red["num"]))
	return str(int(red["num"])) + "/" + str(int(red["den"]))

func _est_fraction(r: Dictionary) -> bool:
	if not r.has("num") or not r.has("den"):
		return false
	var tn: int = typeof(r["num"])
	var td: int = typeof(r["den"])
	if tn != TYPE_INT and tn != TYPE_FLOAT:
		return false
	if td != TYPE_INT and td != TYPE_FLOAT:
		return false
	return true

func _pgcd(a: int, b: int) -> int:
	## plus grand commun diviseur par l algorithme d Euclide.
	var x: int = absi(a)
	var y: int = absi(b)
	while y != 0:
		var t: int = y
		y = x % y
		x = t
	return x

func rapport() -> String:
	return "fractions pret : reduction par pgcd, somme, produit, comparaison, rendu"