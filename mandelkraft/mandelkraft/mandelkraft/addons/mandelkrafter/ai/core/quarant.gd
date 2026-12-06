class_name QuarantKit
extends RefCounted

# Quarant : quarantaine logique de fichiers suspects. Un fichier
# isole porte un motif obligatoire (raison de la quarantaine).
# Liberation, purge, listing, plafond d index.

const PLAFOND: int = 100

var _index: Dictionary = {}
var _horloge: int = 500

func _init() -> void:
	pass

func avancer(secondes: int) -> void:
	if secondes > 0:
		_horloge += secondes

func _est_chemin_valide(chemin: String) -> bool:
	if chemin.length() < 1 or chemin.length() > 128:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_./-]+$")
	return regex.search(chemin) != null

func mets(chemin: String, motif: String) -> Dictionary:
	if not _est_chemin_valide(chemin):
		return {"ok": false, "resultat": {}, "error": "chemin invalide : " + chemin}
	if motif.length() < 3:
		return {"ok": false, "resultat": {}, "error": "motif obligatoire (3 caracteres minimum)"}
	if _index.has(chemin):
		return {"ok": false, "resultat": {}, "error": "deja isole : " + chemin}
	if _index.size() >= PLAFOND:
		return {"ok": false, "resultat": {}, "error": "plafond atteint"}
	_index[chemin] = {"motif": motif, "quand": _horloge}
	return {"ok": true, "resultat": {"chemin": chemin, "total": _index.size()}, "error": ""}

func libere(chemin: String) -> Dictionary:
	if not _index.has(chemin):
		return {"ok": false, "resultat": {}, "error": "non isole : " + chemin}
	_index.erase(chemin)
	return {"ok": true, "resultat": {"chemin": chemin}, "error": ""}

func purge() -> Dictionary:
	var n: int = _index.size()
	_index.clear()
	return {"ok": true, "resultat": {"purges": n}, "error": ""}

func liste() -> Dictionary:
	return {"ok": true, "resultat": {"total": _index.size(), "fichiers": _index.keys()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["avancer(secondes: int) -> void", "mets(chemin: String, motif: String) -> Dictionary", "libere(chemin: String) -> Dictionary", "purge() -> Dictionary", "liste() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "quarantkit", "version": "1.3", "classe": "QuarantKit", "fichiers": ["addons/mandelkrafter/ai/core/quarant.gd", "tests/quarant_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var q: QuarantKit = QuarantKit.new()
	var v1: Dictionary = q.mets("tmp/suspect.gd", "signature inconnue")
	resultats.append({"nom": "isole_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = q.mets("tmp/suspect.gd", "autre raison")
	resultats.append({"nom": "deja_isole", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = q.mets("tmp/autre.gd", "x")
	resultats.append({"nom": "motif_obligatoire", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = q.libere("tmp/suspect.gd")
	resultats.append({"nom": "libere", "ok": bool(v4.get("ok", false)) and int(q.liste().get("resultat", {}).get("total", 9)) == 0})
	q.mets("a.gd", "raison un")
	q.mets("b.gd", "raison deux")
	var v5: Dictionary = q.purge()
	resultats.append({"nom": "purge", "ok": int(v5.get("resultat", {}).get("purges", 0)) == 2})
	q.mets("c.gd", "raison trois")
	resultats.append({"nom": "liste", "ok": int(q.liste().get("resultat", {}).get("total", 9)) == 1})
	var p: QuarantKit = QuarantKit.new()
	var plein: bool = false
	for i in range(101):
		var v: Dictionary = p.mets("f" + str(i) + ".gd", "raison")
		if i == 100 and not bool(v.get("ok", true)):
			plein = true
	resultats.append({"nom": "plafond", "ok": plein})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
