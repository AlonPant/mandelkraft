class_name ReleasecheckKit
extends RefCounted

# ReleaseCheck : liste de controle de release. Points avec
# statut en_attente / ok / ko et drapeau obligatoire. Verdict
# pret si tous les points sont ok ; bloque si un point
# obligatoire est ko ; en_attente sinon. Plafond de points.

const PLAFOND_POINTS: int = 50

var _points: Dictionary = {}

func _init() -> void:
	pass

func point(nom: String, obligatoire: bool, ok: bool) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if _points.has(nom):
		return {"ok": false, "resultat": {}, "error": "point double : " + nom}
	if _points.size() >= PLAFOND_POINTS:
		return {"ok": false, "resultat": {}, "error": "plafond de points atteint"}
	var statut: String = "en_attente"
	if ok:
		statut = "ok"
	else:
		statut = "ko"
	_points[nom] = {"obligatoire": obligatoire, "statut": statut}
	return {"ok": true, "resultat": {"nom": nom, "statut": statut}, "error": ""}

func verdict() -> Dictionary:
	if _points.size() == 0:
		return {"ok": false, "resultat": {}, "error": "aucun point de controle"}
	var verdict: String = "pret"
	var ko_obligatoire: int = 0
	var en_attente: int = 0
	for nom in _points.keys():
		var p: Dictionary = _points[nom] as Dictionary
		var statut: String = str(p.get("statut", ""))
		if statut == "ko":
			if bool(p.get("obligatoire", false)):
				ko_obligatoire += 1
		elif statut == "en_attente":
			en_attente += 1
	if ko_obligatoire > 0:
		verdict = "bloque"
	elif en_attente > 0:
		verdict = "en_attente"
	return {"ok": true, "resultat": {"verdict": verdict, "ko_obligatoire": ko_obligatoire, "en_attente": en_attente}, "error": ""}

func liste() -> Dictionary:
	var non_ok: Array = []
	for nom in _points.keys():
		var p: Dictionary = _points[nom] as Dictionary
		if str(p.get("statut", "")) != "ok":
			non_ok.append(str(nom))
	return {"ok": true, "resultat": {"non_ok": non_ok, "total": _points.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["point(nom: String, obligatoire: bool, ok: bool) -> Dictionary", "verdict() -> Dictionary", "liste() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "releasecheckkit", "version": "1.3", "classe": "ReleasecheckKit", "fichiers": ["addons/mandelkrafter/ai/core/release_check.gd", "tests/release_check_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ReleasecheckKit = ReleasecheckKit.new()
	k.point("tests", true, true)
	k.point("docs", false, true)
	resultats.append({"nom": "verdict_pret", "ok": str(k.verdict().get("resultat", {}).get("verdict", "")) == "pret"})
	var k2: ReleasecheckKit = ReleasecheckKit.new()
	k2.point("tests", true, false)
	resultats.append({"nom": "verdict_bloque", "ok": str(k2.verdict().get("resultat", {}).get("verdict", "")) == "bloque"})
	var k3: ReleasecheckKit = ReleasecheckKit.new()
	k3.point("tests", true, true)
	k3.point("docs", false, false)
	resultats.append({"nom": "verdict_attente", "ok": str(k3.verdict().get("resultat", {}).get("verdict", "")) == "en_attente"})
	resultats.append({"nom": "point_ok", "ok": bool(k.point("signature", true, true).get("ok", false))})
	resultats.append({"nom": "point_ko", "ok": str(k3.liste().get("resultat", {}).get("non_ok", [""])[0]) == "docs"})
	resultats.append({"nom": "invalide", "ok": not bool(k.point("", true, true).get("ok", true))})
	resultats.append({"nom": "double", "ok": not bool(k.point("tests", true, true).get("ok", true))})
	var gros: ReleasecheckKit = ReleasecheckKit.new()
	var i: int = 0
	while i < 50:
		gros.point("p" + str(i), false, true)
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.point("de_trop", false, true).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
