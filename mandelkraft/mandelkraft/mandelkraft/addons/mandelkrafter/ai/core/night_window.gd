class_name NightwindowKit
extends RefCounted

# NightWindow : fenetre de maintenance nocturne. Bornes en
# heures pleines (0 a 23). Une fenetre a cheval sur minuit
# (debut > fin, ex 23 -> 6) est supportee. Dedans = heure >=
# debut ou heure < fin pour une fenetre a cheval, sinon debut
# <= heure < fin. Restant = minutes avant fermeture.

var _debut: int = 0
var _fin: int = 0

func _init() -> void:
	pass

func configure(debut: int, fin: int) -> Dictionary:
	if debut < 0 or debut > 23 or fin < 0 or fin > 23:
		return {"ok": false, "resultat": {}, "error": "fenetre invalide : " + str(debut) + "-" + str(fin)}
	if debut == fin:
		return {"ok": false, "resultat": {}, "error": "fenetre vide"}
	_debut = debut
	_fin = fin
	return {"ok": true, "resultat": {"debut": debut, "fin": fin}, "error": ""}

func dedans(heure: int) -> Dictionary:
	if heure < 0 or heure > 23:
		return {"ok": false, "resultat": {}, "error": "heure invalide : " + str(heure)}
	var ok: bool = false
	if _debut < _fin:
		ok = heure >= _debut and heure < _fin
	else:
		ok = heure >= _debut or heure < _fin
	return {"ok": true, "resultat": {"heure": heure, "dedans": ok}, "error": ""}

func restant(heure: int) -> Dictionary:
	if heure < 0 or heure > 23:
		return {"ok": false, "resultat": {}, "error": "heure invalide : " + str(heure)}
	var heures: int = 0
	if _debut < _fin:
		if heure < _debut or heure >= _fin:
			heures = 0
		else:
			heures = _fin - heure
	else:
		if heure >= _debut:
			heures = 24 - heure + _fin
		elif heure < _fin:
			heures = _fin - heure
		else:
			heures = 0
	return {"ok": true, "resultat": {"heures_restantes": heures, "minutes_restantes": heures * 60}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["configure(debut: int, fin: int) -> Dictionary", "dedans(heure: int) -> Dictionary", "restant(heure: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "nightwindowkit", "version": "1.3", "classe": "NightwindowKit", "fichiers": ["addons/mandelkrafter/ai/core/night_window.gd", "tests/night_window_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: NightwindowKit = NightwindowKit.new()
	k.configure(22, 6)
	var k2: NightwindowKit = NightwindowKit.new()
	k2.configure(8, 12)
	resultats.append({"nom": "fenetre_simple", "ok": not bool(k2.dedans(14).get("resultat", {}).get("dedans", true))})
	resultats.append({"nom": "cheval_minuit", "ok": bool(k.dedans(23).get("resultat", {}).get("dedans", false)) and bool(k.dedans(3).get("resultat", {}).get("dedans", false))})
	resultats.append({"nom": "borne_debut", "ok": bool(k.dedans(22).get("resultat", {}).get("dedans", false))})
	resultats.append({"nom": "borne_fin", "ok": not bool(k.dedans(6).get("resultat", {}).get("dedans", true))})
	resultats.append({"nom": "restant", "ok": int(k.restant(23).get("resultat", {}).get("heures_restantes", 0)) == 7})
	resultats.append({"nom": "heures_self", "ok": int(k.restant(2).get("resultat", {}).get("heures_restantes", 0)) == 4})
	resultats.append({"nom": "fenetre_invalide", "ok": not bool(k.configure(25, 6).get("ok", true)) and not bool(k.configure(9, 9).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
