class_name TestseedKit
extends RefCounted

# TestSeed : graines de test reproductibles. La graine d un test
# est derivee de son nom par un hash simple (somme ponderee des
# caracteres) combine a la graine maitresse. Meme nom = meme
# graine. Journal plafonne des graines produites.

const PLAFOND_JOURNAL: int = 100

var _maitresse: int
var _journal: Array = []

func _init(maitresse: int = 1) -> void:
	_maitresse = maitresse

func _hash_nom(nom: String) -> int:
	var h: int = 0
	var i: int = 0
	while i < nom.length():
		h = (h * 31 + nom.unicode_at(i)) % 2147483647
		i += 1
	return h

func graine(nom: String) -> Dictionary:
	if nom.length() < 1 or nom.length() > 64:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	var h: int = _hash_nom(nom)
	var graine: int = (h + _maitresse) % 2147483647
	if graine == 0:
		graine = 1
	_journal.append({"nom": nom, "graine": graine})
	while _journal.size() > PLAFOND_JOURNAL:
		_journal.pop_front()
	return {"ok": true, "resultat": {"nom": nom, "graine": graine}, "error": ""}

func journal() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _journal.size(), "lignes": _journal}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["graine(nom: String) -> Dictionary", "journal() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "testseedkit", "version": "1.3", "classe": "TestseedKit", "fichiers": ["addons/mandelkrafter/ai/core/test_seed.gd", "tests/test_seed_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var a: TestseedKit = TestseedKit.new(7)
	var b: TestseedKit = TestseedKit.new(7)
	var g1: Dictionary = a.graine("lecture_fichier")
	resultats.append({"nom": "graine_ok", "ok": bool(g1.get("ok", false)) and int(g1.get("resultat", {}).get("graine", 0)) > 0})
	var g2: Dictionary = a.graine("lecture_fichier")
	resultats.append({"nom": "reproductible", "ok": int(g1.get("resultat", {}).get("graine", 0)) == int(g2.get("resultat", {}).get("graine", 0))})
	var g3: Dictionary = a.graine("ecriture_fichier")
	resultats.append({"nom": "noms_differents", "ok": int(g3.get("resultat", {}).get("graine", 0)) != int(g1.get("resultat", {}).get("graine", 0))})
	resultats.append({"nom": "journal", "ok": int(a.journal().get("resultat", {}).get("entrees", 0)) == 3})
	var c: TestseedKit = TestseedKit.new(99)
	var g4: Dictionary = c.graine("lecture_fichier")
	resultats.append({"nom": "graine_maitresse", "ok": int(g4.get("resultat", {}).get("graine", 0)) != int(g1.get("resultat", {}).get("graine", 0))})
	resultats.append({"nom": "nom_invalide", "ok": not bool(a.graine("").get("ok", true))})
	var non_nulles: bool = true
	for e in a.journal().get("resultat", {}).get("lignes", []) as Array:
		if int((e as Dictionary).get("graine", 0)) <= 0:
			non_nulles = false
	resultats.append({"nom": "graine_non_nulle", "ok": non_nulles})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
