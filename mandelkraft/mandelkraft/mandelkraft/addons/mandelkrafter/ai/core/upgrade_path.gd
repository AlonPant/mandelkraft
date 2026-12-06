class_name UpgradepathKit
extends RefCounted

# UpgradePath : chemin de mise a niveau. Versions nommees avec
# rang croissant et etape de migration ; le chemin de de vers
# vers liste les etapes des versions intermediaires ; un saut
# (version intermediaire absente) est refuse ; descendre n a
# pas de chemin. Plafond de versions.

const PLAFOND_VERSIONS: int = 20

var _versions: Dictionary = {}

func _init() -> void:
	pass

func version(nom: String, rang: int, etape: String) -> Dictionary:
	if nom.length() < 1 or nom.length() > 20:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if etape.length() < 1 or etape.length() > 100:
		return {"ok": false, "resultat": {}, "error": "etape invalide"}
	if _versions.has(nom):
		return {"ok": false, "resultat": {}, "error": "version double : " + nom}
	if _versions.size() >= PLAFOND_VERSIONS:
		return {"ok": false, "resultat": {}, "error": "plafond de versions atteint"}
	for v in _versions.keys():
		if int((_versions[v] as Dictionary).get("rang", 0)) == rang:
			return {"ok": false, "resultat": {}, "error": "rang deja pris : " + str(rang)}
	_versions[nom] = {"rang": rang, "etape": etape}
	return {"ok": true, "resultat": {"nom": nom, "rang": rang}, "error": ""}

func chemin(de: String, vers: String) -> Dictionary:
	if not _versions.has(de):
		return {"ok": false, "resultat": {}, "error": "version inconnue : " + de}
	if not _versions.has(vers):
		return {"ok": false, "resultat": {}, "error": "version inconnue : " + vers}
	var rang_de: int = int((_versions[de] as Dictionary).get("rang", 0))
	var rang_vers: int = int((_versions[vers] as Dictionary).get("rang", 0))
	if rang_vers <= rang_de:
		return {"ok": false, "resultat": {}, "error": "pas de chemin descendant"}
	var etapes: Array = []
	var rangs: Array = []
	var r: int = rang_de + 1
	while r <= rang_vers:
		rangs.append(r)
		r += 1
	for rang in rangs:
		var trouve: bool = false
		for nom in _versions.keys():
			var v: Dictionary = _versions[nom] as Dictionary
			if int(v.get("rang", 0)) == int(rang):
				etapes.append(str(nom) + " : " + str(v.get("etape", "")))
				trouve = true
		if not trouve:
			return {"ok": false, "resultat": {}, "error": "saut refuse : rang manquant " + str(rang)}
	return {"ok": true, "resultat": {"de": de, "vers": vers, "etapes": etapes}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["version(nom: String, rang: int, etape: String) -> Dictionary", "chemin(de: String, vers: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "upgradepathkit", "version": "1.3", "classe": "UpgradepathKit", "fichiers": ["addons/mandelkrafter/ai/core/upgrade_path.gd", "tests/upgrade_path_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: UpgradepathKit = UpgradepathKit.new()
	k.version("v1", 1, "base installee")
	var k_test: UpgradepathKit = UpgradepathKit.new()
	resultats.append({"nom": "version", "ok": bool(k_test.version("v1", 1, "base installee").get("ok", false))})
	k.version("v2", 2, "migration des donnees")
	k.version("v3", 3, "nouveau format")
	var c1: Dictionary = k.chemin("v1", "v2")
	resultats.append({"nom": "chemin_simple", "ok": (c1.get("resultat", {}).get("etapes", []) as Array).size() == 1})
	var c2: Dictionary = k.chemin("v1", "v3")
	resultats.append({"nom": "chemin_multi", "ok": (c2.get("resultat", {}).get("etapes", []) as Array).size() == 2 and str((c2.get("resultat", {}).get("etapes", []) as Array)[0]).begins_with("v2")})
	var k2: UpgradepathKit = UpgradepathKit.new()
	k2.version("v1", 1, "a")
	k2.version("v3", 3, "c")
	resultats.append({"nom": "saut_refuse", "ok": not bool(k2.chemin("v1", "v3").get("ok", true))})
	resultats.append({"nom": "descendant", "ok": not bool(k.chemin("v3", "v1").get("ok", true))})
	resultats.append({"nom": "inconnue", "ok": not bool(k.chemin("v1", "v99").get("ok", true))})
	resultats.append({"nom": "double", "ok": not bool(k.version("v1", 9, "x").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
