class_name ChecklistKit
extends RefCounted

# Checklist : liste de verification. Items nommes ajoutes non
# coches ; coche / decoche ; progression = cochees sur total ;
# tout coche = liste terminee. Item inconnu refuse, plafond.

const PLAFOND_ITEMS: int = 50

var _items: Dictionary = {}

func _init() -> void:
	pass

func ajoute(item: String) -> Dictionary:
	if item.length() < 1 or item.length() > 60:
		return {"ok": false, "resultat": {}, "error": "item invalide : " + item}
	if _items.has(item):
		return {"ok": false, "resultat": {}, "error": "item double : " + item}
	if _items.size() >= PLAFOND_ITEMS:
		return {"ok": false, "resultat": {}, "error": "plafond d items atteint"}
	_items[item] = false
	return {"ok": true, "resultat": {"item": item}, "error": ""}

func coche(item: String, valeur: bool) -> Dictionary:
	if not _items.has(item):
		return {"ok": false, "resultat": {}, "error": "item inconnu : " + item}
	_items[item] = valeur
	return {"ok": true, "resultat": {"item": item, "coche": valeur}, "error": ""}

func progression() -> Dictionary:
	var cochees: int = 0
	for item in _items.keys():
		if bool(_items[item]):
			cochees += 1
	var total: int = _items.size()
	var pourcent: int = 0
	if total > 0:
		pourcent = int(cochees * 100 / total)
	return {"ok": true, "resultat": {"cochees": cochees, "total": total, "pourcent": pourcent, "termine": cochees == total and total > 0}, "error": ""}

func liste() -> Dictionary:
	var non_coches: Array = []
	for item in _items.keys():
		if not bool(_items[item]):
			non_coches.append(str(item))
	return {"ok": true, "resultat": {"non_coches": non_coches}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(item: String) -> Dictionary", "coche(item: String, valeur: bool) -> Dictionary", "progression() -> Dictionary", "liste() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "checklistkit", "version": "1.3", "classe": "ChecklistKit", "fichiers": ["addons/mandelkrafter/ai/core/checklist.gd", "tests/checklist_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ChecklistKit = ChecklistKit.new()
	k.ajoute("a")
	resultats.append({"nom": "ajoute", "ok": int(k.progression().get("resultat", {}).get("total", 0)) == 1})
	k.coche("a", true)
	resultats.append({"nom": "coche", "ok": int(k.progression().get("resultat", {}).get("cochees", 0)) == 1})
	k.coche("a", false)
	resultats.append({"nom": "decoche", "ok": int(k.progression().get("resultat", {}).get("cochees", 9)) == 0})
	k.ajoute("b")
	k.coche("a", true)
	k.coche("b", true)
	resultats.append({"nom": "tout_coche", "ok": bool(k.progression().get("resultat", {}).get("termine", false)) and int(k.progression().get("resultat", {}).get("pourcent", 0)) == 100})
	resultats.append({"nom": "inconnu", "ok": not bool(k.coche("fantome", true).get("ok", true))})
	resultats.append({"nom": "double", "ok": not bool(k.ajoute("a").get("ok", true))})
	var gros: ChecklistKit = ChecklistKit.new()
	var i: int = 0
	while i < 50:
		gros.ajoute("i" + str(i))
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.ajoute("de_trop").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
