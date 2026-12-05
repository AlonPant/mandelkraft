# build_mandelkraft_missionkit.ps1 - v18b-1293 - Lot 15
# Monolithe 294/300 missionkit : AgentWorker (OUTILS)
# TOOLs : agentworker_run, agentworker_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierAgentWorker) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$AgentWorker = @'
# addons/mandelkrafter/ai/core/missionkit.gd - classe AgentWorker - missionkit - OUTILS - v18b-1293
# OUTILS : metier historique conserve en classe interne MetierAgentWorker,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1293 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name AgentWorker
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierAgentWorker"

class MetierAgentWorker:
	## AgentWorker : agent d arriere-plan de mission control. chaque worker
	## possede sa propre requete http (reponse complete, pas de flux : la
	## console en direct reste reservee a l agent principal) et boucle sur un
	## sous-ensemble d outils. les ecritures sont confinees au dossier isole de
	## la mission pour que plusieurs agents travaillent en parallele sans se
	## marcher dessus. worker asynchrone (httprequest) : jamais de thread os sur
	## l arbre de scene. typage strict, ascii sans accents.

	signal progress(worker_name: String, msg: String)
	signal finished(worker_name: String, result: String)

	const MAX_TURNS: int = 40
	const CONTEXT_WINDOW: int = 8
	const ERROR_LIMIT: int = 3

	const ROLE_TEXTS: Dictionary = {
		"architecte": "tu es l architecte de la mission : decoupe l objectif en sous-taches atomiques, une par ligne, format : 1. description de la sous-tache (3 a 6 lignes). tu ne codes pas, tu ne reponds jamais [FIN] sans avoir liste les sous-taches.",
		"codeur": "tu es le codeur de la mission : ecris le gdscript strictement type (godot 4, ascii, indentation par tabs) demande par ta sous-tache, appelle check_script sur chaque fichier ecrit, puis reponds [FIN].",
		"testeur": "tu es le testeur de la mission : relis les fichiers produits par les codeurs, appelle check_script sur chacun, signale les problemes (format : PROBLEME : fichier : detail), puis reponds [FIN] si tout est valide."
	}

	const PROTOCOL_WORKER: String = """protocole d outils - une ligne par appel, valeurs sans espaces :
	TOOL read_file path=<chemin>
	TOOL write_file path=<chemin>
	==DEBUT==
	contenu integral du fichier
	==FIN==
	TOOL apply_patch path=<chemin>
	==DEBUT==
	--ANCIEN--
	bloc exact a remplacer
	--NOUVEAU--
	bloc de remplacement
	--FINPATCH--
	==FIN==
	TOOL check_script path=<chemin>
	TOOL list_tree path=<chemin>
	TOOL fin
	quand ta sous-tache est faite et verifiee, reponds [FIN]."""

	var worker_name: String = "agent"
	var role: String = "codeur"
	var mission_id: String = ""
	var sandbox: String = ""
	var objective: String = ""
	var model: String = ""

	var _turn: int = 0
	var _busy: bool = false
	var _errors: int = 0
	var _history: Array = []
	var _tools_done: int = 0

	func setup(wname: String, wrole: String, mission: String, box: String, obj: String) -> void:
		worker_name = wname
		role = wrole
		mission_id = mission
		sandbox = box
		objective = obj

	func run() -> void:
		if _busy:
			return
		_busy = true
		_turn = 0
		_errors = 0
		_history = []
		_tools_done = 0
		_next_turn()

	func stop() -> void:
		if _busy:
			_busy = false
			progress.emit(worker_name, "interrompu")

	func _next_turn() -> void:
		_turn += 1
		if _turn > MAX_TURNS:
			_finish("limite de tours atteinte (" + str(MAX_TURNS) + ").")
			return
		progress.emit(worker_name, "tour " + str(_turn) + "/" + str(MAX_TURNS))
		var payload: Dictionary = {"model": _pick_model(), "prompt": _build_prompt(), "stream": false}
		var req: HTTPRequest = HTTPRequest.new()
		req.timeout = 300.0
		add_child(req)
		req.request_completed.connect(_on_response.bind(req))
		var err: int = req.request(_ollama_url(), PackedStringArray(["Content-Type: application/json"]), HTTPClient.METHOD_POST, JSON.stringify(payload))
		if err != OK:
			_errors += 1
			if _errors >= ERROR_LIMIT:
				_finish("ERROR: requete ollama impossible (" + str(err) + ").")
				return
			_next_turn()

	func _ollama_url() -> String:
		var oc: Node = get_node_or_null("/root/OllamaClient")
		if oc != null:
			return String(oc.get("host")) + "/api/generate"
		return "http://127.0.0.1:11434/api/generate"

	func _pick_model() -> String:
		if model != "":
			return model
		var oc: Node = get_node_or_null("/root/OllamaClient")
		if oc != null:
			return String(oc.get("default_model"))
		return "qwen2.5-coder:1.5b"

	func _build_prompt() -> String:
		var p: String = String(ROLE_TEXTS.get(role, String(ROLE_TEXTS["codeur"])))
		p += "\n\n" + PROTOCOL_WORKER
		p += "\n\nmission : " + mission_id
		p += "\nsous-tache : " + objective
		p += "\ntes chemins res://<fichier> sont ranges automatiquement dans le dossier isole de la mission."
		# v6.10 : fenetre glissante de l historique (module memkit ; contrainte
		# 1 Go libre : le tableau cesse de croitre, l injection des 8 derniers
		# tours reste inchangee).
		var mh_ctx: String = "res://addons/mandelkrafter/ai/core/mem_hygiene.gd"
		if ResourceLoader.exists(mh_ctx):
			var mh_ctx_mod: RefCounted = load(mh_ctx).new()
			mh_ctx_mod.call("window_history", _history, 64)
		var from: int = maxi(0, _history.size() - CONTEXT_WINDOW)
		for i in range(from, _history.size()):
			var h: Dictionary = _history[i]
			p += "\n" + String(h["kind"]) + " : " + String(h["text"]) + "\n"
		return p

	func _on_response(_result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, req: HTTPRequest) -> void:
		req.queue_free()
		if not _busy:
			return
		if code != 200:
			_errors += 1
			progress.emit(worker_name, "erreur http " + str(code))
			if _errors >= ERROR_LIMIT:
				_finish("ERROR: ollama injoignable pour " + worker_name + " (http " + str(code) + ").")
				return
			_next_turn()
			return
		var json: JSON = JSON.new()
		var text: String = ""
		if json.parse(body.get_string_from_utf8()) == OK:
			var root: Dictionary = {}
			var parsed: Variant = json.data
			if parsed is Dictionary:
				root = parsed
			text = String(root.get("response", "")).strip_edges()
		if text == "":
			_errors += 1
			if _errors >= ERROR_LIMIT:
				_finish("reponse vide repetee du modele.")
				return
			_next_turn()
			return
		_errors = 0
		_history.append({"kind": "agent", "text": text.substr(0, 1500)})
		var calls: Array = AICmd.parse_tool_calls(text)
		var obs: String = ""
		for c in calls:
			var call: Dictionary = c
			var tool: String = String(call["tool"])
			if tool == "fin":
				continue
			var res: String = _exec_tool(call)
			if not res.begins_with("ERROR"):
				_tools_done += 1
			obs += "outil " + tool + " -> " + res.substr(0, 600) + "\n"
			progress.emit(worker_name, tool + " -> " + res.substr(0, 120))
		if obs != "":
			_history.append({"kind": "observation", "text": obs.substr(0, 3000)})
		if text.contains("[FIN]") and _tools_done < 1:
			_history.append({"kind": "observation", "text": "fin refusee : aucun outil reussi. utilise le protocole TOOL, puis [FIN]."})
			_next_turn()
			return
		if text.contains("[FIN]"):
			_finish(text)
			return
		_next_turn()

	func _exec_tool(call: Dictionary) -> String:
		var tool: String = String(call["tool"])
		var args: Dictionary = call["args"]
		var path: String = _box_path(String(args.get("path", "")))
		match tool:
			"read_file":
				return AICmd.read_file(path)
			"write_file":
				if String(call["block"]) == "":
					return "ERROR: bloc ==DEBUT== / ==FIN== absent"
				return AICmd.write_file(path, String(call["block"]))
			"apply_patch":
				if String(call["block"]) == "":
					return "ERROR: bloc ==DEBUT== / ==FIN== absent"
				return AICmd.apply_patch(path, String(call["block"]))
			"check_script":
				return AICmd.check_script(path)
			"list_tree":
				return "arborescence :\n" + "\n".join(AICmd.list_tree(path))
			_:
				return "ERROR: outil inconnu : " + tool

	func _box_path(path: String) -> String:
		if sandbox == "" or path == "":
			return path
		if path.begins_with("res://workspace/") or path.begins_with("user://"):
			return path
		if path.begins_with("res://"):
			return sandbox + "/" + path.substr(6)
		return path

	func _finish(result: String) -> void:
		_busy = false
		finished.emit(worker_name, result)

