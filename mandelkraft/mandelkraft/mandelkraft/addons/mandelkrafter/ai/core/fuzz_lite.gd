class_name FuzzliteKit
extends RefCounted

# FuzzLite : mini fuzzing deterministe. Entrees hostiles tirees
# d une graine : chaine longue, caracteres speciaux, chaine vide,
# entier extreme. La cible est un comportement declare :
# "tolerant" accepte tout, "strict" refuse les entrees de plus de
# 100 caracteres, vides ou avec un entier extreme. Les echecs
# sont enregistres avec l entree fautive (tronquee).

const PLAFOND_ECHECS: int = 50
const ENTREES_PAR_TOUR: int = 4

var _graine: int
var _rechecs: Array = []

func _init(graine: int = 1) -> void:
	_graine = graine

func _suivant() -> int:
	_graine = (_graine * 1103515245 + 12345) % 2147483648
	return _graine

func _entree_hostile(index: int) -> Array:
	var classe: int = index % ENTREES_PAR_TOUR
	if classe == 0:
		var longue: String = ""
		var i: int = 0
		while i < 200:
			longue += "x"
			i += 1
		return [longue, 0]
	if classe == 1:
		return ["<>{}|;!*", 0]
	if classe == 2:
		return ["", 0]
	return ["normal", 2147483647]

func _cible_accepte(mode: String, entree: String, nombre: int) -> bool:
	if mode == "tolerant":
		return true
	if entree.length() > 100 or entree.length() == 0 or nombre > 1000:
		return false
	return true

func lance(mode: String, iterations: int) -> Dictionary:
	if mode != "tolerant" and mode != "strict":
		return {"ok": false, "resultat": {}, "error": "mode inconnu : " + mode}
	if iterations < 1 or iterations > 100:
		return {"ok": false, "resultat": {}, "error": "iterations invalides : " + str(iterations)}
	var i: int = 0
	var echecs: int = 0
	while i < iterations:
		var entree: Array = _entree_hostile(_suivant() % 1000)
		var texte: String = str(entree[0])
		var nombre: int = int(entree[1])
		if not _cible_accepte(mode, texte, nombre):
			echecs += 1
			if _rechecs.size() < PLAFOND_ECHECS:
				var extrait: String = texte
				if extrait.length() > 20:
					extrait = extrait.substr(0, 20)
				_rechecs.append({"iteration": i, "entree": extrait, "nombre": nombre})
		i += 1
	return {"ok": true, "resultat": {"iterations": iterations, "echecs": echecs}, "error": ""}

func rechecs() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _rechecs.size(), "lignes": _rechecs}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["lance(mode: String, iterations: int) -> Dictionary", "rechecs() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "fuzzlitekit", "version": "1.3", "classe": "FuzzliteKit", "fichiers": ["addons/mandelkrafter/ai/core/fuzz_lite.gd", "tests/fuzz_lite_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: FuzzliteKit = FuzzliteKit.new(7)
	var v1: Dictionary = k.lance("tolerant", 40)
	resultats.append({"nom": "cible_tolerante", "ok": bool(v1.get("ok", false)) and int(v1.get("resultat", {}).get("echecs", 1)) == 0})
	var v2: Dictionary = k.lance("strict", 40)
	resultats.append({"nom": "cible_stricte", "ok": int(v2.get("resultat", {}).get("echecs", 0)) > 0})
	var trouve_vide: bool = false
	for e in k.rechecs().get("resultat", {}).get("lignes", []) as Array:
		if (e as Dictionary).get("entree", "") == "":
			trouve_vide = true
	resultats.append({"nom": "entree_vide", "ok": trouve_vide})
	var trouve_longue: bool = false
	for e in k.rechecs().get("resultat", {}).get("lignes", []) as Array:
		if (e as Dictionary).get("entree", "").find("x") >= 0:
			trouve_longue = true
	resultats.append({"nom": "chaine_longue", "ok": trouve_longue})
	var trouve_extreme: bool = false
	for e in k.rechecs().get("resultat", {}).get("lignes", []) as Array:
		if int((e as Dictionary).get("nombre", 0)) == 2147483647:
			trouve_extreme = true
	resultats.append({"nom": "entier_extreme", "ok": trouve_extreme})
	resultats.append({"nom": "echecs_enregistres", "ok": int(k.rechecs().get("resultat", {}).get("entrees", 0)) <= 50})
	resultats.append({"nom": "iterations_invalides", "ok": not bool(k.lance("strict", 0).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
