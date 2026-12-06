class_name IdentKit
extends RefCounted

# Ident : cles numeriques stables pour les entrees. Hash simple
# (somme ponderee des caracteres modulo un nombre premier).
# Meme chaine = meme cle. Verification chaine/cle disponible.
# Journal plafonne des cles produites.

const PREMIER: int = 2147483647
const PLAFOND_JOURNAL: int = 100

var _journal: Array = []

func _init() -> void:
	pass

func cle(chaine: String) -> Dictionary:
	if chaine.length() < 1 or chaine.length() > 200:
		return {"ok": false, "resultat": {}, "error": "chaine invalide"}
	var h: int = 0
	var i: int = 0
	while i < chaine.length():
		h = (h * 31 + chaine.unicode_at(i)) % PREMIER
		i += 1
	if h == 0:
		h = 1
	_journal.append({"chaine": chaine, "cle": h})
	while _journal.size() > PLAFOND_JOURNAL:
		_journal.pop_front()
	return {"ok": true, "resultat": {"chaine": chaine, "cle": h}, "error": ""}

func verifie(chaine: String, cle_attendue: int) -> Dictionary:
	var v: Dictionary = cle(chaine)
	if not bool(v.get("ok", false)):
		return v
	var ok: bool = int(v.get("resultat", {}).get("cle", 0)) == cle_attendue
	return {"ok": true, "resultat": {"correspond": ok}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["cle(chaine: String) -> Dictionary", "verifie(chaine: String, cle_attendue: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "identkit", "version": "1.3", "classe": "IdentKit", "fichiers": ["addons/mandelkrafter/ai/core/ident.gd", "tests/ident_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: IdentKit = IdentKit.new()
	var c1: Dictionary = k.cle("fichier_alpha")
	resultats.append({"nom": "cle_stable", "ok": bool(c1.get("ok", false)) and int(c1.get("resultat", {}).get("cle", 0)) > 0})
	var c2: Dictionary = k.cle("fichier_alpha")
	resultats.append({"nom": "cle_stable_bis", "ok": int(c1.get("resultat", {}).get("cle", 0)) == int(c2.get("resultat", {}).get("cle", 0))})
	var c3: Dictionary = k.cle("fichier_beta")
	resultats.append({"nom": "cles_differentes", "ok": int(c3.get("resultat", {}).get("cle", 0)) != int(c1.get("resultat", {}).get("cle", 0))})
	resultats.append({"nom": "chaine_vide", "ok": not bool(k.cle("").get("ok", true))})
	resultats.append({"nom": "verifie_ok", "ok": bool(k.verifie("fichier_alpha", int(c1.get("resultat", {}).get("cle", 0))).get("resultat", {}).get("correspond", false))})
	resultats.append({"nom": "verifie_ko", "ok": not bool(k.verifie("fichier_alpha", 12345).get("resultat", {}).get("correspond", true))})
	var maj: Dictionary = k.cle("Fichier_Alpha")
	resultats.append({"nom": "casse", "ok": int(maj.get("resultat", {}).get("cle", 0)) != int(c1.get("resultat", {}).get("cle", 0))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
