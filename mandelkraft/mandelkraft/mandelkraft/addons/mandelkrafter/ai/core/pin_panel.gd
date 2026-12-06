class_name PinpanelKit
extends RefCounted

# PinPanel : panneaux epingles. L ordre d epinglage est conserve ;
# deplacer en fin de pile possible ; doublons refuses ; plafond
# d epingles.

const PLAFOND: int = 12

var _epingles: Array = []

func _init() -> void:
	pass

func _est_identifiant_valide(identifiant: String) -> bool:
	if identifiant.length() < 1 or identifiant.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(identifiant) != null

func epingle(identifiant: String) -> Dictionary:
	if not _est_identifiant_valide(identifiant):
		return {"ok": false, "resultat": {}, "error": "identifiant invalide : " + identifiant}
	if _epingles.has(identifiant):
		return {"ok": false, "resultat": {}, "error": "deja epingle : " + identifiant}
	if _epingles.size() >= PLAFOND:
		return {"ok": false, "resultat": {}, "error": "plafond d epingles atteint"}
	_epingles.append(identifiant)
	return {"ok": true, "resultat": {"identifiant": identifiant, "total": _epingles.size()}, "error": ""}

func retire(identifiant: String) -> Dictionary:
	var i: int = _epingles.find(identifiant)
	if i < 0:
		return {"ok": false, "resultat": {}, "error": "non epingle : " + identifiant}
	_epingles.remove_at(i)
	return {"ok": true, "resultat": {"identifiant": identifiant, "total": _epingles.size()}, "error": ""}

func deplace(identifiant: String) -> Dictionary:
	var i: int = _epingles.find(identifiant)
	if i < 0:
		return {"ok": false, "resultat": {}, "error": "non epingle : " + identifiant}
	_epingles.remove_at(i)
	_epingles.append(identifiant)
	return {"ok": true, "resultat": {"identifiant": identifiant, "total": _epingles.size()}, "error": ""}

func liste() -> Dictionary:
	return {"ok": true, "resultat": {"epingles": _epingles, "total": _epingles.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["epingle(identifiant: String) -> Dictionary", "retire(identifiant: String) -> Dictionary", "deplace(identifiant: String) -> Dictionary", "liste() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "pinpanelkit", "version": "1.3", "classe": "PinpanelKit", "fichiers": ["addons/mandelkrafter/ai/core/pin_panel.gd", "tests/pin_panel_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: PinpanelKit = PinpanelKit.new()
	k.epingle("explorateur")
	var v1: Dictionary = k.epingle("journal")
	resultats.append({"nom": "epingle_ok", "ok": bool(v1.get("ok", false)) and int(v1.get("resultat", {}).get("total", 0)) == 2})
	resultats.append({"nom": "ordre", "ok": str((k.liste().get("resultat", {}).get("epingles", [])[0] as String)) == "explorateur"})
	var v2: Dictionary = k.retire("explorateur")
	resultats.append({"nom": "retire", "ok": bool(v2.get("ok", false)) and not (k.liste().get("resultat", {}).get("epingles", []) as Array).has("explorateur")})
	k.epingle("journal")
	var v3: Dictionary = k.epingle("journal")
	resultats.append({"nom": "doublon", "ok": not bool(v3.get("ok", true))})
	k.epingle("terminal")
	k.deplace("journal")
	resultats.append({"nom": "deplace", "ok": str((k.liste().get("resultat", {}).get("epingles", [])[1] as String)) == "journal"})
	var p: PinpanelKit = PinpanelKit.new()
	var plein: bool = false
	for i in range(13):
		var v: Dictionary = p.epingle("p" + str(i))
		if i == 12 and not bool(v.get("ok", true)):
			plein = true
	resultats.append({"nom": "plafond", "ok": plein})
	resultats.append({"nom": "identifiant_invalide", "ok": not bool(k.epingle("mauvais id").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
