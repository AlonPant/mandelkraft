class_name BenchmarkSuite
extends RefCounted
## BenchmarkSuite : banc de performances interne de l IDE.
##  - register(nom, callable, iterations) : enregistre un banc (nom
##    identifiant de 48 caracteres maximum, callable valide, iterations
##    bornees 1-1000, doublon refuse, plafond 32 bancs) ;
##  - busy_check : callable injectable retournant vrai quand une activite
##    lourde est en cours (agent en train de modifier le code, indexation) :
##    tout run est alors refuse (jamais de benchmark pendant une ecriture) ;
##  - run(nom) : chronometrage Time.get_ticks_usec par iteration avec une
##    iteration d echauffement non comptee ; historique plafonne a 64 ;
##  - run_all / report / results / clear_results / remove / count / reset.
## typage strict, ascii, aucun reseau, aucun arbre de scene.

var busy_check: Callable = Callable()

const MAX_BENCHS: int = 32
const MAX_RESULTS: int = 64
const MAX_NOM: int = 48

var _benchs: Dictionary = {}
var _results: Array = []

static var _shared_inst: RefCounted = null

static func shared() -> RefCounted:
	if _shared_inst == null:
		_shared_inst = load("res://addons/mandelkrafter/ai/core/benchmark_suite.gd").new()
	return _shared_inst

func register(nom: String, callable: Callable, iterations: int = 10) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	if nom.is_empty() or nom.length() > MAX_NOM:
		out["error"] = "nom de banc vide ou trop long (48 maximum)"
		return out
	if not callable.is_valid():
		out["error"] = "callable invalide"
		return out
	if _benchs.has(nom):
		out["error"] = "banc deja enregistre : " + nom
		return out
	if _benchs.size() >= MAX_BENCHS:
		out["error"] = "plafond de bancs atteint (" + str(MAX_BENCHS) + ")"
		return out
	_benchs[nom] = {"callable": callable, "iterations": clampi(iterations, 1, 1000)}
	out["ok"] = true
	return out

func remove(nom: String) -> bool:
	return _benchs.erase(nom)

func count() -> int:
	return _benchs.size()

func list_benchs() -> Array:
	var out: Array = []
	for k in _benchs:
		out.append(str(k))
	out.sort()
	return out

func run(nom: String) -> Dictionary:
	var min_us: int = -1
	var max_us: int = 0
	var out: Dictionary = {"ok": false, "error": "", "nom": nom, "iterations": 0, "min_us": 0, "moy_us": 0.0, "max_us": 0, "total_ms": 0.0}
	if busy_check.is_valid():
		var busy: bool = bool(busy_check.call())
		if busy:
			out["error"] = "activite lourde en cours : benchmark refuse"
			return out
	if not _benchs.has(nom):
		out["error"] = "banc inconnu : " + nom
		return out
	var bench: Dictionary = _benchs[nom]
	var fn: Callable = bench["callable"]
	var iters: int = int(bench["iterations"])
	fn.call()
	var total_us: int = 0
	var i: int = 0
	while i < iters:
		var t0: int = Time.get_ticks_usec()
		fn.call()
		var duree: int = Time.get_ticks_usec() - t0
		if min_us < 0 or duree < min_us:
			min_us = duree
		if duree > max_us:
			max_us = duree
		total_us += duree
		i += 1
	out["ok"] = true
	out["iterations"] = iters
	out["min_us"] = min_us
	out["max_us"] = max_us
	out["moy_us"] = float(total_us) / float(iters)
	out["total_ms"] = float(total_us) / 1000.0
	_results.append(out)
	while _results.size() > MAX_RESULTS:
		_results.remove_at(0)
	return out

func run_all() -> Array:
	var out: Array = []
	for nom in list_benchs():
		out.append(run(str(nom)))
	return out

func results() -> Array:
	return _results.duplicate(true)

func report() -> String:
	if _results.is_empty():
		return "aucun resultat de benchmark"
	var lignes: Array = []
	lignes.append("banc | iterations | min_us | moy_us | max_us | total_ms")
	for r in _results:
		var d: Dictionary = r
		if not bool(d.get("ok", false)):
			lignes.append(str(d.get("nom", "?")) + " : ERREUR " + str(d.get("error", "")))
			continue
		lignes.append(str(d.get("nom", "?")) + " | " + str(int(d.get("iterations", 0))) + " | " + str(int(d.get("min_us", 0))) + " | " + str(d.get("moy_us", 0.0)) + " | " + str(int(d.get("max_us", 0))) + " | " + str(d.get("total_ms", 0.0)))
	return "\n".join(lignes)

func clear_results() -> void:
	_results.clear()

func reset() -> void:
	_benchs.clear()
	_results.clear()
