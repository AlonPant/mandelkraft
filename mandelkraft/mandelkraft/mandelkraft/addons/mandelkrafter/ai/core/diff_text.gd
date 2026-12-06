class_name DifftextKit
extends RefCounted

# DiffText : differ de textes ligne a ligne. Les lignes communes
# sont conservees, les lignes de b absentes de a sont ajoutees,
# les lignes de a absentes de b sont supprimees. Resume du diff,
# texte vide refuse, plafond de lignes.

const PLAFOND_LIGNES: int = 500

func _init() -> void:
	pass

func _decoupe(texte: String) -> Array:
	var lignes: Array = []
	var courant: String = ""
	var i: int = 0
	while i < texte.length():
		var c: String = texte[i]
		if c == "\n":
			lignes.append(courant)
			courant = ""
		else:
			courant += c
		i += 1
	if courant.length() > 0:
		lignes.append(courant)
	return lignes

func compare(a: String, b: String) -> Dictionary:
	if a.length() == 0 or b.length() == 0:
		return {"ok": false, "resultat": {}, "error": "texte vide"}
	var la: Array = _decoupe(a)
	var lb: Array = _decoupe(b)
	if la.size() > PLAFOND_LIGNES or lb.size() > PLAFOND_LIGNES:
		return {"ok": false, "resultat": {}, "error": "plafond de lignes"}
	var ensemble_a: Dictionary = {}
	for l in la:
		ensemble_a[str(l)] = true
	var ensemble_b: Dictionary = {}
	for l in lb:
		ensemble_b[str(l)] = true
	var ajoutees: Array = []
	var supprimees: Array = []
	var communes: int = 0
	for l in lb:
		if ensemble_a.has(str(l)):
			communes += 1
		else:
			ajoutees.append(str(l))
	for l in la:
		if not ensemble_b.has(str(l)):
			supprimees.append(str(l))
	return {"ok": true, "resultat": {"ajoutees": ajoutees, "supprimees": supprimees, "communes": communes}, "error": ""}

func resume(diff: Dictionary) -> Dictionary:
	var ajoutees: int = (diff.get("ajoutees", []) as Array).size()
	var supprimees: int = (diff.get("supprimees", []) as Array).size()
	var verdict: String = "identique"
	if ajoutees > 0 and supprimees == 0:
		verdict = "ajout"
	elif supprimees > 0 and ajoutees == 0:
		verdict = "suppression"
	elif ajoutees > 0 and supprimees > 0:
		verdict = "mixte"
	return {"ok": true, "resultat": {"ajoutees": ajoutees, "supprimees": supprimees, "verdict": verdict}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["compare(a: String, b: String) -> Dictionary", "resume(diff: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "difftextkit", "version": "1.3", "classe": "DifftextKit", "fichiers": ["addons/mandelkrafter/ai/core/diff_text.gd", "tests/diff_text_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: DifftextKit = DifftextKit.new()
	var d1: Dictionary = k.compare("ligne1\nligne2", "ligne1\nligne2")
	resultats.append({"nom": "identiques", "ok": int(d1.get("resultat", {}).get("communes", 0)) == 2 and (d1.get("resultat", {}).get("ajoutees", []) as Array).size() == 0})
	var d2: Dictionary = k.compare("ligne1", "ligne1\nligne2")
	resultats.append({"nom": "ajoute", "ok": (d2.get("resultat", {}).get("ajoutees", []) as Array).has("ligne2") and (d2.get("resultat", {}).get("supprimees", []) as Array).size() == 0})
	var d3: Dictionary = k.compare("ligne1\nligne2", "ligne1")
	resultats.append({"nom": "supprime", "ok": (d3.get("resultat", {}).get("supprimees", []) as Array).has("ligne2")})
	var d4: Dictionary = k.compare("a\nb\nc", "a\nx\nc")
	resultats.append({"nom": "mixte", "ok": (d4.get("resultat", {}).get("ajoutees", []) as Array).has("x") and (d4.get("resultat", {}).get("supprimees", []) as Array).has("b")})
	resultats.append({"nom": "resume", "ok": str(k.resume(d4.get("resultat", {})).get("resultat", {}).get("verdict", "")) == "mixte"})
	resultats.append({"nom": "texte_vide", "ok": not bool(k.compare("", "x").get("ok", true))})
	var gros_a: String = "l\n"
	var i: int = 0
	while i <= PLAFOND_LIGNES:
		gros_a += "x" + str(i) + "\n"
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(k.compare(gros_a, "y").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