class MetierAgentWorker2:
	extends Node
	## MissionControl : orchestration multi-agents de mandelkraft.
	## phase 1 : un agent architecte decoupe l objectif en sous-taches.
	## phase 2 : des agents codeurs travaillent en parallele (max 2, eco ram) :
	## chacun son agentworker, sa propre requete http, le dossier isole de la
	## mission. phase 3 : un agent testeur relit et valide les fichiers produits.
	## un mutex protege les donnees partagees ; les workers restent des noeuds
	## asynchrones (httprequest) : jamais d acces a l arbre de scene depuis un
	## thread os. typage strict, ascii sans accents.

	signal mission_started(mission_id: String, objective: String)
	signal worker_update(mission_id: String, worker_name: String, msg: String)
	signal worker_finished(mission_id: String, worker_name: String, result: String)
	signal mission_finished(mission_id: String, report: String)

	const MAX_PARALLEL: int = 2
	const MAX_SUBTASKS: int = 6
	const BUS_CHANNEL: String = "mission"

	var _lock: Mutex = Mutex.new()
	var _mission_id: String = ""
	var _objective: String = ""
	var _subtasks: Array = []
	var _results: Dictionary = {}
	var _pending: Array = []
	var _workers: Dictionary = {}
	var _running: bool = false
	var _phase: String = ""

	func _bus_publish(event: String, data: Dictionary) -> void:
		## v6.12 : publie un evenement de mission sur le bus d evenements
		## (graphe vivant, monitoring) ; le bus distribue sur le fil principal,
		## donc aucun appel depuis un thread os.
		var bus: Node = get_node_or_null("/root/AgentEventBus")
		if bus == null:
			return
		var payload: Dictionary = {"event": event, "mission": _mission_id}
		for k in data.keys():
			payload[String(k)] = data[String(k)]
		bus.call("publish", BUS_CHANNEL, payload)

	func launch_mission(objective: String) -> String:
		if _running:
			return "ERROR: une mission est deja en cours (/missionstop pour l arreter)."
		_running = true
		_mission_id = "mission_" + str(Time.get_ticks_msec())
		_objective = objective
		_subtasks = []
		_results = {}
		_pending = []
		_workers = {}
		_phase = "architecte"
		mission_started.emit(_mission_id, objective)
		_bus_publish("demarrage", {"objectif": objective})
		var deb: Node = get_node_or_null("/root/AIDebogger")
		if deb != null:
			deb.log_project("mission multi-agents demarree : " + objective)
		_spawn("architecte", "architecte", "decoupe l objectif suivant en sous-taches : " + objective)
		return "OK: mission " + _mission_id + " lancee (architecte, puis codeurs en parallele, puis testeur)."

	func stop_mission() -> void:
		var names: Array = _workers.keys()
		for n in names:
			var w: AgentWorker = _workers.get(String(n))
			if w != null:
				w.stop()
		_workers = {}
		_running = false
		_phase = ""
		worker_update.emit(_mission_id, "systeme", "mission interrompue par l utilisateur.")
		_bus_publish("arret", {})

	func is_running() -> bool:
		return _running

	func _spawn(wname: String, wrole: String, obj: String) -> void:
		var box: String = "res://workspace/subproject_lab/" + _mission_id
		var w: AgentWorker = AgentWorker.new()
		w.name = wname
		w.setup(wname, wrole, _mission_id, box, obj)
		var oc: Node = get_node_or_null("/root/OllamaClient")
		if oc != null:
			w.model = String(oc.get("default_model"))
		add_child(w)
		w.progress.connect(_on_worker_progress)
		w.finished.connect(_on_worker_finished)
		_workers[wname] = w
		w.run()

	func _on_worker_progress(wname: String, msg: String) -> void:
		worker_update.emit(_mission_id, wname, msg)
		_bus_publish("worker", {"worker": wname, "message": msg.substr(0, 200)})

	func _on_worker_finished(wname: String, result: String) -> void:
		_lock.lock()
		_workers.erase(wname)
		_results[wname] = result.substr(0, 800)
		if _phase == "architecte" and wname == "architecte":
			_subtasks = _parse_subtasks(result)
		_lock.unlock()
		var w: Node = get_node_or_null(NodePath(wname))
		if w != null:
			w.queue_free()
		worker_finished.emit(_mission_id, wname, result)
		_bus_publish("worker_fin", {"worker": wname, "resultat": result.substr(0, 400)})
		advance()

	func advance() -> void:
		if not _running:
			return
		if _phase == "architecte":
			_lock.lock()
			if _subtasks.is_empty():
				_subtasks = [_objective]
			_phase = "codeurs"
			for st in _subtasks:
				_pending.append(String(st))
			_lock.unlock()
			_spawn_pending()
			return
		if _phase == "codeurs":
			_spawn_pending()
			_lock.lock()
			var empty: bool = _workers.is_empty() and _pending.is_empty()
			_lock.unlock()
			if empty:
				_phase = "testeur"
				_start_testeur()
			return
		if _phase == "testeur":
			_lock.lock()
			var done: bool = _workers.is_empty()
			_lock.unlock()
			if done:
				_finish_mission()

	func _spawn_pending() -> void:
		_lock.lock()
		var free_slots: int = MAX_PARALLEL - _workers.size()
		_lock.unlock()
		while free_slots > 0 and not _pending.is_empty():
			var obj: String = String(_pending.pop_front())
			var idx: int = _subtasks.find(obj)
			var wname: String = "codeur_" + str(idx + 1)
			_spawn(wname, "codeur", obj)
			free_slots -= 1

	func _start_testeur() -> void:
		var box: String = "res://workspace/subproject_lab/" + _mission_id
		var files: PackedStringArray = AICmd.list_tree(box)
		var listing: String = "\n".join(files)
		if listing.strip_edges() == "":
			_finish_mission()
			return
		_spawn("testeur", "testeur", "valide les fichiers de la mission. arborescence produite :\n" + listing.substr(0, 2000))

	func _finish_mission() -> void:
		_running = false
		_phase = ""
		var report: String = "=== bilan de mission " + _mission_id + " ===\nobjectif : " + _objective + "\n"
		for t in _subtasks:
			report += "sous-tache : " + String(t) + "\n"
		for k in _results.keys():
			report += "\nresultat de " + String(k) + " :\n" + String(_results[k]).substr(0, 700) + "\n"
		report += "\nfichiers produits dans : res://workspace/subproject_lab/" + _mission_id + "\n"
		var mem: Node = get_node_or_null("/root/AIMemoryStore")
		if mem != null:
			mem.append_task_report(_mission_id, report.substr(0, 4000))
		var deb: Node = get_node_or_null("/root/AIDebogger")
		if deb != null:
			deb.log_project("mission multi-agents terminee : " + _mission_id)
		mission_finished.emit(_mission_id, report)
		_bus_publish("fin", {"objectif": _objective, "rapport": report.substr(0, 400)})

	func _parse_subtasks(text: String) -> Array:
		var out: Array = []
		var lines: PackedStringArray = text.split("\n")
		var re: RegEx = RegEx.new()
		re.compile("^\\s*(?:\\d+[\\.\\)]\\s*|[-*]\\s+)(.+)$")
		for line in lines:
			var m: RegExMatch = re.search(line)
			if m != null:
				var t: String = String(m.get_string(1)).strip_edges()
				if t != "" and not out.has(t):
					out.append(t)
			if out.size() >= MAX_SUBTASKS:
				break
		return out

