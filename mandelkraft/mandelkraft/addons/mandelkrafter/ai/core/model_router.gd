class_name ModelRouter
extends RefCounted
## ModelRouter : routeur de modeles avec repli automatique.
##  - register_chain(tache, modeles) : chaine ordonnee de 1 a 4 modeles par
##    type de tache ; doublon de tache = remplacement ; plafond 16 chaines ;
##  - pick(tache, charge) : modele de tete ; charge 0-100, seuil 70 : saut
##    vers le modele suivant (degradation) ; les modeles en echec repetes
##    (3 echecs consecutifs) sont ecarter automatiquement ;
##  - report_failure / reset_failures : gestion des echecs consecutifs ;
##  - history plafonne a 32 decisions, stats(), chaines par defaut en
##    constante (defaut : modele local puis modele cloud).
## typage strict, ascii, aucun reseau : le routeur ne fait que choisir.

const MAX_CHAINS: int = 16
const MAX_MODELS: int = 4
const MAX_TACHE: int = 32
const FAIL_LIMIT: int = 3
const CHARGE_SEUIL: int = 70
const HISTORY_MAX: int = 32

const DEFAULT_CHAINS: Dictionary = {"defaut": ["qwen2.5-coder:1.5b", "gemini-2.0-flash", "gemini-flash-latest"]}

var _chains: Dictionary = {}
var _failures: Dictionary = {}
var _history: Array = []

static var _shared_inst: RefCounted = null

static func shared() -> RefCounted:
	if _shared_inst == null:
		_shared_inst = load("res://addons/mandelkrafter/ai/core/model_router.gd").new()
	return _shared_inst

func _init() -> void:
	for k in DEFAULT_CHAINS:
		_chains[str(k)] = (DEFAULT_CHAINS[k] as Array).duplicate()

func register_chain(tache: String, modeles: Array) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	if tache.is_empty() or tache.length() > MAX_TACHE:
		out["error"] = "tache vide ou trop longue (32 maximum)"
		return out
	if (modeles as Array).size() < 1 or (modeles as Array).size() > MAX_MODELS:
		out["error"] = "chaine de 1 a " + str(MAX_MODELS) + " modeles attendue"
		return out
	for m in modeles:
		var nom: String = str(m)
		if nom.is_empty() or nom.length() > 64:
			out["error"] = "nom de modele vide ou trop long (64 maximum)"
			return out
	if _chains.size() >= MAX_CHAINS and not _chains.has(tache):
		out["error"] = "plafond de chaines atteint (" + str(MAX_CHAINS) + ")"
		return out
	_chains[tache] = (modeles as Array).duplicate()
	out["ok"] = true
	return out

func chain_for(tache: String) -> Array:
	if _chains.has(tache):
		return (_chains[tache] as Array).duplicate()
	if _chains.has("defaut"):
		return (_chains["defaut"] as Array).duplicate()
	return []

func pick(tache: String, charge: int = 0) -> Dictionary:
	var rang: int = 0
	var degrade: bool = false
	var out: Dictionary = {"ok": false, "error": "", "model": "", "rang": 0, "degrade": false}
	var chaine: Array = chain_for(tache)
	if (chaine as Array).is_empty():
		out["error"] = "aucune chaine pour la tache : " + tache
		return out
	if int(charge) >= CHARGE_SEUIL and (chaine as Array).size() > 1:
		degrade = true
		rang = 1
	while rang < (chaine as Array).size():
		var candidat: String = str(chaine[rang])
		var cle: String = tache + "|" + candidat
		if int(_failures.get(cle, 0)) < FAIL_LIMIT:
			out["ok"] = true
			out["model"] = candidat
			out["rang"] = rang
			out["degrade"] = degrade
			_history.append({"tache": tache, "model": candidat, "charge": int(charge), "degrade": degrade})
			while _history.size() > HISTORY_MAX:
				_history.remove_at(0)
			return out
		rang += 1
	out["error"] = "aucun modele disponible pour : " + tache
	return out

func report_failure(tache: String, model: String) -> bool:
	if tache.is_empty() or model.is_empty():
		return false
	var cle: String = tache + "|" + model
	var n: int = int(_failures.get(cle, 0)) + 1
	_failures[cle] = n
	return n >= FAIL_LIMIT

func reset_failures(tache: String) -> int:
	var remis: int = 0
	var cles: Array = []
	for k in _failures:
		if tache.is_empty() or str(k).begins_with(tache + "|"):
			cles.append(str(k))
	for k in cles:
		_failures.erase(k)
		remis += 1
	return remis

func history() -> Array:
	return _history.duplicate(true)

func stats() -> Dictionary:
	var total_modeles: int = 0
	var echecs_actifs: int = 0
	for k in _chains:
		total_modeles += (_chains[k] as Array).size()
	for k in _failures:
		if int(_failures[k]) > 0:
			echecs_actifs += 1
	return {"chaines": _chains.size(), "modeles": total_modeles, "echecs_actifs": echecs_actifs, "decisions": _history.size()}
