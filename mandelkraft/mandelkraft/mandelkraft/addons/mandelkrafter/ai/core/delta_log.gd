class_name DeltalogKit
extends RefCounted

# DeltaLog : journal de deltas. Chaque delta note une cle, la
# valeur avant et la valeur apres. Rejouer les deltas depuis un
# etat initial reconstruit l etat final ; un retour de N pas
# restaure l etat d avant les N derniers deltas. Plafond de
# journal.

const PLAFOND: int = 100

var _deltas: Array = []

func _init() -> void:
	pass

func applique(etat: Dictionary, cle: String, valeur: String) -> Dictionary:
	if cle.length() < 1:
		return {"ok": false, "resultat": {}, "error": "cle vide"}
	var avant: String = str(etat.get(cle, ""))
	_deltas.append({"cle": cle, "avant": avant, "apres": valeur})
	while _deltas.size() > PLAFOND:
		_deltas.pop_front()
	etat[cle] = valeur
	return {"ok": true, "resultat": {"cle": cle, "avant": avant, "apres": valeur, "journal": _deltas.size()}, "error": ""}

func rejoue(etat: Dictionary, depuis_delta: int = 0) -> Dictionary:
	if depuis_delta < 0 or depuis_delta > _deltas.size():
		return {"ok": false, "resultat": {}, "error": "index de delta invalide"}
	var i: int = depuis_delta
	while i < _deltas.size():
		var delta: Dictionary = _deltas[i] as Dictionary
		etat[str(delta.get("cle", ""))] = str(delta.get("apres", ""))
		i += 1
	return {"ok": true, "resultat": {"etat": etat, "rejoues": _deltas.size() - depuis_delta}, "error": ""}

func retour(etat: Dictionary, pas: int) -> Dictionary:
	if pas < 1 or pas > _deltas.size():
		return {"ok": false, "resultat": {}, "error": "nombre de pas invalide"}
	var i: int = 0
	while i < pas:
		var delta: Dictionary = _deltas[_deltas.size() - 1 - i] as Dictionary
		var cle: String = str(delta.get("cle", ""))
		var avant: String = str(delta.get("avant", ""))
		if avant == "" and etat.has(cle) and str(delta.get("apres", "")) == str(etat.get(cle, "")):
			etat.erase(cle)
		else:
			etat[cle] = avant
		i += 1
	var restants: Array = []
	var garde: int = _deltas.size() - pas
	var j: int = 0
	while j < garde:
		restants.append(_deltas[j])
		j += 1
	_deltas = restants
	return {"ok": true, "resultat": {"etat": etat, "annules": pas, "journal": _deltas.size()}, "error": ""}

func journal() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _deltas.size(), "lignes": _deltas}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["applique(etat: Dictionary, cle: String, valeur: String) -> Dictionary", "rejoue(etat: Dictionary, depuis_delta: int = 0) -> Dictionary", "retour(etat: Dictionary, pas: int) -> Dictionary", "journal() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "deltalogkit", "version": "1.3", "classe": "DeltalogKit", "fichiers": ["addons/mandelkrafter/ai/core/delta_log.gd", "tests/delta_log_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: DeltalogKit = DeltalogKit.new()
	var etat: Dictionary = {"a": "1"}
	var v1: Dictionary = k.applique(etat, "a", "2")
	resultats.append({"nom": "delta_ok", "ok": bool(v1.get("ok", false)) and str(v1.get("resultat", {}).get("avant", "")) == "1" and str(etat.get("a", "")) == "2"})
	var v2: Dictionary = k.applique(etat, "b", "x")
	resultats.append({"nom": "ajout", "ok": bool(v2.get("ok", false)) and str((v2.get("resultat", {}).get("avant", "y") as String)) == "" and str(etat.get("b", "")) == "x"})
	resultats.append({"nom": "valeur_avant", "ok": int(k.journal().get("resultat", {}).get("entrees", 0)) == 2})
	var etat2: Dictionary = {"a": "0", "b": "0"}
	var v3: Dictionary = k.rejoue(etat2, 0)
	var etat3: Dictionary = v3.get("resultat", {}).get("etat", {}) as Dictionary
	resultats.append({"nom": "rejoue", "ok": str(etat3.get("a", "")) == "2" and str(etat3.get("b", "")) == "x"})
	var etat4: Dictionary = {"a": "2", "b": "x"}
	var v4: Dictionary = k.retour(etat4, 1)
	var etat5: Dictionary = v4.get("resultat", {}).get("etat", {}) as Dictionary
	resultats.append({"nom": "retour_arriere", "ok": str(etat5.get("b", "")) == "" and int(v4.get("resultat", {}).get("journal", 0)) == 1})
	var p: DeltalogKit = DeltalogKit.new()
	var gros: Dictionary = {}
	for i in range(105):
		p.applique(gros, "cle" + str(i), "v")
	resultats.append({"nom": "plafond", "ok": int(p.journal().get("resultat", {}).get("entrees", 0)) == 100})
	resultats.append({"nom": "cle_vide", "ok": not bool(k.applique(etat, "", "v").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