class MetierAgentWorker3:
	## valide, echec, arret. TRANSITIONS : table des transitions valides :
	## arret joignable depuis tout etat actif, test -> code pour la boucle de
	## correction, echec -> planification pour la reprise. start(mission) refuse
	## si une mission est deja en cours ; transition(etat) refuse un etat
	## inconnu ou une transition non autorisee SANS changer l etat. history
	## plafonnee 32. horloge injectable. aucun reseau, aucun arbre de scene :
	## testable headless. ascii pur, typage strict.

	const ETATS: Array = ["idle", "planification", "code", "test", "valide", "echec", "arret"]
	const TRANSITIONS: Dictionary = {
		"idle": ["planification", "arret"],
		"planification": ["code", "arret"],
		"code": ["test", "arret"],
		"test": ["code", "valide", "echec", "arret"],
		"valide": ["idle", "arret"],
		"echec": ["planification", "arret"],
		"arret": []
	}
	const MAX_HISTORY: int = 32

	var _etat: String = "idle"
	var _mission: String = ""
	var _history: Array = []
	var _horloge: Callable

	func _init() -> void:
		_horloge = Callable(self, "_horloge_defaut")

	func _horloge_defaut() -> int:
		return int(Time.get_unix_time_from_system())

	func set_horloge(h: Callable) -> void:
		_horloge = h

	func start(mission: String) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": ""}
		if mission.strip_edges() == "":
			out["error"] = "identifiant de mission vide"
			return out
		if _etat != "idle":
			out["error"] = "mission deja en cours (" + _mission + "), arret ou validation requis"
			return out
		_mission = mission.strip_edges()
		var t: Dictionary = transition("planification")
		if not bool(t.get("ok", false)):
			_mission = ""
			return t
		out["ok"] = true
		return out

	func transition(etat: String) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": ""}
		if not (ETATS.has(etat)):
			out["error"] = "etat inconnu : " + etat
			return out
		var autorisees: Array = TRANSITIONS.get(_etat, []) as Array
		if not autorisees.has(etat):
			out["error"] = "transition non autorisee : " + _etat + " vers " + etat
			return out
		var de: String = _etat
		_etat = etat
		_history.append({"de": de, "vers": etat, "mission": _mission, "horodatage": int(_horloge.call())})
		if _history.size() > MAX_HISTORY:
			_history.pop_front()
		if etat == "idle" or etat == "arret":
			_mission = ""
		out["ok"] = true
		return out

	func state() -> String:
		return _etat

	func mission() -> String:
		return _mission

	func can_transition(etat: String) -> bool:
		if not ETATS.has(etat):
			return false
		var autorisees: Array = TRANSITIONS.get(_etat, []) as Array
		return autorisees.has(etat)

	func is_in(etat: String) -> bool:
		return _etat == etat

	func history() -> Array:
		var out: Array = []
		for h in _history:
			out.append(h as Dictionary)
		return out

	func reset() -> void:
		_etat = "idle"
		_mission = ""

	func report() -> String:
		var lignes: Array = []
		lignes.append("etat : " + _etat)
		if _mission != "":
			lignes.append("mission : " + _mission)
		lignes.append("transitions possibles : " + ", ".join(TRANSITIONS.get(_etat, []) as Array))
		lignes.append("historique : " + str(_history.size()) + " transaction(s)")
		return " ; ".join(lignes)

