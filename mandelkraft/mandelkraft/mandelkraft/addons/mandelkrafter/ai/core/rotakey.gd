class_name RotaKeyKit
extends RefCounted

# RotaKey : rotation de cles. Chaque generation porte une etiquette
# et une date de creation ; la rotation genere une nouvelle cle
# a partir d une graine deterministe, ne garde que N generations,
# et la verification distingue cle active, ancienne et inconnue.

const GENERATIONS_MAX: int = 3
const LONGUEUR_CLE: int = 16

var _historique: Array = []
var _graine: int

func _init(graine: int = 1) -> void:
	_graine = graine
	_rotation_interne("init")

func _suivant() -> int:
	_graine = (_graine * 1103515245 + 12345) % 2147483648
	return _graine

func _rotation_interne(etiquette: String) -> void:
	var caracteres: String = "abcdef0123456789"
	var cle: String = ""
	for i in range(LONGUEUR_CLE):
		cle += caracteres[_suivant() % caracteres.length()]
	_historique.append({"cle": cle, "etiquette": etiquette, "creation": _historique.size() + 1})
	while _historique.size() > GENERATIONS_MAX:
		_historique.pop_front()

func rotation() -> Dictionary:
	_rotation_interne("rotation_" + str(_historique.size() + 1))
	var active: Dictionary = _historique[_historique.size() - 1] as Dictionary
	return {"ok": true, "resultat": {"cle": str(active.get("cle", "")), "etiquette": str(active.get("etiquette", ""))}, "error": ""}

func active() -> Dictionary:
	if _historique.is_empty():
		return {"ok": false, "resultat": {}, "error": "aucune cle"}
	var active: Dictionary = _historique[_historique.size() - 1] as Dictionary
	return {"ok": true, "resultat": {"cle": str(active.get("cle", "")), "etiquette": str(active.get("etiquette", ""))}, "error": ""}

func verifie(cle: String) -> Dictionary:
	if cle.length() < 1:
		return {"ok": false, "resultat": {}, "error": "cle vide"}
	var i: int = _historique.size() - 1
	while i >= 0:
		var entree: Dictionary = _historique[i] as Dictionary
		if str(entree.get("cle", "")) == cle:
			if i == _historique.size() - 1:
				return {"ok": true, "resultat": {"statut": "active"}, "error": ""}
			return {"ok": true, "resultat": {"statut": "expiree"}, "error": ""}
		i -= 1
	return {"ok": true, "resultat": {"statut": "inconnue"}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["rotation() -> Dictionary", "active() -> Dictionary", "verifie(cle: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "rotakeykit", "version": "1.3", "classe": "RotaKeyKit", "fichiers": ["addons/mandelkrafter/ai/core/rotakey.gd", "tests/rotakey_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var a: RotaKeyKit = RotaKeyKit.new(7)
	var b: RotaKeyKit = RotaKeyKit.new(7)
	var v1: Dictionary = a.active()
	resultats.append({"nom": "premiere_cle", "ok": bool(v1.get("ok", false)) and (v1.get("resultat", {}).get("etiquette", "x") as String) == "rotation_1"})
	var c1: String = v1.get("resultat", {}).get("cle", "") as String
	var v2: Dictionary = a.rotation()
	var c2: String = v2.get("resultat", {}).get("cle", "") as String
	resultats.append({"nom": "rotation", "ok": bool(v2.get("ok", false)) and c2 != c1})
	a.rotation()
	a.rotation()
	var statut1: String = a.verifie(c1).get("resultat", {}).get("statut", "") as String
	resultats.append({"nom": "garde_generations", "ok": statut1 == "inconnue"})
	var v4: Dictionary = a.verifie(c2)
	resultats.append({"nom": "cle_active", "ok": (v4.get("resultat", {}).get("statut", "") as String) == "active"})
	resultats.append({"nom": "cle_inconnue", "ok": (a.verifie("ffffffffffffffff").get("resultat", {}).get("statut", "") as String) == "inconnue"})
	var w1: Dictionary = b.active()
	resultats.append({"nom": "etiquettes", "ok": (w1.get("resultat", {}).get("etiquette", "") as String) == "rotation_1"})
	var w2: Dictionary = b.rotation()
	var c3: String = w2.get("resultat", {}).get("cle", "") as String
	var a2: RotaKeyKit = RotaKeyKit.new(7)
	a2.rotation()
	var c4: String = a2.active().get("resultat", {}).get("cle", "") as String
	resultats.append({"nom": "graine_deterministe", "ok": c3 == c4})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
