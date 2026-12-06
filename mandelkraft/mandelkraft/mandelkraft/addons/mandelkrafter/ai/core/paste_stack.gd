class_name PastestackKit
extends RefCounted

# PasteStack : pile de presse-papiers. Empile les copies, depile
# la derniere, dedoublonne la copie consecutive identique, apercu
# tronque, plafond circulaire.

const PLAFOND: int = 20
const APERCU_MAX: int = 24

var _pile: Array = []

func _init() -> void:
	pass

func copie(texte: String) -> Dictionary:
	if texte.length() < 1:
		return {"ok": false, "resultat": {}, "error": "texte vide"}
	if _pile.size() > 0 and str(_pile[_pile.size() - 1]) == texte:
		return {"ok": true, "resultat": {"empile": false, "total": _pile.size()}, "error": ""}
	if _pile.size() >= PLAFOND:
		_pile.pop_front()
	_pile.append(texte)
	return {"ok": true, "resultat": {"empile": true, "total": _pile.size()}, "error": ""}

func colle() -> Dictionary:
	if _pile.is_empty():
		return {"ok": false, "resultat": {}, "error": "pile vide"}
	var texte: String = str(_pile[_pile.size() - 1])
	_pile.pop_back()
	return {"ok": true, "resultat": {"texte": texte, "total": _pile.size()}, "error": ""}

func apercu() -> Dictionary:
	var lignes: Array = []
	for t in _pile:
		var texte: String = str(t)
		if texte.length() > APERCU_MAX:
			texte = texte.substr(0, APERCU_MAX) + "..."
		lignes.append(texte)
	return {"ok": true, "resultat": {"lignes": lignes, "total": _pile.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["copie(texte: String) -> Dictionary", "colle() -> Dictionary", "apercu() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "pastestackkit", "version": "1.3", "classe": "PastestackKit", "fichiers": ["addons/mandelkrafter/ai/core/paste_stack.gd", "tests/paste_stack_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: PastestackKit = PastestackKit.new()
	var v1: Dictionary = k.copie("premiere")
	resultats.append({"nom": "copie_ok", "ok": bool(v1.get("resultat", {}).get("empile", false))})
	var v2: Dictionary = k.colle()
	resultats.append({"nom": "colle", "ok": str(v2.get("resultat", {}).get("texte", "")) == "premiere" and int(v2.get("resultat", {}).get("total", 9)) == 0})
	k.copie("a")
	var v3: Dictionary = k.copie("a")
	resultats.append({"nom": "dedoublonne", "ok": not bool(v3.get("resultat", {}).get("empile", true)) and int(v3.get("resultat", {}).get("total", 0)) == 1})
	var p: PastestackKit = PastestackKit.new()
	for i in range(25):
		p.copie("texte " + str(i))
	var v4: Dictionary = p.apercu()
	resultats.append({"nom": "plafond", "ok": int(v4.get("resultat", {}).get("total", 0)) == 20 and str((v4.get("resultat", {}).get("lignes", [])[0] as String)) == "texte 5"})
	k.copie("un texte vraiment beaucoup trop long pour l apercu")
	var v5: Dictionary = k.apercu()
	var lignes: Array = v5.get("resultat", {}).get("lignes", []) as Array
	resultats.append({"nom": "apercu", "ok": str(lignes[lignes.size() - 1]).ends_with("...")})
	resultats.append({"nom": "vide", "ok": not bool(k.colle().get("ok", true))})
	resultats.append({"nom": "texte_vide", "ok": not bool(k.copie("").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
