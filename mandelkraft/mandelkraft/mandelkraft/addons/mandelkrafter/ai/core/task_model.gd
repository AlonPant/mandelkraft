class_name TaskModelKit
extends RefCounted

# TaskModel : routage des taches vers les modeles locaux. Une
# table declaree (type de tache -> modele prefere + repli) ; a
# chaque routage, le modele prefere est choisi s'il est
# disponible, sinon le repli ; journal des choix plafonne.

const PLAFOND_TYPES: int = 32
const PLAFOND_JOURNAL: int = 100

var _table: Dictionary = {}
var _journal: Array = []

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(nom) != null

func set_route(type: String, modele: String, repli: String) -> Dictionary:
	if not _est_nom_valide(type) or not _est_nom_valide(modele) or not _est_nom_valide(repli):
		return {"ok": false, "resultat": {}, "error": "identifiants invalides"}
	if _table.size() >= PLAFOND_TYPES and not _table.has(type):
		return {"ok": false, "resultat": {}, "error": "plafond de types atteint"}
	_table[type] = {"modele": modele, "repli": repli}
	return {"ok": true, "resultat": {"type": type, "modele": modele, "repli": repli}, "error": ""}

func route(type: String, disponibles: Array) -> Dictionary:
	if not _table.has(type):
		return {"ok": false, "resultat": {}, "error": "type sans route : " + type}
	var t: Dictionary = _table[type] as Dictionary
	var prefere: String = t.get("modele", "") as String
	var repli: String = t.get("repli", "") as String
	var choix: String = ""
	var repli_utilise: bool = false
	if disponibles.has(prefere):
		choix = prefere
	elif disponibles.has(repli):
		choix = repli
		repli_utilise = true
	else:
		return {"ok": false, "resultat": {}, "error": "ni modele ni repli disponibles"}
	_journal.append({"type": type, "choix": choix, "repli": repli_utilise})
	while _journal.size() > PLAFOND_JOURNAL:
		_journal.pop_front()
	return {"ok": true, "resultat": {"choix": choix, "repli_utilise": repli_utilise}, "error": ""}

func journal() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _journal.size(), "lignes": _journal}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["set_route(type: String, modele: String, repli: String) -> Dictionary", "route(type: String, disponibles: Array) -> Dictionary", "journal() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "taskmodelkit", "version": "1.3", "classe": "TaskModelKit", "fichiers": ["addons/mandelkrafter/ai/core/task_model.gd", "tests/task_model_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var t: TaskModelKit = TaskModelKit.new()
	var v1: Dictionary = t.set_route("resume", "mini", "nano")
	resultats.append({"nom": "set_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = t.set_route("x invalide", "mini", "nano")
	resultats.append({"nom": "nom_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = t.route("inconnu", ["mini"])
	resultats.append({"nom": "type_inconnu_refuse", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = t.route("resume", ["mini", "nano"])
	var v4_res: Dictionary = v4.get("resultat", {}) as Dictionary
	resultats.append({"nom": "route_directe", "ok": (v4_res.get("choix", "") as String) == "mini" and not bool(v4_res.get("repli_utilise", true))})
	var v5: Dictionary = t.route("resume", ["nano"])
	var v5_res: Dictionary = v5.get("resultat", {}) as Dictionary
	resultats.append({"nom": "route_repli", "ok": (v5_res.get("choix", "") as String) == "nano" and bool(v5_res.get("repli_utilise", false))})
	var v6: Dictionary = t.route("resume", ["autre"])
	resultats.append({"nom": "rien_disponible_refuse", "ok": not bool(v6.get("ok", true))})
	resultats.append({"nom": "journal_ok", "ok": int(t.journal().get("resultat", {}).get("entrees", 0)) == 2})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
