class_name PlanBKit
extends RefCounted

# PlanB : plans de secours declares par risque. Chaque plan porte
# un declencheur (condition decrite), des etapes ordonnees et une
# activation journalisee. Plafonds stricts, horloge injectable.

const PLAFOND_PLANS: int = 32
const PLAFOND_JOURNAL: int = 100
const PLAFOND_ETAPES: int = 16

var _horloge: Object
var _plans: Dictionary = {}
var _journal: Array = []

func _init(horloge: Object = null) -> void:
	_horloge = horloge

func _maintenant() -> float:
	if _horloge != null and _horloge.has_method("maintenant"):
		return float(_horloge.call("maintenant"))
	return Time.get_unix_time_from_system()

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(nom) != null

func add(nom: String, declencheur: String, etapes: Array) -> Dictionary:
	if not _est_nom_valide(nom):
		return {"ok": false, "resultat": {}, "error": "nom de plan invalide"}
	if _plans.size() >= PLAFOND_PLANS and not _plans.has(nom):
		return {"ok": false, "resultat": {}, "error": "plafond de plans atteint"}
	if declencheur.length() < 1 or declencheur.length() > 200:
		return {"ok": false, "resultat": {}, "error": "declencheur invalide"}
	if etapes.is_empty() or etapes.size() > PLAFOND_ETAPES:
		return {"ok": false, "resultat": {}, "error": "etapes invalides"}
	for e in etapes:
		if not (e is String):
			return {"ok": false, "resultat": {}, "error": "etape non textuelle"}
		var texte: String = e as String
		if texte.length() < 1 or texte.length() > 200:
			return {"ok": false, "resultat": {}, "error": "etape invalide"}
	_plans[nom] = {"declencheur": declencheur, "etapes": etapes, "actif": false, "activation": ""}
	return {"ok": true, "resultat": {"nom": nom, "etapes": etapes.size()}, "error": ""}

func activate(nom: String) -> Dictionary:
	if not _plans.has(nom):
		return {"ok": false, "resultat": {}, "error": "plan inconnu : " + nom}
	var plan: Dictionary = _plans[nom] as Dictionary
	if bool(plan.get("actif", true)):
		return {"ok": false, "resultat": {}, "error": "plan deja actif"}
	plan["actif"] = true
	plan["activation"] = str(_maintenant())
	_journal.append({"nom": nom, "activation": plan["activation"]})
	while _journal.size() > PLAFOND_JOURNAL:
		_journal.pop_front()
	return {"ok": true, "resultat": {"nom": nom, "activation": plan["activation"]}, "error": ""}

func actifs() -> Dictionary:
	var liste: Array = []
	for nom in _plans.keys():
		var plan: Dictionary = _plans[nom] as Dictionary
		if bool(plan.get("actif", false)):
			liste.append(nom)
	return {"ok": true, "resultat": {"actifs": liste, "total": liste.size()}, "error": ""}

func journal() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _journal.size(), "lignes": _journal}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["add(nom: String, declencheur: String, etapes: Array) -> Dictionary", "activate(nom: String) -> Dictionary", "actifs() -> Dictionary", "journal() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "planbkit", "version": "1.3", "classe": "PlanBKit", "fichiers": ["addons/mandelkrafter/ai/core/planb.gd", "tests/planb_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var horloge_factice: Object = _FabriqueHorloge.new(1000.0)
	var p: PlanBKit = PlanBKit.new(horloge_factice)
	var v1: Dictionary = p.add("plan_a", "tests rouges", ["revenir", "relancer"])
	resultats.append({"nom": "add_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = p.add("plan invalide", "c", ["x"])
	resultats.append({"nom": "nom_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = p.add("plan_b", "c", [])
	resultats.append({"nom": "etapes_vides_refuse", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = p.activate("inconnu")
	resultats.append({"nom": "inconnu_refuse", "ok": not bool(v4.get("ok", true))})
	var v5: Dictionary = p.activate("plan_a")
	resultats.append({"nom": "activation_ok", "ok": bool(v5.get("ok", false))})
	var v6: Dictionary = p.activate("plan_a")
	resultats.append({"nom": "double_activation_refuse", "ok": not bool(v6.get("ok", true))})
	var a: Dictionary = p.actifs()
	var a_res: Dictionary = a.get("resultat", {}) as Dictionary
	resultats.append({"nom": "actifs_un", "ok": int(a_res.get("total", 0)) == 1})
	var j: Dictionary = p.journal()
	var j_res: Dictionary = j.get("resultat", {}) as Dictionary
	resultats.append({"nom": "journal_une_entree", "ok": int(j_res.get("entrees", 0)) == 1})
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
