class_name EdgecaseKit
extends RefCounted

# EdgeCase : cas limites pour une valeur entiere (taille). Cas
# joues : 0, 1, taille maximale (1000), -1, 999999. Le mode
# cible "tolerant" accepte tout ; "strict" refuse 0 et les
# negatifs et au dela de 1000. Rapport des cas refuses.

const TAILLE_NORMALE_MAX: int = 1000

var _derniers_refuses: Array = []

func _init() -> void:
	pass

func _cas() -> Array:
	return [
		{"nom": "taille_zero", "valeur": 0},
		{"nom": "un_element", "valeur": 1},
		{"nom": "taille_max", "valeur": TAILLE_NORMALE_MAX},
		{"nom": "negatif", "valeur": -1},
		{"nom": "extreme", "valeur": 999999}
	]

func _accepte(mode: String, valeur: int) -> bool:
	if mode == "tolerant":
		return true
	if valeur < 1 or valeur > TAILLE_NORMALE_MAX:
		return false
	return true

func joue(mode: String) -> Dictionary:
	if mode != "tolerant" and mode != "strict":
		return {"ok": false, "resultat": {}, "error": "mode inconnu : " + mode}
	_derniers_refuses = []
	var joues: int = 0
	for c in _cas():
		var cas: Dictionary = c as Dictionary
		joues += 1
		if not _accepte(mode, int(cas.get("valeur", 0))):
			_derniers_refuses.append(str(cas.get("nom", "")))
	return {"ok": true, "resultat": {"mode": mode, "joues": joues, "refuses": _derniers_refuses.size()}, "error": ""}

func rapport() -> Dictionary:
	return {"ok": true, "resultat": {"refuses": _derniers_refuses}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["joue(mode: String) -> Dictionary", "rapport() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "edgecasekit", "version": "1.3", "classe": "EdgecaseKit", "fichiers": ["addons/mandelkrafter/ai/core/edgecase.gd", "tests/edgecase_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: EdgecaseKit = EdgecaseKit.new()
	var v1: Dictionary = k.joue("tolerant")
	resultats.append({"nom": "cas_tolerant", "ok": int(v1.get("resultat", {}).get("refuses", 1)) == 0 and int(v1.get("resultat", {}).get("joues", 0)) == 5})
	var v2: Dictionary = k.joue("strict")
	resultats.append({"nom": "cas_strict", "ok": int(v2.get("resultat", {}).get("refuses", 0)) == 3})
	resultats.append({"nom": "taille_zero", "ok": (k.rapport().get("resultat", {}).get("refuses", []) as Array).has("taille_zero")})
	resultats.append({"nom": "un_element", "ok": not (k.rapport().get("resultat", {}).get("refuses", []) as Array).has("un_element")})
	resultats.append({"nom": "taille_max", "ok": not (k.rapport().get("resultat", {}).get("refuses", []) as Array).has("taille_max")})
	resultats.append({"nom": "negatif", "ok": (k.rapport().get("resultat", {}).get("refuses", []) as Array).has("negatif")})
	resultats.append({"nom": "rapport", "ok": int((k.rapport().get("resultat", {}).get("refuses", []) as Array).size()) == 3})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
