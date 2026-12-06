class_name EffortlogKit
extends RefCounted

# EffortLog : journal d effort. Entrees (tache, minutes) ;
# total par tache, total global ; top des taches triees par
# temps decroissant (tri manuel par insertion, sans lambda) ;
# plafond d entrees, entree invalide refusee.

const PLAFOND_ENTREES: int = 100

var _entrees: Dictionary = {}

func _init() -> void:
	pass

func ajoute(tache: String, minutes: int) -> Dictionary:
	if tache.length() < 1 or tache.length() > 40:
		return {"ok": false, "resultat": {}, "error": "tache invalide : " + tache}
	if minutes < 1 or minutes > 1440:
		return {"ok": false, "resultat": {}, "error": "minutes invalides : " + str(minutes)}
	if _entrees.size() >= PLAFOND_ENTREES and not _entrees.has(tache):
		return {"ok": false, "resultat": {}, "error": "plafond d entrees atteint"}
	var actuel: int = 0
	if _entrees.has(tache):
		actuel = int(_entrees[tache])
	_entrees[tache] = actuel + minutes
	return {"ok": true, "resultat": {"tache": tache, "total": actuel + minutes}, "error": ""}

func total(tache: String) -> Dictionary:
	if not _entrees.has(tache):
		return {"ok": false, "resultat": {}, "error": "tache inconnue : " + tache}
	return {"ok": true, "resultat": {"tache": tache, "minutes": int(_entrees[tache])}, "error": ""}

func total_global() -> Dictionary:
	var somme: int = 0
	for t in _entrees.keys():
		somme += int(_entrees[t])
	return {"ok": true, "resultat": {"minutes": somme, "taches": _entrees.size()}, "error": ""}

func top() -> Dictionary:
	var paires: Array = []
	for t in _entrees.keys():
		paires.append({"tache": str(t), "minutes": int(_entrees[t])})
	var trie: Array = []
	for p in paires:
		var insere: bool = false
		var i: int = 0
		while i < trie.size() and not insere:
			if int((p as Dictionary).get("minutes", 0)) > int((trie[i] as Dictionary).get("minutes", 0)):
				trie.insert(i, p)
				insere = true
			i += 1
		if not insere:
			trie.append(p)
	return {"ok": true, "resultat": {"classement": trie}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(tache: String, minutes: int) -> Dictionary", "total(tache: String) -> Dictionary", "total_global() -> Dictionary", "top() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "effortlogkit", "version": "1.3", "classe": "EffortlogKit", "fichiers": ["addons/mandelkrafter/ai/core/effort_log.gd", "tests/effort_log_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: EffortlogKit = EffortlogKit.new()
	k.ajoute("scan", 30)
	resultats.append({"nom": "ajoute", "ok": bool(k.total("scan").get("ok", false))})
	k.ajoute("scan", 20)
	k.ajoute("parse", 60)
	resultats.append({"nom": "total_par_tache", "ok": int(k.total("scan").get("resultat", {}).get("minutes", 0)) == 50})
	resultats.append({"nom": "total_global", "ok": int(k.total_global().get("resultat", {}).get("minutes", 0)) == 110 and int(k.total_global().get("resultat", {}).get("taches", 0)) == 2})
	resultats.append({"nom": "invalide", "ok": not bool(k.ajoute("", 10).get("ok", true)) and not bool(k.ajoute("x", 0).get("ok", true))})
	var t: Array = k.top().get("resultat", {}).get("classement", []) as Array
	resultats.append({"nom": "top", "ok": str((t[0] as Dictionary).get("tache", "")) == "parse" and str((t[1] as Dictionary).get("tache", "")) == "scan"})
	k.ajoute("scan", 30)
	k.ajoute("scan", 30)
	resultats.append({"nom": "entrees_multiples", "ok": int(k.total("scan").get("resultat", {}).get("minutes", 0)) == 130})
	var gros: EffortlogKit = EffortlogKit.new()
	var i: int = 0
	while i < 100:
		gros.ajoute("t" + str(i), 1)
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.ajoute("de_trop", 1).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
