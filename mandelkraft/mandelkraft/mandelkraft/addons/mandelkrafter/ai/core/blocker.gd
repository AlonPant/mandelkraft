class_name BlockerKit
extends RefCounted

# Blocker : blocages declares. Une tache bloquee porte une cause,
# un responsable de deblocage et une severite (mineur, majeur,
# critique). Duree d'attente calculee, escalade automatique au-dela
# du delai declare, historique plafonne. Horloge injectable.

const PLAFOND_BLOCAGES: int = 64
const PLAFOND_HISTORIQUE: int = 100
const SEVERITES: Array = ["mineur", "majeur", "critique"]

var _horloge: Object
var _blocages: Dictionary = {}
var _historique: Array = []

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

func declare(nom: String, cause: String, responsable: String, severite: String, delai_s: float) -> Dictionary:
	if not _est_nom_valide(nom):
		return {"ok": false, "resultat": {}, "error": "nom de blocage invalide"}
	if _blocages.has(nom):
		return {"ok": false, "resultat": {}, "error": "blocage deja declare : " + nom}
	if _blocages.size() >= PLAFOND_BLOCAGES:
		return {"ok": false, "resultat": {}, "error": "plafond de blocages atteint"}
	if cause.length() < 1 or cause.length() > 200:
		return {"ok": false, "resultat": {}, "error": "cause invalide"}
	if responsable.length() < 1 or responsable.length() > 32:
		return {"ok": false, "resultat": {}, "error": "responsable invalide"}
	if not SEVERITES.has(severite):
		return {"ok": false, "resultat": {}, "error": "severite inconnue : " + severite}
	if delai_s <= 0.0 or delai_s > 31536000.0:
		return {"ok": false, "resultat": {}, "error": "delai hors bornes"}
	_blocages[nom] = {"cause": cause, "responsable": responsable, "severite": severite, "delai_s": delai_s, "debut": _maintenant()}
	return {"ok": true, "resultat": {"nom": nom, "severite": severite}, "error": ""}

func list() -> Dictionary:
	var maintenant: float = _maintenant()
	var ouverts: Array = []
	var escalades: Array = []
	for nom in _blocages.keys():
		var b: Dictionary = _blocages[nom] as Dictionary
		var attente: float = maintenant - float(b.get("debut", 0.0))
		if attente > float(b.get("delai_s", 0.0)):
			escalades.append(nom)
		ouverts.append({"nom": nom, "severite": b.get("severite", ""), "attente_s": attente})
	return {"ok": true, "resultat": {"ouverts": ouverts, "escalades": escalades, "total": ouverts.size()}, "error": ""}

func resoudre(nom: String) -> Dictionary:
	if not _blocages.has(nom):
		return {"ok": false, "resultat": {}, "error": "blocage inconnu : " + nom}
	var b: Dictionary = _blocages[nom] as Dictionary
	var duree: float = _maintenant() - float(b.get("debut", 0.0))
	_historique.append({"nom": nom, "duree_s": duree, "severite": b.get("severite", "")})
	while _historique.size() > PLAFOND_HISTORIQUE:
		_historique.pop_front()
	_blocages.erase(nom)
	return {"ok": true, "resultat": {"nom": nom, "duree_s": duree}, "error": ""}

func historique() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _historique.size(), "lignes": _historique}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["declare(nom: String, cause: String, responsable: String, severite: String, delai_s: float) -> Dictionary", "list() -> Dictionary", "resoudre(nom: String) -> Dictionary", "historique() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "blockerkit", "version": "1.3", "classe": "BlockerKit", "fichiers": ["addons/mandelkrafter/ai/core/blocker.gd", "tests/blocker_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var horloge: Object = _FabriqueHorloge.new(1000.0)
	var b: BlockerKit = BlockerKit.new(horloge)
	var v1: Dictionary = b.declare("bloq_a", "dependance absente", "jules", "mineur", 200.0)
	resultats.append({"nom": "declare_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = b.declare("b invalide", "c", "j", "mineur", 10.0)
	resultats.append({"nom": "nom_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = b.declare("bloq_b", "c", "j", "grave", 10.0)
	resultats.append({"nom": "severite_inconnue_refuse", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = b.declare("bloq_a", "c", "j", "mineur", 10.0)
	resultats.append({"nom": "doublon_refuse", "ok": not bool(v4.get("ok", true))})
	var v5: Dictionary = b.declare("bloq_e", "silence", "jules", "critique", 10.0)
	horloge.avancer(100.0)
	var l: Dictionary = b.list()
	var l_res: Dictionary = l.get("resultat", {}) as Dictionary
	var escalades: Array = l_res.get("escalades", []) as Array
	resultats.append({"nom": "escalade_apres_delai", "ok": bool(v5.get("ok", false)) and escalades.size() == 1})
	var v6: Dictionary = b.resoudre("bloq_a")
	var v6_res: Dictionary = v6.get("resultat", {}) as Dictionary
	resultats.append({"nom": "resoudre_duree", "ok": float(v6_res.get("duree_s", 0.0)) == 100.0})
	b.resoudre("bloq_e")
	var v7: Dictionary = b.list()
	var v7_res: Dictionary = v7.get("resultat", {}) as Dictionary
	resultats.append({"nom": "liste_vide_apres_resolution", "ok": int(v7_res.get("total", 1)) == 0})
	var h: Dictionary = b.historique()
	var h_res: Dictionary = h.get("resultat", {}) as Dictionary
	resultats.append({"nom": "historique_deux_entrees", "ok": int(h_res.get("entrees", 0)) == 2})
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
	func avancer(delta: float) -> void:
		_t += delta
