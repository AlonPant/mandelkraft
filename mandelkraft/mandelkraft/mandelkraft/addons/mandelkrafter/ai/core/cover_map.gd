class_name CovermapKit
extends RefCounted

# CoverMap : carte de couverture de tests. On declare des points
# de code, on marque ceux qui sont couverts, le rapport donne le
# pourcentage et la liste des non couverts. Un point inconnu est
# refuse. Plafond de points declares.

const PLAFOND_POINTS: int = 200

var _points: Dictionary = {}

func _init() -> void:
	pass

func declare(point: String) -> Dictionary:
	if point.length() < 1 or point.length() > 40:
		return {"ok": false, "resultat": {}, "error": "point invalide : " + point}
	if _points.size() >= PLAFOND_POINTS:
		return {"ok": false, "resultat": {}, "error": "plafond de points atteint"}
	if _points.has(point):
		return {"ok": false, "resultat": {}, "error": "point deja declare : " + point}
	_points[point] = false
	return {"ok": true, "resultat": {"point": point}, "error": ""}

func marque(point: String) -> Dictionary:
	if not _points.has(point):
		return {"ok": false, "resultat": {}, "error": "point inconnu : " + point}
	_points[point] = true
	return {"ok": true, "resultat": {"point": point, "couvert": true}, "error": ""}

func rapport() -> Dictionary:
	var couverts: int = 0
	var manquants: Array = []
	for point in _points.keys():
		if bool(_points[point]):
			couverts += 1
		else:
			manquants.append(str(point))
	var total: int = _points.size()
	var pourcent: int = 0
	if total > 0:
		pourcent = int(couverts * 100 / total)
	return {"ok": true, "resultat": {"total": total, "couverts": couverts, "pourcent": pourcent, "manquants": manquants}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["declare(point: String) -> Dictionary", "marque(point: String) -> Dictionary", "rapport() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "covermapkit", "version": "1.3", "classe": "CovermapKit", "fichiers": ["addons/mandelkrafter/ai/core/cover_map.gd", "tests/cover_map_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: CovermapKit = CovermapKit.new()
	resultats.append({"nom": "declare", "ok": bool(k.declare("lecture").get("ok", false))})
	resultats.append({"nom": "inconnu", "ok": not bool(k.marque("fantome").get("ok", true))})
	k.marque("lecture")
	resultats.append({"nom": "marque", "ok": bool(k.marque("lecture").get("ok", false))})
	resultats.append({"nom": "marque_double", "ok": not bool(k.declare("lecture").get("ok", true))})
	k.declare("ecriture")
	k.declare("purge")
	k.marque("ecriture")
	var r: Dictionary = k.rapport().get("resultat", {})
	resultats.append({"nom": "pourcent", "ok": int(r.get("pourcent", 0)) == 66 and int(r.get("total", 0)) == 3})
	resultats.append({"nom": "manquants", "ok": (r.get("manquants", []) as Array).has("purge")})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
