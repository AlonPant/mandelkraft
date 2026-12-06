class_name KpireportKit
extends RefCounted

# KpiReport : rapport d indicateurs. KPI nommes avec valeur et
# cible (valeur >= cible = atteint). Rapport trie manuellement
# par ecart a la cible croissant (pires d abord), sans lambda.
# Plafond de KPI, valeurs negatives refusees.

const PLAFOND_KPIS: int = 30

var _kpis: Dictionary = {}

func _init() -> void:
	pass

func kpi(nom: String, valeur: int, cible: int) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if valeur < 0 or cible < 0:
		return {"ok": false, "resultat": {}, "error": "valeur negative : " + str(valeur) + "/" + str(cible)}
	if not _kpis.has(nom) and _kpis.size() >= PLAFOND_KPIS:
		return {"ok": false, "resultat": {}, "error": "plafond de KPI atteint"}
	var ecart: int = valeur - cible
	_kpis[nom] = {"valeur": valeur, "cible": cible, "ecart": ecart, "atteint": ecart >= 0}
	return {"ok": true, "resultat": {"nom": nom, "atteint": ecart >= 0}, "error": ""}

func rapport() -> Dictionary:
	if _kpis.size() == 0:
		return {"ok": false, "resultat": {}, "error": "aucun KPI"}
	var paires: Array = []
	for nom in _kpis.keys():
		var k: Dictionary = _kpis[nom] as Dictionary
		paires.append({"nom": str(nom), "valeur": int(k.get("valeur", 0)), "cible": int(k.get("cible", 0)), "ecart": int(k.get("ecart", 0)), "atteint": bool(k.get("atteint", false))})
	var trie: Array = []
	for p in paires:
		var insere: bool = false
		var i: int = 0
		while i < trie.size() and not insere:
			if int((p as Dictionary).get("ecart", 0)) < int((trie[i] as Dictionary).get("ecart", 0)):
				trie.insert(i, p)
				insere = true
			i += 1
		if not insere:
			trie.append(p)
	var atteints: int = 0
	for p in trie:
		if bool((p as Dictionary).get("atteint", false)):
			atteints += 1
	return {"ok": true, "resultat": {"kpis": trie, "atteints": atteints, "total": trie.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["kpi(nom: String, valeur: int, cible: int) -> Dictionary", "rapport() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "kpireportkit", "version": "1.3", "classe": "KpireportKit", "fichiers": ["addons/mandelkrafter/ai/core/kpi_report.gd", "tests/kpi_report_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: KpireportKit = KpireportKit.new()
	k.kpi("couverture", 90, 80)
	resultats.append({"nom": "kpi_atteint", "ok": bool(k.rapport().get("resultat", {}).get("kpis", [{}])[0].get("atteint", false))})
	k.kpi("latence", 200, 100)
	var r: Dictionary = k.rapport().get("resultat", {})
	var kpis: Array = r.get("kpis", []) as Array
	resultats.append({"nom": "kpi_rate", "ok": not bool((kpis[0] as Dictionary).get("atteint", true))})
	resultats.append({"nom": "rapport_tri", "ok": str((kpis[0] as Dictionary).get("nom", "")) == "latence" and str((kpis[1] as Dictionary).get("nom", "")) == "couverture"})
	resultats.append({"nom": "rapport_complet", "ok": int(r.get("atteints", 0)) == 1 and int(r.get("total", 0)) == 2})
	resultats.append({"nom": "invalide", "ok": not bool(k.kpi("x", -1, 10).get("ok", true)) and not bool(k.kpi("", 1, 1).get("ok", true))})
	resultats.append({"nom": "inconnu", "ok": not bool(KpireportKit.new().rapport().get("ok", true))})
	var gros: KpireportKit = KpireportKit.new()
	var i: int = 0
	while i < 30:
		gros.kpi("k" + str(i), 1, 1)
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.kpi("de_trop", 1, 1).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
