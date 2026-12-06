class_name WipGuardKit
extends RefCounted

# WipGuard : limite de travail en cours. Chaque domaine declare un
# nombre maximal de taches simultanees ; au-dela, la nouvelle tache
# est refusee tant qu'une place ne se libere pas. Rapport par
# domaine, plafonds, horloge injectable.

const PLAFOND_TACHES: int = 256
const LIMITE_MAX: int = 16

var _horloge: Object
var _limites: Dictionary = {}
var _actifs: Dictionary = {}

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

func set_limite(domaine: String, max: int) -> Dictionary:
	if not _est_nom_valide(domaine):
		return {"ok": false, "resultat": {}, "error": "domaine invalide"}
	if max < 1 or max > LIMITE_MAX:
		return {"ok": false, "resultat": {}, "error": "limite hors bornes"}
	_limites[domaine] = max
	return {"ok": true, "resultat": {"domaine": domaine, "max": max}, "error": ""}

func demarrer(domaine: String, agent: String, tache: String) -> Dictionary:
	if not _est_nom_valide(domaine) or not _est_nom_valide(agent) or not _est_nom_valide(tache):
		return {"ok": false, "resultat": {}, "error": "identifiants invalides"}
	if not _limites.has(domaine):
		return {"ok": false, "resultat": {}, "error": "domaine sans limite declaree : " + domaine}
	if _actifs.has(tache):
		return {"ok": false, "resultat": {}, "error": "tache deja active : " + tache}
	if _actifs.size() >= PLAFOND_TACHES:
		return {"ok": false, "resultat": {}, "error": "plafond global atteint"}
	var actifs_domaine: int = 0
	for id in _actifs.keys():
		var t: Dictionary = _actifs[id] as Dictionary
		if (t.get("domaine", "") as String) == domaine:
			actifs_domaine += 1
	if actifs_domaine >= int(_limites[domaine]):
		return {"ok": false, "resultat": {}, "error": "plafond wip atteint pour le domaine : " + domaine}
	_actifs[tache] = {"domaine": domaine, "agent": agent, "debut": _maintenant()}
	return {"ok": true, "resultat": {"tache": tache, "domaine": domaine}, "error": ""}

func terminer(tache: String) -> Dictionary:
	if not _actifs.has(tache):
		return {"ok": false, "resultat": {}, "error": "tache inactive : " + tache}
	_actifs.erase(tache)
	return {"ok": true, "resultat": {"tache": tache}, "error": ""}

func status() -> Dictionary:
	var rapport: Dictionary = {}
	for domaine in _limites.keys():
		var actifs_domaine: int = 0
		for id in _actifs.keys():
			var t: Dictionary = _actifs[id] as Dictionary
			if (t.get("domaine", "") as String) == domaine:
				actifs_domaine += 1
		rapport[domaine] = {"actifs": actifs_domaine, "max": int(_limites[domaine])}
	return {"ok": true, "resultat": {"domaines": rapport, "taches": _actifs.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["set_limite(domaine: String, max: int) -> Dictionary", "demarrer(domaine: String, agent: String, tache: String) -> Dictionary", "terminer(tache: String) -> Dictionary", "status() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "wipguardkit", "version": "1.3", "classe": "WipGuardKit", "fichiers": ["addons/mandelkrafter/ai/core/wip_guard.gd", "tests/wip_guard_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var horloge_factice: Object = _FabriqueHorloge.new(1000.0)
	var w: WipGuardKit = WipGuardKit.new(horloge_factice)
	var v1: Dictionary = w.set_limite("agents", 2)
	resultats.append({"nom": "set_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = w.set_limite("agents", 0)
	resultats.append({"nom": "limite_invalide_refusee", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = w.demarrer("inconnu", "jules", "t1")
	resultats.append({"nom": "domaine_sans_limite_refuse", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = w.demarrer("agents", "jules", "t1")
	resultats.append({"nom": "demarrer_ok", "ok": bool(v4.get("ok", false))})
	var v4b: Dictionary = w.demarrer("agents", "jules", "t1")
	resultats.append({"nom": "tache_deja_active_refusee", "ok": not bool(v4b.get("ok", true))})
	var v5: Dictionary = w.demarrer("agents", "jules", "t2")
	w.demarrer("agents", "jules", "t3")
	var v6: Dictionary = w.demarrer("agents", "jules", "t4")
	resultats.append({"nom": "plafond_refuse", "ok": bool(v5.get("ok", false)) and not bool(v6.get("ok", true))})
	w.terminer("t1")
	var v7: Dictionary = w.demarrer("agents", "jules", "t4")
	resultats.append({"nom": "terminer_libere", "ok": bool(v7.get("ok", false))})
	var s: Dictionary = w.status()
	var s_res: Dictionary = s.get("resultat", {}) as Dictionary
	var rapport: Dictionary = s_res.get("domaines", {}) as Dictionary
	var agents: Dictionary = rapport.get("agents", {}) as Dictionary
	resultats.append({"nom": "status_rapport", "ok": int(agents.get("actifs", 0)) == 2})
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
