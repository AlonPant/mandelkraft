class_name Retryplankit
extends RefCounted

# RetryPlan : plan de retents. Delai apres N echecs : mode
# lineaire (base * N) ou exponentiel (base * 2^(N-1)), plafonne
# par PLAFOND_DELAI. Au dela du nombre max d essais, delai 0
# (on abandonne). Plafond de delai, plan invalide refuse.

const PLAFOND_DELAI: int = 3600
const MAX_ESSAIS: int = 5

var _mode: String = "lineaire"
var _base: int = 10

func _init() -> void:
	pass

func configure(mode: String, base: int) -> Dictionary:
	if mode != "lineaire" and mode != "exponentiel":
		return {"ok": false, "resultat": {}, "error": "plan invalide : " + mode}
	if base < 1 or base > 600:
		return {"ok": false, "resultat": {}, "error": "base invalide : " + str(base)}
	_mode = mode
	_base = base
	return {"ok": true, "resultat": {"mode": mode, "base": base}, "error": ""}

func delai(echecs: int) -> Dictionary:
	if echecs < 0:
		return {"ok": false, "resultat": {}, "error": "echecs negatifs"}
	if echecs >= MAX_ESSAIS:
		return {"ok": true, "resultat": {"delai": 0, "abandon": true}, "error": ""}
	var d: int = 0
	if _mode == "lineaire":
		d = _base * (echecs + 1)
	else:
		d = _base
		var i: int = 0
		while i < echecs:
			d = d * 2
			i += 1
	if d > PLAFOND_DELAI:
		d = PLAFOND_DELAI
	return {"ok": true, "resultat": {"delai": d, "abandon": false}, "error": ""}

func plan() -> Dictionary:
	var delais: Array = []
	var i: int = 0
	while i < MAX_ESSAIS:
		delais.append(int(delai(i).get("resultat", {}).get("delai", 0)))
		i += 1
	return {"ok": true, "resultat": {"mode": _mode, "base": _base, "delais": delais}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["configure(mode: String, base: int) -> Dictionary", "delai(echecs: int) -> Dictionary", "plan() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "retryplankit", "version": "1.3", "classe": "Retryplankit", "fichiers": ["addons/mandelkrafter/ai/core/retry_plan.gd", "tests/retry_plan_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var lin: Retryplankit = Retryplankit.new()
	lin.configure("lineaire", 10)
	resultats.append({"nom": "lineaire", "ok": int(lin.delai(0).get("resultat", {}).get("delai", 0)) == 10 and int(lin.delai(2).get("resultat", {}).get("delai", 0)) == 30})
	var exp: Retryplankit = Retryplankit.new()
	exp.configure("exponentiel", 10)
	resultats.append({"nom": "exponentiel", "ok": int(exp.delai(0).get("resultat", {}).get("delai", 0)) == 10 and int(exp.delai(3).get("resultat", {}).get("delai", 0)) == 80})
	var grand: Retryplankit = Retryplankit.new()
	grand.configure("exponentiel", 600)
	resultats.append({"nom": "plafond_delai", "ok": int(grand.delai(4).get("resultat", {}).get("delai", 0)) == 3600})
	resultats.append({"nom": "max_echecs", "ok": bool(lin.delai(5).get("resultat", {}).get("abandon", false)) and int(lin.delai(5).get("resultat", {}).get("delai", 9)) == 0})
	resultats.append({"nom": "echecs_zero", "ok": int(lin.delai(0).get("resultat", {}).get("delai", 0)) == 10})
	resultats.append({"nom": "plan_invalide", "ok": not bool(lin.configure("au_pif", 10).get("ok", true)) and not bool(lin.configure("lineaire", 0).get("ok", true))})
	var p: Dictionary = lin.plan().get("resultat", {})
	resultats.append({"nom": "plan_complet", "ok": (p.get("delais", []) as Array).size() == MAX_ESSAIS and int((p.get("delais", []) as Array)[4]) == 0})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
