class_name NdjsonKit
extends RefCounted

# Ndjson : une valeur JSON par ligne. Lecture ligne a ligne avec
# numero de ligne en cas d erreur, lignes vides ignorees,
# serialisation d un tableau de dictionnaires, plafond de lignes.

const PLAFOND_LIGNES: int = 500

func _init() -> void:
	pass

func lit(texte: String) -> Dictionary:
	if texte.length() < 1:
		return {"ok": false, "resultat": {}, "error": "texte vide"}
	var lignes: PackedStringArray = texte.split("\n")
	var valeurs: Array = []
	var numero: int = 0
	for l in lignes:
		numero += 1
		var ligne: String = l.strip_edges()
		if ligne.length() < 1:
			continue
		var json: JSON = JSON.new()
		var erreur: Error = json.parse(ligne)
		if erreur != OK:
			return {"ok": false, "resultat": {"ligne": numero}, "error": "ligne " + str(numero) + " invalide"}
		valeurs.append(json.get_data())
		if valeurs.size() > PLAFOND_LIGNES:
			return {"ok": false, "resultat": {"ligne": numero}, "error": "plafond de lignes depasse"}
	return {"ok": true, "resultat": {"valeurs": valeurs, "total": valeurs.size()}, "error": ""}

func ecrit(valeurs: Array) -> Dictionary:
	if valeurs.is_empty():
		return {"ok": false, "resultat": {}, "error": "aucune valeur"}
	var lignes: Array = []
	for v in valeurs:
		lignes.append(JSON.stringify(v))
	var texte: String = "\n".join(lignes) + "\n"
	return {"ok": true, "resultat": {"texte": texte, "lignes": lignes.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["lit(texte: String) -> Dictionary", "ecrit(valeurs: Array) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "ndjsonkit", "version": "1.3", "classe": "NdjsonKit", "fichiers": ["addons/mandelkrafter/ai/core/ndjson.gd", "tests/ndjson_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: NdjsonKit = NdjsonKit.new()
	var v1: Dictionary = k.lit("{\"a\": 1}\n{\"a\": 2}\n")
	var r1: Dictionary = v1.get("resultat", {}) as Dictionary
	resultats.append({"nom": "lit_ok", "ok": bool(v1.get("ok", false)) and int(r1.get("total", 0)) == 2})
	var v2: Dictionary = k.lit("{\"a\": 1}\npas du json\n")
	var r2: Dictionary = v2.get("resultat", {}) as Dictionary
	resultats.append({"nom": "ligne_invalide", "ok": not bool(v2.get("ok", true)) and int(r2.get("ligne", 0)) == 2})
	var v3: Dictionary = k.lit("{\"a\": 1}\n\n\n{\"a\": 2}\n")
	resultats.append({"nom": "lignes_vides", "ok": int(v3.get("resultat", {}).get("total", 0)) == 2})
	var v4: Dictionary = k.ecrit([{"a": 1}, {"a": 2}])
	var t4: String = v4.get("resultat", {}).get("texte", "") as String
	resultats.append({"nom": "ecrit_ok", "ok": bool(v4.get("ok", false)) and t4.find("\n") >= 0})
	var ecrit: Dictionary = k.ecrit([{"a": 1}, {"b": [1, 2]}])
	var texte: String = ecrit.get("resultat", {}).get("texte", "") as String
	var _retour: Dictionary = k.lit(texte)
	var valeurs: Array = _retour.get("resultat", {}).get("valeurs", []) as Array
	resultats.append({"nom": "aller_retour", "ok": bool(_retour.get("ok", false)) and int(valeurs.size()) == 2})
	var gros: Array = []
	for i in range(501):
		gros.append({"i": i})
	var v5: Dictionary = k.ecrit(gros)
	var t5: String = v5.get("resultat", {}).get("texte", "") as String
	var v6: Dictionary = k.lit(t5)
	resultats.append({"nom": "plafond", "ok": not bool(v6.get("ok", true))})
	resultats.append({"nom": "texte_vide", "ok": not bool(k.lit("").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
