class_name MaintrelayKit
extends RefCounted
var horloge: Callable = Callable()

# MaintRelay : relais de maintenance entre sessions. Messages
# (auteur, texte) horodates via une horloge injectable ; prise
# FIFO du message le plus ancien ; purge des messages plus
# vieux qu un age ; plafond de messages.

const PLAFOND_MESSAGES: int = 30

var _horloge: Object
var _file: Array = []

func _init(horloge: Object = null) -> void:
	if horloge != null and horloge.has_method("maintenant"):
		_horloge = horloge
	else:
		_horloge = HorlogeInterne.new()

func depose(auteur: String, texte: String) -> Dictionary:
	if auteur.length() < 1 or auteur.length() > 20:
		return {"ok": false, "resultat": {}, "error": "auteur invalide : " + auteur}
	if texte.length() < 1 or texte.length() > 300:
		return {"ok": false, "resultat": {}, "error": "texte invalide"}
	if _file.size() >= PLAFOND_MESSAGES:
		return {"ok": false, "resultat": {}, "error": "plafond de messages atteint"}
	_file.append({"auteur": auteur, "texte": texte, "moment": int(_horloge.maintenant())})
	return {"ok": true, "resultat": {"auteur": auteur, "taille": _file.size()}, "error": ""}

func prend() -> Dictionary:
	if _file.size() == 0:
		return {"ok": false, "resultat": {}, "error": "file vide"}
	var m: Dictionary = _file[0] as Dictionary
	_file.pop_front()
	return {"ok": true, "resultat": {"auteur": str(m.get("auteur", "")), "texte": str(m.get("texte", "")), "moment": int(m.get("moment", 0))}, "error": ""}

func purge(age_max: int) -> Dictionary:
	if age_max < 1:
		return {"ok": false, "resultat": {}, "error": "age invalide : " + str(age_max)}
	var maintenant: int = int(_horloge.maintenant())
	var gardes: Array = []
	var supprimes: int = 0
	for m in _file:
		if maintenant - int((m as Dictionary).get("moment", 0)) > age_max:
			supprimes += 1
		else:
			gardes.append(m)
	_file = gardes
	return {"ok": true, "resultat": {"supprimes": supprimes, "total": _file.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["depose(auteur: String, texte: String) -> Dictionary", "prend() -> Dictionary", "purge(age_max: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "maintrelaykit", "version": "1.3", "classe": "MaintrelayKit", "fichiers": ["addons/mandelkrafter/ai/core/maint_relay.gd", "tests/maint_relay_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var h: HorlogeInterne = HorlogeInterne.new()
	var k: MaintrelayKit = MaintrelayKit.new(h)
	k.depose("jules", "penser a regenerer l index")
	resultats.append({"nom": "depose", "ok": int(k.prend().get("resultat", {}).get("moment", 9)) == 0})
	k.depose("jules", "premier")
	k.depose("marie", "second")
	var p1: Dictionary = k.prend()
	resultats.append({"nom": "prend_fifo", "ok": str(p1.get("resultat", {}).get("texte", "")) == "premier"})
	h.avance(100)
	k.depose("jules", "recent")
	var p2: Dictionary = k.purge(50)
	resultats.append({"nom": "purge_age", "ok": int(p2.get("resultat", {}).get("supprimes", 0)) == 1})
	resultats.append({"nom": "message_recent", "ok": str(k.prend().get("resultat", {}).get("texte", "")) == "recent"})
	resultats.append({"nom": "file_vide", "ok": not bool(k.prend().get("ok", true))})
	resultats.append({"nom": "invalide", "ok": not bool(k.depose("", "x").get("ok", true)) and not bool(k.depose("jules", "").get("ok", true))})
	var gros: MaintrelayKit = MaintrelayKit.new()
	var i: int = 0
	while i < 30:
		gros.depose("a", "m" + str(i))
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.depose("a", "de trop").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}

class HorlogeInterne:
	extends RefCounted

	var _t: int = 0

	func maintenant() -> int:
		return _t

	func avance(secondes: int) -> void:
		_t += secondes
