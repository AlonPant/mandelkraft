class_name LengthFitKit
extends RefCounted

# LengthFit : budgets de taille declares par contexte. Mesure du
# texte, etat (juste, long, court) ; si le texte est trop long,
# une condensation plafonnee est proposee (troncature au dernier
# espace) sans jamais etre appliquee automatiquement.

const PLAFOND_BUDGETS: int = 16
const BUDGET_MAX: int = 100000

var _budgets: Dictionary = {}

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(nom) != null

func set_budget(contexte: String, min_c: int, max_c: int) -> Dictionary:
	if not _est_nom_valide(contexte):
		return {"ok": false, "resultat": {}, "error": "contexte invalide"}
	if min_c < 1 or max_c < min_c or max_c > BUDGET_MAX:
		return {"ok": false, "resultat": {}, "error": "budget hors bornes"}
	_budgets[contexte] = {"min": min_c, "max": max_c}
	return {"ok": true, "resultat": {"contexte": contexte, "min": min_c, "max": max_c}, "error": ""}

func fit(contexte: String, texte: String) -> Dictionary:
	if not _budgets.has(contexte):
		return {"ok": false, "resultat": {}, "error": "contexte sans budget : " + contexte}
	if texte.length() < 1 or texte.length() > BUDGET_MAX:
		return {"ok": false, "resultat": {}, "error": "texte invalide"}
	var b: Dictionary = _budgets[contexte] as Dictionary
	var n: int = texte.length()
	if n > int(b.get("max", 0)):
		var coupe: String = texte.substr(0, int(b.get("max", 0)))
		var dernier_espace: int = coupe.rfind(" ")
		if dernier_espace > 0:
			coupe = coupe.substr(0, dernier_espace)
		return {"ok": true, "resultat": {"etat": "long", "longueur": n, "proposition": coupe}, "error": ""}
	if n < int(b.get("min", 0)):
		return {"ok": true, "resultat": {"etat": "court", "longueur": n, "proposition": ""}, "error": ""}
	return {"ok": true, "resultat": {"etat": "juste", "longueur": n, "proposition": ""}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["set_budget(contexte: String, min_c: int, max_c: int) -> Dictionary", "fit(contexte: String, texte: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "lengthfitkit", "version": "1.3", "classe": "LengthFitKit", "fichiers": ["addons/mandelkrafter/ai/tools/length_fit.gd", "tests/length_fit_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var f: LengthFitKit = LengthFitKit.new()
	var v1: Dictionary = f.set_budget("resume", 10, 40)
	resultats.append({"nom": "set_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = f.set_budget("resume", 50, 10)
	resultats.append({"nom": "budget_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = f.fit("titre", "abc")
	resultats.append({"nom": "contexte_inconnu_refuse", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = f.fit("resume", "abcdefghij")
	var v4_res: Dictionary = v4.get("resultat", {}) as Dictionary
	resultats.append({"nom": "juste", "ok": (v4_res.get("etat", "") as String) == "juste"})
	var long: String = "mot "
	for i in range(20):
		long = long + "mot "
	var v5: Dictionary = f.fit("resume", long)
	var v5_res: Dictionary = v5.get("resultat", {}) as Dictionary
	resultats.append({"nom": "long_proposition", "ok": (v5_res.get("etat", "") as String) == "long" and ((v5_res.get("proposition", "x") as String).length()) <= 40})
	var v6: Dictionary = f.fit("resume", "court")
	var v6_res: Dictionary = v6.get("resultat", {}) as Dictionary
	resultats.append({"nom": "court", "ok": (v6_res.get("etat", "") as String) == "court"})
	var v7: Dictionary = f.set_budget("resume", 5, 8)
	var v7_fit: Dictionary = f.fit("resume", "abcdefghij")
	var v7_res: Dictionary = v7_fit.get("resultat", {}) as Dictionary
	resultats.append({"nom": "budget_majore", "ok": bool(v7.get("ok", false)) and (v7_res.get("etat", "") as String) == "long"})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
