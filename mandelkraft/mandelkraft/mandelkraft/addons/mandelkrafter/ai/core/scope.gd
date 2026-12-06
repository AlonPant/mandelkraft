class_name ScopeKit
extends RefCounted

# Scope : perimetre declare. Deux listes de prefixes (dans le
# perimetre, hors perimetre) ; un chemin est autorise s'il tombe
# sous un prefixe "dans" et sous aucun prefixe "hors" ; tout
# chemin non declare est refuse avec motif. Journal des
# ajustements plafonne, horloge injectable.

const PLAFOND_PREFIXES: int = 32
const PLAFOND_JOURNAL: int = 100

var _horloge: Object
var _dans: Array = []
var _hors: Array = []
var _journal: Array = []

func _init(horloge: Object = null) -> void:
	_horloge = horloge

func _maintenant() -> float:
	if _horloge != null and _horloge.has_method("maintenant"):
		return float(_horloge.call("maintenant"))
	return Time.get_unix_time_from_system()

func _prefixes_valides(liste: Array) -> bool:
	if liste.size() > PLAFOND_PREFIXES:
		return false
	for e in liste:
		if not (e is String):
			return false
		var prefixe: String = e as String
		if prefixe.length() < 1 or prefixe.length() > 64:
			return false
	return true

func definir(dans: Array, hors: Array) -> Dictionary:
	if not _prefixes_valides(dans) or not _prefixes_valides(hors):
		return {"ok": false, "resultat": {}, "error": "prefixes invalides"}
	_dans = dans
	_hors = hors
	_journal.append({"dans": dans.size(), "hors": hors.size(), "horodatage": str(_maintenant())})
	while _journal.size() > PLAFOND_JOURNAL:
		_journal.pop_front()
	return {"ok": true, "resultat": {"dans": dans.size(), "hors": hors.size()}, "error": ""}

func _correspond(liste: Array, chemin: String) -> bool:
	for p in liste:
		var prefixe: String = p as String
		if chemin.begins_with(prefixe):
			return true
	return false

func check(chemin: String) -> Dictionary:
	if chemin.length() < 1 or chemin.length() > 256:
		return {"ok": false, "resultat": {}, "error": "chemin invalide"}
	if _correspond(_hors, chemin):
		return {"ok": true, "resultat": {"autorise": false, "motif": "hors perimetre declare"}, "error": ""}
	if _correspond(_dans, chemin):
		return {"ok": true, "resultat": {"autorise": true, "motif": "dans le perimetre"}, "error": ""}
	return {"ok": true, "resultat": {"autorise": false, "motif": "non declare dans le perimetre"}, "error": ""}

func journal() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _journal.size(), "lignes": _journal}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["set(dans: Array, hors: Array) -> Dictionary", "check(chemin: String) -> Dictionary", "journal() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "scopekit", "version": "1.3", "classe": "ScopeKit", "fichiers": ["addons/mandelkrafter/ai/core/scope.gd", "tests/scope_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var horloge_factice: Object = _FabriqueHorloge.new(1000.0)
	var s: ScopeKit = ScopeKit.new(horloge_factice)
	var v1: Dictionary = s.definir(["res://addons/mandelkrafter/"], ["res://addons/mandelkrafter/tmp/"])
	resultats.append({"nom": "set_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = s.definir([""], [])
	resultats.append({"nom": "prefixe_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = s.definir(["res://addons/mandelkrafter/"], [])
	var c1: Dictionary = s.check("res://addons/mandelkrafter/ai/core/x.gd")
	var c1_res: Dictionary = c1.get("resultat", {}) as Dictionary
	resultats.append({"nom": "dans_autorise", "ok": bool(v3.get("ok", false)) and bool(c1_res.get("autorise", false))})
	var c2: Dictionary = s.check("res://addons/mandelkrafter/tmp/junk.txt")
	var c2_res: Dictionary = c2.get("resultat", {}) as Dictionary
	resultats.append({"nom": "hors_refuse", "ok": not bool(c2_res.get("autorise", true))})
	var c3: Dictionary = s.check("res://autres/monde.gd")
	var c3_res: Dictionary = c3.get("resultat", {}) as Dictionary
	resultats.append({"nom": "non_declare_refuse", "ok": not bool(c3_res.get("autorise", true))})
	var c4: Dictionary = s.check("")
	resultats.append({"nom": "chemin_vide_refuse", "ok": not bool(c4.get("ok", true))})
	var j: Dictionary = s.journal()
	var j_res: Dictionary = j.get("resultat", {}) as Dictionary
	resultats.append({"nom": "journal_ajustements", "ok": int(j_res.get("entrees", 0)) == 2})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}

class _FabriqueHorloge:
	extends RefCounted
	var _t: float
	func _init(t: float) -> void:
		_t = t
	func maintenant() -> float:
		return _t