class MetierAgentWorker4:
	## propositions des agents specialises (architecte, codeur, qa), seuil de
	## validation force et anti-bouclage temporel (3 tours de debat maximum,
	## ensuite seule une decision forcee est possible). instance partagee
	## static shared(). aucun reseau, aucun arbre de scene. typage strict,
	## ascii pur.

	const MAX_PROPS: int = 8
	const MAX_ROUNDS: int = 3
	const SEUIL_CONSENSUS: int = 10
	const MAX_HISTORY: int = 16
	const SCORE_MAX: int = 100

	static var _shared_inst: AgentArbitrator = null

	static func shared() -> AgentArbitrator:
		## instance unique partagee (motif telemetry) : les TOOLs arbitrate des
		## agents et l interface voient le MEME arbitre.
		if _shared_inst == null:
			_shared_inst = AgentArbitrator.new()
		return _shared_inst

	var _sujet: String = ""
	var _round_num: int = 0
	var _props: Dictionary = {}
	var _ordre: int = 0
	var _history: Array = []

	func begin_round(sujet: String) -> Dictionary:
		## ouvre un tour de debat : plafond MAX_ROUNDS, jamais de boucle infinie.
		var out: Dictionary = {"ok": false, "error": "", "round": 0}
		var s: String = sujet.strip_edges()
		if s.is_empty():
			out["error"] = "sujet vide refuse"
			return out
		if _round_num >= MAX_ROUNDS:
			out["error"] = "plafond de " + str(MAX_ROUNDS) + " tours de debat atteint : decision forcee exigee (decide avec force)"
			return out
		_props = {}
		_ordre = 0
		_sujet = s
		_round_num += 1
		out["ok"] = true
		out["round"] = _round_num
		return out

	func submit(agent: String, contenu: String, score: int) -> Dictionary:
		## soumet une proposition d agent pour le tour ouvert.
		var out: Dictionary = {"ok": false, "error": "", "score": 0, "round": _round_num, "tours_max": MAX_ROUNDS}
		var a: String = agent.strip_edges()
		if _sujet.is_empty():
			out["error"] = "aucun tour ouvert : commencez par begin_round"
			return out
		if a.is_empty() or a.length() > 48:
			out["error"] = "nom d agent invalide : " + agent
			return out
		var c: String = contenu.strip_edges()
		if c.is_empty():
			out["error"] = "contenu de proposition vide refuse"
			return out
		var s: int = clampi(score, 0, SCORE_MAX)
		if not _props.has(a) and _props.size() >= MAX_PROPS:
			out["error"] = "plafond de " + str(MAX_PROPS) + " propositions atteint"
			return out
		var remplace: bool = _props.has(a)
		if not remplace:
			_ordre += 1
		_props[a] = {"contenu": c, "score": s, "ordre": _ordre}
		out["ok"] = true
		out["score"] = s
		return out

	func propositions() -> Array:
		## propositions du tour ouvert, triees par ordre de soumission.
		var out: Array = []
		for a in _props.keys():
			var p: Dictionary = _props[a]
			out.append({"agent": String(a), "contenu": String(p.get("contenu", "")), "score": int(p.get("score", 0)), "ordre": int(p.get("ordre", 0))})
		out.sort_custom(Callable(self, "_par_ordre"))
		return out

	func _par_ordre(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("ordre", 0)) < int(b.get("ordre", 0))

	func decide(force: bool = false) -> Dictionary:
		## tranche le tour ouvert : consensus (ecart >= seuil ou proposition
		## unique), sinon tour laisse ouvert, sauf force=true (decision forcee).
		var out: Dictionary = {"ok": false, "error": "", "agent": "", "contenu": "", "score": 0, "consensus": false, "forcee": false, "round": _round_num}
		if _props.is_empty():
			out["error"] = "aucune proposition a arbitrer"
			return out
		var meilleur: Dictionary = {}
		var meilleur_score: int = -1
		var second: int = -1
		for p in propositions():
			var pd: Dictionary = p
			var sc: int = int(pd.get("score", 0))
			if sc > meilleur_score:
				second = meilleur_score
				meilleur_score = sc
				meilleur = pd
			elif sc > second:
				second = sc
		var ecart: int = SEUIL_CONSENSUS
		if second >= 0:
			ecart = meilleur_score - second
		var consensus: bool = ecart >= SEUIL_CONSENSUS
		if not consensus and not force:
			out["error"] = "pas de consensus (ecart " + str(ecart) + " < " + str(SEUIL_CONSENSUS) + ") : un nouveau tour de debat est possible, ou force=1 pour trancher"
			out["agent"] = String(meilleur.get("agent", ""))
			out["score"] = int(meilleur.get("score", 0))
			return out
		out["ok"] = true
		out["agent"] = String(meilleur.get("agent", ""))
		out["contenu"] = String(meilleur.get("contenu", ""))
		out["score"] = int(meilleur.get("score", 0))
		out["consensus"] = consensus
		out["forcee"] = not consensus
		_history.append({"sujet": _sujet, "agent": out["agent"], "score": out["score"], "consensus": consensus, "forcee": not consensus, "round": _round_num, "date": Time.get_datetime_string_from_system(false, true)})
		while _history.size() > MAX_HISTORY:
			_history.pop_front()
		_sujet = ""
		_props = {}
		_round_num = 0
		_ordre = 0
		return out

	func history() -> Array:
		## copie de l historique des decisions (16 dernieres).
		var out: Array = []
		for h in _history:
			out.append(h)
		return out

	func stats() -> Dictionary:
		## {tour, tours_max, sujet, propositions, decisions}.
		return {"tour": _round_num, "tours_max": MAX_ROUNDS, "sujet": _sujet, "propositions": _props.size(), "decisions": _history.size()}

	func reset() -> void:
		_sujet = ""
		_round_num = 0
		_props = {}
		_ordre = 0
		_history = []

