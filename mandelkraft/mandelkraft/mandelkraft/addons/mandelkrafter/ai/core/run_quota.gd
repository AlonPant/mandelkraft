class_name Runquotakit
extends RefCounted

# RunQuota : budget d operations. Consommation declaree unite
# par unite ou par lots ; refusee si le quota serait depasse ;
# remise a zero possible ; restant consultable a tout moment.

var _quota: int = 100
var _consomme: int = 0

func _init() -> void:
	pass

func configure(quota: int) -> Dictionary:
	if quota < 1 or quota > 100000:
		return {"ok": false, "resultat": {}, "error": "quota invalide : " + str(quota)}
	_quota = quota
	_consomme = 0
	return {"ok": true, "resultat": {"quota": quota}, "error": ""}

func consomme(n: int) -> Dictionary:
	if n < 1 or n > 10000:
		return {"ok": false, "resultat": {}, "error": "consommation invalide : " + str(n)}
	if _consomme + n > _quota:
		return {"ok": false, "resultat": {}, "error": "quota depasse : " + str(_consomme + n) + "/" + str(_quota)}
	_consomme += n
	return {"ok": true, "resultat": {"consomme": _consomme, "restant": _quota - _consomme}, "error": ""}

func restant() -> Dictionary:
	return {"ok": true, "resultat": {"quota": _quota, "consomme": _consomme, "restant": _quota - _consomme}, "error": ""}

func remise_zero() -> Dictionary:
	_consomme = 0
	return {"ok": true, "resultat": {"restant": _quota}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["configure(quota: int) -> Dictionary", "consomme(n: int) -> Dictionary", "restant() -> Dictionary", "remise_zero() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "runquotakit", "version": "1.3", "classe": "Runquotakit", "fichiers": ["addons/mandelkrafter/ai/core/run_quota.gd", "tests/run_quota_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: Runquotakit = Runquotakit.new()
	k.configure(100)
	var v1: Dictionary = k.consomme(30)
	resultats.append({"nom": "consomme", "ok": bool(v1.get("ok", false)) and int(v1.get("resultat", {}).get("consomme", 0)) == 30})
	resultats.append({"nom": "restant", "ok": int(k.restant().get("resultat", {}).get("restant", 0)) == 70})
	k.consomme(50)
	resultats.append({"nom": "depasse", "ok": not bool(k.consomme(30).get("ok", true))})
	resultats.append({"nom": "consommations_cumulees", "ok": int(k.restant().get("resultat", {}).get("consomme", 0)) == 80})
	k.remise_zero()
	resultats.append({"nom": "remise_zero", "ok": int(k.restant().get("resultat", {}).get("restant", 9)) == 100})
	resultats.append({"nom": "negative", "ok": not bool(k.consomme(-1).get("ok", true))})
	resultats.append({"nom": "quota_invalide", "ok": not bool(k.configure(0).get("ok", true)) and not bool(k.configure(200000).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
