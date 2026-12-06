class_name AllowlistKit
extends RefCounted

# AllowList : liste blanche de noms. Verification exacte ou par
# prefixe. Plafond d entrees, noms invalides et doublons refuses.

const PLAFOND: int = 200

var _entrees: Array = []

func _init(entrees: Array = []) -> void:
	for e in entrees:
		ajoute(str(e))

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 64:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_./-]+$")
	return regex.search(nom) != null

func ajoute(nom: String) -> Dictionary:
	if not _est_nom_valide(nom):
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if _entrees.find(nom) >= 0:
		return {"ok": false, "resultat": {}, "error": "deja present : " + nom}
	if _entrees.size() >= PLAFOND:
		return {"ok": false, "resultat": {}, "error": "plafond atteint"}
	_entrees.append(nom)
	return {"ok": true, "resultat": {"taille": _entrees.size()}, "error": ""}

func retire(nom: String) -> Dictionary:
	var i: int = _entrees.find(nom)
	if i < 0:
		return {"ok": false, "resultat": {}, "error": "absent : " + nom}
	_entrees.remove_at(i)
	return {"ok": true, "resultat": {"taille": _entrees.size()}, "error": ""}

func verifie(nom: String, prefixe: bool = false) -> Dictionary:
	if _entrees.find(nom) >= 0:
		return {"ok": true, "resultat": {"autorise": true, "motif": "exact"}, "error": ""}
	if prefixe:
		for e in _entrees:
			if nom.begins_with(str(e)):
				return {"ok": true, "resultat": {"autorise": true, "motif": "prefixe"}, "error": ""}
	return {"ok": true, "resultat": {"autorise": false, "motif": "absent"}, "error": ""}

func entrees() -> Dictionary:
	return {"ok": true, "resultat": {"taille": _entrees.size(), "noms": _entrees}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(nom: String) -> Dictionary", "retire(nom: String) -> Dictionary", "verifie(nom: String, prefixe: bool = false) -> Dictionary", "entrees() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "allowlistkit", "version": "1.3", "classe": "AllowlistKit", "fichiers": ["addons/mandelkrafter/ai/core/allowlist.gd", "tests/allowlist_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var a: AllowlistKit = AllowlistKit.new()
	a.ajoute("git")
	a.ajoute("git/status")
	var v1: Dictionary = a.verifie("git")
	resultats.append({"nom": "ajoute_verifie", "ok": bool(v1.get("resultat", {}).get("autorise", false))})
	var v2: Dictionary = a.verifie("curl")
	resultats.append({"nom": "absent", "ok": not bool(v2.get("resultat", {}).get("autorise", true))})
	var v3: Dictionary = a.verifie("git/push", true)
	resultats.append({"nom": "prefixe", "ok": bool(v3.get("resultat", {}).get("autorise", false)) and (v3.get("resultat", {}).get("motif", "") as String) == "prefixe"})
	var v4: Dictionary = a.retire("git")
	resultats.append({"nom": "retire", "ok": bool(v4.get("ok", false)) and int(v4.get("resultat", {}).get("taille", 9)) == 1})
	var v5: Dictionary = a.ajoute("git/status")
	resultats.append({"nom": "doublon", "ok": not bool(v5.get("ok", true))})
	var v6: Dictionary = a.ajoute("mauvais nom!")
	resultats.append({"nom": "nom_invalide", "ok": not bool(v6.get("ok", true))})
	var p: AllowlistKit = AllowlistKit.new()
	var plein: bool = false
	for i in range(201):
		var v: Dictionary = p.ajoute("out_" + str(i))
		if i == 200 and not bool(v.get("ok", true)):
			plein = true
	resultats.append({"nom": "plafond", "ok": plein})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
