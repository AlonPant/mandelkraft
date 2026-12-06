class_name ConfineKit
extends RefCounted

# Confine : confinement des actions. Un chemin n est acceptable
# que s il tombe sous une racine autorisee et ne contient aucun
# motif interdit. Verdict motive, journal plafonne.

const PLAFOND_JOURNAL: int = 100
const SEPARATEUR: String = "/"

var _racines: Array = []
var _interdits: Array = []
var _journal: Array = []

func _init(racines: Array = [], interdits: Array = []) -> void:
	for r in racines:
		_racines.append(_normalise(str(r)))
	for m in interdits:
		_interdits.append(str(m))

func _normalise(chemin: String) -> String:
	var c: String = chemin.replace("\\", SEPARATEUR)
	while c.length() > 1 and c.ends_with(SEPARATEUR):
		c = c.substr(0, c.length() - 1)
	return c

func _dans_perimetre(chemin: String) -> bool:
	for r in _racines:
		var racine: String = str(r)
		if chemin == racine or chemin.begins_with(racine + SEPARATEUR):
			return true
	return false

func _est_interdit(chemin: String) -> bool:
	for m in _interdits:
		if chemin.find(str(m)) >= 0:
			return true
	return false

func verdict(chemin: String) -> Dictionary:
	if chemin.length() < 1:
		return {"ok": false, "resultat": {}, "error": "chemin vide"}
	var c: String = _normalise(chemin)
	var autorise: bool = false
	var motif: String = "hors perimetre"
	if _est_interdit(c):
		autorise = false
		motif = "motif interdit"
	elif _dans_perimetre(c):
		autorise = true
		motif = ""
	_journal.append({"chemin": c, "autorise": autorise, "motif": motif})
	while _journal.size() > PLAFOND_JOURNAL:
		_journal.pop_front()
	return {"ok": true, "resultat": {"autorise": autorise, "motif": motif}, "error": ""}

func journal() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _journal.size(), "lignes": _journal}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["verdict(chemin: String) -> Dictionary", "journal() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "confinekit", "version": "1.3", "classe": "ConfineKit", "fichiers": ["addons/mandelkrafter/ai/core/confine.gd", "tests/confine_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ConfineKit = ConfineKit.new(["projet/src"], ["secret", ".tmp"])
	var v1: Dictionary = k.verdict("projet/src/main.gd")
	resultats.append({"nom": "autorise", "ok": bool(v1.get("resultat", {}).get("autorise", false))})
	var v2: Dictionary = k.verdict("autre/main.gd")
	resultats.append({"nom": "hors_perimetre", "ok": not bool(v2.get("resultat", {}).get("autorise", true))})
	var v3: Dictionary = k.verdict("projet/src/secret.gd")
	resultats.append({"nom": "pattern_interdit", "ok": (v3.get("resultat", {}).get("motif", "") as String) == "motif interdit"})
	var v4: Dictionary = k.verdict("projet\\src\\main.gd")
	resultats.append({"nom": "chemin_normalise", "ok": bool(v4.get("resultat", {}).get("autorise", false))})
	var v5: Dictionary = k.verdict("projet/src")
	resultats.append({"nom": "racine_exacte", "ok": bool(v5.get("resultat", {}).get("autorise", false))})
	var vide: ConfineKit = ConfineKit.new()
	var v6: Dictionary = vide.verdict("libre.gd")
	resultats.append({"nom": "perimetre_vide", "ok": not bool(v6.get("resultat", {}).get("autorise", true))})
	resultats.append({"nom": "journal", "ok": int(k.journal().get("resultat", {}).get("entrees", 0)) == 5})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
