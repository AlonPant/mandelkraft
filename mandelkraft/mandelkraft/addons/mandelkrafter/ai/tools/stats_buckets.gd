extends RefCounted
## stats_buckets : histogramme a seaux (module statmath).
## v1.0 : repartit les valeurs dans N seaux a bornes egales entre min et
## max, barres ascii proportionnelles. Plafond 10000 valeurs, 2..32
## seaux. ascii pur, typage strict.

const PLAFOND: int = 10000

func run(args: Dictionary) -> Dictionary:
	var valeurs: PackedFloat64Array = PackedFloat64Array()
	var brut: Variant = args.get("valeurs", [])
	if not (brut is Array) or (brut as Array).is_empty():
		return {"ok": false, "error": "argument valeurs manquant ou vide"}
	if (brut as Array).size() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " valeurs depasse"}
	var seaux: int = clampi(int(args.get("seaux", 8)), 2, 32)
	for v in brut as Array:
		if not (v is float) and not (v is int):
			return {"ok": false, "error": "valeur non numerique : " + str(v)}
		valeurs.append(float(v))
	var mini: float = Array(valeurs).min()
	var maxi: float = Array(valeurs).max()
	var largeur: float = (maxi - mini) / float(seaux)
	if largeur <= 0.0:
		largeur = 1.0
	var comptes: PackedInt64Array = PackedInt64Array()
	comptes.resize(seaux)
	for v in valeurs:
		var index: int = int((v - mini) / largeur)
		if index >= seaux:
			index = seaux - 1
		comptes[index] += 1
	var maximum_compte: int = Array(comptes).max()
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append("histogramme : " + str(valeurs.size()) + " valeur(s), " + str(seaux) + " seaux, bornes [" + str(snappedf(mini, 0.001)) + " ; " + str(snappedf(maxi, 0.001)) + "]")
	for i in range(seaux):
		var borne_b: float = mini + float(i + 1) * largeur
		var barre: String = ""
		if maximum_compte > 0:
			barre = "#".repeat(int(round(float(comptes[i]) / float(maximum_compte) * 30.0)))
		lignes.append("  [" + str(snappedf(mini + float(i) * largeur, 0.001)) + " ; " + str(snappedf(borne_b, 0.001)) + ") : " + str(comptes[i]) + " " + barre)
	return {"ok": true, "comptes": Array(comptes), "resultat": "\n".join(lignes)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var valeurs: Array = []
	for i in range(100):
		valeurs.append(i)
	var r: Dictionary = run({"valeurs": valeurs, "seaux": 4})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("buckets : echec")
	else:
		var comptes: Array = r.get("comptes", [])
		if comptes.size() != 4 or int(comptes[0]) != 25:
			echecs += 1
			notes.append("buckets : repartition incorrecte")
	var e1: Dictionary = run({"valeurs": [], "seaux": 4})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("valeurs vides acceptees")
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
