class_name ProofLoop
extends RefCounted

## boucle de preuve : chaque modification de code est testee immediatement
## par le banc headless et le resultat est journalise par empreinte de patch.
## trois echecs IDENTIQUES (meme empreinte) = boucle d auto-correction
## detectee : une strategie alternative est exige avant de reessayer.
## aucune ecriture disque, aucun reseau, testable headless.
## typage strict, ascii pur.

const MAX_HISTORY: int = 64
const MAX_IDENTIQUES: int = 3

static var _shared_inst: ProofLoop = null

static func shared() -> ProofLoop:
	## instance unique partagee (motif telemetry) : les TOOLs de l agent et
	## l interface voient le MEME historique d essais.
	if _shared_inst == null:
		_shared_inst = ProofLoop.new()
	return _shared_inst

var _echecs: Dictionary = {}
var _proves: Dictionary = {}
var _history: Array = []

func record_attempt(empreinte: String, resultat: String) -> Dictionary:
	## journalise un essai : resultat "" = preuve, sinon message d echec.
	## rend {ok, prouve, alternative} ou {ok: false, error}.
	var out: Dictionary = {"ok": false, "error": "", "prouve": false, "alternative": false}
	if empreinte.strip_edges() == "":
		out["error"] = "empreinte vide (hachez le patch ou le fichier modifie)"
		return out
	var entree: Dictionary = {"empreinte": empreinte, "ok": resultat.strip_edges() == "", "date": Time.get_datetime_string_from_system(false, true), "message": resultat.strip_edges().substr(0, 200)}
	_history.append(entree)
	while _history.size() > MAX_HISTORY:
		_history.pop_at(0)
	if entree["ok"]:
		_proves[empreinte] = true
		_echecs[empreinte] = 0
		out["ok"] = true
		out["prouve"] = true
		return out
	var n: int = int(_echecs.get(empreinte, 0)) + 1
	_echecs[empreinte] = n
	out["ok"] = true
	out["alternative"] = n >= MAX_IDENTIQUES
	return out

func is_proven(empreinte: String) -> bool:
	## au moins un essai reussi sur cette empreinte.
	return empreinte != "" and _proves.has(empreinte)

func should_try_alternative(empreinte: String) -> bool:
	## contremesure de la boucle d auto-correction : 3 echecs identiques.
	return empreinte != "" and int(_echecs.get(empreinte, 0)) >= MAX_IDENTIQUES

func failure_count(empreinte: String) -> int:
	return int(_echecs.get(empreinte, 0))

func stats() -> Dictionary:
	## {essais, prouvees, echecs, en_alternative}.
	var en_alt: int = 0
	for empreinte in _echecs.keys():
		if should_try_alternative(str(empreinte)):
			en_alt += 1
	var ok_total: int = 0
	for e in _history:
		var entree: Dictionary = e
		if bool(entree.get("ok", false)):
			ok_total += 1
	return {"essais": _history.size(), "prouvees": ok_total, "echecs": _history.size() - ok_total, "en_alternative": en_alt}

func history() -> Array:
	## copie de l historique (la plus ancienne en premier).
	var copie: Array = []
	for e in _history:
		copie.append(e)
	return copie

func reset() -> void:
	_echecs = {}
	_proves = {}
	_history = []
