class_name TestReport
extends RefCounted

## juge d integrite du banc headless : parse la sortie JSON du TestRunner,
## verdict structure, historique des echecs (3 essais max par patch avant
## strategie alternative). pur calcul, aucun reseau, aucun fichier.
## typage strict, ascii sans accents.

const MAX_ESSAIS: int = 3

var historique: Dictionary = {}

func extraire_json(sortie: String) -> String:
	var debut: int = sortie.find(char(123))
	if debut < 0:
		return ""
	var profondeur: int = 0
	for i in range(debut, sortie.length()):
		var c: String = sortie[i]
		if c == char(123):
			profondeur += 1
		elif c == char(125):
			profondeur -= 1
			if profondeur == 0:
				return sortie.substr(debut, i - debut + 1)
	return ""

func parse(sortie: String) -> Dictionary:
	var brut: String = extraire_json(sortie)
	if brut.is_empty():
		return {"ok": false, "verdict": "aucun json", "resume": "sortie sans bloc JSON"}
	var donnees: Variant = JSON.parse_string(brut)
	if typeof(donnees) != TYPE_DICTIONARY:
		return {"ok": false, "verdict": "json invalide", "resume": "bloc JSON illisible"}
	var d: Dictionary = donnees
	if not d.has("status") or not d.has("total_tests"):
		return {"ok": false, "verdict": "schema invalide", "resume": "cles obligatoires absentes"}
	var total: int = int(d.get("total_tests", 0))
	var passes: int = int(d.get("passed", 0))
	var echecs: int = int(d.get("failed", 0))
	var statut: String = str(d.get("status", ""))
	var erreurs: Array = []
	var e: Variant = d.get("errors", [])
	if e is Array:
		for item in (e as Array):
			if item is Dictionary:
				var ed: Dictionary = item
				erreurs.append({
					"test": str(ed.get("test", "?")),
					"line": int(ed.get("line", 0)),
					"message": str(ed.get("message", ""))
				})
	var ok: bool = statut == "passed" and echecs == 0 and passes == total
	var verdict: String = "succes" if ok else "echec"
	return {
		"ok": ok,
		"verdict": verdict,
		"resume": str(passes) + "/" + str(total) + " test(s), " + str(echecs) + " echec(s)",
		"erreurs": erreurs
	}

func enregistrer(cle: String, ok: bool) -> int:
	var n: int = int(historique.get(cle, 0))
	if not ok:
		n += 1
	else:
		n = 0
	historique[cle] = n
	return n

func strategie_alternative(cle: String) -> bool:
	return int(historique.get(cle, 0)) >= MAX_ESSAIS

func verdict_texte(r: Dictionary) -> String:
	if bool(r.get("ok", false)):
		return "banc : " + str(r.get("resume", ""))
	var lignes: String = str(r.get("resume", "?"))
	var e: Variant = r.get("erreurs", [])
	if e is Array:
		for item in (e as Array):
			var d: Dictionary = item
			lignes += " | " + str(d.get("test", "?")) + ":" + str(int(d.get("line", 0))) + " " + str(d.get("message", ""))
	return "banc : ECHEC " + lignes
