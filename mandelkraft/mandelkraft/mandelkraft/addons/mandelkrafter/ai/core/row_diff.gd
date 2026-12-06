class_name RowdiffKit
extends RefCounted

# RowDiff : comparaison de deux tableaux de dictionnaires par cle
# primaire. Lignes ajoutees, supprimees, modifiees (liste des
# champs changes). Doublons de cle primaire refuses. Bilan compte.

var _dernier_bilan: Dictionary = {}

func _init() -> void:
	pass

func _indexe(lignes: Array, cle: String) -> Dictionary:
	var index: Dictionary = {}
	for l in lignes:
		var ligne: Dictionary = l as Dictionary
		if not ligne.has(cle):
			return {}
		var identifiant: String = str(ligne[cle])
		if index.has(identifiant):
			return {}
		index[identifiant] = ligne
	return index

func compare(avant: Array, apres: Array, cle: String) -> Dictionary:
	if cle.length() < 1:
		return {"ok": false, "resultat": {}, "error": "cle primaire vide"}
	var index_avant: Dictionary = _indexe(avant, cle)
	if index_avant.is_empty() and avant.size() > 0:
		return {"ok": false, "resultat": {}, "error": "cle primaire absente ou dupliquee dans avant"}
	var index_apres: Dictionary = _indexe(apres, cle)
	if index_apres.is_empty() and apres.size() > 0:
		return {"ok": false, "resultat": {}, "error": "cle primaire absente ou dupliquee dans apres"}
	var ajoutees: Array = []
	var supprimees: Array = []
	var modifiees: Array = []
	for identifiant in index_apres.keys():
		if not index_avant.has(identifiant):
			ajoutees.append(identifiant)
			continue
		var ligne_avant: Dictionary = index_avant[identifiant] as Dictionary
		var ligne_apres: Dictionary = index_apres[identifiant] as Dictionary
		var champs_changes: Array = []
		for champ in ligne_apres.keys():
			if not ligne_avant.has(champ) or str(ligne_avant[champ]) != str(ligne_apres[champ]):
				champs_changes.append(str(champ))
		if champs_changes.size() > 0:
			modifiees.append({"cle": identifiant, "champs": champs_changes})
	for identifiant in index_avant.keys():
		if not index_apres.has(identifiant):
			supprimees.append(identifiant)
	_dernier_bilan = {"ajoutees": ajoutees.size(), "supprimees": supprimees.size(), "modifiees": modifiees.size()}
	return {"ok": true, "resultat": {"ajoutees": ajoutees, "supprimees": supprimees, "modifiees": modifiees, "bilan": _dernier_bilan}, "error": ""}

func bilan() -> Dictionary:
	return {"ok": true, "resultat": _dernier_bilan, "error": ""}

func aide() -> Array:
	var methodes: Array = ["compare(avant: Array, apres: Array, cle: String) -> Dictionary", "bilan() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "rowdiffkit", "version": "1.3", "classe": "RowdiffKit", "fichiers": ["addons/mandelkrafter/ai/core/row_diff.gd", "tests/row_diff_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: RowdiffKit = RowdiffKit.new()
	var avant: Array = [{"id": "1", "nom": "alice"}, {"id": "2", "nom": "bob"}]
	var apres: Array = [{"id": "2", "nom": "bob"}, {"id": "3", "nom": "carla"}, {"id": "1", "nom": "alice2"}]
	var v1: Dictionary = k.compare(avant, apres, "id")
	var r1: Dictionary = v1.get("resultat", {}) as Dictionary
	resultats.append({"nom": "ajoutes", "ok": (r1.get("ajoutees", []) as Array).has("3")})
	resultats.append({"nom": "modifiees", "ok": int((r1.get("modifiees", []) as Array).size()) == 1 and ((r1.get("modifiees", [])[0] as Dictionary).get("champs", []) as Array).has("nom")})
	var v2: Dictionary = k.compare(apres, avant, "id")
	resultats.append({"nom": "supprimees", "ok": (v2.get("resultat", {}).get("supprimees", []) as Array).has("3")})
	var v3: Dictionary = k.compare(avant, avant.duplicate(true), "id")
	var r3: Dictionary = v3.get("resultat", {}) as Dictionary
	resultats.append({"nom": "sans_changement", "ok": int(r3.get("bilan", {}).get("ajoutees", 1)) == 0 and int(r3.get("bilan", {}).get("modifiees", 1)) == 0 and int(r3.get("bilan", {}).get("supprimees", 1)) == 0})
	var sans_cle: Array = [{"nom": "alice"}]
	resultats.append({"nom": "cle_primaire_manquante", "ok": not bool(k.compare(sans_cle, [], "id").get("ok", true))})
	var doublon: Array = [{"id": "1"}, {"id": "1"}]
	resultats.append({"nom": "doublon_refuse", "ok": not bool(k.compare(doublon, [], "id").get("ok", true))})
	resultats.append({"nom": "bilan", "ok": int(k.bilan().get("resultat", {}).get("modifiees", 9)) == 0})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
