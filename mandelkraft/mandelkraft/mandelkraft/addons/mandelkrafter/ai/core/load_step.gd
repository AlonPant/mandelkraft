class_name LoadstepKit
extends RefCounted

# LoadStep : montee en charge pas a pas. Chaque palier declare un
# nombre de requetes et un cout mesure ; le budget est un cout
# maximal par requete. Verdict par palier, historique plafonne.

const PLAFOND_PALIERS: int = 20
const BUDGET_DEFAUT: float = 1.0

var _historique: Array = []
var _budget: float = BUDGET_DEFAUT

func _init(budget: float = BUDGET_DEFAUT) -> void:
	if budget > 0.0:
		_budget = budget

func palier(requetes: int, cout: float) -> Dictionary:
	if requetes < 1 or requetes > 1000000:
		return {"ok": false, "resultat": {}, "error": "nombre de requetes invalide : " + str(requetes)}
	if cout < 0.0:
		return {"ok": false, "resultat": {}, "error": "cout negatif"}
	var par_requete: float = cout / float(requetes)
	var conforme: bool = par_requete <= _budget
	_historique.append({"requetes": requetes, "cout": cout, "par_requete": par_requete, "conforme": conforme})
	while _historique.size() > PLAFOND_PALIERS:
		_historique.pop_front()
	return {"ok": true, "resultat": {"requetes": requetes, "par_requete": par_requete, "conforme": conforme}, "error": ""}

func historique() -> Dictionary:
	return {"ok": true, "resultat": {"paliers": _historique.size(), "lignes": _historique}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["palier(requetes: int, cout: float) -> Dictionary", "historique() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "loadstepkit", "version": "1.3", "classe": "LoadstepKit", "fichiers": ["addons/mandelkrafter/ai/core/load_step.gd", "tests/load_step_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: LoadstepKit = LoadstepKit.new()
	var v1: Dictionary = k.palier(10, 5.0)
	resultats.append({"nom": "palier_sous_budget", "ok": bool(v1.get("resultat", {}).get("conforme", false))})
	var v2: Dictionary = k.palier(10, 50.0)
	resultats.append({"nom": "palier_depasse", "ok": not bool(v2.get("resultat", {}).get("conforme", true))})
	var s: LoadstepKit = LoadstepKit.new(0.5)
	var v3: Dictionary = s.palier(100, 40.0)
	resultats.append({"nom": "budget_par_requete", "ok": bool(v3.get("resultat", {}).get("conforme", false)) and int(v3.get("resultat", {}).get("par_requete", 0) * 100) == 40})
	resultats.append({"nom": "historique", "ok": int(k.historique().get("resultat", {}).get("paliers", 0)) == 2})
	k.palier(100, 50.0)
	k.palier(1000, 400.0)
	var lignes: Array = k.historique().get("resultat", {}).get("lignes", []) as Array
	var croissants: bool = int((lignes[1] as Dictionary).get("requetes", 0)) < int((lignes[2] as Dictionary).get("requetes", 0)) and int((lignes[2] as Dictionary).get("requetes", 0)) < int((lignes[3] as Dictionary).get("requetes", 0))
	resultats.append({"nom": "paliers_croissants", "ok": croissants})
	resultats.append({"nom": "cout_negatif", "ok": not bool(k.palier(10, -1.0).get("ok", true))})
	var p: LoadstepKit = LoadstepKit.new()
	for i in range(21):
		p.palier(10, 1.0)
	resultats.append({"nom": "plafond", "ok": int(p.historique().get("resultat", {}).get("paliers", 0)) == 20})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
