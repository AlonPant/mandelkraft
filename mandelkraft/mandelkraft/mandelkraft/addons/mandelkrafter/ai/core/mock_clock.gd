class_name MockclockKit
extends RefCounted

# MockClock : horloge factice pour les tests. Temps courant en
# secondes avance a la main ; minuteurs nommes avec echeance ;
# expiration verifiee a la demande ; annulation ; liste des
# minuteurs expires.

var _maintenant: int = 0
var _minuteurs: Dictionary = {}

func _init() -> void:
	pass

func avance(secondes: int) -> Dictionary:
	if secondes < 0:
		return {"ok": false, "resultat": {}, "error": "avance negative"}
	_maintenant += secondes
	return {"ok": true, "resultat": {"maintenant": _maintenant}, "error": ""}

func maintenant() -> Dictionary:
	return {"ok": true, "resultat": {"maintenant": _maintenant}, "error": ""}

func programme(nom: String, duree: int) -> Dictionary:
	if nom.length() < 1 or nom.length() > 32:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if duree < 1:
		return {"ok": false, "resultat": {}, "error": "duree invalide : " + str(duree)}
	if _minuteurs.has(nom):
		return {"ok": false, "resultat": {}, "error": "minuteurs dupliques : " + nom}
	_minuteurs[nom] = {"echeance": _maintenant + duree}
	return {"ok": true, "resultat": {"nom": nom, "echeance": _maintenant + duree}, "error": ""}

func annule(nom: String) -> Dictionary:
	if not _minuteurs.has(nom):
		return {"ok": false, "resultat": {}, "error": "minuteur inconnu : " + nom}
	_minuteurs.erase(nom)
	return {"ok": true, "resultat": {"nom": nom}, "error": ""}

func expirees() -> Dictionary:
	var liste: Array = []
	for nom in _minuteurs.keys():
		var minuteur: Dictionary = _minuteurs[nom] as Dictionary
		if _maintenant >= int(minuteur.get("echeance", 0)):
			liste.append(str(nom))
	return {"ok": true, "resultat": {"expirees": liste, "total": liste.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["avance(secondes: int) -> Dictionary", "maintenant() -> Dictionary", "programme(nom: String, duree: int) -> Dictionary", "annule(nom: String) -> Dictionary", "expirees() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "mockclockkit", "version": "1.3", "classe": "MockclockKit", "fichiers": ["addons/mandelkrafter/ai/core/mock_clock.gd", "tests/mock_clock_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: MockclockKit = MockclockKit.new()
	resultats.append({"nom": "temps_zero", "ok": int(k.maintenant().get("resultat", {}).get("maintenant", 9)) == 0})
	k.avance(30)
	resultats.append({"nom": "avance", "ok": int(k.maintenant().get("resultat", {}).get("maintenant", 0)) == 30})
	k.programme("sync", 100)
	resultats.append({"nom": "minuteur_pas_encore", "ok": int(k.expirees().get("resultat", {}).get("total", 9)) == 0})
	k.avance(70)
	resultats.append({"nom": "minuteur_expire", "ok": (k.expirees().get("resultat", {}).get("expirees", []) as Array).has("sync")})
	k.avance(-1)
	resultats.append({"nom": "avance_negative", "ok": not bool(k.avance(-1).get("ok", true))})
	k.programme("purge", 50)
	var v1: Dictionary = k.annule("purge")
	resultats.append({"nom": "annule", "ok": bool(v1.get("ok", false)) and not (k.expirees().get("resultat", {}).get("expirees", []) as Array).has("purge")})
	resultats.append({"nom": "minuteurs_dupliques", "ok": not bool(k.programme("sync", 10).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
