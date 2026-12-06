class_name QuoteGroundKit
extends RefCounted

# QuoteGround : ancrage aux sources locales. Les sources du
# projet sont declarees (fichier, nombre de lignes) ; chaque
# affirmation cle doit citer une source existante a une ligne
# valide. Rapport de couverture plafonne.

const PLAFOND_SOURCES: int = 64
const PLAFOND_CITATIONS: int = 256

var _sources: Dictionary = {}
var _citations: Array = []

func declare_source(fichier: String, lignes: int) -> Dictionary:
	if fichier.length() < 1 or fichier.length() > 128:
		return {"ok": false, "resultat": {}, "error": "fichier invalide"}
	if lignes < 1 or lignes > 100000:
		return {"ok": false, "resultat": {}, "error": "nombre de lignes hors bornes"}
	if _sources.size() >= PLAFOND_SOURCES and not _sources.has(fichier):
		return {"ok": false, "resultat": {}, "error": "plafond de sources atteint"}
	_sources[fichier] = lignes
	return {"ok": true, "resultat": {"fichier": fichier, "lignes": lignes}, "error": ""}

func check(affirmation: String, fichier: String, ligne: int) -> Dictionary:
	if affirmation.length() < 1 or affirmation.length() > 200:
		return {"ok": false, "resultat": {}, "error": "affirmation invalide"}
	var cite: bool = false
	var motif: String = ""
	if not _sources.has(fichier):
		motif = "source inconnue : " + fichier
	elif ligne < 1 or ligne > int(_sources[fichier]):
		motif = "ligne hors fichier"
	else:
		cite = true
	if _citations.size() < PLAFOND_CITATIONS:
		_citations.append({"affirmation": affirmation, "fichier": fichier, "ligne": ligne, "cite": cite})
	return {"ok": true, "resultat": {"cite": cite, "motif": motif}, "error": ""}

func report() -> Dictionary:
	var citees: int = 0
	for c in _citations:
		if bool((c as Dictionary).get("cite", false)):
			citees += 1
	var total: int = _citations.size()
	var couverture: float = 0.0
	if total > 0:
		couverture = float(citees) / float(total)
	return {"ok": true, "resultat": {"total": total, "citees": citees, "couverture": couverture}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["declare_source(fichier: String, lignes: int) -> Dictionary", "check(affirmation: String, fichier: String, ligne: int) -> Dictionary", "report() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "quotegroundkit", "version": "1.3", "classe": "QuoteGroundKit", "fichiers": ["addons/mandelkrafter/ai/tools/quote_ground.gd", "tests/quote_ground_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var q: QuoteGroundKit = QuoteGroundKit.new()
	var v1: Dictionary = q.declare_source("addons/mandelkrafter/ai/core/x.gd", 120)
	resultats.append({"nom": "declare_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = q.declare_source("", 10)
	resultats.append({"nom": "fichier_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = q.check("la classe existe", "autre.gd", 10)
	var v3_res: Dictionary = v3.get("resultat", {}) as Dictionary
	resultats.append({"nom": "source_inconnue", "ok": not bool(v3_res.get("cite", true))})
	var v4: Dictionary = q.check("la classe existe", "addons/mandelkrafter/ai/core/x.gd", 999)
	var v4_res: Dictionary = v4.get("resultat", {}) as Dictionary
	resultats.append({"nom": "ligne_hors_fichier", "ok": not bool(v4_res.get("cite", true))})
	var v5: Dictionary = q.check("la classe existe", "addons/mandelkrafter/ai/core/x.gd", 42)
	var v5_res: Dictionary = v5.get("resultat", {}) as Dictionary
	resultats.append({"nom": "citation_ok", "ok": bool(v5_res.get("cite", false))})
	var r: Dictionary = q.report()
	var r_res: Dictionary = r.get("resultat", {}) as Dictionary
	resultats.append({"nom": "report_couverture", "ok": int(r_res.get("total", 0)) == 3 and int(r_res.get("citees", 0)) == 1})
	q.declare_source("tests/x_test.gd", 30)
	var v6: Dictionary = q.check("le harnais passe", "tests/x_test.gd", 1)
	var v6_res: Dictionary = v6.get("resultat", {}) as Dictionary
	resultats.append({"nom": "deux_sources", "ok": bool(v6_res.get("cite", false))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
