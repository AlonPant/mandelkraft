class_name FixturegenKit
extends RefCounted

# FixtureGen : generation de jeux d essai deterministes. Une
# fixture nommee est un tableau de dictionnaires produit depuis
# une graine : meme nom + meme graine = meme contenu. Taille
# parametrable et plafonnee, catalogue des fixtures produites.

const TAILLE_MAX: int = 100

var _graine: int
var _catalogue: Dictionary = {}

func _init(graine: int = 1) -> void:
	_graine = graine

func _suivant() -> int:
	_graine = (_graine * 1103515245 + 12345) % 2147483648
	return _graine

func produit(nom: String, taille: int) -> Dictionary:
	if nom.length() < 1 or nom.length() > 32:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if taille < 1 or taille > TAILLE_MAX:
		return {"ok": false, "resultat": {}, "error": "taille invalide : " + str(taille)}
	var lignes: Array = []
	var i: int = 0
	while i < taille:
		var valeur: int = _suivant()
		lignes.append({"nom": nom + "_" + str(i), "valeur": valeur % 1000, "actif": valeur % 2 == 0})
		i += 1
	_catalogue[nom] = taille
	return {"ok": true, "resultat": {"nom": nom, "lignes": lignes, "total": lignes.size()}, "error": ""}

func catalogue() -> Dictionary:
	return {"ok": true, "resultat": {"fixtures": _catalogue}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["produit(nom: String, taille: int) -> Dictionary", "catalogue() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "fixturegenkit", "version": "1.3", "classe": "FixturegenKit", "fichiers": ["addons/mandelkrafter/ai/core/fixture_gen.gd", "tests/fixture_gen_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var a: FixturegenKit = FixturegenKit.new(7)
	var b: FixturegenKit = FixturegenKit.new(7)
	var v1: Dictionary = a.produit("clients", 5)
	resultats.append({"nom": "produit_ok", "ok": bool(v1.get("ok", false)) and int(v1.get("resultat", {}).get("total", 0)) == 5})
	var l1: Array = v1.get("resultat", {}).get("lignes", []) as Array
	var v2: Dictionary = b.produit("clients", 5)
	var l2: Array = v2.get("resultat", {}).get("lignes", []) as Array
	var pareil: bool = true
	var i: int = 0
	while i < 5:
		if JSON.stringify(l1[i]) != JSON.stringify(l2[i]):
			pareil = false
		i += 1
	resultats.append({"nom": "determinisme", "ok": pareil})
	var v3: Dictionary = a.produit("clients", 3)
	resultats.append({"nom": "taille_parametrable", "ok": int(v3.get("resultat", {}).get("total", 0)) == 3})
	var actifs: int = 0
	for l in l1:
		if bool((l as Dictionary).get("actif", false)):
			actifs += 1
	resultats.append({"nom": "champ_varie", "ok": actifs > 0 and actifs < 5})
	resultats.append({"nom": "catalogue", "ok": int(a.catalogue().get("resultat", {}).get("fixtures", {}).size()) == 1})
	resultats.append({"nom": "taille_invalide", "ok": not bool(a.produit("gros", 101).get("ok", true))})
	var v4: Dictionary = a.produit("clients", 4)
	resultats.append({"nom": "nouvel_appel", "ok": int(v4.get("resultat", {}).get("total", 0)) == 4 and int(a.catalogue().get("resultat", {}).get("fixtures", {}).get("clients", 0)) == 4})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
