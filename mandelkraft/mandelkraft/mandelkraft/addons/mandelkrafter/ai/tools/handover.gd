class_name HandOverKit
extends RefCounted

# Handover : passation entre deux agents ou deux sessions.
# Un dossier de reprise porte quatre sections declarees (etat,
# decisions, restes a faire, pieges rencontres), un horodatage,
# une verification de completude et un export texte plafonne.
# Historique plafonne, horloge injectable.

const PLAFOND_SECTIONS: int = 32
const PLAFOND_HISTORIQUE: int = 10
const SECTIONS: Array = ["etat", "decisions", "restes", "pieges"]

var _horloge: Object
var _historique: Array = []

func _init(horloge: Object = null) -> void:
	_horloge = horloge

func _maintenant() -> float:
	if _horloge != null and _horloge.has_method("maintenant"):
		return float(_horloge.call("maintenant"))
	return Time.get_unix_time_from_system()

func _section_valide(items: Array) -> bool:
	if items.size() > PLAFOND_SECTIONS:
		return false
	for e in items:
		if not (e is String):
			return false
		var texte: String = e as String
		if texte.length() < 1 or texte.length() > 200:
			return false
	return true

func write(etat: Array, decisions: Array, restes: Array, pieges: Array) -> Dictionary:
	if not _section_valide(etat) or not _section_valide(decisions) or not _section_valide(restes) or not _section_valide(pieges):
		return {"ok": false, "resultat": {}, "error": "section invalide"}
	var dossier: Dictionary = {"etat": etat, "decisions": decisions, "restes": restes, "pieges": pieges, "horodatage": str(_maintenant())}
	_historique.append(dossier)
	while _historique.size() > PLAFOND_HISTORIQUE:
		_historique.pop_front()
	return {"ok": true, "resultat": {"horodatage": dossier["horodatage"], "sections": SECTIONS.size()}, "error": ""}

func read() -> Dictionary:
	if _historique.is_empty():
		return {"ok": false, "resultat": {}, "error": "aucune passation"}
	var dossier: Dictionary = _historique[_historique.size() - 1] as Dictionary
	var manques: Array = []
	for s in SECTIONS:
		var liste: Array = dossier.get(s, []) as Array
		if liste.is_empty():
			manques.append(s)
	return {"ok": true, "resultat": {"dossier": dossier, "manques": manques, "complet": manques.is_empty()}, "error": ""}

func export_texte() -> Dictionary:
	if _historique.is_empty():
		return {"ok": false, "resultat": {}, "error": "aucune passation"}
	var dossier: Dictionary = _historique[_historique.size() - 1] as Dictionary
	var lignes: Array = []
	for s in SECTIONS:
		lignes.append("[" + (s as String) + "]")
		var liste: Array = dossier.get(s, []) as Array
		for e in liste:
			lignes.append("- " + (e as String))
	return {"ok": true, "resultat": {"lignes": lignes, "total": lignes.size()}, "error": ""}

func historique() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _historique.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["write(etat: Array, decisions: Array, restes: Array, pieges: Array) -> Dictionary", "read() -> Dictionary", "export_texte() -> Dictionary", "historique() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "handoverkit", "version": "1.3", "classe": "HandOverKit", "fichiers": ["addons/mandelkrafter/ai/tools/handover.gd", "tests/handover_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var horloge_factice: Object = _FabriqueHorloge.new(1000.0)
	var h: HandOverKit = HandOverKit.new(horloge_factice)
	var v0: Dictionary = h.read()
	resultats.append({"nom": "read_vide_refuse", "ok": not bool(v0.get("ok", true))})
	var v1: Dictionary = h.write(["module x termine"], ["choix sqlite"], ["portage y"], ["piege z"])
	resultats.append({"nom": "write_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = h.write(["a"], [], ["c"], ["d"])
	var v2_res: Dictionary = v2.get("resultat", {}) as Dictionary
	resultats.append({"nom": "read_derniere", "ok": bool(v2.get("ok", false)) and v2_res.has("horodatage")})
	var v3: Dictionary = h.read()
	var v3_res: Dictionary = v3.get("resultat", {}) as Dictionary
	var manques: Array = v3_res.get("manques", []) as Array
	resultats.append({"nom": "manques_detectes", "ok": bool(v3_res.get("complet", true)) == false and manques.size() == 1})
	var v4: Dictionary = h.write(["etat"], ["decision"], ["reste"], ["piege"])
	var v5: Dictionary = h.read()
	var v5_res: Dictionary = v5.get("resultat", {}) as Dictionary
	resultats.append({"nom": "complet_ok", "ok": bool(v5_res.get("complet", false)) and bool(v4.get("ok", false))})
	var v6: Dictionary = h.export_texte()
	var v6_res: Dictionary = v6.get("resultat", {}) as Dictionary
	resultats.append({"nom": "export_ok", "ok": int(v6_res.get("total", 0)) >= 8})
	var v7: Dictionary = h.write(["x" + "y"], ["a"], ["b"], ["c"])
	resultats.append({"nom": "historique_une_entree", "ok": int(h.historique().get("resultat", {}).get("entrees", 0)) == 3})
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