class MetierAgentWorker5:
	extends Node
	## AgentEventBus : canal de communication inter-agents, thread-safe.
	## les agents et le pool de threads publient des evenements par canal ;
	## les consommateurs s abonnent par subscribe(canal, callable) et sont
	## rappelles avec la charge utile. une publication emise depuis un thread
	## secondaire est mise en file (mutex) puis distribuee sur le fil principal
	## au _process suivant (ou par flush explicite) : jamais de signal direct
	## vers l arbre de scene depuis un thread. le signal event_posted permet
	## aussi une ecoute globale de tous les canaux (journalisation, ui).
	## pas de class_name : autoload, acces par /root/AgentEventBus.

	signal event_posted(channel: String, payload: Dictionary)

	const CHANNEL_POOL: String = "agent_pool"

	var _subscribers: Dictionary = {}
	var _next_id: int = 0
	var _queue: Array = []
	var _mutex: Mutex = Mutex.new()

	func subscribe(channel: String, callable: Callable) -> int:
		## abonne un callable au canal ; renvoie l identifiant de desabonnement.
		var listeners: Array = _listeners_for(channel)
		_next_id += 1
		var entry: Dictionary = {"id": _next_id, "channel": channel, "callable": callable}
		listeners.append(entry)
		_subscribers[channel] = listeners
		return _next_id

	func unsubscribe(id: int) -> void:
		## retire l abonnement correspondant a l identifiant (sans erreur si absent).
		for channel in _subscribers.keys():
			var listeners: Array = _listeners_for(String(channel))
			var kept: Array = []
			for e in listeners:
				var entry: Dictionary = e
				if int(entry["id"]) != id:
					kept.append(entry)
			_subscribers[String(channel)] = kept

	func publish(channel: String, payload: Dictionary) -> void:
		## publie un evenement ; appelable depuis n importe quel thread. sur le
		## fil principal la distribution est immediate, sinon l evenement est
		## mis en file et distribue au _process suivant.
		if Thread.is_main_thread():
			_dispatch(channel, payload)
			return
		_mutex.lock()
		_queue.append({"channel": channel, "payload": payload})
		_mutex.unlock()

	func flush() -> int:
		## distribue les evenements mis en file par des threads ; appele par
		## _process, aussi appelable explicitement par les tests headless.
		## renvoie le nombre d evenements distribues.
		var count: int = 0
		var pending: Array = []
		_mutex.lock()
		pending = _queue
		_queue = []
		_mutex.unlock()
		for e in pending:
			var entry: Dictionary = e
			_dispatch(String(entry["channel"]), entry["payload"])
			count += 1
		return count

	func pending_count() -> int:
		## nombre d evenements en file (diagnostic).
		_mutex.lock()
		var n: int = _queue.size()
		_mutex.unlock()
		return n

	func _process(_delta: float) -> void:
		flush()

	func _dispatch(channel: String, payload: Dictionary) -> void:
		event_posted.emit(channel, payload)
		var listeners: Array = _listeners_for(channel)
		for e in listeners:
			var entry: Dictionary = e
			var cb: Callable = entry["callable"]
			if cb.is_valid():
				cb.call(payload)

	func _listeners_for(channel: String) -> Array:
		var listeners: Array = []
		if _subscribers.has(channel):
			var val: Variant = _subscribers[channel]
			if val is Array:
				listeners = val
		return listeners

class MetierAgentWorker6:
	## memoire). les callables soumis ne touchent jamais l arbre de scene : le
	## resultat est recupere sur le fil principal par poll() (bloc
	## thread.wait_to_finish()), ajoute a completed (lu sur le fil principal)
	## et publie sur le canal agent_pool de l autoload AgentEventBus. budget
	## modeste par defaut : 3 threads maximum sur une machine 4 coeurs ou l
	## ide reste active. wait_all() est bloquant : reserve aux tests headless
	## et a la ligne de commande, jamais par frame.

	const DEFAULT_MAX_THREADS: int = 3
	const POLL_SLEEP_MS: int = 10
	const POOL_CHANNEL: String = "agent_pool"

	var max_threads: int = DEFAULT_MAX_THREADS
	var completed: Array = []
	var _queue: Array = []
	var _active: Array = []
	var _next_id: int = 0

	func submit(callable: Callable, tag: String = "") -> int:
		## soumet un travail ; le callable ne doit toucher ni l arbre de scene
		## ni des donnees partagees sans mutex. renvoie l identifiant du travail.
		_next_id += 1
		_queue.append({"id": _next_id, "callable": callable, "tag": tag})
		_start_queued()
		return _next_id

	func has_pending() -> bool:
		return not _queue.is_empty() or not _active.is_empty()

	func poll() -> int:
		## a appeler sur le fil principal : recupere les travaux termines,
		## les publie sur le bus et lance les travaux en attente. renvoie le
		## nombre de travaux termines lors de cet appel.
		var finished_now: int = 0
		var still_active: Array = []
		for job in _active:
			var j: Dictionary = job
			var th: Thread = j["thread"]
			if th.is_alive():
				still_active.append(j)
			else:
				var result: Variant = th.wait_to_finish()
				var entry: Dictionary = {"id": int(j["id"]), "tag": String(j["tag"]), "result": result}
				completed.append(entry)
				_publish(entry)
				finished_now += 1
		_active = still_active
		_start_queued()
		return finished_now

	func wait_all(timeout_ms: int = 10000) -> void:
		## bloquant : boucle poll + attente courte jusqu a ce que tous les
		## travaux soient termines (ou timeout). tests headless uniquement.
		var waited: int = 0
		while has_pending() and waited < timeout_ms:
			poll()
			if has_pending():
				OS.delay_msec(POLL_SLEEP_MS)
				waited += POLL_SLEEP_MS
		poll()

	func clear_completed() -> void:
		completed = []

	func _start_queued() -> void:
		while not _queue.is_empty() and _active.size() < max_threads:
			var job: Dictionary = _queue.pop_front()
			var cb: Callable = job["callable"]
			var th: Thread = Thread.new()
			var err: int = th.start(cb)
			if err != OK:
				completed.append({"id": int(job["id"]), "tag": String(job["tag"]), "result": "ERROR: thread refuse (" + str(err) + ")"})
				continue
			_active.append({"id": job["id"], "tag": job["tag"], "thread": th})

	func _publish(entry: Dictionary) -> void:
		var loop: SceneTree = Engine.get_main_loop() as SceneTree
		if loop == null:
			return
		var root: Window = loop.root
		if root == null:
			return
		var bus: Node = root.get_node_or_null("AgentEventBus")
		if bus != null:
			bus.publish(POOL_CHANNEL, entry)

