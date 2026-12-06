class_name ReadinessKit
extends RefCounted

# Readiness : niveau de preparation. Criteres avec poids
# (1 a 10) et statut ok / ko. Score pondere 0-100 : somme des
# poids des criteres ok sur somme des poids. Niveau vert >= 80,
# orange >= 50, rouge en dessous. Plafond de criteres.

const PLAFOND_CRITERES: int = 30

var _criteres: Dictionary = {}

func _init() -> void:
	pass

func critere(nom: String, poids: int, ok: bool) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if poids < 1 or poids > 10:
		return {"ok": false, "resultat": {}, "error": "poids invalide : " + str(poids)}
	if _criteres.has(nom):
		return {"ok": false, "resultat": {}, "error": "critere double : " + nom}
	if _criteres.size() >= PLAFOND_CRITERES:
		return {"ok": false, "resultat": {}, "error": "plafond de criteres atteint"}
	_criteres[nom] = {"poids": poids, "ok": ok}
	return {"ok": true, "resultat": {"nom": nom}, "error": ""}

func score() -> Dictionary:
	if _criteres.size() == 0:
		return {"ok": false, "resultat": {}, "error": "aucun critere"}
	var total: int = 0
	var obtenu: int = 0
	for nom in _criteres.keys():
		var c: Dictionary = _criteres[nom] as Dictionary
		var poids: int = int(c.get("poids", 0))
		total += poids
		if bool(c.get("ok", false)):
			obtenu += poids
	var s: int = 0
	if total > 0:
		s = int(obtenu * 100 / total)
	var niveau: String = "rouge"
	if s >= 80:
		niveau = "vert"
	elif s >= 50:
		niveau = "orange"
	return {"ok": true, "resultat": {"score": s, "niveau": niveau, "criteres": _criteres.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["critere(nom: String, poids: int, ok: bool) -> Dictionary", "score() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "readinesskit", "version": "1.3", "classe": "ReadinessKit", "fichiers": ["addons/mandelkrafter/ai/core/readiness.gd", "tests/readiness_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ReadinessKit = ReadinessKit.new()
	k.critere("tests", 5, true)
	k.critere("docs", 5, true)
	resultats.append({"nom": "score_pondere", "ok": int(k.score().get("resultat", {}).get("score", 0)) == 100})
	var k2: ReadinessKit = ReadinessKit.new()
	k2.critere("tests", 8, true)
	k2.critere("docs", 2, false)
	resultats.append({"nom": "niveau_vert", "ok": str(k2.score().get("resultat", {}).get("niveau", "")) == "vert" and int(k2.score().get("resultat", {}).get("score", 0)) == 80})
	var k3: ReadinessKit = ReadinessKit.new()
	k3.critere("tests", 5, true)
	k3.critere("docs", 5, false)
	resultats.append({"nom": "niveau_orange", "ok": str(k3.score().get("resultat", {}).get("niveau", "")) == "orange" and int(k3.score().get("resultat", {}).get("score", 0)) == 50})
	var k4: ReadinessKit = ReadinessKit.new()
	k4.critere("tests", 2, false)
	k4.critere("docs", 8, false)
	resultats.append({"nom": "niveau_rouge", "ok": str(k4.score().get("resultat", {}).get("niveau", "")) == "rouge"})
	resultats.append({"nom": "sans_criteres", "ok": not bool(ReadinessKit.new().score().get("ok", true))})
	resultats.append({"nom": "invalide", "ok": not bool(k.critere("x", 0, true).get("ok", true)) and not bool(k.critere("", 5, true).get("ok", true))})
	resultats.append({"nom": "double", "ok": not bool(k.critere("tests", 5, true).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
