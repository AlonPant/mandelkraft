extends RefCounted
## sparkline : mini-graphique sur une ligne (module sparkkit).
## v1.0 : 8 niveaux ascii (" .:-=+*#@"), echelle min..max, plafond
## 512 valeurs (aligne sur les series de stat_report). Calcul pur :
## aucune ecriture fichier. ascii pur, typage strict.

const PLAFOND: int = 512
const NIVEAUX: String = " .:-=+*@"

func run(args: Dictionary) -> Dictionary:
	var valeurs: PackedFloat64Array = PackedFloat64Array()
	var brut: Variant = args.get("valeurs", [])
	if not (brut is Array) or (brut as Array).is_empty():
		return {"ok": false, "error": "argument valeurs manquant ou vide"}
	if (brut as Array).size() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " valeurs depasse"}
	for v in brut as Array:
		if not (v is float) and not (v is int):
			return {"ok": false, "error": "valeur non numerique : " + str(v)}
		valeurs.append(float(v))
	var mini: float = valeurs.min()
	var maxi: float = valeurs.max()
	var etendue: float = maxi - mini
	var ligne: String = ""
	for v in valeurs:
		var niveau: int = 0
		if etendue > 0.0:
			niveau = int(round((v - mini) / etendue * 7.0))
		ligne += NIVEAUX[niveau]
	return {"ok": true, "ligne": ligne, "min": mini, "max": maxi, "resultat": ligne}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"valeurs": [0, 1, 2, 3, 4, 5, 6, 7]})
	if str(r.get("ligne", "")) != " .:-=+*@":
		echecs += 1
		notes.append("echelle complete : attendu ' .:-=+*@', obtenu '" + str(r.get("ligne", "")) + "'")
	var r2: Dictionary = run({"valeurs": [5, 5, 5]})
	if str(r2.get("ligne", "")) != "   ":
		echecs += 1
		notes.append("valeurs constantes : attendu espaces")
	var e1: Dictionary = run({"valeurs": ["x"]})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("valeur non numerique acceptee")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
