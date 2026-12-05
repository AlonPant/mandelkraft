class_name PerfGuard
extends Node
## PerfGuard : modes de ressources selectionnables (eco, equilibre,
## performance, auto) pour une machine modeste (8 go ram, gtx 960).
## leviers : plafond de tours de l agent, parallelisme ollama et duree
## de garde des modeles (variables MK_NUM_PARALLEL et MK_KEEP_ALIVE,
## lues par OllamaClient.ensure_server ; valeurs natives 1 / 5m
## conservees si ces variables sont absentes). en mode auto, surveille
## la memoire disponible toutes les 5 s : retrograde en eco sous 1200
## mo, revient au mode choisi au-dessus de 2200 mo (hysteresis). pas un
## autoload : instancie par main.gd, utilisable seul dans les tests.

signal perf_event(msg: String)

const MODE_ECO: String = "eco"
const MODE_EQUILIBRE: String = "equilibre"
const MODE_PERFORMANCE: String = "performance"
const MODE_AUTO: String = "auto"
const SEUIL_BAS_MO: int = 1200
const SEUIL_HAUT_MO: int = 2200
const PROBE_INTERVAL: float = 5.0

var chosen_mode: String = MODE_EQUILIBRE
var effective_mode: String = MODE_EQUILIBRE
var auto_adjust: bool = false
var _probe: float = 0.0

static func get_profiles() -> Dictionary:
	## leviers par mode : tours de l agent, requetes ollama paralleles,
	## garde des modeles en memoire, threads du pool de travaux.
	return {
		"eco": {"max_turns": 30, "num_parallel": 1, "keep_alive": "2m", "pool_threads": 1},
		"equilibre": {"max_turns": 60, "num_parallel": 1, "keep_alive": "5m", "pool_threads": 2},
		"performance": {"max_turns": 150, "num_parallel": 2, "keep_alive": "15m", "pool_threads": 3}
	}

static func mode_names() -> PackedStringArray:
	return PackedStringArray([MODE_ECO, MODE_EQUILIBRE, MODE_PERFORMANCE, MODE_AUTO])

static func pick_auto_mode(available_mb: int) -> String:
	## choisit le mode selon la memoire disponible (methode pure, testee).
	if available_mb <= SEUIL_BAS_MO:
		return MODE_ECO
	if available_mb <= SEUIL_HAUT_MO:
		return MODE_EQUILIBRE
	return MODE_PERFORMANCE

func set_mode(new_mode: String) -> String:
	## applique un mode (eco, equilibre, performance, auto) et renvoie un
	## resume affichable. mode inconnu : erreur explicite, rien ne change.
	if not mode_names().has(new_mode):
		return "ERROR: mode inconnu : " + new_mode + " (modes : eco, equilibre, performance, auto)"
	if new_mode == MODE_AUTO:
		auto_adjust = true
		chosen_mode = pick_auto_mode(available_mb())
		effective_mode = chosen_mode
	else:
		auto_adjust = false
		chosen_mode = new_mode
		effective_mode = new_mode
	return _apply_effective()

func describe() -> String:
	## resume affichable : mode courant, leviers, memoire disponible.
	var auto_txt: String = ""
	if auto_adjust:
		auto_txt = " (auto)"
	var prof: Dictionary = _profile()
	var avail: int = available_mb()
	return "perf : mode " + effective_mode + auto_txt + ", agent " + str(int(prof.get("max_turns", 60))) + " tours, ollama " + str(int(prof.get("num_parallel", 1))) + " requete(s) parallele(s), garde " + str(prof.get("keep_alive", "5m")) + ", ram disponible " + str(avail) + " mo."

func available_mb() -> int:
	## memoire disponible en mo (repli sur free, 0 si inconnu).
	var info: Dictionary = OS.get_memory_info()
	var bytes: int = int(info.get("available", 0))
	if bytes <= 0:
		bytes = int(info.get("free", 0))
	if bytes <= 0:
		return 0
	return int(bytes / 1048576)

func _process(delta: float) -> void:
	if not auto_adjust:
		return
	_probe += delta
	if _probe < PROBE_INTERVAL:
		return
	_probe = 0.0
	var avail: int = available_mb()
	if avail <= 0:
		return
	if avail <= SEUIL_BAS_MO and effective_mode != MODE_ECO:
		var previous: String = effective_mode
		effective_mode = MODE_ECO
		perf_event.emit("ram disponible " + str(avail) + " mo : passage en eco (depuis " + previous + ").")
		_apply_effective()
	elif avail >= SEUIL_HAUT_MO and effective_mode != chosen_mode:
		effective_mode = chosen_mode
		perf_event.emit("ram disponible " + str(avail) + " mo : retour au mode " + chosen_mode + ".")
		_apply_effective()

func _apply_effective() -> String:
	## applique les leviers du mode effectif : variables d environnement
	## lues par OllamaClient.ensure_server, plafond de tours de l agent.
	var prof: Dictionary = _profile()
	OS.set_environment("MK_NUM_PARALLEL", str(int(prof.get("num_parallel", 1))))
	OS.set_environment("MK_KEEP_ALIVE", str(prof.get("keep_alive", "5m")))
	var mgr: Node = _agent_manager()
	if mgr != null:
		mgr.call("set_max_turns", int(prof.get("max_turns", 60)))
	return describe()

func _agent_manager() -> Node:
	## acces protege a l autoload AIAgentManager (fonctionne aussi hors
	## arbre, pour les tests headless).
	var loop: SceneTree = Engine.get_main_loop() as SceneTree
	if loop == null:
		return null
	var root: Window = loop.root
	if root == null:
		return null
	return root.get_node_or_null("AIAgentManager")

func _profile() -> Dictionary:
	var profiles: Dictionary = get_profiles()
	var prof: Dictionary = {}
	var pv: Variant = profiles.get(effective_mode, {})
	if pv is Dictionary:
		prof = pv
	return prof
