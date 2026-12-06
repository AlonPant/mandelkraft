class_name ScratchpadKit
extends RefCounted

# Scratchpad : bloc-notes temporaire. Notes nommees ecrites et
# relues ; ecrasement possible ; suppression ; liste des notes ;
# note inconnue refusee ; plafond de notes et de taille.

const PLAFOND_NOTES: int = 20
const PLAFOND_TAILLE: int = 2000

var _notes: Dictionary = {}

func _init() -> void:
	pass

func ecrit(nom: String, contenu: String) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if contenu.length() > PLAFOND_TAILLE:
		return {"ok": false, "resultat": {}, "error": "note trop longue : " + str(contenu.length())}
	if not _notes.has(nom) and _notes.size() >= PLAFOND_NOTES:
		return {"ok": false, "resultat": {}, "error": "plafond de notes atteint"}
	_notes[nom] = contenu
	return {"ok": true, "resultat": {"nom": nom, "taille": contenu.length()}, "error": ""}

func lit(nom: String) -> Dictionary:
	if not _notes.has(nom):
		return {"ok": false, "resultat": {}, "error": "note inconnue : " + nom}
	return {"ok": true, "resultat": {"nom": nom, "contenu": str(_notes[nom])}, "error": ""}

func supprime(nom: String) -> Dictionary:
	if not _notes.has(nom):
		return {"ok": false, "resultat": {}, "error": "note inconnue : " + nom}
	_notes.erase(nom)
	return {"ok": true, "resultat": {"nom": nom}, "error": ""}

func liste() -> Dictionary:
	var noms: Array = []
	for nom in _notes.keys():
		noms.append(str(nom))
	return {"ok": true, "resultat": {"total": noms.size(), "noms": noms}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ecrit(nom: String, contenu: String) -> Dictionary", "lit(nom: String) -> Dictionary", "supprime(nom: String) -> Dictionary", "liste() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "scratchpadkit", "version": "1.3", "classe": "ScratchpadKit", "fichiers": ["addons/mandelkrafter/ai/core/scratchpad.gd", "tests/scratchpad_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ScratchpadKit = ScratchpadKit.new()
	k.ecrit("brouillon", "premiere idee")
	var l1: Dictionary = k.lit("brouillon")
	resultats.append({"nom": "ecrit", "ok": bool(l1.get("ok", false))})
	resultats.append({"nom": "lit", "ok": str(l1.get("resultat", {}).get("contenu", "")) == "premiere idee"})
	k.ecrit("brouillon", "seconde idee")
	resultats.append({"nom": "ecrase", "ok": str(k.lit("brouillon").get("resultat", {}).get("contenu", "")) == "seconde idee"})
	k.ecrit("autre", "note b")
	resultats.append({"nom": "liste", "ok": int(k.liste().get("resultat", {}).get("total", 0)) == 2})
	k.supprime("autre")
	resultats.append({"nom": "supprime", "ok": int(k.liste().get("resultat", {}).get("total", 9)) == 1 and not bool(k.lit("autre").get("ok", true))})
	resultats.append({"nom": "inconnu", "ok": not bool(k.lit("fantome").get("ok", true))})
	var longue: String = ""
	var i: int = 0
	while i <= PLAFOND_TAILLE:
		longue += "x"
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(k.ecrit("longue", longue).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
