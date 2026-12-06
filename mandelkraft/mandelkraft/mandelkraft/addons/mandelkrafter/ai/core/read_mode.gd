class_name ReadmodeKit
extends RefCounted

# ReadMode : mode lecture. Largeur de colonne reglable (plage
# 40 a 120 colonnes), liste declaree de panneaux secondaires
# masques quand le mode est actif, etat exporte pour l interface.

const LARGEUR_MIN: int = 40
const LARGEUR_MAX: int = 120
const LARGEUR_DEFAUT: int = 80

var _actif: bool = false
var _largeur: int = LARGEUR_DEFAUT
var _panneaux: Array = []

func _init(panneaux: Array = []) -> void:
	for p in panneaux:
		_panneaux.append(str(p))

func bascule() -> Dictionary:
	_actif = not _actif
	return {"ok": true, "resultat": {"actif": _actif}, "error": ""}

func largeur(valeur: int) -> Dictionary:
	if valeur < LARGEUR_MIN or valeur > LARGEUR_MAX:
		return {"ok": false, "resultat": {}, "error": "largeur hors plage : " + str(valeur)}
	_largeur = valeur
	return {"ok": true, "resultat": {"largeur": _largeur}, "error": ""}

func etat() -> Dictionary:
	var masques: Array = []
	if _actif:
		for p in _panneaux:
			masques.append(p)
	return {"ok": true, "resultat": {"actif": _actif, "largeur": _largeur, "masques": masques}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["bascule() -> Dictionary", "largeur(valeur: int) -> Dictionary", "etat() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "readmodekit", "version": "1.3", "classe": "ReadmodeKit", "fichiers": ["addons/mandelkrafter/ai/core/read_mode.gd", "tests/read_mode_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ReadmodeKit = ReadmodeKit.new(["explorateur", "journal"])
	var v1: Dictionary = k.bascule()
	resultats.append({"nom": "activation", "ok": bool(v1.get("resultat", {}).get("actif", false))})
	var v2: Dictionary = k.bascule()
	resultats.append({"nom": "desactivation", "ok": not bool(v2.get("resultat", {}).get("actif", true))})
	var v3: Dictionary = k.largeur(200)
	resultats.append({"nom": "largeur_plafonnee", "ok": not bool(v3.get("ok", true))})
	k.bascule()
	var v4: Dictionary = k.etat()
	var masques: Array = v4.get("resultat", {}).get("masques", []) as Array
	resultats.append({"nom": "panneaux_masques", "ok": masques.has("explorateur") and masques.has("journal")})
	resultats.append({"nom": "etat_exporte", "ok": bool(v4.get("resultat", {}).get("actif", false)) and int(v4.get("resultat", {}).get("largeur", 0)) == 80})
	var v5: Dictionary = k.largeur(10)
	resultats.append({"nom": "largeur_invalide", "ok": not bool(v5.get("ok", true))})
	k.bascule()
	var v6: Dictionary = k.etat()
	resultats.append({"nom": "panneaux_visibles", "ok": int((v6.get("resultat", {}).get("masques", []) as Array).size()) == 0})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
