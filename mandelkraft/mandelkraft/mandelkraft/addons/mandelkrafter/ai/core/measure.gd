class_name MeasureKit
extends RefCounted
var horloge: Callable = Callable()

# Measure : mesures simples. Moyenne, minimum et maximum d une
# liste d entiers (liste vide refusee, plafond d echantillons) ;
# duree entre deux instants avec horloge injectable.

const PLAFOND_ECHANTILLONS: int = 1000

var _horloge: Object

func _init(horloge: Object = null) -> void:
	if horloge != null and horloge.has_method("maintenant"):
		_horloge = horloge
	else:
		_horloge = HorlogeInterne.new()

func stats(valeurs: Array) -> Dictionary:
	if valeurs.size() == 0:
		return {"ok": false, "resultat": {}, "error": "liste vide"}
	if valeurs.size() > PLAFOND_ECHANTILLONS:
		return {"ok": false, "resultat": {}, "error": "plafond d echantillons : " + str(valeurs.size())}
	var somme: int = 0
	var mini: int = int(valeurs[0])
	var maxi: int = int(valeurs[0])
	for v in valeurs:
		var n: int = int(v)
		somme += n
		if n < mini:
			mini = n
		if n > maxi:
			maxi = n
	var moyenne: int = int(somme / valeurs.size())
	return {"ok": true, "resultat": {"moyenne": moyenne, "min": mini, "max": maxi, "total": valeurs.size()}, "error": ""}

func maintenant() -> int:
	return int(_horloge.maintenant())

func duree(debut: int, fin: int) -> Dictionary:
	if fin < debut:
		return {"ok": false, "resultat": {}, "error": "duree negative"}
	return {"ok": true, "resultat": {"duree": fin - debut}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["stats(valeurs: Array) -> Dictionary", "maintenant() -> int", "duree(debut: int, fin: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "measurekit", "version": "1.3", "classe": "MeasureKit", "fichiers": ["addons/mandelkrafter/ai/core/measure.gd", "tests/measure_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: MeasureKit = MeasureKit.new()
	var s: Dictionary = k.stats([10, 20, 30, 40]).get("resultat", {})
	resultats.append({"nom": "moyenne", "ok": int(s.get("moyenne", 0)) == 25})
	resultats.append({"nom": "min_max", "ok": int(s.get("min", 0)) == 10 and int(s.get("max", 0)) == 40})
	resultats.append({"nom": "liste_vide", "ok": not bool(k.stats([]).get("ok", true))})
	var s2: Dictionary = k.stats([-5, 5, 0]).get("resultat", {})
	resultats.append({"nom": "negatifs", "ok": int(s2.get("min", 9)) == -5 and int(s2.get("moyenne", 9)) == 0})
	var gros: Array = []
	var i: int = 0
	while i <= PLAFOND_ECHANTILLONS:
		gros.append(1)
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(k.stats(gros).get("ok", true))})
	resultats.append({"nom": "duree", "ok": int(k.duree(10, 70).get("resultat", {}).get("duree", 0)) == 60})
	resultats.append({"nom": "duree_negative", "ok": not bool(k.duree(70, 10).get("ok", true))})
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
