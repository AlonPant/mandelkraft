extends RefCounted
## stats_basic : dispersion statistique (module statmath).
## v1.1 : complete stat_report de numkit (min / max / moyenne /
## percentiles sur series enregistrees) sans le recouvrir : calcule ici
## la DISPERSION d une liste fournie ad hoc, sans rien enregistrer.
## Retour : n, somme, variance (population), ecart-type, coefficient de
## variation. Plafond 10000 valeurs, validation numerique stricte.
## ascii pur.

const PLAFOND: int = 10000

func run(args: Dictionary) -> Dictionary:
	var valeurs: Array = []
	var brut: Variant = args.get("valeurs", [])
	if not (brut is Array) or (brut as Array).is_empty():
		return {"ok": false, "error": "argument valeurs manquant ou vide"}
	if (brut as Array).size() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " valeurs depasse"}
	for v in brut as Array:
		if not (v is float) and not (v is int):
			return {"ok": false, "error": "valeur non numerique : " + str(v)}
		valeurs.append(float(v))
	var somme: float = 0.0
	for v in valeurs:
		somme += float(v)
	var moyenne: float = somme / float(valeurs.size())
	var variance: float = 0.0
	for v in valeurs:
		variance += (float(v) - moyenne) * (float(v) - moyenne)
	variance /= float(valeurs.size())
	var ecart: float = sqrt(variance)
	var cv: float = 0.0 if moyenne == 0.0 else ecart / absf(moyenne)
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append("n=" + str(valeurs.size()) + "  somme=" + str(snappedf(somme, 0.001)))
	lignes.append("variance=" + str(snappedf(variance, 0.001)) + "  ecart-type=" + str(snappedf(ecart, 0.001)))
	lignes.append("coef-variation=" + str(snappedf(cv, 0.001)))
	return {"ok": true, "n": valeurs.size(), "somme": somme, "variance": variance, "ecart_type": ecart, "coef_variation": cv, "resultat": "\n".join(lignes)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"valeurs": [2, 4, 4, 4, 5, 5, 7, 9]})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("basic : echec")
	else:
		if str(snappedf(float(r.get("variance", 0.0)), 0.001)) != "4":
			echecs += 1
			notes.append("basic : variance incorrecte (attendu 4)")
		if str(snappedf(float(r.get("ecart_type", 0.0)), 0.001)) != "2":
			echecs += 1
			notes.append("basic : ecart-type incorrect (attendu 2)")
	var r2: Dictionary = run({"valeurs": [5, 5]})
	if float(r2.get("coef_variation", -1.0)) != 0.0:
		echecs += 1
		notes.append("basic : coefficient de variation incorrect")
	var e1: Dictionary = run({"valeurs": ["a"]})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("valeur non numerique acceptee")
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
