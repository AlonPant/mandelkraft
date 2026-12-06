class_name AuditTrailKit
extends RefCounted

# AuditTrail : piste d audit des actions sensibles. Chaque
# evenement est horodate par une horloge interne (avancee a la
# main pour les tests), plafond circulaire, filtre par
# categorie, export texte.

const PLAFOND: int = 200

var _evenements: Array = []
var _maintenant: int = 1000

func _init() -> void:
	pass

func avancer(secondes: int) -> void:
	if secondes > 0:
		_maintenant += secondes

func evenement(categorie: String, message: String) -> Dictionary:
	if categorie.length() < 1:
		return {"ok": false, "resultat": {}, "error": "categorie vide"}
	if message.length() < 1:
		return {"ok": false, "resultat": {}, "error": "message vide"}
	_evenements.append({"quand": _maintenant, "categorie": categorie, "message": message})
	while _evenements.size() > PLAFOND:
		_evenements.pop_front()
	return {"ok": true, "resultat": {"quand": _maintenant, "total": _evenements.size()}, "error": ""}

func filtre(categorie: String) -> Dictionary:
	var selection: Array = []
	for e in _evenements:
		var ev: Dictionary = e as Dictionary
		if str(ev.get("categorie", "")) == categorie:
			selection.append(ev)
	return {"ok": true, "resultat": {"entrees": selection.size(), "lignes": selection}, "error": ""}

func export() -> Dictionary:
	var lignes: Array = []
	for e in _evenements:
		var ev: Dictionary = e as Dictionary
		lignes.append(str(ev.get("quand", 0)) + " [" + str(ev.get("categorie", "")) + "] " + str(ev.get("message", "")))
	return {"ok": true, "resultat": {"texte": "\n".join(lignes)}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["avancer(secondes: int) -> void", "evenement(categorie: String, message: String) -> Dictionary", "filtre(categorie: String) -> Dictionary", "export() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "audittrailkit", "version": "1.3", "classe": "AuditTrailKit", "fichiers": ["addons/mandelkrafter/ai/core/audit_trail.gd", "tests/audit_trail_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var a: AuditTrailKit = AuditTrailKit.new()
	var v1: Dictionary = a.evenement("ecriture", "fichier x")
	resultats.append({"nom": "evenement_ok", "ok": bool(v1.get("ok", false)) and int(v1.get("resultat", {}).get("quand", 0)) == 1000})
	a.avancer(10)
	var v2: Dictionary = a.evenement("lecture", "fichier y")
	resultats.append({"nom": "horodatage", "ok": int(v2.get("resultat", {}).get("quand", 0)) == 1010})
	var v3: Dictionary = a.filtre("ecriture")
	resultats.append({"nom": "filtre_categorie", "ok": int(v3.get("resultat", {}).get("entrees", 0)) == 1})
	var v4: Dictionary = a.export()
	var texte: String = v4.get("resultat", {}).get("texte", "") as String
	resultats.append({"nom": "export", "ok": texte.find("[ecriture]") >= 0 and texte.find("[lecture]") >= 0})
	var p: AuditTrailKit = AuditTrailKit.new()
	for i in range(205):
		p.evenement("boucle", "e" + str(i))
	resultats.append({"nom": "plafond", "ok": int(p.filtre("boucle").get("resultat", {}).get("entrees", 0)) == 200})
	resultats.append({"nom": "categorie_vide", "ok": not bool(a.evenement("", "x").get("ok", true))})
	resultats.append({"nom": "message_vide", "ok": not bool(a.evenement("ecriture", "").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
