class_name ReleasenotesKit
extends RefCounted

# ReleaseNotes : notes de version. Entrees (type, texte) avec
# types ajoute / modifie / corrige / retire. Rendu texte trie
# par type dans l ordre canonique. Comptage par type, plafond.

const PLAFOND_ENTREES: int = 100

var _entrees: Array = []

func _init() -> void:
	pass

func ajoute(type: String, texte: String) -> Dictionary:
	if type != "ajoute" and type != "modifie" and type != "corrige" and type != "retire":
		return {"ok": false, "resultat": {}, "error": "type invalide : " + type}
	if texte.length() < 1 or texte.length() > 200:
		return {"ok": false, "resultat": {}, "error": "texte vide ou trop long"}
	if _entrees.size() >= PLAFOND_ENTREES:
		return {"ok": false, "resultat": {}, "error": "plafond d entrees atteint"}
	_entrees.append({"type": type, "texte": texte})
	return {"ok": true, "resultat": {"type": type, "total": _entrees.size()}, "error": ""}

func rendu() -> Dictionary:
	var ordre: Array = ["ajoute", "modifie", "corrige", "retire"]
	var lignes: Array = []
	var compte: Dictionary = {}
	for t in ordre:
		compte[t] = 0
	for t in ordre:
		for e in _entrees:
			if str((e as Dictionary).get("type", "")) == str(t):
				lignes.append(str(t) + " : " + str((e as Dictionary).get("texte", "")))
				compte[t] = int(compte[t]) + 1
	return {"ok": true, "resultat": {"lignes": lignes, "compte": compte}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(type: String, texte: String) -> Dictionary", "rendu() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "releasenoteskit", "version": "1.3", "classe": "ReleasenotesKit", "fichiers": ["addons/mandelkrafter/ai/core/release_notes.gd", "tests/release_notes_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ReleasenotesKit = ReleasenotesKit.new()
	k.ajoute("corrige", "plantage a la sauvegarde")
	k.ajoute("ajoute", "nouveau panneau de diagnostics")
	k.ajoute("modifie", "rendu plus rapide")
	var r: Dictionary = k.rendu().get("resultat", {})
	var lignes: Array = r.get("lignes", []) as Array
	resultats.append({"nom": "rendu", "ok": str(lignes[0]).begins_with("ajoute :") and lignes.size() == 3})
	resultats.append({"nom": "ajoute", "ok": int(k.rendu().get("resultat", {}).get("compte", {}).get("ajoute", 0)) == 1})
	resultats.append({"nom": "comptage", "ok": int(r.get("compte", {}).get("corrige", 0)) == 1 and int(r.get("compte", {}).get("retire", 0)) == 0})
	resultats.append({"nom": "type_valide", "ok": bool(k.ajoute("retire", "ancien panneau").get("ok", false))})
	resultats.append({"nom": "type_invalide", "ok": not bool(k.ajoute("au_pif", "texte").get("ok", true))})
	resultats.append({"nom": "texte_vide", "ok": not bool(k.ajoute("ajoute", "").get("ok", true))})
	var gros: ReleasenotesKit = ReleasenotesKit.new()
	var i: int = 0
	while i < 100:
		gros.ajoute("ajoute", "entree " + str(i))
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.ajoute("ajoute", "de trop").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
