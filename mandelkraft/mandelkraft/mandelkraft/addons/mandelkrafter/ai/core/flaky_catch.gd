class_name FlakycatchKit
extends RefCounted

# FlakyCatch : detection de tests fragiles. On rejoue un test N
# fois a partir d une sequence de resultats booleens ; chaque
# changement ok/ko entre deux tours est une bascule. Verdict
# stable si aucune bascule, fragile sinon. Plafond de tours.

const PLAFOND_TOURS: int = 100

var _verdicts: Dictionary = {}

func _init() -> void:
	pass

func rejoue(nom: String, resultats: Array) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if resultats.size() < 1:
		return {"ok": false, "resultat": {}, "error": "sequence vide : " + nom}
	if resultats.size() > PLAFOND_TOURS:
		return {"ok": false, "resultat": {}, "error": "plafond de tours : " + str(resultats.size())}
	var bascules: int = 0
	var i: int = 1
	while i < resultats.size():
		if bool(resultats[i]) != bool(resultats[i - 1]):
			bascules += 1
		i += 1
	var fragile: bool = bascules > 0
	_verdicts[nom] = {"tours": resultats.size(), "bascules": bascules, "fragile": fragile}
	return {"ok": true, "resultat": {"nom": nom, "bascules": bascules, "fragile": fragile, "stable": not fragile}, "error": ""}

func verdict(nom: String) -> Dictionary:
	if not _verdicts.has(nom):
		return {"ok": false, "resultat": {}, "error": "verdict inconnu : " + nom}
	return {"ok": true, "resultat": _verdicts[nom] as Dictionary, "error": ""}

func aide() -> Array:
	var methodes: Array = ["rejoue(nom: String, resultats: Array) -> Dictionary", "verdict(nom: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "flakycatchkit", "version": "1.3", "classe": "FlakycatchKit", "fichiers": ["addons/mandelkrafter/ai/core/flaky_catch.gd", "tests/flaky_catch_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: FlakycatchKit = FlakycatchKit.new()
	var v1: Dictionary = k.rejoue("lecture", [true, true, true])
	resultats.append({"nom": "stable", "ok": bool(v1.get("resultat", {}).get("stable", false)) and int(v1.get("resultat", {}).get("bascules", 9)) == 0})
	var v2: Dictionary = k.rejoue("ecriture", [true, false, true, true])
	resultats.append({"nom": "fragile", "ok": bool(v2.get("resultat", {}).get("fragile", false)) and int(v2.get("resultat", {}).get("bascules", 0)) == 2})
	resultats.append({"nom": "compte_bascules", "ok": int(k.rejoue("purge", [false, true, false, false]).get("resultat", {}).get("bascules", 9)) == 2})
	resultats.append({"nom": "sequence_vide", "ok": not bool(k.rejoue("vide", []).get("ok", true))})
	resultats.append({"nom": "nom_invalide", "ok": not bool(k.rejoue("", [true]).get("ok", true))})
	var gros: Array = []
	var i: int = 0
	while i <= PLAFOND_TOURS:
		gros.append(true)
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(k.rejoue("gros", gros).get("ok", true))})
	var v3: Dictionary = k.verdict("ecriture")
	resultats.append({"nom": "verdict", "ok": bool(v3.get("ok", false)) and int(v3.get("resultat", {}).get("tours", 0)) == 4})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