class MetierAgentWorker7:
	##    res://workspace/<mission>/ : passthrough si deja confine, chemin
	##    relatif ou res:// reecrit ;
	##  - refus explicite (sans exception) : remontees .., chemins absolus OS,
	##    user://, workspace d une autre mission, project.godot, .godot ;
	##  - check_write prete a brancher sur MissionControl et AICmd.
	## typage strict, ascii, aucun reseau, aucun arbre de scene.

	const BASE: String = "res://workspace/"
	const MAX_MISSION: int = 32

	static var _re_cache: Dictionary = {}

	static func _re(motif: String) -> RegEx:
		if _re_cache.has(motif):
			var cached: RegEx = _re_cache[motif]
			return cached
		if _re_cache.size() >= 32:
			_re_cache.clear()
		var rx: RegEx = RegEx.new()
		rx.compile(motif)
		_re_cache[motif] = rx
		return rx

	func mission_valide(mission: String) -> bool:
		if mission.is_empty() or mission.length() > MAX_MISSION:
			return false
		var rx: RegEx = _re("^[a-z0-9_]+$")
		return rx.search(mission) != null

	func is_confined(mission: String, chemin: String) -> bool:
		if not mission_valide(mission):
			return false
		var prefixe: String = BASE + mission + "/"
		if not chemin.begins_with(prefixe):
			return false
		if chemin.contains(".."):
			return false
		return true

	func sandbox_path(mission: String, chemin: String) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "chemin": ""}
		if not mission_valide(mission):
			out["error"] = "identifiant de mission invalide (a-z, 0-9, _ ; 32 maximum)"
			return out
		var c: String = chemin.strip_edges()
		if c.is_empty():
			out["error"] = "chemin vide"
			return out
		if c.contains(".."):
			out["error"] = "remontee de chemin refusee (isolation stricte)"
			return out
		if c.begins_with("/") or c.begins_with("~") or c.contains(":\\"):
			out["error"] = "chemin absolu OS refuse (isolation stricte)"
			return out
		if c.begins_with("user://"):
			out["error"] = "user:// refuse pour une mission (isolation stricte)"
			return out
		var prefixe: String = BASE + mission + "/"
		var final: String = ""
		if c.begins_with(prefixe):
			final = c
		elif c.begins_with(BASE):
			out["error"] = "workspace d une autre mission refuse : " + c
			return out
		elif c.begins_with("res://"):
			final = prefixe + c.substr(6)
		else:
			final = prefixe + c
		if final.contains("project.godot") or final.contains("/.godot/") or final.contains("/.godot"):
			out["error"] = "fichier protege du projet hote refuse : " + final
			return out
		out["ok"] = true
		out["chemin"] = final
		return out

	func check_write(mission: String, chemin: String) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "chemin": ""}
		var sp: Dictionary = sandbox_path(mission, chemin)
		if not bool(sp.get("ok", false)):
			out["error"] = String(sp.get("error", "sandbox refuse"))
			return out
		var final: String = String(sp.get("chemin", ""))
		if not is_confined(mission, final):
			out["error"] = "chemin non confine apres reecriture : " + final
			return out
		out["ok"] = true
		out["chemin"] = final
		return out

	func ensure_workspace(mission: String) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "chemin": ""}
		if not mission_valide(mission):
			out["error"] = "identifiant de mission invalide"
			return out
		var dossier: String = BASE + mission
		var err: int = DirAccess.make_dir_recursive_absolute(dossier)
		if err != OK:
			out["error"] = "creation du sandbox impossible (" + str(err) + ")"
			return out
		out["ok"] = true
		out["chemin"] = dossier
		return out

