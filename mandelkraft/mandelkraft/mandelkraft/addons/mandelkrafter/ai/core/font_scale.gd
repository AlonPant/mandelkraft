class_name FontscaleKit
extends RefCounted

# FontScale : echelle de police. Niveaux de 0.75 a 2.0 par pas
# de 0.25, valeur demandee arrondie au pas le plus proche,
# conversion en pixels (base 16), historique plafonne des
# changements.

const NIVEAU_MIN: float = 0.75
const NIVEAU_MAX: float = 2.0
const PAS: float = 0.25
const BASE_PIXELS: int = 16
const PLAFOND_HISTORIQUE: int = 50

var _niveau: float = 1.0
var _historique: Array = []

func _init() -> void:
	pass

func _arrondit(valeur: float) -> float:
	var pas: int = int(round(valeur / PAS))
	var niveau: float = float(pas) * PAS
	if niveau < NIVEAU_MIN:
		niveau = NIVEAU_MIN
	if niveau > NIVEAU_MAX:
		niveau = NIVEAU_MAX
	return niveau

func regle(valeur: float) -> Dictionary:
	if valeur < 0.0 or valeur > 3.0:
		return {"ok": false, "resultat": {}, "error": "valeur aberrante : " + str(valeur)}
	var niveau: float = _arrondit(valeur)
	if niveau != _niveau:
		_historique.append({"de": _niveau, "vers": niveau})
		while _historique.size() > PLAFOND_HISTORIQUE:
			_historique.pop_front()
	_niveau = niveau
	return {"ok": true, "resultat": {"niveau": _niveau}, "error": ""}

func pixels() -> Dictionary:
	return {"ok": true, "resultat": {"pixels": int(round(_niveau * float(BASE_PIXELS))), "niveau": _niveau}, "error": ""}

func historique() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _historique.size(), "lignes": _historique}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["regle(valeur: float) -> Dictionary", "pixels() -> Dictionary", "historique() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "fontscalekit", "version": "1.3", "classe": "FontscaleKit", "fichiers": ["addons/mandelkrafter/ai/core/font_scale.gd", "tests/font_scale_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: FontscaleKit = FontscaleKit.new()
	resultats.append({"nom": "niveau_defaut", "ok": int(k.pixels().get("resultat", {}).get("pixels", 0)) == 16})
	var v1: Dictionary = k.regle(1.1)
	resultats.append({"nom": "arrondi_pas", "ok": int(v1.get("resultat", {}).get("niveau", 0) * 100) == 100})
	var v2: Dictionary = k.regle(9.0)
	resultats.append({"nom": "plage_refusee", "ok": not bool(v2.get("ok", true))})
	k.regle(1.5)
	resultats.append({"nom": "pixels", "ok": int(k.pixels().get("resultat", {}).get("pixels", 0)) == 24})
	k.regle(2.0)
	k.regle(0.75)
	resultats.append({"nom": "historique", "ok": int(k.historique().get("resultat", {}).get("entrees", 0)) == 3})
	var p: FontscaleKit = FontscaleKit.new()
	for i in range(60):
		p.regle(1.0 + float(i % 5) * 0.25)
	resultats.append({"nom": "serie_changements", "ok": int(p.historique().get("resultat", {}).get("entrees", 0)) == 50})
	var r: FontscaleKit = FontscaleKit.new()
	r.regle(2.0)
	r.regle(1.0)
	resultats.append({"nom": "retour_defaut", "ok": int(r.pixels().get("resultat", {}).get("pixels", 0)) == 16})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
