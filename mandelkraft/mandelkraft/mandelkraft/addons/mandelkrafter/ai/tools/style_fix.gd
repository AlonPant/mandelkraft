class_name StyleFixKit
extends RefCounted

# StyleFix : regles de style declarables. Longueur maximale de
# phrase et vocabulaire banni avec suggestion de remplacement.
# Le kit ne propose jamais qu'une suggestion : aucune correction
# n'est appliquee sans validation humaine.

const PLAFOND_BANNIS: int = 64
const TEXTE_MAX: int = 8000
const LONGUEUR_MIN: int = 20
const LONGUEUR_MAX: int = 400

var _bannis: Dictionary = {}
var _longueur_max: int = 200

func rules(longueur_max: int, bannis: Dictionary) -> Dictionary:
	if longueur_max < LONGUEUR_MIN or longueur_max > LONGUEUR_MAX:
		return {"ok": false, "resultat": {}, "error": "longueur hors bornes"}
	if bannis.size() > PLAFOND_BANNIS:
		return {"ok": false, "resultat": {}, "error": "trop de mots bannis"}
	for mot in bannis.keys():
		var cle: String = mot as String
		if cle.length() < 1 or cle.length() > 32:
			return {"ok": false, "resultat": {}, "error": "mot banni invalide"}
		var suggestion: String = bannis[mot] as String
		if suggestion.length() > 64:
			return {"ok": false, "resultat": {}, "error": "suggestion trop longue"}
	_bannis = bannis
	_longueur_max = longueur_max
	return {"ok": true, "resultat": {"bannis": bannis.size(), "longueur_max": longueur_max}, "error": ""}

func check(texte: String) -> Dictionary:
	if texte.length() < 1 or texte.length() > TEXTE_MAX:
		return {"ok": false, "resultat": {}, "error": "texte invalide"}
	var phrases: Array = texte.split(".")
	var trop_longues: int = 0
	for p in phrases:
		var phrase: String = p as String
		if phrase.length() > _longueur_max:
			trop_longues += 1
	var trouve: Array = []
	for mot in _bannis.keys():
		var cle: String = mot as String
		if texte.find(cle) >= 0:
			trouve.append({"mot": cle, "suggestion": _bannis[mot] as String})
	return {"ok": true, "resultat": {"phrases_trop_longues": trop_longues, "bannis_trouves": trouve, "suggestions": trouve.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["rules(longueur_max: int, bannis: Dictionary) -> Dictionary", "check(texte: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "stylefixkit", "version": "1.3", "classe": "StyleFixKit", "fichiers": ["addons/mandelkrafter/ai/tools/style_fix.gd", "tests/style_fix_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var s: StyleFixKit = StyleFixKit.new()
	var v1: Dictionary = s.rules(60, {"rapide": "expedie"})
	resultats.append({"nom": "rules_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = s.rules(5, {})
	resultats.append({"nom": "longueur_invalide_refusee", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = s.check("Une phrase courte. Ici une phrase volontairement tres longue qui depasse largement la limite declaree par les regles de style du kit pour declencher le signalement.")
	var v3_res: Dictionary = v3.get("resultat", {}) as Dictionary
	resultats.append({"nom": "phrase_trop_longue", "ok": int(v3_res.get("phrases_trop_longues", 0)) == 1})
	var v4: Dictionary = s.check("Un traitement rapide du lot.")
	var v4_res: Dictionary = v4.get("resultat", {}) as Dictionary
	var trouves: Array = v4_res.get("bannis_trouves", []) as Array
	resultats.append({"nom": "mot_banni", "ok": trouves.size() == 1})
	var avec_suggestion: bool = false
	if trouves.size() == 1:
		avec_suggestion = ((trouves[0] as Dictionary).get("suggestion", "") as String) == "expedie"
	resultats.append({"nom": "suggestion_associee", "ok": avec_suggestion})
	var v5: Dictionary = s.check("")
	resultats.append({"nom": "texte_vide_refuse", "ok": not bool(v5.get("ok", true))})
	var v6: Dictionary = s.rules(60, {"simple": "direct"})
	var v6_c: Dictionary = s.check("Un traitement rapide du lot.")
	var v6_res: Dictionary = v6_c.get("resultat", {}) as Dictionary
	resultats.append({"nom": "bannis_remplaces", "ok": bool(v6.get("ok", false)) and (v6_res.get("bannis_trouves", []) as Array).size() == 0})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
