class_name DebriefKit
extends RefCounted

# Debrief : debriefing de session. Points classes en succes /
# echec / action. Rendu structure par categorie dans l ordre
# canonique, comptage, texte vide refuse, plafond de points.

const PLAFOND_POINTS: int = 50

var _points: Array = []

func _init() -> void:
	pass

func ajoute(categorie: String, texte: String) -> Dictionary:
	if categorie != "succes" and categorie != "echec" and categorie != "action":
		return {"ok": false, "resultat": {}, "error": "categorie invalide : " + categorie}
	if texte.length() < 1 or texte.length() > 200:
		return {"ok": false, "resultat": {}, "error": "texte vide ou trop long"}
	if _points.size() >= PLAFOND_POINTS:
		return {"ok": false, "resultat": {}, "error": "plafond de points atteint"}
	_points.append({"categorie": categorie, "texte": texte})
	return {"ok": true, "resultat": {"categorie": categorie, "total": _points.size()}, "error": ""}

func rendu() -> Dictionary:
	var ordre: Array = ["succes", "echec", "action"]
	var lignes: Array = []
	var compte: Dictionary = {}
	for c in ordre:
		compte[c] = 0
	for c in ordre:
		for p in _points:
			if str((p as Dictionary).get("categorie", "")) == str(c):
				lignes.append(str(c) + " : " + str((p as Dictionary).get("texte", "")))
				compte[c] = int(compte[c]) + 1
	return {"ok": true, "resultat": {"lignes": lignes, "compte": compte}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(categorie: String, texte: String) -> Dictionary", "rendu() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "debriefkit", "version": "1.3", "classe": "DebriefKit", "fichiers": ["addons/mandelkrafter/ai/core/debrief.gd", "tests/debrief_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: DebriefKit = DebriefKit.new()
	k.ajoute("echec", "test flaky en integration")
	k.ajoute("succes", "couverture en hausse")
	k.ajoute("action", "isoler le test flaky")
	var r: Dictionary = k.rendu().get("resultat", {})
	var lignes: Array = r.get("lignes", []) as Array
	resultats.append({"nom": "rendu", "ok": str(lignes[0]).begins_with("succes :") and lignes.size() == 3})
	resultats.append({"nom": "point_succes", "ok": int(r.get("compte", {}).get("succes", 0)) == 1})
	resultats.append({"nom": "point_echec", "ok": int(r.get("compte", {}).get("echec", 0)) == 1})
	resultats.append({"nom": "point_action", "ok": int(r.get("compte", {}).get("action", 0)) == 1})
	resultats.append({"nom": "comptage", "ok": int(r.get("compte", {}).get("succes", 0)) + int(r.get("compte", {}).get("echec", 0)) + int(r.get("compte", {}).get("action", 0)) == 3})
	resultats.append({"nom": "categorie_invalide", "ok": not bool(k.ajoute("au_pif", "texte").get("ok", true))})
	resultats.append({"nom": "texte_vide", "ok": not bool(k.ajoute("succes", "").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
