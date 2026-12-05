# servers/agent/ai_agent_manager.gd - autoload AIAgentManager (socle v3.0)
extends Node
const VERSION: String = "3.0"
const PLAFOND_AGENTS: int = 32
const TOURS_DEFAUT: int = 60
const TOURS_PLAFOND: int = 15250
signal agent_declare(nom: String)
signal task_started(id: String)
signal task_step_updated(id: String, tour: int, message: String)
signal tool_executed(id: String, outil: String, resultat: String)
signal task_finished(id: String, resultat: String)
var model: String = ""
var _agents: Dictionary = {}
var _tours_max: int = TOURS_DEFAUT
var _tache_active: String = ""
func declarer(nom: String, role: String) -> bool:
	if nom.is_empty() or _agents.size() >= PLAFOND_AGENTS:
		return false
	_agents[nom] = {"role": role, "tours": 0}
	agent_declare.emit(nom)
	return true
func agent(nom: String) -> Dictionary:
	if _agents.has(nom):
		return _agents[nom]
	return {}
func incr_tours(nom: String) -> void:
	if _agents.has(nom):
		var fiche: Dictionary = _agents[nom]
		fiche["tours"] = int(fiche["tours"]) + 1
func compter() -> int:
	return _agents.size()
func set_max_turns(n: int) -> void:
	if n < 1:
		n = 1
	if n > TOURS_PLAFOND:
		n = TOURS_PLAFOND
	_tours_max = n
func max_turns() -> int:
	return _tours_max
func demarrer_tache(id: String) -> bool:
	if id.is_empty() or _tache_active != "":
		return false
	_tache_active = id
	task_started.emit(id)
	return true
func etape_tache(id: String, tour: int, message: String) -> void:
	task_step_updated.emit(id, tour, message)
func outil_tache(id: String, outil: String, resultat: String) -> void:
	tool_executed.emit(id, outil, resultat)
func finir_tache(id: String, resultat: String) -> void:
	if _tache_active == id:
		_tache_active = ""
	task_finished.emit(id, resultat)
func stop() -> void:
	if _tache_active != "":
		task_finished.emit(_tache_active, "stop demande")
		_tache_active = ""
func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"agents": _agents.size(), "tours_max": _tours_max, "model": model}, "error": ""}
