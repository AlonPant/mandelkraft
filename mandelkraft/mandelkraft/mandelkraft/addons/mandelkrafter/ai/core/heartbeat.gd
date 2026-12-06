class_name HeartbeatKit
extends RefCounted
var horloge: Callable = Callable()

# Heartbeat : signes de vie d une tache de fond. Le moment du
# dernier battement est enregistre via une horloge injectable
# (objet avec la methole maintenant() -> int). Vivant si
# maintenant - dernier_battement <= SEUIL. Historique plafonne.

const SEUIL: int = 30
const PLAFOND_HISTORIQUE: int = 50

var _horloge: Object
var _dernier_bat: int = 0
var _historique: Array = []

func _init(horloge: Object = null) -> void:
	if horloge != null and horloge.has_method("maintenant"):
		_horloge = horloge
	else:
		_horloge = HorlogeInterne.new()

func bat() -> Dictionary:
	var t: int = int(_horloge.maintenant())
	_dernier_bat = t
	_historique.append(t)
	while _historique.size() > PLAFOND_HISTORIQUE:
		_historique.pop_front()
	return {"ok": true, "resultat": {"moment": t}, "error": ""}

func vivant() -> Dictionary:
	var t: int = int(_horloge.maintenant())
	var ecart: int = t - _dernier_bat
	var vivant: bool = ecart <= SEUIL
	return {"ok": true, "resultat": {"vivant": vivant, "ecart": ecart}, "error": ""}

func historique() -> Dictionary:
	return {"ok": true, "resultat": {"battements": _historique.size(), "moments": _historique}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["bat() -> Dictionary", "vivant() -> Dictionary", "historique() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "heartbeatkit", "version": "1.3", "classe": "HeartbeatKit", "fichiers": ["addons/mandelkrafter/ai/core/heartbeat.gd", "tests/heartbeat_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var h: HorlogeInterne = HorlogeInterne.new()
	var k: HeartbeatKit = HeartbeatKit.new(h)
	k.bat()
	resultats.append({"nom": "premier_bat", "ok": int(k.historique().get("resultat", {}).get("battements", 0)) == 1})
	resultats.append({"nom": "vivant", "ok": bool(k.vivant().get("resultat", {}).get("vivant", false))})
	h.avance(100)
	resultats.append({"nom": "mort", "ok": not bool(k.vivant().get("resultat", {}).get("vivant", true))})
	h.avance(-90)
	k.bat()
	h.avance(30)
	resultats.append({"nom": "seuil", "ok": bool(k.vivant().get("resultat", {}).get("vivant", false)) and int(k.vivant().get("resultat", {}).get("ecart", 0)) == 30})
	h.avance(1)
	resultats.append({"nom": "ecart", "ok": not bool(k.vivant().get("resultat", {}).get("vivant", true)) and int(k.vivant().get("resultat", {}).get("ecart", 0)) == 31})
	var k2: HeartbeatKit = HeartbeatKit.new()
	k2.bat()
	resultats.append({"nom": "horloge_injectee", "ok": int(k2.historique().get("resultat", {}).get("battements", 0)) == 1})
	var i: int = 0
	while i < 60:
		k.bat()
		i += 1
	resultats.append({"nom": "historique", "ok": int(k.historique().get("resultat", {}).get("battements", 0)) == 50})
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
