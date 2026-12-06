class_name AnswerCheckKit
extends RefCounted

# AnswerCheck : verification de reponse contre un contrat de
# format declare (champs, types, plages). Verdict ok/ko avec
# motifs explicites, jamais de correction automatique.

const PLAFOND_CHAMPS: int = 16

var _contrat: Dictionary = {}

func set_contrat(contrat: Dictionary) -> Dictionary:
	if contrat.size() < 1 or contrat.size() > PLAFOND_CHAMPS:
		return {"ok": false, "resultat": {}, "error": "contrat vide ou trop grand"}
	for champ in contrat.keys():
		var spec: Dictionary = contrat[champ] as Dictionary
		if spec.is_empty():
			return {"ok": false, "resultat": {}, "error": "spec vide pour : " + (champ as String)}
		var type: String = spec.get("type", "") as String
		if type != "string" and type != "int":
			return {"ok": false, "resultat": {}, "error": "type inconnu : " + type}
	_contrat = contrat
	return {"ok": true, "resultat": {"champs": contrat.size()}, "error": ""}

func run(reponse: Dictionary) -> Dictionary:
	if _contrat.is_empty():
		return {"ok": false, "resultat": {}, "error": "aucun contrat declare"}
	var motifs: Array = []
	for champ in _contrat.keys():
		var nom_champ: String = champ as String
		var spec: Dictionary = _contrat[champ] as Dictionary
		var requis: bool = bool(spec.get("requis", false))
		if not reponse.has(champ):
			if requis:
				motifs.append("champ manquant : " + nom_champ)
			continue
		var valeur: Variant = reponse[champ]
		var type: String = spec.get("type", "") as String
		if type == "string":
			if not (valeur is String):
				motifs.append("type attendu string : " + nom_champ)
				continue
			var texte: String = valeur as String
			var mn: int = int(spec.get("min", 0))
			var mx: int = int(spec.get("max", 10000))
			if texte.length() < mn or texte.length() > mx:
				motifs.append("longueur hors plage : " + nom_champ)
		else:
			if not (valeur is int):
				motifs.append("type attendu int : " + nom_champ)
				continue
			var n: int = valeur as int
			var mn2: int = int(spec.get("min", -1000000))
			var mx2: int = int(spec.get("max", 1000000))
			if n < mn2 or n > mx2:
				motifs.append("valeur hors plage : " + nom_champ)
	var verdict: String = "ko"
	if motifs.is_empty():
		verdict = "ok"
	return {"ok": true, "resultat": {"verdict": verdict, "motifs": motifs}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["set_contrat(contrat: Dictionary) -> Dictionary", "run(reponse: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "answercheckkit", "version": "1.3", "classe": "AnswerCheckKit", "fichiers": ["addons/mandelkrafter/ai/tools/answer_check.gd", "tests/answer_check_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var a: AnswerCheckKit = AnswerCheckKit.new()
	var contrat: Dictionary = {"titre": {"type": "string", "requis": true, "min": 1, "max": 50}, "score": {"type": "int", "requis": true, "min": 0, "max": 100}, "note": {"type": "string", "requis": false, "min": 0, "max": 200}}
	var v1: Dictionary = a.set_contrat(contrat)
	resultats.append({"nom": "set_ok", "ok": bool(v1.get("ok", false))})
	var mauvais: Dictionary = {"x": {"type": "float"}}
	var v2: Dictionary = a.set_contrat(mauvais)
	resultats.append({"nom": "type_inconnu_refuse", "ok": not bool(v2.get("ok", true))})
	var sans: AnswerCheckKit = AnswerCheckKit.new()
	var v3: Dictionary = sans.run({})
	resultats.append({"nom": "sans_contrat_refuse", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = a.run({"titre": "bonjour", "score": 50})
	var v4_res: Dictionary = v4.get("resultat", {}) as Dictionary
	resultats.append({"nom": "verdict_ok", "ok": (v4_res.get("verdict", "") as String) == "ok"})
	var v5: Dictionary = a.run({"score": 50})
	var v5_res: Dictionary = v5.get("resultat", {}) as Dictionary
	resultats.append({"nom": "champ_requis_manquant", "ok": (v5_res.get("verdict", "ok") as String) == "ko"})
	var v6: Dictionary = a.run({"titre": "bonjour", "score": 200})
	var v6_res: Dictionary = v6.get("resultat", {}) as Dictionary
	resultats.append({"nom": "plage_hors", "ok": (v6_res.get("verdict", "ok") as String) == "ko"})
	var v7: Dictionary = a.run({"titre": 12, "score": 50})
	var v7_res: Dictionary = v7.get("resultat", {}) as Dictionary
	resultats.append({"nom": "type_faux", "ok": (v7_res.get("verdict", "ok") as String) == "ko"})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
