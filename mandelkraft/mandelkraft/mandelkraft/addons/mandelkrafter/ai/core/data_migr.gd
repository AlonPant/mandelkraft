class_name DatamigrKit
extends RefCounted

# DataMigr : migration par etapes declarees. Chaque etape est
# {"action": "renomme"|"defaut"|"supprime", "champ": ..., "vers":
# ..., "valeur": ...}. Le plan joue dans l ordre sur chaque
# enregistrement, bilan comptable par etape.

const PLAFOND: int = 500

var _plan: Array = []
var _bilan: Array = []

func _init(plan: Array = []) -> void:
	for e in plan:
		_plan.append(e as Dictionary)

func _applique_etape(enregistrement: Dictionary, etape: Dictionary) -> Dictionary:
	var action: String = str(etape.get("action", ""))
	var champ: String = str(etape.get("champ", ""))
	var sortie: Dictionary = enregistrement.duplicate(true)
	if action == "renomme":
		if sortie.has(champ):
			sortie[str(etape.get("vers", ""))] = sortie[champ]
			sortie.erase(champ)
	elif action == "defaut":
		if not sortie.has(champ):
			sortie[champ] = etape.get("valeur", "")
	elif action == "supprime":
		sortie.erase(champ)
	return sortie

func joue(enregistrements: Array) -> Dictionary:
	if enregistrements.is_empty():
		return {"ok": false, "resultat": {}, "error": "aucun enregistrement"}
	if _plan.is_empty():
		return {"ok": false, "resultat": {}, "error": "plan vide"}
	if enregistrements.size() > PLAFOND:
		return {"ok": false, "resultat": {}, "error": "plafond d enregistrements depasse"}
	_bilan = []
	var i: int = 0
	for etape in _plan:
		_bilan.append({"etape": i, "action": str((etape as Dictionary).get("action", "")), "passes": enregistrements.size()})
		i += 1
	var sorties: Array = []
	for e in enregistrements:
		var courant: Dictionary = e as Dictionary
		for etape in _plan:
			courant = _applique_etape(courant, etape as Dictionary)
		sorties.append(courant)
	return {"ok": true, "resultat": {"sorties": sorties, "total": sorties.size()}, "error": ""}

func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"etapes": _bilan}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["joue(enregistrements: Array) -> Dictionary", "bilan() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "datamigrkit", "version": "1.3", "classe": "DatamigrKit", "fichiers": ["addons/mandelkrafter/ai/core/data_migr.gd", "tests/data_migr_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var plan: Array = [
		{"action": "renomme", "champ": "nom", "vers": "identite"},
		{"action": "defaut", "champ": "statut", "valeur": "nouveau"},
		{"action": "supprime", "champ": "vieux"}
	]
	var k: DatamigrKit = DatamigrKit.new(plan)
	var v1: Dictionary = k.joue([{"nom": "alice", "vieux": true}])
	var sorties: Array = v1.get("resultat", {}).get("sorties", []) as Array
	var sortie: Dictionary = sorties[0] as Dictionary
	resultats.append({"nom": "renomme_champ", "ok": sortie.has("identite") and not sortie.has("nom")})
	resultats.append({"nom": "valeur_defaut", "ok": str(sortie.get("statut", "")) == "nouveau"})
	resultats.append({"nom": "supprime_champ", "ok": not sortie.has("vieux")})
	var v2: Dictionary = k.joue([{"nom": "a", "vieux": 1}, {"nom": "b", "vieux": 2}])
	resultats.append({"nom": "ordre_etapes", "ok": int(v2.get("resultat", {}).get("total", 0)) == 2 and int((v2.get("resultat", {}).get("sorties", [])[0] as Dictionary).get("vieux", 9)) == 1})
	var sortie2: Dictionary = (v2.get("resultat", {}).get("sorties", [])[1] as Dictionary)
	resultats.append({"nom": "enregistrement_vide", "ok": str(sortie2.get("statut", "")) == "nouveau"})
	resultats.append({"nom": "bilan", "ok": int(k.bilan().get("resultat", {}).get("etapes", []).size()) == 3})
	var vide: DatamigrKit = DatamigrKit.new()
	resultats.append({"nom": "plan_vide", "ok": not bool(vide.joue([{"a": 1}]).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
