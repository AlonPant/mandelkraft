class_name FocusmodeKit
extends RefCounted

# FocusMode : mode concentration. Pendant la fenetre (duree
# declaree, horloge interne), seules les categories prioritaires
# passent ; les autres vont en file d attente et sont liberees a
# la fin de la fenetre.

const PLAFOND_FILE: int = 100
const CATEGORIES_PRIORITAIRES: Array = ["erreur", "securite"]

var _actif_jusqu_a: int = -1
var _maintenant: int = 0
var _file: Array = []

func _init() -> void:
	pass

func avancer(secondes: int) -> void:
	if secondes > 0:
		_maintenant += secondes

func active(duree: int) -> Dictionary:
	if duree < 1 or duree > 3600:
		return {"ok": false, "resultat": {}, "error": "duree invalide : " + str(duree)}
	_actif_jusqu_a = _maintenant + duree
	return {"ok": true, "resultat": {"actif_jusqu_a": _actif_jusqu_a}, "error": ""}

func _est_actif() -> bool:
	return _maintenant < _actif_jusqu_a

func notifie(categorie: String, message: String) -> Dictionary:
	if categorie.length() < 1:
		return {"ok": false, "resultat": {}, "error": "categorie vide"}
	if message.length() < 1:
		return {"ok": false, "resultat": {}, "error": "message vide"}
	if not _est_actif():
		return {"ok": true, "resultat": {"passe": true, "file": 0}, "error": ""}
	for c in CATEGORIES_PRIORITAIRES:
		if str(c) == categorie:
			return {"ok": true, "resultat": {"passe": true, "file": _file.size()}, "error": ""}
	if _file.size() >= PLAFOND_FILE:
		return {"ok": false, "resultat": {}, "error": "file de diffusion pleine"}
	_file.append({"categorie": categorie, "message": message, "quand": _maintenant})
	return {"ok": true, "resultat": {"passe": false, "file": _file.size()}, "error": ""}

func libere() -> Dictionary:
	var en_attente: Array = _file
	_file = []
	return {"ok": true, "resultat": {"liberees": en_attente.size(), "messages": en_attente}, "error": ""}

func etat() -> Dictionary:
	return {"ok": true, "resultat": {"actif": _est_actif(), "restant": maxi(0, _actif_jusqu_a - _maintenant), "file": _file.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["avancer(secondes: int) -> void", "active(duree: int) -> Dictionary", "notifie(categorie: String, message: String) -> Dictionary", "libere() -> Dictionary", "etat() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "focusmodekit", "version": "1.3", "classe": "FocusmodeKit", "fichiers": ["addons/mandelkrafter/ai/core/focus_mode.gd", "tests/focus_mode_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: FocusmodeKit = FocusmodeKit.new()
	k.active(100)
	resultats.append({"nom": "active", "ok": bool(k.etat().get("resultat", {}).get("actif", false))})
	var v1: Dictionary = k.notifie("erreur", "disque plein")
	resultats.append({"nom": "prioritaire_passe", "ok": bool(v1.get("resultat", {}).get("passe", false))})
	var v2: Dictionary = k.notifie("info", "build termine")
	resultats.append({"nom": "non_prioritaire_bloquee", "ok": not bool(v2.get("resultat", {}).get("passe", true)) and int(v2.get("resultat", {}).get("file", 0)) == 1})
	k.avancer(100)
	var v3: Dictionary = k.notifie("info", "apres la fenetre")
	resultats.append({"nom": "expire", "ok": bool(v3.get("resultat", {}).get("passe", false))})
	var d: FocusmodeKit = FocusmodeKit.new()
	d.active(10)
	d.notifie("info", "a")
	d.notifie("info", "b")
	d.avancer(10)
	var v4: Dictionary = d.libere()
	resultats.append({"nom": "file_liberation", "ok": int(v4.get("resultat", {}).get("liberees", 0)) == 2})
	resultats.append({"nom": "categorie_vide", "ok": not bool(k.notifie("", "x").get("ok", true))})
	resultats.append({"nom": "duree_invalide", "ok": not bool(k.active(0).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
