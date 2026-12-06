class_name ConsentKit
extends RefCounted

# Consent : consentements par domaine d action. Un accord porte
# sur un domaine et une duree ; il expire selon une horloge
# interne (avancee a la main pour les tests). Retrait immediat
# possible. Les domaines sont independants.

const PLAFOND: int = 100

var _accords: Dictionary = {}
var _maintenant: int = 0

func _init() -> void:
	pass

func avancer(secondes: int) -> void:
	if secondes > 0:
		_maintenant += secondes

func _est_domaine_valide(domaine: String) -> bool:
	if domaine.length() < 1 or domaine.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(domaine) != null

func accorde(domaine: String, duree: int) -> Dictionary:
	if not _est_domaine_valide(domaine):
		return {"ok": false, "resultat": {}, "error": "domaine invalide : " + domaine}
	if duree <= 0:
		return {"ok": false, "resultat": {}, "error": "duree invalide : " + str(duree)}
	if _accords.size() >= PLAFOND and not _accords.has(domaine):
		return {"ok": false, "resultat": {}, "error": "plafond atteint"}
	_accords[domaine] = {"depuis": _maintenant, "jusqu_a": _maintenant + duree}
	return {"ok": true, "resultat": {"domaine": domaine, "jusqu_a": _maintenant + duree}, "error": ""}

func retire(domaine: String) -> Dictionary:
	if not _accords.has(domaine):
		return {"ok": false, "resultat": {}, "error": "aucun accord : " + domaine}
	_accords.erase(domaine)
	return {"ok": true, "resultat": {"domaine": domaine}, "error": ""}

func verifie(domaine: String) -> Dictionary:
	if not _accords.has(domaine):
		return {"ok": true, "resultat": {"accorde": false, "motif": "absent"}, "error": ""}
	var accord: Dictionary = _accords[domaine] as Dictionary
	if _maintenant >= int(accord.get("jusqu_a", 0)):
		_accords.erase(domaine)
		return {"ok": true, "resultat": {"accorde": false, "motif": "expire"}, "error": ""}
	return {"ok": true, "resultat": {"accorde": true, "motif": ""}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["avancer(secondes: int) -> void", "accorde(domaine: String, duree: int) -> Dictionary", "retire(domaine: String) -> Dictionary", "verifie(domaine: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "consentkit", "version": "1.3", "classe": "ConsentKit", "fichiers": ["addons/mandelkrafter/ai/core/consent.gd", "tests/consent_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var c: ConsentKit = ConsentKit.new()
	var v1: Dictionary = c.accorde("fichiers", 100)
	resultats.append({"nom": "demande_accorde", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = c.verifie("fichiers")
	resultats.append({"nom": "verifie_accorde", "ok": bool(v2.get("resultat", {}).get("accorde", false))})
	var v3: Dictionary = c.verifie("reseau")
	resultats.append({"nom": "verifie_refuse", "ok": not bool(v3.get("resultat", {}).get("accorde", true))})
	c.retire("fichiers")
	var v4: Dictionary = c.verifie("fichiers")
	resultats.append({"nom": "retire", "ok": not bool(v4.get("resultat", {}).get("accorde", true))})
	var d: ConsentKit = ConsentKit.new()
	d.accorde("fichiers", 10)
	d.avancer(10)
	var v5: Dictionary = d.verifie("fichiers")
	resultats.append({"nom": "expire", "ok": not bool(v5.get("resultat", {}).get("accorde", true)) and (v5.get("resultat", {}).get("motif", "") as String) == "expire"})
	var e: ConsentKit = ConsentKit.new()
	e.accorde("fichiers", 100)
	e.accorde("reseau", 100)
	e.retire("fichiers")
	var v6: Dictionary = e.verifie("reseau")
	resultats.append({"nom": "domaines_separes", "ok": bool(v6.get("resultat", {}).get("accorde", false))})
	var v7: Dictionary = e.accorde("fichiers", -5)
	resultats.append({"nom": "duree_invalide", "ok": not bool(v7.get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
