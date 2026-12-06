class_name SnippetKit
extends RefCounted

# Snippet : bibliotheque d extraits de code. Extraits nommes
# avec langage et contenu ; recherche par mot cle dans le nom
# ou le contenu ; suppression ; snippet inconnu refuse ;
# plafond de snippets et de taille.

const PLAFOND_SNIPPETS: int = 30
const PLAFOND_TAILLE: int = 1000

var _snippets: Dictionary = {}

func _init() -> void:
	pass

func ajoute(nom: String, langage: String, contenu: String) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if langage.length() < 1 or langage.length() > 15:
		return {"ok": false, "resultat": {}, "error": "langage invalide : " + langage}
	if contenu.length() < 1 or contenu.length() > PLAFOND_TAILLE:
		return {"ok": false, "resultat": {}, "error": "contenu invalide"}
	if not _snippets.has(nom) and _snippets.size() >= PLAFOND_SNIPPETS:
		return {"ok": false, "resultat": {}, "error": "plafond de snippets atteint"}
	_snippets[nom] = {"langage": langage, "contenu": contenu}
	return {"ok": true, "resultat": {"nom": nom}, "error": ""}

func lit(nom: String) -> Dictionary:
	if not _snippets.has(nom):
		return {"ok": false, "resultat": {}, "error": "snippet inconnu : " + nom}
	var s: Dictionary = _snippets[nom] as Dictionary
	return {"ok": true, "resultat": {"nom": nom, "langage": str(s.get("langage", "")), "contenu": str(s.get("contenu", ""))}, "error": ""}

func cherche(mot: String) -> Dictionary:
	if mot.length() < 1 or mot.length() > 30:
		return {"ok": false, "resultat": {}, "error": "mot invalide : " + mot}
	var trouves: Array = []
	for nom in _snippets.keys():
		var s: Dictionary = _snippets[nom] as Dictionary
		var contenu: String = str(s.get("contenu", ""))
		if str(nom).find(mot) >= 0 or contenu.find(mot) >= 0:
			trouves.append(str(nom))
	return {"ok": true, "resultat": {"mot": mot, "trouves": trouves}, "error": ""}

func supprime(nom: String) -> Dictionary:
	if not _snippets.has(nom):
		return {"ok": false, "resultat": {}, "error": "snippet inconnu : " + nom}
	_snippets.erase(nom)
	return {"ok": true, "resultat": {"nom": nom}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(nom: String, langage: String, contenu: String) -> Dictionary", "lit(nom: String) -> Dictionary", "cherche(mot: String) -> Dictionary", "supprime(nom: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "snippetkit", "version": "1.3", "classe": "SnippetKit", "fichiers": ["addons/mandelkrafter/ai/core/snippet.gd", "tests/snippet_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: SnippetKit = SnippetKit.new()
	k.ajoute("tri_bulles", "gdscript", "func tri_bulles(liste: Array) -> void:")
	resultats.append({"nom": "ajoute", "ok": bool(k.lit("tri_bulles").get("ok", false))})
	resultats.append({"nom": "lit", "ok": str(k.lit("tri_bulles").get("resultat", {}).get("langage", "")) == "gdscript"})
	k.ajoute("tri_rapide", "gdscript", "func tri_rapide(liste: Array) -> Array:")
	var c1: Dictionary = k.cherche("tri")
	resultats.append({"nom": "cherche_nom", "ok": (c1.get("resultat", {}).get("trouves", []) as Array).size() == 2})
	var c2: Dictionary = k.cherche("rapide")
	resultats.append({"nom": "cherche_contenu", "ok": (c2.get("resultat", {}).get("trouves", []) as Array).has("tri_rapide")})
	k.supprime("tri_bulles")
	resultats.append({"nom": "supprime", "ok": not bool(k.lit("tri_bulles").get("ok", true))})
	resultats.append({"nom": "inconnu", "ok": not bool(k.lit("fantome").get("ok", true))})
	var gros: SnippetKit = SnippetKit.new()
	var i: int = 0
	while i < 30:
		gros.ajoute("s" + str(i), "gdscript", "pass")
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.ajoute("de_trop", "gdscript", "pass").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
