class_name ShaderWarmer
extends RefCounted
## ShaderWarmer : pre-compilation (chargement anticipe) des shaders au
## demarrage de l IDE. scan(racine) collecte les .gdshader (profondeur 6,
## plafond 256, dossiers caches ignores). warm_all() demande le chargement
## asynchrone natif (ResourceLoader.load_threaded_request, aucun thread OS
## maison) ; poll_progress() est appele par l interface a chaque image
## (THREAD_LOAD_LOADED -> load_threaded_get ; THREAD_LOAD_FAILED ou
## INVALID_RESOURCE -> echec journalise). warm_sync() charge directement
## sur le fil principal (ResourceLoader.load, jamais dans un thread) :
## utile pour les petits ensembles et les tests deterministes. ascii pur,
## typage strict, testable headless.

const MAX_FICHIERS: int = 256
const PROFONDEUR_MAX: int = 6
const EXTENSION: String = ".gdshader"

var racine: String = "res://"

var _pending_list: Array = []
var _charges: Array = []
var _echecs: Array = []

func _scan(dossier: String, base: String, profondeur: int, chemins: Array) -> void:
	if profondeur > PROFONDEUR_MAX:
		return
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		var plein: String = dossier + "/" + nom
		if d.current_is_dir():
			if not nom.begins_with("."):
				_scan(plein, base, profondeur + 1, chemins)
		else:
			if nom.ends_with(EXTENSION) and chemins.size() < MAX_FICHIERS:
				chemins.append(plein)
		nom = d.get_next()
	d.list_dir_end()

func scan(racine_scan: String = "") -> Array:
	var r: String = racine_scan.strip_edges()
	if r == "":
		r = racine
	var chemins: Array = []
	_scan(r, r, 0, chemins)
	chemins.sort()
	return chemins

func warm_all() -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "demandes": 0}
	var chemins: Array = scan()
	if chemins.is_empty():
		out["error"] = "aucun shader trouve sous " + racine
		return out
	for c in chemins:
		var chemin: String = str(c)
		ResourceLoader.load_threaded_request(chemin)
		_pending_list.append(chemin)
	out["ok"] = true
	out["demandes"] = _pending_list.size()
	return out

func warm_sync(racine_scan: String = "") -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "charges": 0, "echecs": 0}
	var chemins: Array = scan(racine_scan)
	if chemins.is_empty():
		out["error"] = "aucun shader trouve"
		return out
	for c in chemins:
		var chemin: String = str(c)
		var res: Resource = load(chemin)
		if res == null:
			if not _echecs.has(chemin):
				_echecs.append(chemin)
			out["echecs"] = int(out["echecs"]) + 1
		else:
			if not _charges.has(chemin):
				_charges.append(chemin)
			out["charges"] = int(out["charges"]) + 1
	out["ok"] = int(out["echecs"]) == 0
	return out

func poll_progress() -> Dictionary:
	var restants: Array = []
	var out: Dictionary = {"restants": 0, "charges_total": _charges.size(), "echecs_total": _echecs.size(), "nouveaux_charges": 0, "nouveaux_echecs": 0}
	for c in _pending_list:
		var chemin: String = str(c)
		var statut: int = ResourceLoader.load_threaded_get_status(chemin)
		if statut == ResourceLoader.THREAD_LOAD_LOADED:
			var res: Resource = ResourceLoader.load_threaded_get(chemin)
			if res != null and not _charges.has(chemin):
				_charges.append(chemin)
				out["nouveaux_charges"] = int(out["nouveaux_charges"]) + 1
		elif statut == ResourceLoader.THREAD_LOAD_FAILED or statut == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			if not _echecs.has(chemin):
				_echecs.append(chemin)
				out["nouveaux_echecs"] = int(out["nouveaux_echecs"]) + 1
		else:
			restants.append(chemin)
	_pending_list = restants
	out["restants"] = _pending_list.size()
	out["charges_total"] = _charges.size()
	out["echecs_total"] = _echecs.size()
	return out

func is_warmed() -> bool:
	return _pending_list.is_empty()

func loaded() -> Array:
	return _charges.duplicate()

func failed() -> Array:
	return _echecs.duplicate()

func pending() -> Array:
	return _pending_list.duplicate()

func reset() -> void:
	_pending_list = []
	_charges = []
	_echecs = []

func report() -> String:
	var lignes: Array = []
	lignes.append("shaders : " + str(_charges.size()) + " charge(s), " + str(_echecs.size()) + " echec(s), " + str(_pending_list.size()) + " en attente")
	if not _echecs.is_empty():
		lignes.append("echecs : " + ", ".join(_echecs))
	return "\n".join(lignes)
