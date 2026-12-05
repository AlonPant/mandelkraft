# servers/agent/mission_control.gd - autoload MissionControl (socle v3.0)
extends Node
const VERSION: String = "3.0"
signal mission_changee(objectif: String)
signal mission_started(objectif: String)
signal worker_update(nom: String, message: String)
signal worker_finished(nom: String, ok: bool)
signal mission_finished(objectif: String, ok: bool)
const ETAT_INACTIF: String = "inactif"
const ETAT_EN_COURS: String = "en cours"
const ETAT_TERMINEE: String = "terminee"
var _objectif: String = ""
var _etat: String = ETAT_INACTIF
var _journal: Array[String] = []
func demarrer(objectif: String) -> bool:
	if objectif.strip_edges().is_empty():
		return false
	_objectif = objectif
	_etat = ETAT_EN_COURS
	_journal.append("demarrage : " + objectif)
	mission_changee.emit(objectif)
	mission_started.emit(objectif)
	return true
func launch_mission(objectif: String) -> String:
	if not demarrer(objectif):
		return "mission refusee : objectif vide"
	return "mission lancee : " + objectif
func stop_mission() -> void:
	if _etat == ETAT_EN_COURS:
		_etat = ETAT_TERMINEE
		_journal.append("interrompue : " + _objectif)
		mission_finished.emit(_objectif, false)
func terminer() -> void:
	if _etat == ETAT_EN_COURS:
		_etat = ETAT_TERMINEE
		_journal.append("terminee : " + _objectif)
		mission_finished.emit(_objectif, true)
func etat() -> String:
	return _etat
func objectif() -> String:
	return _objectif
func journal() -> Array:
	return _journal
func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"etat": _etat, "objectif": _objectif}, "error": ""}
