class_name BinindexKit
extends RefCounted

# BinIndex : index binaire de presence. Chaque cle enregistree
# porte un bit present / absent. Bascule d etat, compte des
# presents, liste des absents dans un intervalle d index, plafond.

const PLAFOND: int = 200

var _bits: Dictionary = {}
var _ordre: Array = []

func _init() -> void:
	pass

func _est_cle_valide(cle: String) -> bool:
	if cle.length() < 1 or cle.length() > 64:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(cle) != null

func marque(cle: String, present: bool) -> Dictionary:
	if not _est_cle_valide(cle):
		return {"ok": false, "resultat": {}, "error": "cle invalide : " + cle}
	if not _bits.has(cle):
		if _bits.size() >= PLAFOND:
			return {"ok": false, "resultat": {}, "error": "plafond de cles atteint"}
		_ordre.append(cle)
	_bits[cle] = present
	return {"ok": true, "resultat": {"cle": cle, "present": present, "total": _bits.size()}, "error": ""}

func bascule(cle: String) -> Dictionary:
	if not _bits.has(cle):
		return {"ok": false, "resultat": {}, "error": "cle inconnue : " + cle}
	var nouveau: bool = not bool(_bits[cle])
	_bits[cle] = nouveau
	return {"ok": true, "resultat": {"cle": cle, "present": nouveau}, "error": ""}

func presents() -> Dictionary:
	var liste: Array = []
	for cle in _ordre:
		if bool(_bits[cle]):
			liste.append(cle)
	return {"ok": true, "resultat": {"cles": liste, "total": liste.size()}, "error": ""}

func absents(depuis: int, jusqu_a: int) -> Dictionary:
	if depuis < 0 or jusqu_a > _ordre.size() or depuis > jusqu_a:
		return {"ok": false, "resultat": {}, "error": "intervalle invalide"}
	var liste: Array = []
	var i: int = depuis
	while i < jusqu_a:
		var cle: String = str(_ordre[i])
		if not bool(_bits[cle]):
			liste.append(cle)
		i += 1
	return {"ok": true, "resultat": {"cles": liste, "total": liste.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["marque(cle: String, present: bool) -> Dictionary", "bascule(cle: String) -> Dictionary", "presents() -> Dictionary", "absents(depuis: int, jusqu_a: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "binindexkit", "version": "1.3", "classe": "BinindexKit", "fichiers": ["addons/mandelkrafter/ai/core/bin_index.gd", "tests/bin_index_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: BinindexKit = BinindexKit.new()
	var v1: Dictionary = k.marque("a", true)
	resultats.append({"nom": "marque_ok", "ok": bool(v1.get("ok", false))})
	resultats.append({"nom": "present_absent", "ok": bool(k.presents().get("resultat", {}).get("cles", []).has("a"))})
	var v2: Dictionary = k.bascule("a")
	resultats.append({"nom": "bascule", "ok": bool(v2.get("ok", false)) and not bool(v2.get("resultat", {}).get("present", true))})
	k.marque("b", true)
	k.marque("c", false)
	var v3: Dictionary = k.presents()
	resultats.append({"nom": "presents", "ok": int(v3.get("resultat", {}).get("total", 0)) == 1 and str((v3.get("resultat", {}).get("cles", [])[0] as String)) == "b"})
	k.marque("d", false)
	var v4: Dictionary = k.absents(1, 4)
	resultats.append({"nom": "absents_intervalle", "ok": int(v4.get("resultat", {}).get("total", 0)) == 2})
	var v5: Dictionary = k.marque("a", true)
	resultats.append({"nom": "doublon_ok", "ok": bool(v5.get("ok", false)) and int(v5.get("resultat", {}).get("total", 0)) == 4})
	var v6: Dictionary = k.marque("mauvaise cle!", true)
	resultats.append({"nom": "cle_invalide", "ok": not bool(v6.get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
