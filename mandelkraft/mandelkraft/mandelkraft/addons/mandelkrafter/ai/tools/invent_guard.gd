class_name InventGuardKit
extends RefCounted

# InventGuard : detection d'inventions. Un inventaire de noms
# existants est declare (fichiers, symboles, commandes) ; chaque
# reference citee est verifiee ; une reference inexistante est
# signalee avec, si possible, un nom proche suggere (distance de
# Levenshtein bornee). Jamais de correction automatique.

const PLAFOND_INVENTAIRE: int = 256
const PLAFOND_REFERENCES: int = 256
const TAILLE_NOM_MAX: int = 64
const DISTANCE_MAX: int = 2

var _inventaire: Array = []

func declare_inventaire(noms: Array) -> Dictionary:
	if noms.size() > PLAFOND_INVENTAIRE:
		return {"ok": false, "resultat": {}, "error": "inventaire trop grand"}
	for e in noms:
		if not (e is String):
			return {"ok": false, "resultat": {}, "error": "nom non textuel"}
		var nom: String = e as String
		if nom.length() < 1 or nom.length() > TAILLE_NOM_MAX:
			return {"ok": false, "resultat": {}, "error": "nom invalide"}
	_inventaire = noms
	return {"ok": true, "resultat": {"noms": noms.size()}, "error": ""}

func _distance(a: String, b: String) -> int:
	var n: int = a.length()
	var m: int = b.length()
	if n - m > DISTANCE_MAX or m - n > DISTANCE_MAX:
		return DISTANCE_MAX + 1
	var prec: Array = []
	for j in range(m + 1):
		prec.append(j)
	for i in range(1, n + 1):
		var cour: Array = [i]
		for j in range(1, m + 1):
			var cout: int = 1
			if a.substr(i - 1, 1) == b.substr(j - 1, 1):
				cout = 0
			var v: int = int(prec[j]) + 1
			var v2: int = int(cour[j - 1]) + 1
			var v3: int = int(prec[j - 1]) + cout
			if v2 < v:
				v = v2
			if v3 < v:
				v = v3
			cour.append(v)
		prec = cour
	return int(prec[m])

func _suggestion(ref: String) -> String:
	var meilleure: String = ""
	var dist_min: int = DISTANCE_MAX + 1
	for e in _inventaire:
		var nom: String = e as String
		var d: int = _distance(ref, nom)
		if d < dist_min:
			dist_min = d
			meilleure = nom
	if dist_min > DISTANCE_MAX:
		return ""
	return meilleure

func scan(references: Array) -> Dictionary:
	if references.size() > PLAFOND_REFERENCES:
		return {"ok": false, "resultat": {}, "error": "trop de references"}
	var existants: Array = []
	var inventes: Array = []
	for e in references:
		if not (e is String):
			return {"ok": false, "resultat": {}, "error": "reference non textuelle"}
		var ref: String = e as String
		if ref.length() < 1 or ref.length() > TAILLE_NOM_MAX:
			return {"ok": false, "resultat": {}, "error": "reference invalide"}
		if _inventaire.has(ref):
			existants.append(ref)
		else:
			inventes.append({"ref": ref, "suggestion": _suggestion(ref)})
	return {"ok": true, "resultat": {"existants": existants, "inventes": inventes, "total": references.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["declare_inventaire(noms: Array) -> Dictionary", "scan(references: Array) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "inventguardkit", "version": "1.3", "classe": "InventGuardKit", "fichiers": ["addons/mandelkrafter/ai/tools/invent_guard.gd", "tests/invent_guard_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var g: InventGuardKit = InventGuardKit.new()
	var v1: Dictionary = g.declare_inventaire(["scope", "blocker", "waypoint"])
	resultats.append({"nom": "declare_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = g.declare_inventaire([""])
	resultats.append({"nom": "nom_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var s1: Dictionary = g.scan(["scope"])
	var s1_res: Dictionary = s1.get("resultat", {}) as Dictionary
	resultats.append({"nom": "existant_ok", "ok": int(s1_res.get("total", 0)) == 1 and (s1_res.get("inventes", []) as Array).is_empty()})
	var s2: Dictionary = g.scan(["zzzzzzzzzzzz"])
	var s2_res: Dictionary = s2.get("resultat", {}) as Dictionary
	var inv2: Array = s2_res.get("inventes", []) as Array
	var sans_suggestion: bool = true
	if inv2.size() == 1:
		sans_suggestion = ((inv2[0] as Dictionary).get("suggestion", "x") as String) == ""
	resultats.append({"nom": "invente_sans_suggestion", "ok": sans_suggestion})
	var s3: Dictionary = g.scan(["scoep"])
	var s3_res: Dictionary = s3.get("resultat", {}) as Dictionary
	var inv3: Array = s3_res.get("inventes", []) as Array
	var avec_suggestion: bool = false
	if inv3.size() == 1:
		avec_suggestion = ((inv3[0] as Dictionary).get("suggestion", "") as String) == "scope"
	resultats.append({"nom": "invente_avec_suggestion", "ok": avec_suggestion})
	var vide: InventGuardKit = InventGuardKit.new()
	var s4: Dictionary = vide.scan(["scope"])
	var s4_res: Dictionary = s4.get("resultat", {}) as Dictionary
	resultats.append({"nom": "inventaire_vide", "ok": (s4_res.get("inventes", []) as Array).size() == 1})
	var s5: Dictionary = g.scan(["scope", "blocker", "scoep"])
	var s5_res: Dictionary = s5.get("resultat", {}) as Dictionary
	resultats.append({"nom": "scan_mixte", "ok": int(s5_res.get("total", 0)) == 3 and (s5_res.get("existants", []) as Array).size() == 2})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
