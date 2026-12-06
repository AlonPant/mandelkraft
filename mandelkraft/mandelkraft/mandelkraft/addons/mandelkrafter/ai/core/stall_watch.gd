class_name StallwatchKit
extends RefCounted
var horloge: Callable = Callable()

# StallWatch : detecteur de blocage. Une valeur de progression
# avancee a la main ; l horloge injectable donne le temps. Si la
# valeur n a pas bouge depuis SEUIL secondes, le statut passe a
# bloque. Une nouvelle progression remet le compteur et compte
# une reprise. Nombre de blocages cumules.

const SEUIL: int = 60

var _horloge: Object
var _valeur: int = 0
var _dernier_mouvement: int = 0
var _bloque: bool = false
var _blocages: int = 0

func _init(horloge: Object = null) -> void:
	if horloge != null and horloge.has_method("maintenant"):
		_horloge = horloge
	else:
		_horloge = HorlogeInterne.new()
	_dernier_mouvement = int(_horloge.maintenant())

func avance(pas: int) -> Dictionary:
	if pas < 1 or pas > 1000:
		return {"ok": false, "resultat": {}, "error": "pas invalide : " + str(pas)}
	_valeur += pas
	_dernier_mouvement = int(_horloge.maintenant())
	if _bloque:
		_bloque = false
	return {"ok": true, "resultat": {"valeur": _valeur}, "error": ""}

func statut() -> Dictionary:
	var t: int = int(_horloge.maintenant())
	if not _bloque and t - _dernier_mouvement > SEUIL:
		_bloque = true
		_blocages += 1
	return {"ok": true, "resultat": {"bloque": _bloque, "blocages": _blocages, "valeur": _valeur}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["avance(pas: int) -> Dictionary", "statut() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "stallwatchkit", "version": "1.3", "classe": "StallwatchKit", "fichiers": ["addons/mandelkrafter/ai/core/stall_watch.gd", "tests/stall_watch_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var h: HorlogeInterne = HorlogeInterne.new()
	var k: StallwatchKit = StallwatchKit.new(h)
	k.avance(10)
	resultats.append({"nom": "actif", "ok": not bool(k.statut().get("resultat", {}).get("bloque", true))})
	h.avance(100)
	resultats.append({"nom": "seuil_bloque", "ok": bool(k.statut().get("resultat", {}).get("bloque", false))})
	k.avance(5)
	resultats.append({"nom": "reprise", "ok": not bool(k.statut().get("resultat", {}).get("bloque", true))})
	resultats.append({"nom": "progression", "ok": int(k.statut().get("resultat", {}).get("valeur", 0)) == 15})
	resultats.append({"nom": "blocages_comptes", "ok": int(k.statut().get("resultat", {}).get("blocages", 9)) == 1})
	resultats.append({"nom": "pas_invalide", "ok": not bool(k.avance(0).get("ok", true))})
	var k2: StallwatchKit = StallwatchKit.new()
	k2.avance(1)
	resultats.append({"nom": "horloge_injectee", "ok": not bool(k2.statut().get("resultat", {}).get("bloque", true))})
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
