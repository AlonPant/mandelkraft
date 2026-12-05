class_name BootstrapManager
extends RefCounted

## sequence de demarrage de l IDE : etapes enregistrees dans l ordre,
## executees une par une avec chronometrage, rapport lisible et points
## de controle horodates (SessionManager injectable). une etape renvoie
## "" si elle reussit, un message d erreur sinon (convention du banc).

const MAX_STEPS: int = 64

var session: Object = null
var _steps: Array = []
var _results: Array = []
var _done: bool = false

func register_step(nom: String, etape: Callable) -> bool:
	## enregistre une etape (nom unique, callable valide, plafond 64).
	if nom.strip_edges() == "":
		return false
	if not etape.is_valid():
		return false
	if _steps.size() >= MAX_STEPS:
		return false
	for s: Dictionary in _steps:
		if str(s.get("nom", "")) == nom:
			return false
	_steps.append({"nom": nom, "etape": etape})
	return true

func step_count() -> int:
	## nombre d etapes enregistrees.
	return _steps.size()

func run() -> int:
	## execute les etapes dans l ordre d enregistrement, chronometrees.
	## rend le nombre d echecs.
	_results = []
	var echecs: int = 0
	for s: Dictionary in _steps:
		var nom: String = str(s.get("nom", ""))
		var etape: Callable = s.get("etape", Callable()) as Callable
		var t0: int = Time.get_ticks_usec()
		var message: String = ""
		var ok: bool = true
		if not etape.is_valid():
			ok = false
			message = "callable invalide"
		else:
			var v: Variant = etape.call()
			if v is String:
				message = v
				ok = (v as String) == ""
			else:
				ok = false
				message = "type de retour inattendu (" + str(typeof(v)) + ")"
		var ms: int = int((Time.get_ticks_usec() - t0) / 1000)
		if not ok:
			echecs += 1
		_results.append({"nom": nom, "ok": ok, "ms": ms, "message": message})
	_done = true
	return echecs

func results() -> Array:
	## resultats du dernier run (copie profonde) : {nom, ok, ms, message}.
	return _results.duplicate(true)

func failure_count() -> int:
	## nombre d echecs du dernier run.
	var n: int = 0
	for r: Dictionary in _results:
		if not bool(r.get("ok", false)):
			n += 1
	return n

func is_done() -> bool:
	## vrai apres au moins un run.
	return _done

func get_report() -> String:
	## rapport lisible : une ligne par etape, marque OK / ECHEC, duree ms.
	var lignes: PackedStringArray = PackedStringArray()
	for r: Dictionary in _results:
		var nom: String = str(r.get("nom", ""))
		var ms: int = int(r.get("ms", 0))
		if bool(r.get("ok", false)):
			lignes.append("[OK] " + nom + " (" + str(ms) + " ms)")
		else:
			lignes.append("[ECHEC] " + nom + " (" + str(ms) + " ms) : " + str(r.get("message", "")))
	return "\n".join(lignes)

func checkpoint(label: String) -> String:
	## point de controle horodate via le SessionManager injecte (repli :
	## horodatage seul si le module session est absent ou le refuse).
	var stamp: String = Time.get_datetime_string_from_system(false, true)
	if session != null and session.has_method("add_checkpoint"):
		## v6.24 : signature alignee sur SessionManager.add_checkpoint
		## (label + etat Dictionary, retour Dictionary) - l ancien appel a
		## un seul argument levait "Expected 2 argument(s)" au demarrage.
		var v: Variant = session.call("add_checkpoint", label, {"origine": "boot", "horodatage": stamp})
		if v is Dictionary and not bool((v as Dictionary).get("ok", false)):
			return stamp + " " + label + " (checkpoint refuse)"
	return stamp + " " + label
