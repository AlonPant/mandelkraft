class_name UserguideKit
extends RefCounted

# UserGuide : guide utilisateur. Sections nommees ajoutees dans
# l ordre ; table des matieres ; lecture d une section ; rendu
# ordonne ; section inconnue refusee ; plafond de sections.

const PLAFOND_SECTIONS: int = 30

var _sections: Array = []

func _init() -> void:
	pass

func section(titre: String, contenu: String) -> Dictionary:
	if titre.length() < 1 or titre.length() > 60:
		return {"ok": false, "resultat": {}, "error": "titre invalide : " + titre}
	if contenu.length() < 1 or contenu.length() > 2000:
		return {"ok": false, "resultat": {}, "error": "contenu invalide"}
	if _sections.size() >= PLAFOND_SECTIONS:
		return {"ok": false, "resultat": {}, "error": "plafond de sections atteint"}
	var i: int = 0
	while i < _sections.size():
		if str((_sections[i] as Dictionary).get("titre", "")) == titre:
			return {"ok": false, "resultat": {}, "error": "section double : " + titre}
		i += 1
	_sections.append({"titre": titre, "contenu": contenu})
	return {"ok": true, "resultat": {"titre": titre, "position": _sections.size()}, "error": ""}

func lit(titre: String) -> Dictionary:
	for s in _sections:
		if str((s as Dictionary).get("titre", "")) == titre:
			return {"ok": true, "resultat": {"titre": titre, "contenu": str((s as Dictionary).get("contenu", ""))}, "error": ""}
	return {"ok": false, "resultat": {}, "error": "section inconnue : " + titre}

func tdm() -> Dictionary:
	var titres: Array = []
	var i: int = 1
	for s in _sections:
		titres.append(str(i) + ". " + str((s as Dictionary).get("titre", "")))
		i += 1
	return {"ok": true, "resultat": {"tdm": titres, "total": _sections.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["section(titre: String, contenu: String) -> Dictionary", "lit(titre: String) -> Dictionary", "tdm() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "userguidekit", "version": "1.3", "classe": "UserguideKit", "fichiers": ["addons/mandelkrafter/ai/core/user_guide.gd", "tests/user_guide_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: UserguideKit = UserguideKit.new()
	k.section("Demarrage", "Ouvrir le projet puis lancer la scene principale.")
	resultats.append({"nom": "section", "ok": bool(k.lit("Demarrage").get("ok", false))})
	resultats.append({"nom": "lit", "ok": str(k.lit("Demarrage").get("resultat", {}).get("contenu", "")).begins_with("Ouvrir")})
	k.section("Diagnostics", "Panneau de diagnostic accessible depuis le menu.")
	var t: Array = k.tdm().get("resultat", {}).get("tdm", []) as Array
	resultats.append({"nom": "tdm", "ok": str(t[0]) == "1. Demarrage" and str(t[1]) == "2. Diagnostics"})
	resultats.append({"nom": "rendu_ordonne", "ok": int(k.tdm().get("resultat", {}).get("total", 0)) == 2})
	resultats.append({"nom": "inconnue", "ok": not bool(k.lit("fantome").get("ok", true))})
	resultats.append({"nom": "double", "ok": not bool(k.section("Demarrage", "autre").get("ok", true))})
	var gros: UserguideKit = UserguideKit.new()
	var i: int = 0
	while i < 30:
		gros.section("s" + str(i), "x")
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.section("de_trop", "x").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
