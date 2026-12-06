class_name MainpathKit
extends RefCounted

# MainPath : test du chemin principal. Chaque etape est
# {"nom": ..., "ok": bool} (le resultat reel serait produit par
# l action testee). Les etapes sont jouees dans l ordre, arret au
# premier echec avec le nom de l etape fautive, bilan compte.

const PLAFOND: int = 50

var _bilan: Dictionary = {}

func _init() -> void:
	pass

func joue(etapes: Array) -> Dictionary:
	if etapes.is_empty():
		return {"ok": false, "resultat": {}, "error": "aucune etape"}
	if etapes.size() > PLAFOND:
		return {"ok": false, "resultat": {}, "error": "plafond d etapes depasse"}
	var passeees: Array = []
	var i: int = 0
	for e in etapes:
		var etape: Dictionary = e as Dictionary
		var nom: String = str(etape.get("nom", ""))
		if nom.length() < 1:
			return {"ok": false, "resultat": {}, "error": "etape sans nom a l index " + str(i)}
		if not bool(etape.get("ok", false)):
			_bilan = {"passeees": passeees.size(), "echec": nom, "total": etapes.size()}
			return {"ok": true, "resultat": {"succes": false, "echec": nom, "passeees": passeees}, "error": ""}
		passeees.append(nom)
		i += 1
	_bilan = {"passeees": passeees.size(), "echec": "", "total": etapes.size()}
	return {"ok": true, "resultat": {"succes": true, "echec": "", "passeees": passeees}, "error": ""}

func bilan() -> Dictionary:
	return {"ok": true, "resultat": _bilan, "error": ""}

func aide() -> Array:
	var methodes: Array = ["joue(etapes: Array) -> Dictionary", "bilan() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "mainpathkit", "version": "1.3", "classe": "MainpathKit", "fichiers": ["addons/mandelkrafter/ai/core/main_path.gd", "tests/main_path_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: MainpathKit = MainpathKit.new()
	var chemin: Array = [{"nom": "preparation", "ok": true}, {"nom": "action", "ok": true}, {"nom": "verification", "ok": true}]
	var v1: Dictionary = k.joue(chemin)
	var r1: Dictionary = v1.get("resultat", {}) as Dictionary
	resultats.append({"nom": "chemin_complet", "ok": bool(r1.get("succes", false)) and int(r1.get("passeees", []).size()) == 3})
	var casse: Array = [{"nom": "preparation", "ok": true}, {"nom": "action", "ok": false}, {"nom": "verification", "ok": false}]
	var v2: Dictionary = k.joue(casse)
	var r2: Dictionary = v2.get("resultat", {}) as Dictionary
	resultats.append({"nom": "echec_au_milieu", "ok": not bool(r2.get("succes", true)) and str(r2.get("echec", "")) == "action"})
	resultats.append({"nom": "arret_premier_echec", "ok": int(r2.get("passeees", []).size()) == 1})
	resultats.append({"nom": "bilan", "ok": int(k.bilan().get("resultat", {}).get("passeees", 9)) == 1 and str(k.bilan().get("resultat", {}).get("echec", "x")) == "action"})
	var sans_nom: Array = [{"ok": true}]
	resultats.append({"nom": "etape_invalide", "ok": not bool(k.joue(sans_nom).get("ok", true))})
	resultats.append({"nom": "etapes_vides", "ok": not bool(k.joue([]).get("ok", true))})
	var gros: Array = []
	for i in range(51):
		gros.append({"nom": "e" + str(i), "ok": true})
	resultats.append({"nom": "plafond", "ok": not bool(k.joue(gros).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
