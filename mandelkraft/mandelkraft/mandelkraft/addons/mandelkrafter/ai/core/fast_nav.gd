class_name FastnavKit
extends RefCounted

# FastNav : navigation rapide. Index de raccourcis touche ->
# cible. Conflits refuses (une touche = une cible) sauf
# reassociation explicite. Cibles validees, liste triee.

const PLAFOND: int = 50

var _raccourcis: Dictionary = {}

func _init() -> void:
	pass

func _est_touche_valide(touche: String) -> bool:
	if touche.length() < 1 or touche.length() > 12:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9]+$")
	return regex.search(touche) != null

func _est_cible_valide(cible: String) -> bool:
	if cible.length() < 1 or cible.length() > 64:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_./-]+$")
	return regex.search(cible) != null

func enregistre(touche: String, cible: String, reassocie: bool = false) -> Dictionary:
	if not _est_touche_valide(touche):
		return {"ok": false, "resultat": {}, "error": "touche invalide : " + touche}
	if not _est_cible_valide(cible):
		return {"ok": false, "resultat": {}, "error": "cible invalide : " + cible}
	if _raccourcis.has(touche) and not reassocie:
		return {"ok": false, "resultat": {}, "error": "conflit de raccourci : " + touche}
	if _raccourcis.size() >= PLAFOND and not _raccourcis.has(touche):
		return {"ok": false, "resultat": {}, "error": "plafond de raccourcis atteint"}
	_raccourcis[touche] = cible
	return {"ok": true, "resultat": {"touche": touche, "cible": cible, "total": _raccourcis.size()}, "error": ""}

func resout(touche: String) -> Dictionary:
	if not _raccourcis.has(touche):
		return {"ok": true, "resultat": {"cible": "", "trouve": false}, "error": ""}
	return {"ok": true, "resultat": {"cible": str(_raccourcis[touche]), "trouve": true}, "error": ""}

func supprime(touche: String) -> Dictionary:
	if not _raccourcis.has(touche):
		return {"ok": false, "resultat": {}, "error": "raccourci inconnu : " + touche}
	_raccourcis.erase(touche)
	return {"ok": true, "resultat": {"touche": touche}, "error": ""}

func liste() -> Dictionary:
	var touches: Array = _raccourcis.keys()
	var trie: Array = []
	for t in touches:
		trie.append(str(t))
	var n: int = trie.size()
	var i: int = 0
	while i < n:
		var j: int = i + 1
		while j < n:
			if str(trie[j]) < str(trie[i]):
				var tmp = trie[i]
				trie[i] = trie[j]
				trie[j] = tmp
			j += 1
		i += 1
	return {"ok": true, "resultat": {"touches": trie, "total": trie.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["enregistre(touche: String, cible: String, reassocie: bool = false) -> Dictionary", "resout(touche: String) -> Dictionary", "supprime(touche: String) -> Dictionary", "liste() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "fastnavkit", "version": "1.3", "classe": "FastnavKit", "fichiers": ["addons/mandelkrafter/ai/core/fast_nav.gd", "tests/fast_nav_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: FastnavKit = FastnavKit.new()
	var v1: Dictionary = k.enregistre("g", "fichiers/grep")
	resultats.append({"nom": "enregistre_resout", "ok": bool(v1.get("ok", false)) and str(k.resout("g").get("resultat", {}).get("cible", "")) == "fichiers/grep"})
	var v2: Dictionary = k.enregistre("g", "autre/cible")
	resultats.append({"nom": "conflit", "ok": not bool(v2.get("ok", true))})
	k.enregistre("t", "outils/tests")
	var v3: Dictionary = k.supprime("t")
	resultats.append({"nom": "supprime", "ok": bool(v3.get("ok", false)) and not bool(k.resout("t").get("resultat", {}).get("trouve", true))})
	resultats.append({"nom": "inconnue", "ok": not bool(k.resout("z").get("resultat", {}).get("trouve", true))})
	resultats.append({"nom": "touche_invalide", "ok": not bool(k.enregistre("ctrl+g", "x").get("ok", true))})
	resultats.append({"nom": "cible_invalide", "ok": not bool(k.enregistre("x", "mauvaise cible!").get("ok", true))})
	var v4: Dictionary = k.enregistre("g", "nouvelle/cible", true)
	resultats.append({"nom": "reassociation", "ok": bool(v4.get("ok", false)) and str(k.resout("g").get("resultat", {}).get("cible", "")) == "nouvelle/cible"})
	resultats.append({"nom": "liste", "ok": int(k.liste().get("resultat", {}).get("total", 0)) == 1 and str((k.liste().get("resultat", {}).get("touches", [])[0] as String)) == "g"})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
