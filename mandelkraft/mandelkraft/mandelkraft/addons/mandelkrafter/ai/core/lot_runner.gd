class_name LotrunnerKit
extends RefCounted

# LotRunner : executeur de lots. Une action injectable (objet
# avec la methode executer(nom) -> bool) traite chaque tache du
# lot. Mode strict : arret a la premiere erreur. Rapport du
# dernier lot : total, succes, echecs, arret.

const PLAFOND_LOT: int = 50

var _rapport: Dictionary = {}

func _init() -> void:
	pass

func execute(lot: Array, action: Object, strict: bool) -> Dictionary:
	if lot.size() < 1:
		return {"ok": false, "resultat": {}, "error": "lot vide"}
	if lot.size() > PLAFOND_LOT:
		return {"ok": false, "resultat": {}, "error": "plafond de lot : " + str(lot.size())}
	if action == null or not action.has_method("executer"):
		return {"ok": false, "resultat": {}, "error": "action injectee invalide"}
	var succes: int = 0
	var echecs: int = 0
	var arret: bool = false
	var i: int = 0
	while i < lot.size():
		var nom: String = str(lot[i])
		var reussi: bool = bool(action.executer(nom))
		if reussi:
			succes += 1
		else:
			echecs += 1
			if strict:
				arret = true
				break
		i += 1
	_rapport = {"total": lot.size(), "succes": succes, "echecs": echecs, "arret": arret}
	return {"ok": true, "resultat": _rapport, "error": ""}

func rapport() -> Dictionary:
	return {"ok": true, "resultat": _rapport, "error": ""}

func aide() -> Array:
	var methodes: Array = ["execute(lot: Array, action: Object, strict: bool) -> Dictionary", "rapport() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "lotrunnerkit", "version": "1.3", "classe": "LotrunnerKit", "fichiers": ["addons/mandelkrafter/ai/core/lot_runner.gd", "tests/lot_runner_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: LotrunnerKit = LotrunnerKit.new()
	var action_tout_ok: LotAction = LotAction.new(true)
	var v1: Dictionary = k.execute(["a", "b", "c"], action_tout_ok, false)
	resultats.append({"nom": "lot_simple", "ok": bool(v1.get("ok", false)) and int(v1.get("resultat", {}).get("succes", 0)) == 3})
	var action_mitige: LotAction = LotAction.new(false)
	var v2: Dictionary = k.execute(["a", "b", "c"], action_mitige, false)
	resultats.append({"nom": "lots_avec_echec", "ok": int(v2.get("resultat", {}).get("succes", 9)) == 2 and int(v2.get("resultat", {}).get("echecs", 9)) == 1})
	var v3: Dictionary = k.execute(["a", "b", "c"], action_mitige, true)
	resultats.append({"nom": "strict_arret", "ok": bool(v3.get("resultat", {}).get("arret", false)) and int(v3.get("resultat", {}).get("succes", 9)) == 1})
	resultats.append({"nom": "rapport", "ok": int(k.rapport().get("resultat", {}).get("echecs", 9)) == 1})
	resultats.append({"nom": "lot_vide", "ok": not bool(k.execute([], action_tout_ok, false).get("ok", true))})
	resultats.append({"nom": "action_injectee", "ok": not bool(k.execute(["a"], null, false).get("ok", true))})
	var gros: Array = []
	var i: int = 0
	while i <= PLAFOND_LOT:
		gros.append("t" + str(i))
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(k.execute(gros, action_tout_ok, false).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}

class LotAction:
	extends RefCounted

	var _mode: bool

	func _init(tout_ok: bool) -> void:
		_mode = tout_ok

	func executer(nom: String) -> bool:
		if _mode:
			return true
		return nom != "b"
