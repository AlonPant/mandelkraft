class_name ConsolidKit
extends RefCounted

# Consolid : consolidation de fin de volet. Bilans de kits
# (nom, tests, echecs) ; total global des tests et des echecs ;
# liste des kits en echec ; doublon refuse ; plafond de kits.

const PLAFOND_KITS: int = 200

var _kits: Dictionary = {}

func _init() -> void:
	pass

func kit(nom: String, tests: int, echecs: int) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if tests < 1 or tests > 100:
		return {"ok": false, "resultat": {}, "error": "nombre de tests invalide : " + str(tests)}
	if echecs < 0 or echecs > tests:
		return {"ok": false, "resultat": {}, "error": "echecs invalides : " + str(echecs)}
	if _kits.has(nom):
		return {"ok": false, "resultat": {}, "error": "kit double : " + nom}
	if _kits.size() >= PLAFOND_KITS:
		return {"ok": false, "resultat": {}, "error": "plafond de kits atteint"}
	_kits[nom] = {"tests": tests, "echecs": echecs}
	return {"ok": true, "resultat": {"nom": nom}, "error": ""}

func bilan() -> Dictionary:
	if _kits.size() == 0:
		return {"ok": false, "resultat": {}, "error": "aucun kit"}
	var total_tests: int = 0
	var total_echecs: int = 0
	var en_echec: Array = []
	for nom in _kits.keys():
		var k: Dictionary = _kits[nom] as Dictionary
		total_tests += int(k.get("tests", 0))
		total_echecs += int(k.get("echecs", 0))
		if int(k.get("echecs", 0)) > 0:
			en_echec.append(str(nom))
	return {"ok": true, "resultat": {"kits": _kits.size(), "tests": total_tests, "echecs": total_echecs, "en_echec": en_echec}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["kit(nom: String, tests: int, echecs: int) -> Dictionary", "bilan() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "consolidkit", "version": "1.3", "classe": "ConsolidKit", "fichiers": ["addons/mandelkrafter/ai/core/consolid.gd", "tests/consolid_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ConsolidKit = ConsolidKit.new()
	resultats.append({"nom": "kit_ok", "ok": bool(k.kit("memkit", 8, 0).get("ok", false))})
	k.kit("logkit", 8, 2)
	var b: Dictionary = k.bilan().get("resultat", {})
	resultats.append({"nom": "bilan", "ok": int(b.get("tests", 0)) == 16 and int(b.get("echecs", 0)) == 2 and int(b.get("kits", 0)) == 2})
	resultats.append({"nom": "kit_en_echec", "ok": (b.get("en_echec", []) as Array).has("logkit")})
	var k2: ConsolidKit = ConsolidKit.new()
	k2.kit("a", 8, 0)
	k2.kit("b", 8, 0)
	resultats.append({"nom": "tous_ok", "ok": (k2.bilan().get("resultat", {}).get("en_echec", ["x"]) as Array).size() == 0})
	resultats.append({"nom": "doublon", "ok": not bool(k.kit("memkit", 8, 0).get("ok", true))})
	resultats.append({"nom": "invalide", "ok": not bool(k.kit("", 8, 0).get("ok", true)) and not bool(k.kit("x", 8, 9).get("ok", true))})
	var gros: ConsolidKit = ConsolidKit.new()
	var i: int = 0
	while i < 200:
		gros.kit("k" + str(i), 1, 0)
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.kit("de_trop", 1, 0).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
