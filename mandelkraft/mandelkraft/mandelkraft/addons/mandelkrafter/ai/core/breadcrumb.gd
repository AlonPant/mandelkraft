class_name BreadcrumbKit
extends RefCounted

# Breadcrumb : fil d ariane. Pile de segments, ajout, retrait du
# dernier, retour direct a un niveau (tronque la pile), rendu
# texte avec separateur, troncature au plafond de segments.

const PLAFOND: int = 8
const SEPARATEUR: String = " > "

var _segments: Array = []

func _init(racine: String = "racine") -> void:
	_segments.append(racine)

func _est_segment_valide(segment: String) -> bool:
	if segment.length() < 1 or segment.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_ -]+$")
	return regex.search(segment) != null

func va(segment: String) -> Dictionary:
	if not _est_segment_valide(segment):
		return {"ok": false, "resultat": {}, "error": "segment invalide : " + segment}
	if _segments.size() >= PLAFOND:
		return {"ok": false, "resultat": {}, "error": "plafond de segments atteint"}
	_segments.append(segment)
	return {"ok": true, "resultat": {"profondeur": _segments.size() - 1, "segment": segment}, "error": ""}

func retour_dernier() -> Dictionary:
	if _segments.size() <= 1:
		return {"ok": false, "resultat": {}, "error": "deja a la racine"}
	_segments.pop_back()
	return {"ok": true, "resultat": {"profondeur": _segments.size() - 1}, "error": ""}

func retour_niveau(profondeur: int) -> Dictionary:
	if profondeur < 0 or profondeur >= _segments.size():
		return {"ok": false, "resultat": {}, "error": "profondeur invalide : " + str(profondeur)}
	while _segments.size() > profondeur + 1:
		_segments.pop_back()
	return {"ok": true, "resultat": {"profondeur": _segments.size() - 1, "segment": str(_segments[_segments.size() - 1])}, "error": ""}

func rendu() -> Dictionary:
	return {"ok": true, "resultat": {"texte": SEPARATEUR.join(_segments), "profondeur": _segments.size() - 1}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["va(segment: String) -> Dictionary", "retour_dernier() -> Dictionary", "retour_niveau(profondeur: int) -> Dictionary", "rendu() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "breadcrumbkit", "version": "1.3", "classe": "BreadcrumbKit", "fichiers": ["addons/mandelkrafter/ai/core/breadcrumb.gd", "tests/breadcrumb_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: BreadcrumbKit = BreadcrumbKit.new("projet")
	var v1: Dictionary = k.va("dossier")
	resultats.append({"nom": "segment_ok", "ok": bool(v1.get("ok", false)) and int(v1.get("resultat", {}).get("profondeur", 0)) == 1})
	k.va("fichier")
	var v2: Dictionary = k.retour_dernier()
	resultats.append({"nom": "retour_dernier", "ok": bool(v2.get("ok", false)) and int(v2.get("resultat", {}).get("profondeur", 9)) == 1})
	k.va("fichier")
	k.va("details")
	var v3: Dictionary = k.retour_niveau(1)
	resultats.append({"nom": "retour_niveau", "ok": str(v3.get("resultat", {}).get("segment", "")) == "dossier"})
	var v4: Dictionary = k.rendu()
	resultats.append({"nom": "rendu", "ok": (v4.get("resultat", {}).get("texte", "") as String) == "projet > dossier"})
	var p: BreadcrumbKit = BreadcrumbKit.new("r")
	var plein: bool = false
	for i in range(9):
		var v: Dictionary = p.va("n" + str(i))
		if i == 8 and not bool(v.get("ok", true)):
			plein = true
	resultats.append({"nom": "troncature", "ok": plein})
	resultats.append({"nom": "segment_vide", "ok": not bool(k.va("").get("ok", true))})
	var v5: Dictionary = k.retour_niveau(0)
	resultats.append({"nom": "racine", "ok": str(v5.get("resultat", {}).get("segment", "")) == "projet" and int(k.rendu().get("resultat", {}).get("profondeur", 9)) == 0})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
