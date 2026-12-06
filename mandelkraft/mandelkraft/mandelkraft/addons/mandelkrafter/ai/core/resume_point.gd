class_name ResumepointKit
extends RefCounted

# ResumePoint : points de reprise d un long travail. Chaque
# point porte une etape et une position. Le dernier point est
# la reprise par defaut. Les points posterieurs a une position
# peuvent etre supprimes (retour arriere). Plafond de points.

const PLAFOND_POINTS: int = 50

var _points: Array = []

func _init() -> void:
	pass

func marque(etape: String, position: int) -> Dictionary:
	if etape.length() < 1 or etape.length() > 40:
		return {"ok": false, "resultat": {}, "error": "etape invalide : " + etape}
	if position < 0:
		return {"ok": false, "resultat": {}, "error": "position negative : " + str(position)}
	if _points.size() >= PLAFOND_POINTS:
		return {"ok": false, "resultat": {}, "error": "plafond de points atteint"}
	_points.append({"etape": etape, "position": position})
	return {"ok": true, "resultat": {"etape": etape, "position": position}, "error": ""}

func dernier() -> Dictionary:
	if _points.size() == 0:
		return {"ok": false, "resultat": {}, "error": "aucun point"}
	var p: Dictionary = _points[_points.size() - 1] as Dictionary
	return {"ok": true, "resultat": {"etape": str(p.get("etape", "")), "position": int(p.get("position", 0))}, "error": ""}

func liste() -> Dictionary:
	return {"ok": true, "resultat": {"total": _points.size(), "points": _points}, "error": ""}

func supprime_apres(position: int) -> Dictionary:
	if position < 0:
		return {"ok": false, "resultat": {}, "error": "position negative : " + str(position)}
	var gardes: Array = []
	for p in _points:
		if int((p as Dictionary).get("position", 0)) <= position:
			gardes.append(p)
	var supprimes: int = _points.size() - gardes.size()
	_points = gardes
	return {"ok": true, "resultat": {"supprimes": supprimes, "total": _points.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["marque(etape: String, position: int) -> Dictionary", "dernier() -> Dictionary", "liste() -> Dictionary", "supprime_apres(position: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "resumepointkit", "version": "1.3", "classe": "ResumepointKit", "fichiers": ["addons/mandelkrafter/ai/core/resume_point.gd", "tests/resume_point_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ResumepointKit = ResumepointKit.new()
	resultats.append({"nom": "dernier_vide", "ok": not bool(k.dernier().get("ok", true))})
	k.marque("scan", 10)
	k.marque("parse", 40)
	k.marque("write", 90)
	var d: Dictionary = k.dernier()
	resultats.append({"nom": "dernier", "ok": str(d.get("resultat", {}).get("etape", "")) == "write" and int(d.get("resultat", {}).get("position", 0)) == 90})
	resultats.append({"nom": "marque", "ok": int(k.liste().get("resultat", {}).get("total", 0)) == 3})
	var s: Dictionary = k.supprime_apres(40)
	resultats.append({"nom": "supprime_apres", "ok": int(s.get("resultat", {}).get("supprimes", 0)) == 1 and str(k.dernier().get("resultat", {}).get("etape", "")) == "parse"})
	resultats.append({"nom": "position_negative", "ok": not bool(k.marque("x", -1).get("ok", true))})
	resultats.append({"nom": "etape_invalide", "ok": not bool(k.marque("", 5).get("ok", true))})
	var gros: ResumepointKit = ResumepointKit.new()
	var i: int = 0
	while i < 50:
		gros.marque("e" + str(i), i)
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.marque("de_trop", 99).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
