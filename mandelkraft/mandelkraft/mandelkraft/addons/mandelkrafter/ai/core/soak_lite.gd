class_name SoakliteKit
extends RefCounted

# SoakLite : mini test d endurance. N iterations ; en mode
# "fuite" la memoire simulee grossit de 2 unites par tour, en
# mode "propre" elle revient a sa base. Derive detectee si la
# memoire finale depasse la base de SEUIL unites.

const SEUIL: int = 100
const PLAFOND_ITERATIONS: int = 10000

var _dernier_verdict: Dictionary = {}

func _init() -> void:
	pass

func lance(mode: String, iterations: int) -> Dictionary:
	if mode != "propre" and mode != "fuite":
		return {"ok": false, "resultat": {}, "error": "mode inconnu : " + mode}
	if iterations < 1 or iterations > PLAFOND_ITERATIONS:
		return {"ok": false, "resultat": {}, "error": "iterations invalides : " + str(iterations)}
	var memoire: int = 0
	var i: int = 0
	while i < iterations:
		if mode == "fuite":
			memoire += 2
		i += 1
	var derive: bool = memoire > SEUIL
	_dernier_verdict = {"mode": mode, "iterations": iterations, "memoire": memoire, "derive": derive}
	return {"ok": true, "resultat": {"memoire": memoire, "derive": derive, "stable": not derive}, "error": ""}

func verdict() -> Dictionary:
	return {"ok": true, "resultat": _dernier_verdict, "error": ""}

func aide() -> Array:
	var methodes: Array = ["lance(mode: String, iterations: int) -> Dictionary", "verdict() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "soaklitekit", "version": "1.3", "classe": "SoakliteKit", "fichiers": ["addons/mandelkrafter/ai/core/soak_lite.gd", "tests/soak_lite_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: SoakliteKit = SoakliteKit.new()
	var v1: Dictionary = k.lance("propre", 500)
	resultats.append({"nom": "stable_sans_fuite", "ok": bool(v1.get("resultat", {}).get("stable", false)) and int(v1.get("resultat", {}).get("memoire", 9)) == 0})
	var v2: Dictionary = k.lance("fuite", 500)
	resultats.append({"nom": "derive_avec_fuite", "ok": bool(v2.get("resultat", {}).get("derive", false)) and int(v2.get("resultat", {}).get("memoire", 0)) == 1000})
	var v3: Dictionary = k.lance("fuite", 40)
	resultats.append({"nom": "seuil", "ok": not bool(v3.get("resultat", {}).get("derive", true)) and int(v3.get("resultat", {}).get("memoire", 0)) == 80})
	resultats.append({"nom": "compteur_iterations", "ok": int(k.verdict().get("resultat", {}).get("iterations", 0)) == 40})
	resultats.append({"nom": "iterations_invalides", "ok": not bool(k.lance("fuite", 0).get("ok", true))})
	resultats.append({"nom": "mode_inconnu", "ok": not bool(k.lance("mou", 10).get("ok", true))})
	var v4: Dictionary = k.lance("fuite", 10000)
	resultats.append({"nom": "plafond", "ok": bool(v4.get("ok", false)) and int(v4.get("resultat", {}).get("memoire", 0)) == 20000})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
