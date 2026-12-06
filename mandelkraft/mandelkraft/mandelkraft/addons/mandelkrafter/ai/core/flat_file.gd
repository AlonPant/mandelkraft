class_name FlatfileKit
extends RefCounted

# FlatFile : fichier plat par sections. Format :
#   [section]
#   cle = valeur
# Les lignes avant la premiere section vont dans la section "".
# Cle dupliquee dans une meme section refusee. Plafond de sections.

const PLAFOND_SECTIONS: int = 50

func _init() -> void:
	pass

func _est_cle_valide(cle: String) -> bool:
	if cle.length() < 1 or cle.length() > 64:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_.-]+$")
	return regex.search(cle) != null

func lit(texte: String) -> Dictionary:
	if texte.length() < 1:
		return {"ok": false, "resultat": {}, "error": "texte vide"}
	var sections: Dictionary = {}
	var courante: String = ""
	sections[courante] = {}
	var lignes: PackedStringArray = texte.split("\n")
	for l in lignes:
		var ligne: String = l.strip_edges()
		if ligne.length() < 1:
			continue
		if ligne.begins_with("[") and ligne.ends_with("]"):
			courante = ligne.substr(1, ligne.length() - 2)
			if sections.has(courante):
				return {"ok": false, "resultat": {}, "error": "section dupliquee : " + courante}
			if sections.size() >= PLAFOND_SECTIONS:
				return {"ok": false, "resultat": {}, "error": "plafond de sections depasse"}
			sections[courante] = {}
			continue
		var pos: int = ligne.find("=")
		if pos < 1:
			return {"ok": false, "resultat": {}, "error": "ligne sans cle : " + ligne}
		var cle: String = ligne.substr(0, pos).strip_edges()
		var valeur: String = ligne.substr(pos + 1).strip_edges()
		if not _est_cle_valide(cle):
			return {"ok": false, "resultat": {}, "error": "cle invalide : " + cle}
		var section: Dictionary = sections[courante] as Dictionary
		if section.has(cle):
			return {"ok": false, "resultat": {}, "error": "cle dupliquee : " + cle}
		section[cle] = valeur
	return {"ok": true, "resultat": {"sections": sections, "total": sections.size()}, "error": ""}

func ecrit(sections: Dictionary) -> Dictionary:
	if sections.is_empty():
		return {"ok": false, "resultat": {}, "error": "aucune section"}
	var morceaux: Array = []
	for nom in sections.keys():
		var section: Dictionary = sections[nom] as Dictionary
		if str(nom).length() > 0:
			morceaux.append("[" + str(nom) + "]")
		for cle in section.keys():
			morceaux.append(str(cle) + " = " + str(section[cle]))
	return {"ok": true, "resultat": {"texte": "\n".join(morceaux) + "\n"}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["lit(texte: String) -> Dictionary", "ecrit(sections: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "flatfilekit", "version": "1.3", "classe": "FlatfileKit", "fichiers": ["addons/mandelkrafter/ai/core/flat_file.gd", "tests/flat_file_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: FlatfileKit = FlatfileKit.new()
	var v1: Dictionary = k.lit("[general]\nnom = alice\n[reseau]\nport = 8080\n")
	var sections: Dictionary = v1.get("resultat", {}).get("sections", {}) as Dictionary
	resultats.append({"nom": "sections", "ok": sections.size() == 2 and sections.has("general") and sections.has("reseau")})
	var general: Dictionary = sections.get("general", {}) as Dictionary
	resultats.append({"nom": "cles_valeurs", "ok": str(general.get("nom", "")) == "alice" and str((sections.get("reseau", {}) as Dictionary).get("port", "")) == "8080"})
	var v2: Dictionary = k.lit("[a]\nx = 1\nx = 2\n")
	resultats.append({"nom": "dupliquee", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = k.lit("racine = oui\n[a]\nx = 1\n")
	var s3: Dictionary = v3.get("resultat", {}).get("sections", {}) as Dictionary
	resultats.append({"nom": "sans_section", "ok": str((s3.get("", {}) as Dictionary).get("racine", "")) == "oui"})
	var v4: Dictionary = k.ecrit({"general": {"nom": "alice"}})
	var t4: String = v4.get("resultat", {}).get("texte", "") as String
	resultats.append({"nom": "ecrit_ok", "ok": t4.find("[general]") >= 0 and t4.find("nom = alice") >= 0})
	var e: Dictionary = k.ecrit({"a": {"x": "1"}})
	var t: String = e.get("resultat", {}).get("texte", "") as String
	var _retour: Dictionary = k.lit(t)
	var s5: Dictionary = _retour.get("resultat", {}).get("sections", {}) as Dictionary
	resultats.append({"nom": "aller_retour", "ok": str((s5.get("a", {}) as Dictionary).get("x", "")) == "1"})
	resultats.append({"nom": "texte_vide", "ok": not bool(k.lit("").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
