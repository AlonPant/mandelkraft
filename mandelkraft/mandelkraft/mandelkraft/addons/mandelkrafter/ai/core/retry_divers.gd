class_name RetryDiversKit
extends RefCounted

# RetryDivers : diversification des relances. A chaque essai sur
# une cible, une variation declaree : temperature croissante
# plafonnee, graine deterministe (generateur lineaire), formulation
# alternee. Journal des essais plafonne. Graine injectable.

const PLAFOND_JOURNAL: int = 100
const ESSAIS_MAX: int = 8
const TEMPERATURE_MAX: float = 2.0
const FORMULATIONS: Array = ["reformule", "synthetise", "exemples", "etapes"]

var _graine: int
var _essais: Dictionary = {}
var _journal: Array = []

func _init(graine: int = 1) -> void:
	_graine = graine

func _suivant() -> int:
	_graine = (_graine * 1103515245 + 12345) % 2147483648
	return _graine

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(nom) != null

func next(cible: String) -> Dictionary:
	if not _est_nom_valide(cible):
		return {"ok": false, "resultat": {}, "error": "cible invalide"}
	var essai: int = int(_essais.get(cible, 0)) + 1
	if essai > ESSAIS_MAX:
		return {"ok": false, "resultat": {}, "error": "trop d'essais pour la cible : " + cible}
	_essais[cible] = essai
	var temperature: float = 0.7 + 0.1 * float(essai - 1)
	if temperature > TEMPERATURE_MAX:
		temperature = TEMPERATURE_MAX
	var graine: int = _suivant()
	var formulation: String = FORMULATIONS[(essai - 1) % FORMULATIONS.size()] as String
	_journal.append({"cible": cible, "essai": essai, "graine": graine})
	while _journal.size() > PLAFOND_JOURNAL:
		_journal.pop_front()
	return {"ok": true, "resultat": {"essai": essai, "temperature": temperature, "graine": graine, "formulation": formulation}, "error": ""}

func log() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _journal.size(), "lignes": _journal}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["next(cible: String) -> Dictionary", "log() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "retrydiverskit", "version": "1.3", "classe": "RetryDiversKit", "fichiers": ["addons/mandelkrafter/ai/core/retry_divers.gd", "tests/retry_divers_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var a: RetryDiversKit = RetryDiversKit.new(7)
	var b: RetryDiversKit = RetryDiversKit.new(7)
	var v1: Dictionary = a.next("traduction")
	resultats.append({"nom": "next_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = a.next("cible invalide")
	resultats.append({"nom": "cible_invalide_refusee", "ok": not bool(v2.get("ok", true))})
	var w1: Dictionary = b.next("traduction")
	var w2: Dictionary = b.next("traduction")
	var v3: Dictionary = a.next("traduction")
	var g1: int = int(v3.get("resultat", {}).get("graine", 0))
	var g2: int = int(w2.get("resultat", {}).get("graine", 0))
	resultats.append({"nom": "determinisme", "ok": g1 == g2})
	var f1: String = (v1.get("resultat", {}).get("formulation", "") as String)
	var f2: String = (v3.get("resultat", {}).get("formulation", "") as String)
	resultats.append({"nom": "formulation_variee", "ok": f1 != f2})
	var dernier: Dictionary = a.next("traduction")
	var dernier_res: Dictionary = dernier.get("resultat", {}) as Dictionary
	resultats.append({"nom": "temperature_croissante", "ok": float(dernier_res.get("temperature", 0.0)) > 0.7})
	var c: RetryDiversKit = RetryDiversKit.new(7)
	var refuse: bool = false
	for i in range(10):
		var v: Dictionary = c.next("boucle")
		if i == ESSAIS_MAX and not bool(v.get("ok", false)):
			refuse = true
	resultats.append({"nom": "trop_essais_refuse", "ok": refuse})
	resultats.append({"nom": "journal_ok", "ok": int(a.log().get("resultat", {}).get("entrees", 0)) >= 3})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
