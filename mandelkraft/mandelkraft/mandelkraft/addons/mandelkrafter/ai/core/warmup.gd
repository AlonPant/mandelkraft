class_name WarmUpKit
extends RefCounted

# WarmUp : prechauffage memoire au demarrage.
# Etapes declarees avec un ordre et un budget de temps par etape.
# Chaque etape est une fonction enregistree par l appelant (Callable).
# Jamais d attente active : l horloge est injectee ou passee en parametre.

const PLAFOND_ETAPES: int = 32
const PLAFOND_BUDGET_MS: int = 60000
const PLAFOND_HISTORIQUE: int = 20

var _horloge: Object
var _etapes: Array = []
var _fonctions: Dictionary = {}
var _historique: Array = []

func _init(horloge: Object = null) -> void:
	_horloge = horloge

func _temps_ms() -> int:
	if _horloge != null and _horloge.has_method("temps_ms"):
		return int(_horloge.call("temps_ms"))
	return Time.get_ticks_msec()

func declare_etape(nom: String, priorite: int, budget_ms: int, fonction: Callable) -> Dictionary:
	if nom.length() < 1 or nom.length() > 32:
		return {"ok": false, "resultat": {}, "error": "nom d etape invalide"}
	if _etapes.size() >= PLAFOND_ETAPES:
		return {"ok": false, "resultat": {}, "error": "plafond d etapes atteint"}
	if budget_ms < 1 or budget_ms > PLAFOND_BUDGET_MS:
		return {"ok": false, "resultat": {}, "error": "budget hors bornes"}
	if not _fonctions.has(nom):
		_etapes.append({"nom": nom, "priorite": priorite, "budget_ms": budget_ms})
	_fonctions[nom] = fonction
	_trier_etapes()
	return {"ok": true, "resultat": {"nom": nom, "priorite": priorite, "budget_ms": budget_ms}, "error": ""}

func _trier_etapes() -> void:
	var copie: Array = []
	for e in _etapes:
		copie.append(e)
	copie.sort_custom(Callable(self, "_comparer_etapes"))
	_etapes = copie

func _comparer_etapes(a: Dictionary, b: Dictionary) -> bool:
	var pa: int = int(a.get("priorite", 0))
	var pb: int = int(b.get("priorite", 0))
	if pa != pb:
		return pa < pb
	return str(a.get("nom", "")) < str(b.get("nom", ""))

func plan() -> Dictionary:
	var lignes: Array = []
	for e in _etapes:
		lignes.append({"nom": e.get("nom", ""), "priorite": int(e.get("priorite", 0)), "budget_ms": int(e.get("budget_ms", 0))})
	return {"ok": true, "resultat": {"etapes": lignes, "total": lignes.size()}, "error": ""}

func run(plafond_total_ms: int = PLAFOND_BUDGET_MS) -> Dictionary:
	if plafond_total_ms < 1 or plafond_total_ms > PLAFOND_BUDGET_MS:
		return {"ok": false, "resultat": {}, "error": "plafond total hors bornes"}
	var debut_total: int = _temps_ms()
	var rapport: Array = []
	var faites: int = 0
	var sautees: int = 0
	for e in _etapes:
		var nom: String = str(e.get("nom", ""))
		var budget: int = int(e.get("budget_ms", 0))
		if (int(_temps_ms()) - debut_total) >= plafond_total_ms:
			sautees += 1
			rapport.append({"nom": nom, "fait": false, "motif": "plafond total atteint", "duree_ms": 0})
			continue
		var debut: int = _temps_ms()
		var ok_etape: bool = false
		var fonction: Callable = _fonctions.get(nom, Callable()) as Callable
		if fonction.is_valid():
			var retour: Variant = fonction.call()
			ok_etape = bool(retour)
		var duree: int = int(_temps_ms()) - debut
		var motif: String = ""
		if duree > budget:
			motif = "budget d etape depasse"
		if not ok_etape:
			motif = "etape en echec"
		rapport.append({"nom": nom, "fait": ok_etape, "motif": motif, "duree_ms": duree})
		if ok_etape:
			faites += 1
	_historique.append({"horodatage": str(_temps_ms()), "faites": faites, "sautees": sautees})
	while _historique.size() > PLAFOND_HISTORIQUE:
		_historique.pop_front()
	return {"ok": true, "resultat": {"faites": faites, "sautees": sautees, "rapport": rapport, "duree_totale_ms": int(_temps_ms()) - debut_total}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["declare_etape(nom: String, priorite: int, budget_ms: int, fonction: Callable) -> Dictionary", "plan() -> Dictionary", "run(plafond_total_ms: int = PLAFOND_BUDGET_MS) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "warmupkit", "version": "1.3", "classe": "WarmUpKit", "fichiers": ["addons/mandelkrafter/ai/core/warmup.gd", "tests/warmup_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var w: WarmUpKit = WarmUpKit.new()
	var r1: Dictionary = w.declare_etape("index", 1, 100, Callable(self, "_faux_chargement"))
	resultats.append({"nom": "declare_ok", "ok": bool(r1.get("ok", false))})
	var r1b: Dictionary = w.declare_etape("index", 5, 100, Callable(self, "_faux_chargement"))
	resultats.append({"nom": "redeclare_sans_doublon", "ok": bool(r1b.get("ok", false)) and (w.plan().get("resultat", {}) as Dictionary).get("etapes", []).size() == 1})
	var r2: Dictionary = w.declare_etape("prefs", 2, 100, Callable(self, "_faux_chargement"))
	var r3: Dictionary = w.declare_etape("sessions", 3, 100, Callable(self, "_faux_echec"))
	var plan_v: Dictionary = w.plan()
	var plan_res: Dictionary = plan_v.get("resultat", {}) as Dictionary
	resultats.append({"nom": "plan_ordonne", "ok": (plan_res.get("etapes", []) as Array).size() == 3 and str(((plan_res.get("etapes", []) as Array)[0] as Dictionary).get("nom", "")) == "index"})
	var run_v: Dictionary = w.run(5000)
	var run_res: Dictionary = run_v.get("resultat", {}) as Dictionary
	resultats.append({"nom": "run_deux_faites", "ok": int(run_res.get("faites", 0)) == 2})
	var rapport: Array = run_res.get("rapport", []) as Array
	var derniere: Dictionary = rapport[2] as Dictionary
	resultats.append({"nom": "echec_signale", "ok": not bool(derniere.get("fait", true))})
	var w2: WarmUpKit = WarmUpKit.new()
	var r4: Dictionary = w2.declare_etape("x", 1, 0, Callable(self, "_faux_chargement"))
	resultats.append({"nom": "budget_invalide_refuse", "ok": not bool(r4.get("ok", true))})
	var r5: Dictionary = w2.run(0)
	resultats.append({"nom": "plafond_total_refuse", "ok": not bool(r5.get("ok", true))})
	var st: Dictionary = w.self_test_interne()
	resultats.append({"nom": "st_interne", "ok": bool(st.get("ok", false))})
	var tout_ok: bool = true
	for r in resultats:
		if not bool((r as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}

func self_test_interne() -> Dictionary:
	var w: WarmUpKit = WarmUpKit.new()
	var r: Dictionary = w.declare_etape("solo", 1, 50, Callable(self, "_faux_chargement"))
	var run_v: Dictionary = w.run(1000)
	var run_res: Dictionary = run_v.get("resultat", {}) as Dictionary
	return {"ok": bool(r.get("ok", false)) and int(run_res.get("faites", 0)) == 1, "resultat": {}, "error": ""}

func _faux_chargement() -> bool:
	return true

func _faux_echec() -> bool:
	return false
