class_name ArchiveliteKit
extends RefCounted
var horloge: Callable = Callable()

# ArchiveLite : archive legere en memoire. Entrees nommees
# horodatees via une horloge injectable ; purge des entrees
# plus vieilles qu un age donne ; plafond d entrees et de
# taille ; entree inconnue refusee.

const PLAFOND_ENTREES: int = 30
const PLAFOND_TAILLE: int = 500

var _horloge: Object
var _entrees: Dictionary = {}

func _init(horloge: Object = null) -> void:
	if horloge != null and horloge.has_method("maintenant"):
		_horloge = horloge
	else:
		_horloge = HorlogeInterne.new()

func range(nom: String, contenu: String) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if contenu.length() < 1 or contenu.length() > PLAFOND_TAILLE:
		return {"ok": false, "resultat": {}, "error": "contenu invalide"}
	if not _entrees.has(nom) and _entrees.size() >= PLAFOND_ENTREES:
		return {"ok": false, "resultat": {}, "error": "plafond d entrees atteint"}
	_entrees[nom] = {"contenu": contenu, "moment": int(_horloge.maintenant())}
	return {"ok": true, "resultat": {"nom": nom, "moment": int(_horloge.maintenant())}, "error": ""}

func lit(nom: String) -> Dictionary:
	if not _entrees.has(nom):
		return {"ok": false, "resultat": {}, "error": "entree inconnue : " + nom}
	var e: Dictionary = _entrees[nom] as Dictionary
	return {"ok": true, "resultat": {"nom": nom, "contenu": str(e.get("contenu", "")), "moment": int(e.get("moment", 0))}, "error": ""}

func purge(age_max: int) -> Dictionary:
	if age_max < 1:
		return {"ok": false, "resultat": {}, "error": "age invalide : " + str(age_max)}
	var maintenant: int = int(_horloge.maintenant())
	var supprimes: int = 0
	var a_supprimer: Array = []
	for nom in _entrees.keys():
		var e: Dictionary = _entrees[nom] as Dictionary
		if maintenant - int(e.get("moment", 0)) > age_max:
			a_supprimer.append(str(nom))
	for nom in a_supprimer:
		_entrees.erase(nom)
		supprimes += 1
	return {"ok": true, "resultat": {"supprimes": supprimes, "total": _entrees.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["range(nom: String, contenu: String) -> Dictionary", "lit(nom: String) -> Dictionary", "purge(age_max: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "archivelitekit", "version": "1.3", "classe": "ArchiveliteKit", "fichiers": ["addons/mandelkrafter/ai/core/archive_lite.gd", "tests/archive_lite_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var h: HorlogeInterne = HorlogeInterne.new()
	var k: ArchiveliteKit = ArchiveliteKit.new(h)
	k.range("rapport_j1", "contenu 1")
	resultats.append({"nom": "range", "ok": bool(k.lit("rapport_j1").get("ok", false))})
	resultats.append({"nom": "lit", "ok": str(k.lit("rapport_j1").get("resultat", {}).get("contenu", "")) == "contenu 1"})
	h.avance(100)
	k.range("rapport_j2", "contenu 2")
	var p1: Dictionary = k.purge(50)
	resultats.append({"nom": "purge_age", "ok": int(p1.get("resultat", {}).get("supprimes", 0)) == 1 and not bool(k.lit("rapport_j1").get("ok", true))})
	resultats.append({"nom": "purge_recent", "ok": bool(k.lit("rapport_j2").get("ok", true))})
	resultats.append({"nom": "inconnu", "ok": not bool(k.lit("fantome").get("ok", true))})
	var longue: String = ""
	var i: int = 0
	while i <= PLAFOND_TAILLE:
		longue += "x"
		i += 1
	resultats.append({"nom": "taille", "ok": not bool(k.range("longue", longue).get("ok", true))})
	var gros: ArchiveliteKit = ArchiveliteKit.new()
	var j: int = 0
	while j < 30:
		gros.range("e" + str(j), "x")
		j += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.range("de_trop", "x").get("ok", true))})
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
