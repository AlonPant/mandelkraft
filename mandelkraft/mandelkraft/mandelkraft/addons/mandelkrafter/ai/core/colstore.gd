class_name ColStoreKit
extends RefCounted

# ColStore : stockage par colonnes. Chaque cle de colonne garde
# un tableau de valeurs ; une ligne ajoutee complete les colonnes
# existantes (manquantes = chaine vide). Lecture par colonne ou
# par ligne reconstituee, plafond de lignes.

const PLAFOND_LIGNES: int = 500

var _colonnes: Dictionary = {}
var _n_lignes: int = 0

func _init() -> void:
	pass

func ajoute(ligne: Dictionary) -> Dictionary:
	if ligne.is_empty():
		return {"ok": false, "resultat": {}, "error": "ligne vide"}
	if _n_lignes >= PLAFOND_LIGNES:
		return {"ok": false, "resultat": {}, "error": "plafond de lignes atteint"}
	for cle in ligne.keys():
		var nom: String = str(cle)
		if not _colonnes.has(nom):
			_colonnes[nom] = []
			var tableau: Array = _colonnes[nom] as Array
			while tableau.size() < _n_lignes:
				tableau.append("")
		(_colonnes[nom] as Array).append(str(ligne[cle]))
	for nom in _colonnes.keys():
		var tableau: Array = _colonnes[nom] as Array
		while tableau.size() < _n_lignes + 1:
			tableau.append("")
	_n_lignes += 1
	return {"ok": true, "resultat": {"lignes": _n_lignes, "colonnes": _colonnes.size()}, "error": ""}

func colonne(nom: String) -> Dictionary:
	if not _colonnes.has(nom):
		return {"ok": false, "resultat": {}, "error": "colonne inconnue : " + nom}
	return {"ok": true, "resultat": {"valeurs": _colonnes[nom], "total": (_colonnes[nom] as Array).size()}, "error": ""}

func ligne(index: int) -> Dictionary:
	if index < 0 or index >= _n_lignes:
		return {"ok": false, "resultat": {}, "error": "index hors bornes : " + str(index)}
	var objet: Dictionary = {}
	for nom in _colonnes.keys():
		objet[nom] = str((_colonnes[nom] as Array)[index])
	return {"ok": true, "resultat": {"ligne": objet}, "error": ""}

func compte() -> Dictionary:
	return {"ok": true, "resultat": {"lignes": _n_lignes, "colonnes": _colonnes.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(ligne: Dictionary) -> Dictionary", "colonne(nom: String) -> Dictionary", "ligne(index: int) -> Dictionary", "compte() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "colstorekit", "version": "1.3", "classe": "ColStoreKit", "fichiers": ["addons/mandelkrafter/ai/core/colstore.gd", "tests/colstore_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ColStoreKit = ColStoreKit.new()
	var v1: Dictionary = k.ajoute({"nom": "alice", "age": "30"})
	resultats.append({"nom": "ajoute_ok", "ok": bool(v1.get("ok", false)) and int(v1.get("resultat", {}).get("lignes", 0)) == 1})
	var v2: Dictionary = k.colonne("nom")
	var valeurs: Array = v2.get("resultat", {}).get("valeurs", []) as Array
	resultats.append({"nom": "colonne", "ok": bool(v2.get("ok", false)) and str(valeurs[0]) == "alice"})
	k.ajoute({"nom": "bob", "age": "25", "ville": "paris"})
	var v3: Dictionary = k.ligne(1)
	var ligne: Dictionary = v3.get("resultat", {}).get("ligne", {}) as Dictionary
	resultats.append({"nom": "ligne_reconstituee", "ok": str(ligne.get("ville", "")) == "paris" and str(ligne.get("nom", "")) == "bob"})
	k.ajoute({"nom": "carla"})
	var v4: Dictionary = k.colonne("age")
	var valeurs4: Array = v4.get("resultat", {}).get("valeurs", []) as Array
	resultats.append({"nom": "colonnes_croissantes", "ok": str(valeurs4[2]) == "" and valeurs4.size() == 3})
	resultats.append({"nom": "compte", "ok": int(k.compte().get("resultat", {}).get("lignes", 0)) == 3})
	resultats.append({"nom": "vide_refuse", "ok": not bool(k.ajoute({}).get("ok", true))})
	resultats.append({"nom": "colonne_inconnue", "ok": not bool(k.colonne("xyz").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