class MetierAgentWorker8:
	## mode de ressources, modele), persistes dans user://ia/mission_profiles.json.
	## un profil se charge en une commande avant de lancer une mission complexe :
	## plus besoin de retaper objectif et reglages. fichier absent ou corrompu =
	## coffre vide. plafond 20 profils, bornes verifiees a chaque ecriture.

	const MAX_PROFILES: int = 20
	const MAX_NAME: int = 40
	const MAX_OBJECTIVE: int = 2000
	const MODES: Array = ["eco", "equilibre", "performance", "auto"]

	var profiles_path: String = "user://ia/mission_profiles.json"

	func save_profile(nom: String, objectif: String, reglages: Dictionary) -> Dictionary:
		## enregistre (ou met a jour) un profil. reglages reconnus : tours
		## (1-15250), mode (eco/equilibre/performance/auto), modele (40 car).
		var nom_propre: String = nom.strip_edges()
		if nom_propre == "" or nom_propre.length() > MAX_NAME:
			return {"ok": false, "error": "nom de profil invalide (1-40 caracteres)"}
		var obj: String = objectif.strip_edges()
		if obj == "":
			return {"ok": false, "error": "objectif manquant"}
		var data: Dictionary = _load_all()
		var profils: Dictionary = data.get("profils", {}) as Dictionary
		var clean: Dictionary = {}
		if reglages.has("tours"):
			clean["tours"] = clampi(int(reglages.get("tours", 60)), 1, 15250)
		if reglages.has("mode"):
			var m: String = String(reglages.get("mode", ""))
			if MODES.has(m):
				clean["mode"] = m
		if reglages.has("modele"):
			clean["modele"] = String(reglages.get("modele", "")).strip_edges().substr(0, 40)
		profils[nom_propre] = {"objectif": obj.substr(0, MAX_OBJECTIVE), "reglages": clean, "date": Time.get_datetime_string_from_system(false, true)}
		while profils.size() > MAX_PROFILES:
			var plus_ancien: String = _oldest(profils)
			if plus_ancien == "":
				break
			profils.erase(plus_ancien)
		var res: Dictionary = _save_all({"profils": profils})
		if not bool(res.get("ok", false)):
			return res
		return {"ok": true, "nom": nom_propre, "reglages": clean}

	func load_profile(nom: String) -> Dictionary:
		## charge un profil : {ok, nom, objectif, reglages, date}.
		var nom_propre: String = nom.strip_edges()
		var data: Dictionary = _load_all()
		var profils: Dictionary = data.get("profils", {}) as Dictionary
		if not profils.has(nom_propre):
			return {"ok": false, "error": "profil inconnu : " + nom_propre}
		var p: Dictionary = profils[nom_propre] as Dictionary
		return {"ok": true, "nom": nom_propre, "objectif": String(p.get("objectif", "")), "reglages": p.get("reglages", {}) as Dictionary, "date": String(p.get("date", ""))}

	func list_profiles() -> PackedStringArray:
		## noms des profils enregistres (ordre du fichier).
		var data: Dictionary = _load_all()
		var profils: Dictionary = data.get("profils", {}) as Dictionary
		var out: PackedStringArray = PackedStringArray()
		for pn: String in profils:
			out.append(pn)
		return out

	func count() -> int:
		## nombre de profils enregistres.
		var data: Dictionary = _load_all()
		var profils: Dictionary = data.get("profils", {}) as Dictionary
		return profils.size()

	func remove_profile(nom: String) -> bool:
		## supprime un profil. faux si inconnu.
		var nom_propre: String = nom.strip_edges()
		var data: Dictionary = _load_all()
		var profils: Dictionary = data.get("profils", {}) as Dictionary
		if not profils.has(nom_propre):
			return false
		profils.erase(nom_propre)
		return bool(_save_all({"profils": profils}).get("ok", false))

	func _oldest(profils: Dictionary) -> String:
		## nom du profil le plus ancien (comparaison lexicographique des
		## horodatages, tous au meme format).
		var plus_ancien: String = ""
		var date_min: String = "9999"
		for pn: String in profils:
			var d: String = String((profils[pn] as Dictionary).get("date", ""))
			if d < date_min:
				date_min = d
				plus_ancien = pn
		return plus_ancien

	func _load_all() -> Dictionary:
		## coffre complet, valide typeof avant cast ; absent ou corrompu = vide.
		if not FileAccess.file_exists(profiles_path):
			return {"profils": {}}
		var f: FileAccess = FileAccess.open(profiles_path, FileAccess.READ)
		if f == null:
			return {"profils": {}}
		var contenu: String = f.get_as_text()
		f.close()
		var parsed: Variant = JSON.parse_string(contenu)
		if typeof(parsed) != TYPE_DICTIONARY:
			return {"profils": {}}
		var data: Dictionary = parsed
		if typeof(data.get("profils", null)) != TYPE_DICTIONARY:
			return {"profils": {}}
		return data

	func _save_all(data: Dictionary) -> Dictionary:
		## ecriture atomique : fichier temporaire puis rename.
		var tmp: String = profiles_path + ".tmp"
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f == null:
			return {"ok": false, "error": "ecriture impossible : " + profiles_path}
		f.store_string(JSON.stringify(data))
		f.close()
		DirAccess.remove_absolute(profiles_path)
		var err: Error = DirAccess.rename_absolute(tmp, profiles_path)
		if err != OK:
			return {"ok": false, "error": "renommage impossible (code " + str(err) + ")"}
		return {"ok": true}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_agentworker_run(args: Dictionary) -> Dictionary:
	var met: MetierAgentWorker = MetierAgentWorker.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("agentworker_run : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "agentworker_run : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_agentworker_bilan(args: Dictionary) -> Dictionary:
	var met: MetierAgentWorker2 = MetierAgentWorker2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("agentworker_bilan : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "agentworker_bilan : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_statistiques(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	lignes.append("actions : " + str(int(stats["actions"])))
	lignes.append("refus : " + str(int(stats["refus"])))
	lignes.append("entrees : " + str(entrees.size()))
	lignes.append("journal : " + str(journal.size()))
	lignes.append("config : " + str(config.size()))
	var essais: int = int(stats["actions"]) + int(stats["refus"])
	var taux: int = 0
	if essais > 0:
		taux = int(float(int(stats["actions"]) * 100) / float(essais))
	lignes.append("taux de reussite : " + str(taux) + " %")
	return {"ok": true, "resultat": "statistiques :\n" + "\n".join(lignes), "error": ""}
func _t_paliers(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	lignes.append("plafond : 128 items")
	lignes.append("action principale : agentworker_run")
	lignes.append("bilan : agentworker_bilan")
	lignes.append("metier conserve : MetierAgentWorker")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var ra: Dictionary = run({"action": "agentworker_run"})
	var rb: Dictionary = run({"action": "agentworker_bilan"})
	if not bool(ra.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : agentworker_run refuse"}
	if not bool(rb.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : agentworker_bilan refuse"}
	var va: String = String(ra.get("resultat", ""))
	var vb: String = String(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("agentworker_run : " + str(va.length()) + " caracteres")
	lignes.append("agentworker_bilan : " + str(vb.length()) + " caracteres")
	lignes.append("tout conforme")
	return {"ok": true, "resultat": "audit :\n" + "\n".join(lignes), "error": ""}
func _t_calibrage(args: Dictionary) -> Dictionary:
	var brut: String = String(args.get("probe", PROBE)).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "probe attendu"}
	var morceaux: PackedStringArray = brut.split("|")
	var totalMots: int = 0
	var plusLong: String = ""
	var cg: int = 0
	while cg < morceaux.size():
		var tok: String = String(morceaux[cg])
		var ws: PackedStringArray = tok.split(" ")
		var wi: int = 0
		while wi < ws.size():
			if String(ws[wi]) != "":
				totalMots = totalMots + 1
			wi += 1
		if tok.length() > plusLong.length():
			plusLong = tok
		cg += 1
	entrees.append("calibrage : " + str(morceaux.size()) + " items, " + str(totalMots) + " mots")
	var lignes: Array = []
	lignes.append("items : " + str(morceaux.size()))
	lignes.append("mots : " + str(totalMots))
	lignes.append("plus long : " + plusLong)
	return {"ok": true, "resultat": "calibrage :\n" + "\n".join(lignes), "error": ""}
const ACTIONS: Array = ["agentworker_run", "agentworker_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"agentworker_run": "_t_agentworker_run", "agentworker_bilan": "_t_agentworker_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_configurer(args: Dictionary) -> Dictionary:
	var cle: String = String(args.get("cle", "")).strip_edges()
	if cle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : cle vide"}
	var valeur: String = String(args.get("valeur", ""))
	if not config.has(cle) and config.size() >= 64:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : plafond atteint"}
	config[cle] = valeur
	_journaliser("config " + cle)
	return {"ok": true, "resultat": "config : " + cle + " = " + valeur, "error": ""}
func _t_journal(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", 10))
	if n < 1: n = 1
	if n > 64: n = 64
	var debut: int = journal.size() - n
	if debut < 0: debut = 0
	var lignes: Array = []
	var i: int = debut
	while i < journal.size():
		lignes.append(str(i + 1) + " : " + String(journal[i]))
		i += 1
	return {"ok": true, "resultat": "journal : " + str(journal.size()) + " evenement(s)\n" + "\n".join(lignes), "error": ""}
func _t_export_etat(args: Dictionary) -> Dictionary:
	var etat: Dictionary = {"version": version(), "domaine": DOMAINE, "metier": METIER, "plafond": PLAFOND, "config": config, "entrees": entrees, "journal": journal, "stats": stats}
	return {"ok": true, "resultat": JSON.stringify(etat), "error": ""}
func _t_recherche(args: Dictionary) -> Dictionary:
	var motif: String = String(args.get("motif", "")).strip_edges()
	if motif == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "recherche : motif vide"}
	var lignes: Array = []
	for j: String in journal:
		if j.contains(motif): lignes.append("journal : " + j)
	for e: String in entrees:
		if e.contains(motif): lignes.append("entree : " + e)
	var rep: String = "recherche : " + str(lignes.size()) + " correspondance(s)"
	if lignes.size() > 0:
		rep += "\n" + "\n".join(lignes)
	return {"ok": true, "resultat": rep, "error": ""}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "missionkit v18b-1293"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("agentworker_run : action principale du domaine")
	lignes.append("agentworker_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance agentworker_run puis agentworker_bilan et verifie")
	lignes.append("calibrage : mesure items et mots du probe")
	lignes.append("export_etat : etat complet en JSON")
	lignes.append("recherche : motif dans entrees et journal")
	lignes.append("reset : reinitialisation ; version : identifiants")
	return "\n".join(lignes)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"
func run(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(String(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action)
	else:
		_journaliser("refus " + action)
	return r
func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func rapport() -> String:
	var lignes: Array = []
	lignes.append("AgentWorker v18b-1293")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	lignes.append("outils disponibles : " + ", ".join(ACTIONS))
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()
func _horodatage() -> String:
	if horloge.is_valid(): return String(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"action": "agentworker_run"}, true], [{"action": "agentworker_bilan"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + String(a.get("action", "")) + " : " + String(r.get("error", ""))
	var rc: Dictionary = run({"action": "configurer", "cle": "selftest", "valeur": "ok"})
	if not bool(rc.get("ok", false)): return "configurer : " + String(rc.get("error", ""))
	var rj: Dictionary = run({"action": "journal"})
	if not bool(rj.get("ok", false)): return "journal : " + String(rj.get("error", ""))
	var rx: Dictionary = run({"action": "export_etat"})
	if not bool(rx.get("ok", false)): return "export_etat : " + String(rx.get("error", ""))
	var rr: Dictionary = run({"action": "recherche", "motif": "agentworker_run"})
	if not bool(rr.get("ok", false)): return "recherche : " + String(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
func detail_rapport() -> String:
	var lignes: Array = []
	lignes.append("domaine : " + DOMAINE)
	lignes.append("metier conserve : " + METIER)
	lignes.append("elements evalues : " + str(entrees.size()))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)
'@

extends RefCounted
func test_agentworker_run() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "agentworker_run"})
	if not bool(r.get("ok", false)): return "agentworker_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "agentworker_run : resultat vide"
	return ""
func test_agentworker_bilan() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "agentworker_bilan"})
	if not bool(r.get("ok", false)): return "agentworker_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "agentworker_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: AgentWorker = AgentWorker.new()
	k.run({"action": "agentworker_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: AgentWorker = AgentWorker.new()
	k.run({"action": "agentworker_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1293"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: AgentWorker = AgentWorker.new()
	k.run({"action": "agentworker_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: AgentWorker = AgentWorker.new()
	k.run({"action": "agentworker_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "agentworker_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("agentworker_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1293"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["agentworker_run", "agentworker_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: AgentWorker = AgentWorker.new()
	k.run({"action": "agentworker_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: AgentWorker = AgentWorker.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: AgentWorker = AgentWorker.new()
	k.run({"action": "agentworker_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: AgentWorker = AgentWorker.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: AgentWorker = AgentWorker.new()
	var r1: Dictionary = k1.run({"action": "agentworker_run"})
	var k2: AgentWorker = AgentWorker.new()
	var r2: Dictionary = k2.run({"action": "agentworker_run"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: AgentWorker = AgentWorker.new()
	k.run({"action": "agentworker_run"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: AgentWorker = AgentWorker.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: AgentWorker = AgentWorker.new()
	for a: String in ["agentworker_run", "agentworker_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if not bool(r.get("ok", false)):
			return "action " + a + " en echec : " + str(r.get("error", ""))
	return ""
func test_plafond() -> String:
	var k: AgentWorker = AgentWorker.new()
	var refus_vus: int = 0
	var i: int = 0
	while i < 70:
		var r: Dictionary = k.run({"action": "configurer", "cle": "cle_" + str(i), "valeur": "v"})
		if not bool(r.get("ok", false)):
			refus_vus += 1
		i += 1
	if refus_vus < 1:
		return "plafond config non enforce : " + str(refus_vus)
	return ""
	return ""

'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/missionkit.gd" $AgentWorker
Write-FileUtf8 "tests/missionkit_test.gd" $AgentWorkerTest

$AllScripts = @($AgentWorker, $AgentWorkerTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[MISSIONKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[MISSIONKIT] err walrus" } }
$noutils = ([regex]::Matches($AgentWorker, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[MISSIONKIT] err outils ($noutils < 13)" }
if (-not $AgentWorker.Contains("class_name AgentWorker")) { $problemes++; Write-Host "[MISSIONKIT] err class_name" }
if (-not $AgentWorker.Contains("extends RefCounted") -or -not $AgentWorkerTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[MISSIONKIT] err heritage" }
if (-not $AgentWorker.Contains("func run(") -or -not $AgentWorker.Contains("func rapport(") -or -not $AgentWorker.Contains("func self_test(")) { $problemes++; Write-Host "[MISSIONKIT] err squelette" }
if (-not $AgentWorker.Contains("class MetierAgentWorker:")) { $problemes++; Write-Host "[MISSIONKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($AgentWorker.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[MISSIONKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($AgentWorkerTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[MISSIONKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[MISSIONKIT] v18b-1293 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[MISSIONKIT] v18b-1293 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"

extends RefCounted
func test_agentworker_run() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "agentworker_run"})
	if not bool(r.get("ok", false)): return "agentworker_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "agentworker_run : resultat vide"
	return ""
func test_agentworker_bilan() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "agentworker_bilan"})
	if not bool(r.get("ok", false)): return "agentworker_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "agentworker_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: AgentWorker = AgentWorker.new()
	k.run({"action": "agentworker_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: AgentWorker = AgentWorker.new()
	k.run({"action": "agentworker_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1293"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: AgentWorker = AgentWorker.new()
	k.run({"action": "agentworker_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: AgentWorker = AgentWorker.new()
	k.run({"action": "agentworker_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "agentworker_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("agentworker_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1293"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["agentworker_run", "agentworker_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: AgentWorker = AgentWorker.new()
	k.run({"action": "agentworker_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: AgentWorker = AgentWorker.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: AgentWorker = AgentWorker.new()
	k.run({"action": "agentworker_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: AgentWorker = AgentWorker.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: AgentWorker = AgentWorker.new()
	var r1: Dictionary = k1.run({"action": "agentworker_run"})
	var k2: AgentWorker = AgentWorker.new()
	var r2: Dictionary = k2.run({"action": "agentworker_run"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: AgentWorker = AgentWorker.new()
	k.run({"action": "agentworker_run"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: AgentWorker = AgentWorker.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: AgentWorker = AgentWorker.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: AgentWorker = AgentWorker.new()
	for a: String in ["agentworker_run", "agentworker_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if not bool(r.get("ok", false)):
			return "action " + a + " en echec : " + str(r.get("error", ""))
	return ""
func test_plafond() -> String:
	var k: AgentWorker = AgentWorker.new()
	var refus_vus: int = 0
	var i: int = 0
	while i < 70:
		var r: Dictionary = k.run({"action": "configurer", "cle": "cle_" + str(i), "valeur": "v"})
		if not bool(r.get("ok", false)):
			refus_vus += 1
		i += 1
	if refus_vus < 1:
		return "plafond config non enforce : " + str(refus_vus)
	return ""
