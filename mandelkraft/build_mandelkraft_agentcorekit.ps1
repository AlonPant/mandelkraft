# build_mandelkraft_agentcorekit.ps1 - v18b-1008 - Lot 1
# Monolithe 9/100 agentcorekit : Agentcore (IA ET AGENTS)
# TOOLs : agentcore_run, agentcore_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierAgentcore) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Agentcore = @'
# addons/mandelkrafter/ai/core/agentcorekit.gd - classe Agentcore - agentcorekit - IA ET AGENTS - v18b-1008
# IA ET AGENTS : metier historique conserve en classe interne MetierAgentcore,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1008 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Agentcore
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "IA ET AGENTS"
const METIER: String = "MetierAgentcore"

class MetierAgentcore:
	extends Node
	## AIAgentManager : moteur agentique multi-tours de mandelkraft.
	## pipeline par tache : plan (architecte) -> execution (outils) ->
	## verification (reviewer + banc de tests). garde-fous v3 conserves :
	## fin prematuree refusee, anti-derive, cycles correctifs, essais reseau.
	## v6 : routage dynamique du modele (saga -> cloud, sinon ollama local),
	## contexte permanent de la memoire injecte dans chaque phase, banc de
	## tests execute en verification et reinjecte en cas d echec, bilan de
	## chaque tache archive dans la memoire persistante.
	## typage strict, ascii sans accents.

	signal task_started(id: String)
	signal task_step_updated(id: String, turn: int, msg: String)
	signal tool_executed(id: String, tool: String, res: String)
	signal task_finished(id: String, res: String)

	const DEFAULT_TURNS: int = 60
	const MAX_TURNS: int = 15250
	const CONTEXT_WINDOW: int = 12
	const MAX_RETRIES: int = 3
	const MAX_EMPTY: int = 5
	const ERROR_BUDGET: int = 30
	const MAX_REVIEW_CYCLES: int = 5
	const IDLE_TOOL_LIMIT: int = 15
	const TURN_PAUSE: float = 0.05
	const CTX_MAX: int = 2000

	const ROLE_SYSTEM: String = """tu es l agent de developpement de mandelkraft, un ide godot 4 autonome.
	reponds en gdscript strictement type (jamais d inference walrus sur une valeur non typee, jamais de class_name sur un autoload), ascii pur, indentation par tabs.
	une seule action majeure par tour. utilise les outils plutot que de detailler."""

	const PROTOCOL: String = ToolProtocol.PROTOCOL

	var max_turns: int = DEFAULT_TURNS
	var model: String = ""
	var is_processing: bool = false
	var task_queue: Array = []
	var active_task: Dictionary = {}
	var current_turn: int = 0
	var _tools_success: int = 0
	var _zk_arena: RefCounted = null
	var _zk_queue: RefCounted = null
	var _idle_turns: int = 0
	var _retries: int = 0
	var _empty: int = 0
	var _error_budget: int = 0
	var _review_cycles: int = 0

	func set_max_turns(t: int) -> void:
		if t > 0:
			max_turns = t

	func add_task(id: String, prompt: String) -> void:
		task_queue.append({"id": id, "prompt": prompt, "history": []})
		if not is_processing:
			_process_next()

	func stop() -> void:
		var id: String = String(active_task.get("id", ""))
		task_queue = []
		if id != "":
			_disconnect_clients()
			_finish_task("interrompu par l utilisateur (/stop).")
		is_processing = false

	func _process_next() -> void:
		if is_processing or task_queue.is_empty():
			return
		is_processing = true
		active_task = task_queue.pop_front()
		current_turn = 0
		_tools_success = 0
		_idle_turns = 0
		_retries = 0
		_empty = 0
		_error_budget = 0
		_review_cycles = 0
		active_task["phase"] = "plan"
		task_started.emit(String(active_task["id"]))
		var deb: Node = get_node_or_null("/root/AIDebogger")
		if deb != null:
			deb.log_project("tache demarree : " + String(active_task["prompt"]).substr(0, 200))
		_run_plan()

	# --- routage dynamique du modele ---------------------------------------------
	# le modele actif commence par "gemini" -> requete cloud (fenetre de contexte
	# massive, raisonnement lourd) ; sinon -> ollama local (rapide, repetitif).

	func _active_client() -> Node:
		var chosen: String = model.to_lower()
		if chosen.begins_with("gemini"):
			var gc: Node = get_node_or_null("/root/SagaClient")
			if gc != null:
				return gc
		var oc: Node = get_node_or_null("/root/OllamaClient")
		if oc != null:
			return oc
		return get_node_or_null("/root/SagaClient")

	func _request(prompt: String) -> void:
		var client: Node = _active_client()
		if client == null:
			_finish_task("ERROR: aucun client ia disponible (ollama ni saga).")
			return
		if not client.response_received.is_connected(_on_response):
			client.response_received.connect(_on_response)
		if not client.error_occurred.is_connected(_on_error):
			client.error_occurred.connect(_on_error)
		client.generate_completion(String(active_task["id"]), prompt, model)

	func _context_prefix() -> String:
		var mem: Node = get_node_or_null("/root/AIMemoryStore")
		if mem == null:
			return ""
		var ctx: String = String(mem.get_permanent_context())
		if ctx == "":
			return ""
		return "contexte permanent du projet (souvenirs durables) :\n" + ctx.substr(0, CTX_MAX) + "\n\n"

	# --- phase 1 : plan -----------------------------------------------------------

	func _run_plan() -> void:
		current_turn += 1
		if current_turn > max_turns:
			_finish_task("limite de tours atteinte (" + str(max_turns) + ").")
			return
		task_step_updated.emit(String(active_task["id"]), current_turn, "plan (tour " + str(current_turn) + ")")
		var prompt: String = _context_prefix() + ROLE_SYSTEM + "\n\n" + PROTOCOL
		prompt += "\n\netape 1/3 : plan.\nobjectif : " + String(active_task["prompt"])
		prompt += "\netablis le plan d action en quelques lignes, puis passe a l execution des outils."
		_request(prompt)

	# --- phase 2 : execution ------------------------------------------------------

	func _handle_exec() -> void:
		current_turn += 1
		if current_turn > max_turns:
			_finish_task("limite de tours atteinte (" + str(max_turns) + ").")
			return
		task_step_updated.emit(String(active_task["id"]), current_turn, "execution (tour " + str(current_turn) + "/" + str(max_turns) + ")")
		_request(_build_exec_prompt())

	func _build_exec_prompt() -> String:
		var prompt: String = _context_prefix() + ROLE_SYSTEM + "\n\n" + PROTOCOL
		prompt += "\n\netape 2/3 : execution.\nobjectif : " + String(active_task["prompt"])
		var history: Array = active_task["history"]
		# v6.17 : fenetre glissante par budget de tokens (module budgetkit ;
		# contrainte 1 Go libre : le bloc historique cesse de croitre meme avec
		# de longs retours d outils ; module absent = fenetre fixe 12 tours).
		var cb_path: String = "res://addons/mandelkrafter/ai/core/context_budget.gd"
		if ResourceLoader.exists(cb_path):
			var cb: RefCounted = load(cb_path).new()
			var lignes_c: Array = []
			var from_c: int = maxi(0, history.size() - CONTEXT_WINDOW)
			for i_c in range(from_c, history.size()):
				var h_c: Dictionary = history[i_c]
				lignes_c.append(String(h_c["kind"]) + " : " + String(h_c["text"]))
			var gardes_c: Array = cb.call("build_window", lignes_c, 1024)
			for j_c in range(gardes_c.size()):
				prompt += "\n" + String(gardes_c[j_c]) + "\n"
			return prompt
		var from: int = maxi(0, history.size() - CONTEXT_WINDOW)
		for i in range(from, history.size()):
			var h: Dictionary = history[i]
			prompt += "\n" + String(h["kind"]) + " : " + String(h["text"]) + "\n"
		return prompt

	func _on_response(id: String, content: String) -> void:
		if id != String(active_task.get("id", "")):
			return
		if content.strip_edges() == "":
			_empty += 1
			if _empty >= MAX_EMPTY:
				_finish_task("reponses vides repetees : modele muet, tache arretee.")
				return
			_resume_exec()
			return
		_empty = 0
		var history: Array = active_task["history"]
		if String(active_task.get("phase", "")) == "review":
			history.append({"kind": "review", "text": content.substr(0, 1500)})
			_handle_review(content)
			return
		if String(active_task.get("phase", "")) == "plan":
			history.append({"kind": "plan", "text": content.substr(0, 1500)})
			active_task["phase"] = "exec"
		else:
			history.append({"kind": "agent", "text": content.substr(0, 1500)})
		var calls: Array = AICmd.parse_tool_calls(content)
		if calls.is_empty():
			_idle_turns += 1
			if _idle_turns >= IDLE_TOOL_LIMIT:
				_finish_task("derive detectee : " + str(IDLE_TOOL_LIMIT) + " tours sans appel d outil. changez de modele ou reformulez la tache.")
				return
			if content.contains("[FIN]"):
				if _tools_success < 1:
					history.append({"kind": "observation", "text": "fin prematuree refusee : aucun outil n a reussi depuis le debut de la tache. continue avec le protocole TOOL."})
				else:
					_start_review_or_finish(content)
					return
		else:
			_idle_turns = 0
			var obs: String = ""
			for c in calls:
				var call: Dictionary = c
				var tool: String = String(call["tool"])
				if tool == "fin":
					continue
				var res: String = _execute_tool(call)
				tool_executed.emit(String(active_task["id"]), tool, res)
				if not res.begins_with("ERROR"):
					_tools_success += 1
				else:
					_error_budget += 1
				obs += "outil " + tool + " -> " + res.substr(0, 600) + "\n"
			if obs != "":
				history.append({"kind": "observation", "text": obs.substr(0, 3000)})
			if _error_budget >= ERROR_BUDGET:
				_finish_task("budget d erreurs epuise (" + str(ERROR_BUDGET) + " echecs d outils cumules).")
				return
			if content.contains("[FIN]") and _tools_success >= 1:
				_start_review_or_finish(content)
				return
		if not content.contains("[FIN]") and calls.is_empty() and String(active_task.get("phase", "")) == "exec" and _idle_turns >= IDLE_TOOL_LIMIT:
			_finish_task("derive detectee : trop de tours sans outil.")
			return
		if content.contains("[FIN]") and _tools_success >= 1 and not calls.is_empty():
			return
		_resume_exec()

	func _resume_exec() -> void:
		var t: Timer = Timer.new()
		t.wait_time = TURN_PAUSE
		t.one_shot = true
		t.autostart = true
		t.timeout.connect(_handle_exec)
		add_child(t)

	func _on_error(error_msg: String) -> void:
		_retries += 1
		if _retries >= MAX_RETRIES:
			_finish_task("ERROR: reseau ia indisponible apres " + str(MAX_RETRIES) + " essais : " + error_msg)
			return
		_resume_exec()

	# --- phase 3 : verification -----------------------------------------------------

	func _start_review_or_finish(text: String) -> void:
		if String(active_task.get("phase", "")) == "review":
			_finish_task(text)
			return
		active_task["phase"] = "review"
		_run_review()

	func _run_review() -> void:
		var test_out: String = String(active_task.get("test_out", ""))
		if test_out == "" or test_out.begins_with("ERROR"):
			test_out = AICmd.run_tests()
			active_task["test_out"] = test_out
		var test_section: String = ""
		if test_out != "":
			if test_out.begins_with("OK"):
				test_section = "\nresultat du banc de tests (a titre informatif) :\n" + test_out.substr(0, CTX_MAX) + "\n"
			else:
				test_section = "\nECHECS DU BANC DE TESTS - corrige les fichiers fautifs puis relance la verification :\n" + test_out.substr(0, CTX_MAX) + "\n"
		var prompt: String = _context_prefix() + ROLE_SYSTEM + "\n\n" + PROTOCOL
		prompt += "\n\netape 3/3 : verification.\nobjectif : " + String(active_task["prompt"])
		var history: Array = active_task["history"]
		var from: int = maxi(0, history.size() - 6)
		for i in range(from, history.size()):
			var h: Dictionary = history[i]
			prompt += "\n" + String(h["kind"]) + " : " + String(h["text"]).substr(0, 800) + "\n"
		prompt += test_section
		prompt += "\nverifie le travail realise. si tout est correct, reponds exactement : VERDICT : OK. sinon reponds VERDICT : CORRIGER suivi de la liste precise des corrections."
		_request(prompt)

	func _handle_review(content: String) -> void:
		if content.contains("VERDICT : OK"):
			_finish_task("tache verifiee et validee par le reviewer.")
			return
		if content.contains("VERDICT : CORRIGER"):
			_review_cycles += 1
			if _review_cycles >= MAX_REVIEW_CYCLES:
				_finish_task("cycles correctifs epuises (" + str(MAX_REVIEW_CYCLES) + ") : verdict final non obtenu, bilan rendu.")
				return
			var history: Array = active_task["history"]
			history.append({"kind": "observation", "text": "verdict du verifier : " + content.substr(0, 1200) + "\ncorrige puis continue."})
			active_task["phase"] = "exec"
			_resume_exec()
			return
		_finish_task("verdict illisible du reviewer, tache cloturee par securite :\n" + content.substr(0, 600))

	# --- outils --------------------------------------------------------------------

	func _execute_tool(call: Dictionary) -> String:
		var tool: String = String(call["tool"])
		var args: Dictionary = call["args"]
		var path: String = String(args.get("path", ""))
		match tool:
			"read_file":
				if path == "":
					return "ERROR: argument path manquant"
				return AICmd.read_file(path)
			"write_file":
				if path == "":
					return "ERROR: argument path manquant"
				if String(call["block"]) == "":
					return "ERROR: bloc ==DEBUT== / ==FIN== absent"
				return AICmd.write_file(path, String(call["block"]))
			"apply_patch":
				if path == "":
					return "ERROR: argument path manquant"
				if String(call["block"]) == "":
					return "ERROR: bloc ==DEBUT== / ==FIN== absent"
				return AICmd.apply_patch(path, String(call["block"]))
			"delete_file":
				if path == "":
					return "ERROR: argument path manquant"
				return AICmd.delete_file(path)
			"list_files":
				return AICmd.list_files(path if path != "" else "res://")
			"list_tree":
				return "\n".join(AICmd.list_tree(path if path != "" else "res://"))
			"check_script":
				if path == "":
					return "ERROR: argument path manquant"
				return AICmd.check_script(path)
			"export":
				var preset: String = String(args.get("preset", ""))
				var exp: Node = get_node_or_null("/root/ExportManager")
				if exp == null:
					return "ERROR: export manager absent"
				if preset == "":
					return "ERROR: argument preset manquant (windows, linux, web, macos, project)"
				return String(exp.export_by_slug(preset))
			"run_tests":
				return AICmd.run_tests()
			"list_symbols":
				if path == "":
					return "ERROR: argument path manquant"
				return AICmd.list_symbols(path)
			"map_deps":
				return AICmd.map_deps()
			"rename_symbol":
				return AICmd.rename_symbol(String(args.get("ancien", "")), String(args.get("nouveau", "")))
			"workspace_set":
				return AICmd.set_workspace(String(args.get("name", "")))
			"workspace_list":
				return AICmd.list_workspaces()
			"mem_note":
				var note_key: String = String(args.get("cle", ""))
				if note_key == "":
					return "ERROR: argument cle manquant"
				var mem: Node = get_node_or_null("/root/AIMemoryStore")
				if mem == null:
					return "ERROR: module memoire absent"
				var block_text: String = String(call["block"])
				if block_text == "":
					block_text = String(args.get("texte", ""))
				var ok: bool = mem.save_memory(note_key, {"texte": block_text})
				if ok:
					return "OK: souvenir enregistre : " + note_key
				return "ERROR: enregistrement du souvenir impossible (cle invalide ?)"
			"gen_image":
				if not ResourceLoader.exists("res://addons/mandelkrafter/ai/tools/image_gen.gd"):
					return "ERROR: module d images absent (executez build_mandelkraft_imagekit.ps1 puis relancez)."
				var img_script: GDScript = load("res://addons/mandelkrafter/ai/tools/image_gen.gd")
				var img_gen: RefCounted = img_script.new()
				var img_opts: Dictionary = {
					"path": AICmd.resolve_path(String(args.get("path", "res://ai_works/images/img_gen.png"))),
					"type": String(args.get("type", "noise")),
					"width": int(args.get("width", 256)),
					"height": int(args.get("height", 256)),
					"seed": int(args.get("seed", 0)),
					"palette": String(args.get("palette", "neon"))
				}
				var img_res: Dictionary = img_gen.call("generate", img_opts)
				if not bool(img_res.get("ok", false)):
					return "ERROR: " + String(img_res.get("error", ""))
				return "OK: image generee " + String(img_res.get("path", "")) + " (" + str(img_res.get("width", 0)) + "x" + str(img_res.get("height", 0)) + ", type " + String(img_res.get("type", "")) + ", graine " + str(img_res.get("seed", 0)) + ")"
			"mem_search":
				var mem_idx: Node = get_node_or_null("/root/MemoryIndex")
				if mem_idx == null:
					return "ERROR: index de souvenirs absent (executez build_mandelkraft_memkit.ps1)."
				var memsearch_path: String = "res://addons/mandelkrafter/ai/tools/mem_search.gd"
				if not ResourceLoader.exists(memsearch_path):
					return "ERROR: module de recherche absent (executez build_mandelkraft_memkit.ps1)."
				var memsearch_script: GDScript = load(memsearch_path)
				var memsearch: RefCounted = memsearch_script.new()
				var memsearch_q: String = String(args.get("requete", ""))
				var memsearch_res: Dictionary = memsearch.call("run", mem_idx, memsearch_q, int(args.get("limite", 5)))
				if not bool(memsearch_res.get("ok", false)):
					return "ERROR: " + String(memsearch_res.get("error", ""))
				return "OK: " + String(memsearch_res.get("formatted", ""))
			"apply_unified":
				if path == "":
					return "ERROR: argument path manquant"
				if String(call["block"]) == "":
					return "ERROR: bloc ==DEBUT== / ==FIN== absent (patch unifie @@ attendu)"
				var patchkit_path: String = "res://addons/mandelkrafter/ai/tools/patch_kit.gd"
				if not ResourceLoader.exists(patchkit_path):
					return "ERROR: module de patchs unifies absent (executez build_mandelkraft_diffkit.ps1)."
				var patchkit: RefCounted = load(patchkit_path).new()
				var pk_res: Dictionary = patchkit.call("apply_unified", AICmd.resolve_path(path), String(call["block"]))
				if not bool(pk_res.get("ok", false)):
					return "ERROR: " + String(pk_res.get("error", "")) + " - fichier intact (refus integral)"
				var pk_bak: String = String(pk_res.get("backup", ""))
				if pk_bak == "":
					return "OK: patch unifie applique : " + String(pk_res.get("path", "")) + " (+" + str(int(pk_res.get("added", 0))) + " / -" + str(int(pk_res.get("removed", 0))) + ")"
				return "OK: patch unifie applique : " + String(pk_res.get("path", "")) + " (+" + str(int(pk_res.get("added", 0))) + " / -" + str(int(pk_res.get("removed", 0))) + ", sauvegarde : " + pk_bak + ")"
			"export_godot_project":
				var selfmod_path: String = "res://addons/mandelkrafter/ai/tools/self_mod.gd"
				if not ResourceLoader.exists(selfmod_path):
					return "ERROR: module d export de projets absent (executez build_mandelkraft_selfmod.ps1)."
				var selfmod: RefCounted = load(selfmod_path).new()
				var exp_src: String = AICmd.resolve_path(String(args.get("source", "res://")))
				var exp_dst: String = AICmd.resolve_path(String(args.get("dest", "res://export_builds/projet_sources.zip")))
				var exp_res: Dictionary = selfmod.call("export_project", exp_src, exp_dst)
				if not bool(exp_res.get("ok", false)):
					return "ERROR: " + String(exp_res.get("error", ""))
				return "OK: projet non compile empaquette : " + String(exp_res.get("path", "")) + " (" + str(int(exp_res.get("files", 0))) + " fichier(s), dossier .godot ignore) - reimportable dans le gestionnaire de projets Godot"
			"self_apply":
				if path == "":
					return "ERROR: argument path manquant"
				if String(call["block"]) == "":
					return "ERROR: bloc ==DEBUT== / ==FIN== absent"
				var selfmod2_path: String = "res://addons/mandelkrafter/ai/tools/self_mod.gd"
				if not ResourceLoader.exists(selfmod2_path):
					return "ERROR: module d auto-modification absent (executez build_mandelkraft_selfmod.ps1)."
				var selfmod2: RefCounted = load(selfmod2_path).new()
				var bak_res: Dictionary = selfmod2.call("make_backup", AICmd.resolve_path(path))
				if not bool(bak_res.get("ok", false)):
					return "ERROR: sauvegarde prealable impossible : " + String(bak_res.get("error", "")) + " - patch refuse par securite"
				var patch_res: String = AICmd.apply_patch(path, String(call["block"]))
				if patch_res.begins_with("ERROR"):
					var rst_res: Dictionary = selfmod2.call("restore_last", AICmd.resolve_path(path))
					if bool(rst_res.get("ok", false)):
						return patch_res + " - fichier restaure depuis " + String(rst_res.get("backup", ""))
					return patch_res + " - ATTENTION : restauration impossible : " + String(rst_res.get("error", ""))
				return "OK: " + patch_res + " (sauvegarde prealable : " + String(bak_res.get("backup", "")) + ")"
			"debug_info":
				var debugkit_path: String = "res://addons/mandelkrafter/ai/tools/debug_kit.gd"
				if not ResourceLoader.exists(debugkit_path):
					return "ERROR: module de diagnostic absent (executez build_mandelkraft_debug.ps1)."
				var debugkit: RefCounted = load(debugkit_path).new()
				var audit_res: Dictionary = debugkit.call("audit_dir", "res://")
				var ram_res: Dictionary = debugkit.call("ram_report")
				var rep_lines: PackedStringArray = PackedStringArray()
				rep_lines.append("scripts .gd verifies : " + str(int(audit_res.get("files", 0))))
				var probs: Array = audit_res.get("problems", [])
				if probs.is_empty():
					rep_lines.append("aucun probleme detecte (ascii, walrus, indentation)")
				else:
					for p in probs:
						var pd: Dictionary = p
						rep_lines.append(String(pd.get("file", "?")) + " : " + String(pd.get("issues", "")))
				rep_lines.append("ram disponible : " + str(int(ram_res.get("disponible_mo", 0))) + " Mo, fps : " + str(int(ram_res.get("fps", 0))) + ", pid : " + str(int(ram_res.get("pid", 0))))
				return "OK:\n" + "\n".join(rep_lines)
			"spell_check":
				if path == "":
					return "ERROR: argument path manquant (fichier .gd ou .md)"
				var spell_path: String = "res://addons/mandelkrafter/ai/tools/spell_check.gd"
				if not ResourceLoader.exists(spell_path):
					return "ERROR: module d orthographe absent (executez build_mandelkraft_i18nkit.ps1)."
				var spell: RefCounted = load(spell_path).new()
				var spell_res: Dictionary = spell.call("check_file", AICmd.resolve_path(path))
				if not bool(spell_res.get("ok", false)):
					return "ERROR: " + String(spell_res.get("error", ""))
				var spell_mots: Array = spell_res.get("mots", [])
				if spell_mots.is_empty():
					return "OK: aucune anomalie detectee (" + str(int(spell_res.get("lignes", 0))) + " ligne(s) verifiee(s))"
				var spell_lines: PackedStringArray = PackedStringArray()
				spell_lines.append(str(spell_mots.size()) + " mot(s) inconnu(s) :")
				for sm in spell_mots:
					var smd: Dictionary = sm
					spell_lines.append("ligne " + str(int(smd.get("ligne", 0))) + " : " + String(smd.get("mot", "")))
				return "OK:\n" + "\n".join(spell_lines)
			"plan_set":
				var taskboard_path: String = "res://addons/mandelkrafter/ai/core/task_board.gd"
				if not ResourceLoader.exists(taskboard_path):
					return "ERROR: module de plan absent (executez build_mandelkraft_schedkit.ps1)."
				var taskboard: RefCounted = load(taskboard_path).new()
				var plan_lines: PackedStringArray = PackedStringArray()
				for pl in String(call["block"]).split("\n"):
					var plt: String = String(pl).strip_edges()
					if plt != "":
						plan_lines.append(plt)
				if plan_lines.is_empty():
					return "ERROR: bloc ==DEBUT== / ==FIN== absent (une tache par ligne attendue)"
				var plan_obj: String = String(args.get("objectif", ""))
				if plan_obj == "":
					plan_obj = String(args.get("texte", ""))
				var plan_res: Dictionary = taskboard.call("set_plan", plan_obj, plan_lines)
				if not bool(plan_res.get("ok", false)):
					return "ERROR: " + String(plan_res.get("error", ""))
				return "OK: plan enregistre : " + str(int(plan_res.get("taches", 0))) + " tache(s) (" + plan_obj + ")"
			"plan_list":
				var taskboard2_path: String = "res://addons/mandelkrafter/ai/core/task_board.gd"
				if not ResourceLoader.exists(taskboard2_path):
					return "ERROR: module de plan absent (executez build_mandelkraft_schedkit.ps1)."
				var taskboard2: RefCounted = load(taskboard2_path).new()
				var tl: Dictionary = taskboard2.call("list_tasks")
				var tl_lines: PackedStringArray = PackedStringArray()
				tl_lines.append("objectif : " + String(tl.get("objectif", "(aucun)")))
				var idx: int = 0
				for t in tl.get("taches", []):
					idx += 1
					var td: Dictionary = t
					var mark: String = "[ ]"
					if bool(td.get("fait", false)):
						mark = "[x]"
					tl_lines.append(mark + " " + str(idx) + ". " + String(td.get("texte", "")))
				if idx == 0:
					tl_lines.append("(plan vide)")
				return "OK:\n" + "\n".join(tl_lines)
			"plan_done":
				var taskboard3_path: String = "res://addons/mandelkrafter/ai/core/task_board.gd"
				if not ResourceLoader.exists(taskboard3_path):
					return "ERROR: module de plan absent (executez build_mandelkraft_schedkit.ps1)."
				var taskboard3: RefCounted = load(taskboard3_path).new()
				var done_idx: int = int(args.get("index", 0))
				var done_val: bool = String(args.get("fait", "1")) != "0"
				var done_res: Dictionary = taskboard3.call("set_done", done_idx, done_val)
				if not bool(done_res.get("ok", false)):
					return "ERROR: " + String(done_res.get("error", ""))
				return "OK: tache " + str(done_idx) + (" cochee" if done_val else " decochee") + " - " + String(taskboard3.call("summary"))
			"snip_add":
				var snip_path: String = "res://addons/mandelkrafter/ai/tools/snip_vault.gd"
				if not ResourceLoader.exists(snip_path):
					return "ERROR: module de snippets absent (executez build_mandelkraft_promptkit.ps1)."
				var snip: RefCounted = load(snip_path).new()
				var snip_nom: String = String(args.get("nom", ""))
				if snip_nom == "":
					return "ERROR: argument nom manquant"
				var snip_code: String = String(call["block"]).strip_edges()
				if snip_code == "":
					return "ERROR: bloc ==DEBUT== / ==FIN== absent (code du snippet attendu)"
				var snip_res: Dictionary = snip.call("add", snip_nom, String(call["block"]), String(args.get("tags", "")))
				if not bool(snip_res.get("ok", false)):
					return "ERROR: " + String(snip_res.get("error", ""))
				return "OK: snippet \"" + snip_nom + "\"" + (" mis a jour" if bool(snip_res.get("remplace", false)) else " enregistre")
			"snip_get":
				var snip2_path: String = "res://addons/mandelkrafter/ai/tools/snip_vault.gd"
				if not ResourceLoader.exists(snip2_path):
					return "ERROR: module de snippets absent (executez build_mandelkraft_promptkit.ps1)."
				var snip2: RefCounted = load(snip2_path).new()
				var g_res: Dictionary = snip2.call("get_snippet", String(args.get("nom", "")))
				if not bool(g_res.get("ok", false)):
					return "ERROR: " + String(g_res.get("error", ""))
				var sn: Dictionary = g_res.get("snippet", {})
				return "OK: [" + String(sn.get("nom", "")) + "] tags : " + ",".join(PackedStringArray(sn.get("tags", []))) + "\n" + String(sn.get("code", ""))
			"snip_list":
				var snip3_path: String = "res://addons/mandelkrafter/ai/tools/snip_vault.gd"
				if not ResourceLoader.exists(snip3_path):
					return "ERROR: module de snippets absent (executez build_mandelkraft_promptkit.ps1)."
				var snip3: RefCounted = load(snip3_path).new()
				var l_res: Dictionary = snip3.call("list_all")
				var l_lines: PackedStringArray = PackedStringArray()
				for it in l_res.get("snippets", []):
					var itd: Dictionary = it
					var tag_str: String = ",".join(PackedStringArray(itd.get("tags", [])))
					l_lines.append(String(itd.get("nom", "")) + " (" + str(int(itd.get("lignes", 0))) + " ligne(s)" + (", tags : " + tag_str if tag_str != "" else "") + ")")
				if l_lines.is_empty():
					l_lines.append("(coffre vide : TOOL snip_add nom=... tags=... + bloc de code)")
				return "OK:\n" + "\n".join(l_lines)
			"snip_search":
				var snip4_path: String = "res://addons/mandelkrafter/ai/tools/snip_vault.gd"
				if not ResourceLoader.exists(snip4_path):
					return "ERROR: module de snippets absent (executez build_mandelkraft_promptkit.ps1)."
				var snip4: RefCounted = load(snip4_path).new()
				var s_res: Dictionary = snip4.call("search", String(args.get("requete", args.get("texte", ""))))
				if not bool(s_res.get("ok", false)):
					return "ERROR: " + String(s_res.get("error", ""))
				var r_res: Array = s_res.get("resultats", [])
				if r_res.is_empty():
					return "OK: aucun snippet ne correspond"
				return "OK:\n" + "\n".join(PackedStringArray(r_res))
			"logs_read":
				## v6.8.1 : lecture des journaux pour l agent (module liveops).
				var ll_path: String = "res://addons/mandelkrafter/ai/tools/live_log.gd"
				if not ResourceLoader.exists(ll_path):
					return "ERROR: module liveops absent (executez build_mandelkraft_liveops.ps1)."
				var llog: RefCounted = load(ll_path).new()
				var src: String = String(args.get("source", ""))
				var nlignes: int = int(args.get("lignes", 60))
				var errs: bool = String(args.get("erreurs", "0")) == "1"
				if src == "":
					var parts_res: Dictionary = llog.call("read_sources", errs)
					var pr: Dictionary = parts_res.get("parts", {})
					var out_l: PackedStringArray = PackedStringArray()
					for pk in pr.keys():
						out_l.append("[" + String(pk) + "]\n" + String(pr[pk]))
					return "OK:\n" + AICmd.redact_text("\n".join(out_l))
				var t_res: Dictionary = llog.call("tail", AICmd.resolve_path(src), nlignes)
				if not bool(t_res.get("ok", false)):
					return "ERROR: " + String(t_res.get("error", ""))
				var txt: String = String(t_res.get("text", ""))
				if errs:
					txt = String(llog.call("errors_of", txt))
					if txt == "":
						return "OK: aucune erreur dans l extrait"
				return "OK:\n" + AICmd.redact_text(txt)
			"batch_execute":
				## v6.8. : execution ATOMIQUE d operations JSON (module liveops) :
				## au premier echec, toutes les cibles deja modifiees sont
				## restaurees depuis les instantanes pris avant modification.
				var be_path: String = "res://addons/mandelkrafter/ai/tools/batch_exec.gd"
				if not ResourceLoader.exists(be_path):
					return "ERROR: module liveops absent (executez build_mandelkraft_liveops.ps1)."
				var be_json: String = String(call["block"]).strip_edges()
				if be_json == "":
					return "ERROR: bloc ==DEBUT== / ==FIN== absent (tableau JSON d operations attendu)"
				var parsed_be: Variant = JSON.parse_string(be_json)
				if not (parsed_be is Array):
					return "ERROR: le bloc doit etre un tableau JSON d operations {outil, args}"
				var be: RefCounted = load(be_path).new()
				var ai_inst: RefCounted = AICmd.new()
				var handlers: Dictionary = {
					"exec": Callable(ai_inst, "batch_exec_op"),
					"snapshot": Callable(ai_inst, "batch_snapshot"),
					"restore": Callable(ai_inst, "batch_restore")
				}
				var be_res: Dictionary = be.call("run", parsed_be, handlers)
				var recap: String = "executed=" + str(int(be_res.get("executed", 0))) + " rolled_back=" + ("1" if bool(be_res.get("rolled_back", false)) else "0")
				if not bool(be_res.get("ok", false)):
					return "ERROR: " + String(be_res.get("error", "")) + " (" + recap + ")"
				return "OK: lot atomique reussi (" + recap + ")"
			"help_add":
				## v6.8.1 : aide vivante, enrichie par l agent (autoload HelpDoc).
				var hd: Node = get_node_or_null("/root/HelpDoc")
				if hd == null:
					return "ERROR: aide absente (executez build_mandelkraft_helpkit.ps1)."
				var h_topic: String = String(args.get("sujet", ""))
				var h_text: String = String(call["block"]).strip_edges()
				if h_text == "":
					h_text = String(args.get("texte", ""))
				if h_topic == "" or h_text == "":
					return "ERROR: arguments sujet et texte requis"
				var h_res: Dictionary = hd.call("add_help", h_topic, h_text)
				if not bool(h_res.get("ok", false)):
					return "ERROR: " + String(h_res.get("error", ""))
				return "OK: aide enrichie : " + h_topic
			"mem_hygiene":
				## v6.9 : hygiene memoire (module memkit) : purges + rapport.
				var mh_path: String = "res://addons/mandelkrafter/ai/core/mem_hygiene.gd"
				if not ResourceLoader.exists(mh_path):
					return "ERROR: module memkit absent (executez build_mandelkraft_memkit.ps1)."
				var mh: RefCounted = load(mh_path).new()
				var mh_res: Dictionary = mh.call("full_pass")
				if not bool(mh_res.get("ok", false)):
					return "ERROR: passage d hygiene en echec"
				return "OK:\n" + String(mh_res.get("resume", ""))
			"scaffold":
				## v6.9 : generation de gabarits verifiee (module scaffold).
				var sg_path: String = "res://addons/mandelkrafter/ai/tools/scaffold_gen.gd"
				if not ResourceLoader.exists(sg_path):
					return "ERROR: module scaffold absent (executez build_mandelkraft_scaffold.ps1)."
				var sg: RefCounted = load(sg_path).new()
				var sg_res: Dictionary = sg.call("generate", String(args.get("kind", "")), String(args.get("nom", "")), String(args.get("dossier", "res://scripts/")))
				if not bool(sg_res.get("ok", false)):
					return "ERROR: " + String(sg_res.get("error", ""))
				return "OK: genere " + String(sg_res.get("path", "")) + " (" + str(int(sg_res.get("lignes", 0))) + " lignes)"
			"validate_project":
				## v6.9 : validation de la structure du projet (module validator).
				var v_path: String = "res://addons/mandelkrafter/ai/tools/project_validator.gd"
				if not ResourceLoader.exists(v_path):
					return "ERROR: module validator absent (executez build_mandelkraft_validator.ps1)."
				var pv: RefCounted = load(v_path).new()
				var v_res: Dictionary = pv.call("validate_project")
				var v_probs: Array = v_res.get("problemes", [])
				var v_out: String = "verifications=" + str(int(v_res.get("verifications", 0))) + " problemes=" + str(v_probs.size())
				for vp in v_probs:
					var vpd: Dictionary = vp
					v_out += "\n- " + String(vpd.get("file", "?")) + " : " + String(vpd.get("issue", ""))
				if v_probs.is_empty():
					return "OK: " + v_out
				return "ERROR: " + v_out
			"sem_search":
				## v6.10 : recherche semantique locale (module semsearch).
				var si_path: String = "res://addons/mandelkrafter/ai/tools/sem_index.gd"
				if not ResourceLoader.exists(si_path):
					return "ERROR: module semsearch absent (executez build_mandelkraft_semsearch.ps1)."
				var si: RefCounted = load(si_path).new()
				var ix: Dictionary = si.call("index_dir", "res://", false)
				if not bool(ix.get("ok", false)):
					return "ERROR: indexation impossible : " + String(ix.get("erreur", ""))
				var hits: Array = si.call("search", String(args.get("requete", "")), int(args.get("limite", 5)))
				if (hits as Array).is_empty():
					return "OK: aucun resultat (" + String(si.call("summary")) + ")"
				var sem_out: String = "OK: " + str((hits as Array).size()) + " resultat(s) (" + String(si.call("summary")) + ")"
				for h in hits:
					var hd: Dictionary = h
					sem_out += "\n- " + String(hd.get("file", "?")) + " :: " + String(hd.get("func", "?")) + " (ligne " + str(int(hd.get("ligne", 0))) + ", score " + str(hd.get("score", 0.0)) + ")\n  " + String(hd.get("extrait", ""))
				return sem_out
			"fuzzy_search":
				## v6.11 : recherche floue des commandes de l IDE (module semsearch).
				var ff_path: String = "res://addons/mandelkrafter/ai/tools/fuzzy_finder.gd"
				if not ResourceLoader.exists(ff_path):
					return "ERROR: module semsearch absent (executez build_mandelkraft_semsearch.ps1)."
				var ffm: RefCounted = load(ff_path).new()
				var fhits: Array = ffm.call("search", String(args.get("requete", "")), int(args.get("limite", 8)))
				if (fhits as Array).is_empty():
					return "OK: aucune commande correspondante"
				var fout: String = "OK: " + str((fhits as Array).size()) + " commande(s)"
				for fh in fhits:
					var fhd: Dictionary = fh
					fout += "\n- " + String(fhd.get("cmd", "?")) + " (score " + str(fhd.get("score", 0.0)) + ")"
				return fout
			"session_save":
				## v6.11 : sauvegarde de session (module sessionkit).
				var ss_path: String = "res://addons/mandelkrafter/ai/core/session_manager.gd"
				if not ResourceLoader.exists(ss_path):
					return "ERROR: module sessionkit absent (executez build_mandelkraft_historykit.ps1)."
				var smm: RefCounted = load(ss_path).new()
				var etat: Dictionary = {"source": "agent", "horodatage": Time.get_datetime_string_from_system(false, true)}
				var sres: Dictionary = smm.call("save_session", etat)
				if not bool(sres.get("ok", false)):
					return "ERROR: " + String(sres.get("error", ""))
				return "OK: session sauvegardee dans user://session_state.json"
			"session_load":
				## v6.11 : restauration de session (module sessionkit).
				var sl_path: String = "res://addons/mandelkrafter/ai/core/session_manager.gd"
				if not ResourceLoader.exists(sl_path):
					return "ERROR: module sessionkit absent (executez build_mandelkraft_historykit.ps1)."
				var sml: RefCounted = load(sl_path).new()
				var lres: Dictionary = sml.call("load_session")
				if not bool(lres.get("ok", false)):
					return "ERROR: " + String(lres.get("error", ""))
				return "OK: session chargee (" + String(lres.get("error", "etat principal intact")) + ") : " + JSON.stringify(lres.get("data", {}))
			"heavy_stats":
				## v6.12 : etat du pool de travaux lourds (module heavykit).
				var hr_path: String = "res://addons/mandelkrafter/ai/core/heavy_runner.gd"
				if not ResourceLoader.exists(hr_path):
					return "ERROR: module heavykit absent (executez build_mandelkraft_heavykit.ps1)."
				var hr_script: GDScript = load(hr_path)
				var hr: RefCounted = hr_script.call("shared")
				var polled: int = int(hr.call("poll"))
				var hres: Array = hr.call("results")
				var hout: String = "OK: " + String(hr.call("stats")) + " (nouveaux resultats: " + str(polled) + ")"
				var start_i: int = maxi(0, (hres as Array).size() - 5)
				for i in range(start_i, (hres as Array).size()):
					var he: Dictionary = hres[i]
					hout += "\n- [" + String(he.get("tag", "?")) + " #" + str(int(he.get("id", 0))) + "] " + JSON.stringify(he.get("result", ""))
				return hout
			"vec_add":
				## v6.13 : memoire vectorielle locale (module veckit).
				var vi_path: String = "res://addons/mandelkrafter/ai/core/vec_index.gd"
				if not ResourceLoader.exists(vi_path):
					return "ERROR: module veckit absent (executez build_mandelkraft_veckit.ps1)."
				var vi: RefCounted = load(vi_path).new()
				vi.call("load_index")
				var txt_v: String = String(call["block"]).strip_edges()
				if txt_v == "":
					txt_v = String(args.get("texte", ""))
				var va_res: Dictionary = vi.call("add", String(args.get("cle", "")), txt_v)
				if not bool(va_res.get("ok", false)):
					return "ERROR: " + String(va_res.get("error", ""))
				var sv: Dictionary = vi.call("save")
				if not bool(sv.get("ok", false)):
					return "ERROR: " + String(sv.get("error", ""))
				return "OK: document vectorise (" + str(int(vi.call("count"))) + " document(s) dans l index)"
			"vec_search":
				## v6.13 : recherche vectorielle locale (module veckit).
				var vs_path: String = "res://addons/mandelkrafter/ai/core/vec_index.gd"
				if not ResourceLoader.exists(vs_path):
					return "ERROR: module veckit absent (executez build_mandelkraft_veckit.ps1)."
				var vis: RefCounted = load(vs_path).new()
				vis.call("load_index")
				if int(vis.call("count")) == 0:
					return "OK: index vectoriel vide (alimentez-le par TOOL vec_add)"
				var vhits: Array = vis.call("search", String(args.get("requete", "")), int(args.get("limite", 5)))
				if (vhits as Array).is_empty():
					return "OK: aucun document similaire (" + str(int(vis.call("count"))) + " document(s) indexes)"
				var vout: String = "OK: " + str((vhits as Array).size()) + " document(s) similaire(s)"
				for vh in vhits:
					var vhd: Dictionary = vh
					vout += "\n- " + String(vhd.get("id", "?")) + " (similarite " + str(vhd.get("score", 0.0)) + ") : " + String(vhd.get("extrait", ""))
				return vout
			"async_index":
				## v6.13 : indexation semantique en arriere-plan (module asyncindex).
				var ax_path: String = "res://addons/mandelkrafter/ai/tools/async_indexer.gd"
				if not ResourceLoader.exists(ax_path):
					return "ERROR: module asyncindex absent (executez build_mandelkraft_semsearch.ps1)."
				var ax: RefCounted = load(ax_path).new()
				var job: int = int(ax.call("index_sem", String(args.get("racine", "res://")), String(args.get("force", "0")) == "1"))
				if job < 0:
					return "ERROR: soumission impossible (pool absent ou module semsearch absent)"
				return "OK: indexation soumise (travail #" + str(job) + ") ; resultat via TOOL heavy_stats ou commande /heavy"
			"deps_async":
				## v6.15 : carte de dependances en ARRIERE-PLAN (module heavykit).
				return AICmd.map_deps_async()
			"boot_report":
				## v6.15 : rapport de demarrage (module bootkit).
				var bt_path: String = "res://addons/mandelkrafter/ai/core/bootstrap_manager.gd"
				if not ResourceLoader.exists(bt_path):
					return "ERROR: module bootkit absent (executez build_mandelkraft_bootkit.ps1)."
				var bt: RefCounted = load(bt_path).new()
				var kit_modules: Array = ["res://addons/mandelkrafter/ai/core/heavy_runner.gd", "res://addons/mandelkrafter/ai/core/vec_index.gd", "res://addons/mandelkrafter/ai/tools/sem_index.gd", "res://addons/mandelkrafter/ai/core/session_manager.gd", "res://addons/mandelkrafter/ai/core/mem_hygiene.gd", "res://addons/mandelkrafter/ai/tools/async_indexer.gd"]
				bt.call("register_step", "modules", Callable(AICmd, "_boot_step_modules").bind(kit_modules))
				var echecs_bt: int = int(bt.call("run"))
				var rapport_bt: String = String(bt.call("get_report"))
				if rapport_bt != "":
					return "OK: " + str(int(bt.call("step_count"))) + " etape(s), " + str(echecs_bt) + " echec(s)\n" + rapport_bt
				return "OK: " + str(int(bt.call("step_count"))) + " etape(s), " + str(echecs_bt) + " echec(s)"
			"log_write":
				## v6.16 : journal structure de l IDE (module telemkit).
				var lk_path: String = "res://addons/mandelkrafter/ai/core/log_kit.gd"
				if not ResourceLoader.exists(lk_path):
					return "ERROR: module telemkit absent (executez build_mandelkraft_telemkit.ps1)."
				var lk: RefCounted = load(lk_path).new()
				var msg_l: String = String(call["block"]).strip_edges()
				if msg_l == "":
					msg_l = String(args.get("message", ""))
				if msg_l == "":
					return "ERROR: message manquant (args message=... ou bloc)"
				var w_res: Dictionary = lk.call("write", String(args.get("niveau", "info")), msg_l)
				if not bool(w_res.get("ok", false)):
					return "ERROR: " + String(w_res.get("error", ""))
				if bool(w_res.get("filtre", false)):
					return "OK: entree filtree (niveau sous le niveau minimal)"
				return "OK: " + String(lk.call("stats"))
			"log_read":
				## v6.16 : lecture filtree du journal (module telemkit).
				var lk2_path: String = "res://addons/mandelkrafter/ai/core/log_kit.gd"
				if not ResourceLoader.exists(lk2_path):
					return "ERROR: module telemkit absent (executez build_mandelkraft_telemkit.ps1)."
				var lk2: RefCounted = load(lk2_path).new()
				var entrees: Array = lk2.call("read", String(args.get("niveau", "debug")), int(args.get("limite", 20)))
				if (entrees as Array).is_empty():
					return "OK: aucune entree de ce niveau en memoire"
				var out_j: PackedStringArray = PackedStringArray()
				for e in entrees:
					var ed: Dictionary = e
					out_j.append("[" + String(ed.get("niveau", "?")) + "] " + String(ed.get("ts", "?")) + " : " + String(ed.get("msg", "")))
				return "OK:\n" + AICmd.redact_text("\n".join(out_j))
			"profile_save":
				## v6.16 : profil de mission preconfigure (module multiagent).
				var mpk_path: String = "res://addons/mandelkrafter/ai/core/mission_profiles.gd"
				if not ResourceLoader.exists(mpk_path):
					return "ERROR: module multiagent absent (executez build_mandelkraft_multiagent.ps1)."
				var mpk: RefCounted = load(mpk_path).new()
				var obj_p: String = String(call["block"]).strip_edges()
				if obj_p == "":
					obj_p = String(args.get("objectif", ""))
				var reglages_p: Dictionary = {}
				if args.has("tours"):
					reglages_p["tours"] = int(args.get("tours", 60))
				if args.has("mode"):
					reglages_p["mode"] = String(args.get("mode", ""))
				if args.has("modele"):
					reglages_p["modele"] = String(args.get("modele", ""))
				var ps_res: Dictionary = mpk.call("save_profile", String(args.get("nom", "")), obj_p, reglages_p)
				if not bool(ps_res.get("ok", false)):
					return "ERROR: " + String(ps_res.get("error", ""))
				return "OK: profil enregistre : " + String(ps_res.get("nom", "")) + " (" + str(int(mpk.call("count"))) + " profil(s))"
			"profile_load":
				## v6.16 : chargement d un profil de mission (module multiagent).
				var mpk2_path: String = "res://addons/mandelkrafter/ai/core/mission_profiles.gd"
				if not ResourceLoader.exists(mpk2_path):
					return "ERROR: module multiagent absent (executez build_mandelkraft_multiagent.ps1)."
				var mpk2: RefCounted = load(mpk2_path).new()
				var pl_res: Dictionary = mpk2.call("load_profile", String(args.get("nom", "")))
				if not bool(pl_res.get("ok", false)):
					return "ERROR: " + String(pl_res.get("error", ""))
				return "OK: profil " + String(pl_res.get("nom", "")) + " : objectif = " + String(pl_res.get("objectif", "")) + " ; reglages = " + JSON.stringify(pl_res.get("reglages", {}))
			"profile_list":
				## v6.16 : liste des profils de mission (module multiagent).
				var mpk3_path: String = "res://addons/mandelkrafter/ai/core/mission_profiles.gd"
				if not ResourceLoader.exists(mpk3_path):
					return "ERROR: module multiagent absent (executez build_mandelkraft_multiagent.ps1)."
				var mpk3: RefCounted = load(mpk3_path).new()
				var noms_p: PackedStringArray = mpk3.call("list_profiles")
				if noms_p.is_empty():
					return "OK: aucun profil (creez-en un par TOOL profile_save nom=...)"
				return "OK: " + str(noms_p.size()) + " profil(s) : " + ", ".join(noms_p)
			"redact":
				## v6.16 : masquage des secrets d un texte (module cryptkit).
				var rk_path: String = "res://addons/mandelkrafter/ai/tools/redact_kit.gd"
				if not ResourceLoader.exists(rk_path):
					return "ERROR: module cryptkit absent (executez build_mandelkraft_cryptkit.ps1)."
				var rk: RefCounted = load(rk_path).new()
				var txt_r: String = String(call["block"]).strip_edges()
				if txt_r == "":
					txt_r = String(args.get("texte", ""))
				if txt_r == "":
					return "ERROR: texte manquant (bloc ou args texte=...)"
				var masque: String = String(rk.call("redact", txt_r))
				if bool(rk.call("is_sensitive", txt_r)):
					return "OK: secrets masques\n" + masque
				return "OK: aucun secret detecte\n" + masque
			"ctx_check":
				## v6.17 : budget de contexte (module budgetkit).
				var cb_path: String = "res://addons/mandelkrafter/ai/core/context_budget.gd"
				if not ResourceLoader.exists(cb_path):
					return "ERROR: module budgetkit absent (executez build_mandelkraft_budgetkit.ps1)."
				var cb: RefCounted = load(cb_path).new()
				var txt_c: String = String(call["block"]).strip_edges()
				if txt_c == "":
					txt_c = String(args.get("texte", ""))
				if txt_c == "":
					return "ERROR: texte manquant (bloc ou args texte=...)"
				var budget_c: int = clampi(int(args.get("budget", 1024)), 64, 8192)
				var estime_c: int = int(cb.call("estimate_tokens", txt_c))
				if estime_c <= budget_c:
					return "OK: " + str(estime_c) + " token(s) estime(s) (budget " + str(budget_c) + ", aucune troncature)"
				var coupe_c: String = String(cb.call("truncate_block", txt_c, budget_c))
				return "OK: " + str(estime_c) + " token(s) estime(s) > budget " + str(budget_c) + ", texte tronque :\n" + coupe_c
			"delta_snap":
				## v6.17 : serialisation delta du projet (module deltakit).
				var dk_path: String = "res://addons/mandelkrafter/ai/core/delta_serializer.gd"
				if not ResourceLoader.exists(dk_path):
					return "ERROR: module deltakit absent (executez build_mandelkraft_deltakit.ps1)."
				var dk: RefCounted = load(dk_path).new()
				var racine_d: String = String(args.get("racine", "res://"))
				var snap_d: Dictionary = dk.call("snapshot", racine_d)
				var tag_d: String = String(args.get("tag", ""))
				if tag_d == "":
					tag_d = "snap_" + str(Time.get_ticks_msec())
				var precedents_d: Array = dk.call("list_deltas")
				var del_d: Dictionary = {"added": [], "removed": [], "changed": []}
				if precedents_d.size() > 0:
					var ancien_r: Dictionary = dk.call("load_delta", String(precedents_d[precedents_d.size() - 1]))
					if bool(ancien_r.get("ok", false)):
						var ancien_d: Dictionary = (ancien_r.get("delta", {}) as Dictionary).get("snap", {})
						del_d = dk.call("delta", ancien_d, snap_d)
				var save_d: Dictionary = dk.call("save_delta", tag_d, snap_d, del_d)
				if not bool(save_d.get("ok", false)):
					return "ERROR: " + String(save_d.get("error", ""))
				var adds_d: Array = del_d.get("added", [])
				var rems_d: Array = del_d.get("removed", [])
				var chgs_d: Array = del_d.get("changed", [])
				return "OK: instantane " + String(save_d.get("path", "")) + " (" + str(snap_d.size()) + " fichier(s)) ; delta : " + str(adds_d.size()) + " ajout(s), " + str(rems_d.size()) + " suppression(s), " + str(chgs_d.size()) + " modification(s)"
			"hash_check":
				## v6.17 : validation par hachage avant chargement dynamique (module cryptkit depuis v6.32).
				var hk_path: String = "res://addons/mandelkrafter/ai/tools/module_integrity.gd"
				if not ResourceLoader.exists(hk_path):
					return "ERROR: module cryptkit absent (executez build_mandelkraft_cryptkit.ps1)."
				var hk: RefCounted = load(hk_path).new()
				var chemin_h: String = String(args.get("chemin", "")).strip_edges()
				if chemin_h == "":
					return "ERROR: chemin manquant (args chemin=res://addons/mandelkrafter/ai/...)"
				if not bool(hk.call("is_registered", chemin_h)):
					var reg_h: Dictionary = hk.call("register", chemin_h)
					if not bool(reg_h.get("ok", false)):
						return "ERROR: " + String(reg_h.get("error", ""))
				var ver_h: Dictionary = hk.call("verify", chemin_h)
				if not bool(ver_h.get("ok", false)):
					return "REFUSE: " + String(ver_h.get("error", ""))
				return "OK: empreinte conforme (" + String(ver_h.get("empreinte", "")).substr(0, 12) + "...), chargement dynamique autorise"
			"lang_list":
				## v6.18 : langues disponibles (module langkit).
				var lp_path: String = "res://addons/mandelkrafter/ai/core/lang_pack.gd"
				if not ResourceLoader.exists(lp_path):
					return "ERROR: module langkit absent (executez build_mandelkraft_langkit.ps1)."
				var lp: RefCounted = load(lp_path).new()
				var langs_l: Array = lp.call("list_langs")
				var parts_l: PackedStringArray = PackedStringArray()
				for l in langs_l:
					parts_l.append(String(l))
				return "OK: langues disponibles (" + str(parts_l.size()) + ") : " + ", ".join(parts_l) + " ; cles en base : " + str(int(lp.call("key_count")))
			"health_check":
				## v6.18 : rapport d etat du deploiement (module healthkit).
				var hkt_path: String = "res://addons/mandelkrafter/ai/core/health_kit.gd"
				if not ResourceLoader.exists(hkt_path):
					return "ERROR: module healthkit absent (executez build_mandelkraft_healthkit.ps1)."
				var hkt: RefCounted = load(hkt_path).new()
				var check_h: Dictionary = hkt.call("health_check")
				var verdict_h: String = String(hkt.call("verdict", check_h))
				return verdict_h + "\n" + String(hkt.call("report"))
			"telem_snapshot":
				## v6.19 : instantane de telemetrie (module telemkit).
				var tm_path: String = "res://addons/mandelkrafter/ai/core/telemetry.gd"
				if not ResourceLoader.exists(tm_path):
					return "ERROR: module telemkit absent (executez build_mandelkraft_telemkit.ps1)."
				var tm: RefCounted = load(tm_path).call("shared")
				var ram_tm: Dictionary = OS.get_memory_info()
				var ram_dispo_tm: int = int(ram_tm.get("available", 0))
				if ram_dispo_tm <= 0:
					ram_dispo_tm = int(ram_tm.get("free", 0))
				tm.call("record", "fps", float(Engine.get_frames_per_second()))
				tm.call("record", "ram_mo", float(ram_dispo_tm) / 1048576.0)
				return "OK: telemetrie (" + str(int(tm.call("count", "fps"))) + " echantillon(s) fps) :\n" + String(tm.call("report"))
			"path_find":
				## v6.19 : A etoile sur une grille ascii (module navkit).
				var pf_path: String = "res://addons/mandelkrafter/ai/tools/path_finder.gd"
				if not ResourceLoader.exists(pf_path):
					return "ERROR: module navkit absent (executez build_mandelkraft_navkit.ps1)."
				var pf: RefCounted = load(pf_path).new()
				var bloc_pf: String = String(call.get("block", ""))
				if bloc_pf.strip_edges() == "":
					bloc_pf = String(args.get("grille", ""))
				var lignes_pf: PackedStringArray = PackedStringArray()
				for ligne_pf in bloc_pf.split("\n"):
					var l_pf: String = String(ligne_pf).strip_edges()
					if l_pf != "":
						lignes_pf.append(l_pf)
				var pg_pf: Dictionary = pf.call("parse_grid", lignes_pf)
				if not bool(pg_pf.get("ok", false)):
					return "ERROR: " + String(pg_pf.get("error", ""))
				var dep_pf: PackedStringArray = String(args.get("depart", "0,0")).split(",")
				var arr_pf: PackedStringArray = String(args.get("arrivee", "")).split(",")
				if dep_pf.size() != 2 or arr_pf.size() != 2:
					return "ERROR: depart et arrivee attendus en forme x,y"
				var diag_pf: bool = String(args.get("diagonal", "0")) == "1"
				var res_pf: Dictionary = pf.call("find_path", pg_pf.get("grille", PackedInt32Array()), int(pg_pf.get("largeur", 0)), int(pg_pf.get("hauteur", 0)), Vector2i(int(dep_pf[0]), int(dep_pf[1])), Vector2i(int(arr_pf[0]), int(arr_pf[1])), diag_pf)
				if not bool(res_pf.get("ok", false)):
					return "ERROR: " + String(res_pf.get("error", ""))
				var chemin_pf: Array = res_pf.get("chemin", [])
				var parts_pf: PackedStringArray = PackedStringArray()
				for c_pf in chemin_pf:
					var v_pf: Vector2i = c_pf
					parts_pf.append(str(v_pf.x) + "," + str(v_pf.y))
				return "OK: chemin " + str(chemin_pf.size()) + " case(s), cout " + String.num(float(res_pf.get("cout", 0.0)), 2) + ", " + str(int(res_pf.get("explores", 0))) + " case(s) explore(s) : " + " ".join(parts_pf)
			"asset_link":
				## v6.20 : integration d une image generee dans les actifs d un projet du workspace (module imagekit).
				var al_path: String = "res://addons/mandelkrafter/ai/tools/asset_linker.gd"
				if not ResourceLoader.exists(al_path):
					return "ERROR: module imagekit absent (executez build_mandelkraft_imagekit.ps1)."
				var al: RefCounted = load(al_path).new()
				var proj_al: String = String(args.get("projet", "")).strip_edges()
				var nom_al: String = String(args.get("nom", "")).strip_edges()
				var img_al: String = String(args.get("image", "")).strip_edges()
				if img_al == "":
					img_al = String(call.get("block", "")).strip_edges()
				if proj_al == "" or nom_al == "" or img_al == "":
					return "ERROR: args attendus projet=<nom> nom=<actif> et image=res://chemin.png (ou bloc = chemin de l image)"
				var r_al: Dictionary = al.call("link", proj_al, img_al, nom_al)
				if not bool(r_al.get("ok", false)):
					return "ERROR: " + String(r_al.get("error", ""))
				return "OK: actif lie : " + String(r_al.get("chemin", "")) + " (empreinte " + String(r_al.get("empreinte", "")).substr(0, 12) + "..., " + str(int(r_al.get("taille", 0))) + " octets)"
			"asset_list":
				## v6.20 : actifs enregistres d un projet du workspace (module imagekit).
				var al2_path: String = "res://addons/mandelkrafter/ai/tools/asset_linker.gd"
				if not ResourceLoader.exists(al2_path):
					return "ERROR: module imagekit absent (executez build_mandelkraft_imagekit.ps1)."
				var al2: RefCounted = load(al2_path).new()
				var proj_al2: String = String(args.get("projet", "")).strip_edges()
				if proj_al2 == "":
					return "ERROR: arg attendu projet=<nom>"
				var liste_al2: Array = al2.call("list_assets", proj_al2)
				if (liste_al2 as Array).is_empty():
					return "OK: 0 actif(s) dans " + proj_al2
				var parts_al2: PackedStringArray = PackedStringArray()
				for e_al2 in liste_al2:
					var ent_al2: Dictionary = e_al2
					parts_al2.append(String(ent_al2.get("nom", "")) + " -> " + String(ent_al2.get("fichier", "")) + " (" + String(ent_al2.get("empreinte", "")).substr(0, 12) + "...)")
				return "OK: " + str(parts_al2.size()) + " actif(s) dans " + proj_al2 + " :\n" + "\n".join(parts_al2)
			"proof_note":
				## v6.20 : journalise le resultat du banc pour un patch (module rollbackkit) :
				## 3 echecs identiques = strategie alternative exigee (boucle d auto-correction).
				var pl_path: String = "res://addons/mandelkrafter/ai/core/proof_loop.gd"
				if not ResourceLoader.exists(pl_path):
					return "ERROR: module rollbackkit absent (executez build_mandelkraft_rollbackkit.ps1)."
				var pl: RefCounted = load(pl_path).call("shared")
				var emp_pl: String = String(args.get("empreinte", "")).strip_edges()
				if emp_pl == "":
					emp_pl = String(call.get("block", "")).strip_edges().substr(0, 128)
				if emp_pl == "":
					return "ERROR: arg attendu empreinte=<hache du patch ou du fichier> (ou bloc = empreinte)"
				var ok_pl: bool = String(args.get("ok", "0")) == "1"
				var res_pl: String = ""
				if not ok_pl:
					res_pl = String(args.get("resultat", "echec du banc de tests")).strip_edges()
				var r_pl: Dictionary = pl.call("record_attempt", emp_pl, res_pl)
				if not bool(r_pl.get("ok", false)):
					return "ERROR: " + String(r_pl.get("error", ""))
				if ok_pl:
					return "OK: empreinte prouvee : " + emp_pl
				if bool(r_pl.get("alternative", false)):
					return "ALERTE: 3 echecs identiques sur cette empreinte : changez de strategie avant de reessayer (boucle d auto-correction)"
				return "OK: echec journalise (" + str(int(pl.call("failure_count", emp_pl))) + "e) sur : " + emp_pl
			"heart_status":
				## v6.20 : etat du battement de coeur reseau (module healthkit).
				var nh_path: String = "res://addons/mandelkrafter/ai/net/net_heartbeat.gd"
				if not ResourceLoader.exists(nh_path):
					return "ERROR: module healthkit absent (executez build_mandelkraft_healthkit.ps1)."
				var nh: RefCounted = load(nh_path).call("shared")
				var s_nh: Dictionary = nh.call("stats")
				var morts_nh: Array = nh.call("dead_peers")
				var rep_nh: String = "OK: battement de coeur : " + str(int(s_nh.get("pairs", 0))) + " pair(s) surveille(s), " + str(int(s_nh.get("vivants", 0))) + " vivant(s), " + str(int(s_nh.get("morts", 0))) + " mort(s), delai " + str(int(s_nh.get("timeout_ms", 0))) + " ms"
				if not (morts_nh as Array).is_empty():
					rep_nh += "\nALERTE: pairs muets (sauvegarde des etats conseillee) : " + ", ".join(morts_nh)
				return rep_nh
			"prompt_save":
				## v6.21 : enregistre ou met a jour un prompt de role (module
				## promptkit) : la version est incrementee automatiquement.
				var pk3_path: String = "res://addons/mandelkrafter/ai/core/prompt_library.gd"
				if not ResourceLoader.exists(pk3_path):
					return "ERROR: module promptkit absent (executez build_mandelkraft_promptkit.ps1)."
				var pk3: RefCounted = load(pk3_path).call("shared")
				var role_pk3: String = String(args.get("role", "")).strip_edges().to_lower()
				var contenu_pk3: String = String(call.get("block", "")).strip_edges()
				if role_pk3 == "" or contenu_pk3 == "":
					return "ERROR: args attendus role=<architecte|codeur|qa|...> + bloc = contenu de la consigne systeme"
				var r_pk3: Dictionary = pk3.call("register", role_pk3, contenu_pk3)
				if not bool(r_pk3.get("ok", false)):
					return "ERROR: " + String(r_pk3.get("error", ""))
				var verbe_pk3: String = "enregistre"
				if bool(r_pk3.get("maj", false)):
					verbe_pk3 = "mis a jour"
				return "OK: prompt du role " + role_pk3 + " " + verbe_pk3 + " (version " + str(int(r_pk3.get("version", 0))) + ")"
			"prompt_get":
				## v6.21 : consigne systeme versionnee d un role (module promptkit).
				var pk_path: String = "res://addons/mandelkrafter/ai/core/prompt_library.gd"
				if not ResourceLoader.exists(pk_path):
					return "ERROR: module promptkit absent (executez build_mandelkraft_promptkit.ps1)."
				var pk: RefCounted = load(pk_path).call("shared")
				var role_pk: String = String(args.get("role", "")).strip_edges().to_lower()
				if role_pk == "":
					return "ERROR: arg attendu role=<architecte|codeur|qa|...>"

				var fmt_pk: String = String(pk.call("format_for_agent", role_pk))
				if fmt_pk == "":
					var noms_pk: Array = pk.call("list_role_names")
					var liste_pk: String = ", ".join(noms_pk)
					if liste_pk == "":
						liste_pk = "(aucun)"
					return "ERROR: aucun prompt pour le role " + role_pk + " (roles connus : " + liste_pk + ")"
				return "OK: prompt du role " + role_pk + " :\n" + fmt_pk
			"prompt_list":
				## v6.21 : roles versionnes de la bibliotheque de prompts (module promptkit).
				var pk2_path: String = "res://addons/mandelkrafter/ai/core/prompt_library.gd"
				if not ResourceLoader.exists(pk2_path):
					return "ERROR: module promptkit absent (executez build_mandelkraft_promptkit.ps1)."
				var pk2: RefCounted = load(pk2_path).call("shared")
				var liste_pk2: Array = pk2.call("list_roles")
				if (liste_pk2 as Array).is_empty():
					return "OK: 0 role versionne (enregistrez-en avec TOOL prompt_save role=<nom> + bloc)"
				var parts_pk2: PackedStringArray = PackedStringArray()
				for e_pk2 in liste_pk2:
					var ed_pk2: Dictionary = e_pk2
					parts_pk2.append(String(ed_pk2.get("role", "?")) + " v" + str(int(ed_pk2.get("version", 0))) + " (" + str(int(ed_pk2.get("taille", 0))) + " car, " + String(ed_pk2.get("date", "?")) + ")")
				return "OK: " + str(parts_pk2.size()) + " role(s) versionne(s) : " + ", ".join(parts_pk2)
			"tool_list":
				## v6.21 : catalogue des outils avec validation des arguments
				## (module toolregistry) : consultez-le avant d appeler un outil.
				var tr_path: String = "res://addons/mandelkrafter/ai/core/tool_registry.gd"
				if not ResourceLoader.exists(tr_path):
					return "ERROR: module toolregistry absent (executez build_mandelkraft_toolregistry.ps1)."
				var tr: RefCounted = load(tr_path).call("shared")
				return "OK: catalogue de " + str(int(tr.call("count"))) + " outil(s) :\n" + String(tr.call("catalog_for_prompt"))
			"arbitrate":
				## v6.21 : arbitre de consensus multi-agents (module arbitrator) :
				## soumission d une proposition, ou decision (decide=1, force=1
				## pour trancher apres 3 tours sans consensus).
				var ar_path: String = "res://addons/mandelkrafter/ai/core/agent_arbitrator.gd"
				if not ResourceLoader.exists(ar_path):
					return "ERROR: module arbitrator absent (executez build_mandelkraft_arbitrator.ps1)."
				var ar: RefCounted = load(ar_path).call("shared")
				if String(args.get("decide", "0")) == "1":
					var d_ar: Dictionary = ar.call("decide", String(args.get("force", "0")) == "1")
					if not bool(d_ar.get("ok", false)):
						return "ERROR: " + String(d_ar.get("error", ""))
					var tag_ar: String = "consensus"
					if bool(d_ar.get("forcee", false)):
						tag_ar = "DECISION FORCEE"
					return "OK: arbitrage (" + tag_ar + ", tour " + str(int(d_ar.get("round", 0))) + ") : gagnant " + String(d_ar.get("agent", "?")) + " (score " + str(int(d_ar.get("score", 0))) + ") : " + String(d_ar.get("contenu", "")).substr(0, 400)
				var ag_ar: String = String(args.get("agent", "")).strip_edges()
				var sc_ar: int = int(args.get("score", "0"))
				var contenu_ar: String = String(call.get("block", "")).strip_edges()
				if ag_ar == "" or contenu_ar == "":
					return "ERROR: args attendus agent=<nom> score=<0-100> + bloc = proposition (ou decide=1 force=0|1 pour trancher)"
				var r_ar: Dictionary = ar.call("submit", ag_ar, contenu_ar, sc_ar)
				if not bool(r_ar.get("ok", false)):
					return "ERROR: " + String(r_ar.get("error", ""))
				return "OK: proposition de " + ag_ar + " enregistree (score " + str(int(r_ar.get("score", 0))) + ", tour " + str(int(r_ar.get("round", 0))) + "/" + str(int(r_ar.get("tours_max", 3))) + "). decide=1 pour trancher"
			"vault_save":
				## v6.21 : chiffre une donnee sensible dans le coffre AES 256
				## (module cryptkit) : rien n est stocke en clair sur le disque.
				var ck_path: String = "res://addons/mandelkrafter/ai/core/crypto_kit.gd"
				if not ResourceLoader.exists(ck_path):
					return "ERROR: module cryptkit absent (executez build_mandelkraft_cryptkit.ps1)."
				var ck: RefCounted = load(ck_path).call("shared")
				var nom_ck: String = String(args.get("nom", "")).strip_edges().to_lower()
				var mdp_ck: String = String(args.get("motdepasse", "")).strip_edges()
				var val_ck: String = String(call.get("block", "")).strip_edges()
				if nom_ck == "" or mdp_ck == "" or val_ck == "":
					return "ERROR: args attendus nom=<identifiant> motdepasse=<phrase> + bloc = valeur a chiffrer"
				var r_ck: Dictionary = ck.call("save_secret", nom_ck, val_ck, mdp_ck)
				if not bool(r_ck.get("ok", false)):
					return "ERROR: " + String(r_ck.get("error", ""))
				return "OK: secret chiffre dans le coffre : " + String(r_ck.get("chemin", "")) + " (AES 256, rien en clair sur le disque)"
			"vault_load":
				## v6.21 : dechiffre une donnee du coffre (module cryptkit).
				## SENSIBLE : utilisez la valeur sans la reafficher inutilement.
				var ck2_path: String = "res://addons/mandelkrafter/ai/core/crypto_kit.gd"
				if not ResourceLoader.exists(ck2_path):
					return "ERROR: module cryptkit absent (executez build_mandelkraft_cryptkit.ps1)."
				var ck2: RefCounted = load(ck2_path).call("shared")
				var nom_ck2: String = String(args.get("nom", "")).strip_edges().to_lower()
				var mdp_ck2: String = String(args.get("motdepasse", "")).strip_edges()
				if nom_ck2 == "" or mdp_ck2 == "":
					return "ERROR: args attendus nom=<identifiant> motdepasse=<phrase>"
				var r_ck2: Dictionary = ck2.call("load_secret", nom_ck2, mdp_ck2)
				if not bool(r_ck2.get("ok", false)):
					return "ERROR: " + String(r_ck2.get("error", ""))
				return "OK: valeur dechargee (SENSIBLE : ne la reaffichez pas) :\n" + String(r_ck2.get("valeur", ""))
			"bench_run":
				## v6.22 : execute un banc de performances (module perf).
				var bs_path: String = "res://addons/mandelkrafter/ai/core/benchmark_suite.gd"
				if not ResourceLoader.exists(bs_path):
					return "ERROR: module perf absent (executez build_mandelkraft_perf.ps1)."
				var bs: RefCounted = load(bs_path).call("shared")
				var nom_bs: String = String(args.get("nom", "")).strip_edges()
				if nom_bs == "":
					return "ERROR: arg attendu nom=<banc>"
				var r_bs: Dictionary = bs.call("run", nom_bs)
				if not bool(r_bs.get("ok", false)):
					return "ERROR: " + String(r_bs.get("error", ""))
				return "OK: " + String(r_bs.get("nom", "")) + " : " + str(int(r_bs.get("iterations", 0))) + " iterations, min " + str(int(r_bs.get("min_us", 0))) + " us, moy " + str(r_bs.get("moy_us", 0.0)) + " us, max " + str(int(r_bs.get("max_us", 0))) + " us"
			"bench_report":
				## v6.22 : rapport des derniers benchmarks (module perf).
				var bs2_path: String = "res://addons/mandelkrafter/ai/core/benchmark_suite.gd"
				if not ResourceLoader.exists(bs2_path):
					return "ERROR: module perf absent (executez build_mandelkraft_perf.ps1)."
				var bs2: RefCounted = load(bs2_path).call("shared")
				return "OK: rapport des benchmarks :\n" + String(bs2.call("report"))
			"theme_list":
				## v6.22 : liste les themes disponibles (module themekit).
				var tm_path: String = "res://addons/mandelkrafter/ai/ui/theme_manager.gd"
				if not ResourceLoader.exists(tm_path):
					return "ERROR: module themekit absent (executez build_mandelkraft_themekit.ps1)."
				var tm: RefCounted = load(tm_path).call("shared")
				var noms_tm: Array = tm.call("list_themes")
				return "OK: themes disponibles : " + ", ".join(noms_tm)
			"doc_extract":
				## v6.22 : extraction de documentation d un dossier (module docgenkit).
				var de_path: String = "res://addons/mandelkrafter/ai/tools/doc_extractor.gd"
				if not ResourceLoader.exists(de_path):
					return "ERROR: module docgenkit absent (executez build_mandelkraft_docgenkit.ps1)."
				var de: RefCounted = load(de_path).new()
				var racine_de: String = String(args.get("racine", "res://addons/mandelkrafter/ai")).strip_edges()
				var prof_de: int = clampi(int(args.get("profondeur", 4)), 1, 6)
				var r_de: Dictionary = de.call("extract_dir", racine_de, prof_de)
				if not bool(r_de.get("ok", false)):
					return "ERROR: " + String(r_de.get("error", ""))
				var docs_de: Dictionary = r_de.get("docs", {})
				var noms_de: Array = []
				for k in docs_de:
					noms_de.append(String(k))
				noms_de.sort()
				return "OK: " + str(int(r_de.get("fichiers", 0))) + " fichiers documentes :\n" + "\n".join(noms_de)
			"route_pick":
				## v6.22 : choisit un modele via le routeur (module routerkit).
				var mr_path: String = "res://addons/mandelkrafter/ai/core/model_router.gd"
				if not ResourceLoader.exists(mr_path):
					return "ERROR: module routerkit absent (executez build_mandelkraft_routerkit.ps1)."
				var mr: RefCounted = load(mr_path).call("shared")
				var tache_mr: String = String(args.get("tache", "")).strip_edges()
				if tache_mr == "":
					return "ERROR: arg attendu tache=<tache> [charge=<0-100>]"
				var r_mr: Dictionary = mr.call("pick", tache_mr, clampi(int(args.get("charge", 0)), 0, 100))
				if not bool(r_mr.get("ok", false)):
					return "ERROR: " + String(r_mr.get("error", ""))
				var suffixe_mr: String = ""
				if bool(r_mr.get("degrade", false)):
					suffixe_mr = ", degradation par charge"
				return "OK: modele " + String(r_mr.get("model", "")) + " (rang " + str(int(r_mr.get("rang", 0))) + suffixe_mr + ")"
			"bak_purge":
				## v6.23 : purge des sauvegardes .bak de plus de 24 h (module memkit).
				var bp_path: String = "res://addons/mandelkrafter/ai/tools/bak_purger.gd"
				if not ResourceLoader.exists(bp_path):
					return "ERROR: module memkit absent (executez build_mandelkraft_memkit.ps1)."
				var bp: RefCounted = load(bp_path).new()
				var racine_bp: String = String(args.get("racine", "res://")).strip_edges()
				var age_bp: int = clampi(int(args.get("age_h", 24)), 0, 8760) * 3600
				var dry_bp: bool = int(args.get("dry", 0)) == 1
				var r_bp: Dictionary = bp.call("purge_older_than", racine_bp, age_bp, dry_bp)
				if not bool(r_bp.get("ok", false)):
					return "ERROR: " + String(r_bp.get("error", ""))
				var prefixe_bp: String = "SIMULATION : " if dry_bp else ""
				return "OK: " + prefixe_bp + str((r_bp.get("purges", []) as Array).size()) + " sauvegarde(s) purgeable(s), " + str(int(r_bp.get("liberes", 0))) + " octets, " + str(int(r_bp.get("conserves", 0))) + " conserve(s)"
			"iso_check":
				## v6.23 : isolation stricte d un chemin de mission (module multiagent).
				var wg_path: String = "res://addons/mandelkrafter/ai/core/workspace_guard.gd"
				if not ResourceLoader.exists(wg_path):
					return "ERROR: module multiagent absent (executez build_mandelkraft_multiagent.ps1)."
				var wg: RefCounted = load(wg_path).new()
				var mission_wg: String = String(args.get("mission", "")).strip_edges()
				var chemin_wg: String = String(args.get("chemin", "")).strip_edges()
				if mission_wg == "" or chemin_wg == "":
					return "ERROR: args attendus mission=<identifiant> chemin=<chemin>"
				var r_wg: Dictionary = wg.call("check_write", mission_wg, chemin_wg)
				if not bool(r_wg.get("ok", false)):
					return "ERROR: " + String(r_wg.get("error", ""))
				return "OK: chemin confine : " + String(r_wg.get("chemin", ""))
			"webhook_set":
				## v6.23 : abonne un webhook de sante (module notifykit).
				var hw_path: String = "res://addons/mandelkrafter/ai/net/health_webhook.gd"
				if not ResourceLoader.exists(hw_path):
					return "ERROR: module notifykit absent (executez build_mandelkraft_notifykit.ps1)."
				var hw: RefCounted = load(hw_path).call("shared")
				var nom_hw: String = String(args.get("nom", "")).strip_edges()
				var url_hw: String = String(args.get("url", "")).strip_edges()
				var ev_hw: String = String(args.get("events", "")).strip_edges()
				if nom_hw == "" or url_hw == "" or ev_hw == "":
					return "ERROR: args attendus nom=<identifiant> url=<http...> events=<liste>"
				var events_hw: Array = ev_hw.split(",", false)
				var r_hw: Dictionary = hw.call("register", nom_hw, url_hw, events_hw)
				if not bool(r_hw.get("ok", false)):
					return "ERROR: " + String(r_hw.get("error", ""))
				return "OK: webhook " + nom_hw + " abonne a : " + ev_hw
			"webhook_notify":
				## v6.23 : notifie les webhooks abonnes (module notifykit).
				var hw2_path: String = "res://addons/mandelkrafter/ai/net/health_webhook.gd"
				if not ResourceLoader.exists(hw2_path):
					return "ERROR: module notifykit absent (executez build_mandelkraft_notifykit.ps1)."
				var hw2: RefCounted = load(hw2_path).call("shared")
				var ev_hw2: String = String(args.get("evenement", "")).strip_edges()
				if ev_hw2 == "":
					return "ERROR: arg attendu evenement=<deploy|crash|health|mission> + bloc = donnees"
				var donnees_hw2: Variant = JSON.parse_string(call.get("block", ""))
				if donnees_hw2 == null:
					donnees_hw2 = String(call.get("block", "")).strip_edges()
				var res_hw2: Array = hw2.call("notify", ev_hw2, donnees_hw2)
				if (res_hw2 as Array).is_empty():
					return "OK: aucun webhook abonne a : " + ev_hw2
				return "OK: " + str((res_hw2 as Array).size()) + " notification(s) : " + String(JSON.stringify(res_hw2))
			"lint_source":
				## v6.24 : analyse statique d un script avant ecriture (module analysekit).
				var gl_path: String = "res://addons/mandelkrafter/ai/tools/gd_linter.gd"
				if not ResourceLoader.exists(gl_path):
					return "ERROR: module analysekit absent (executez build_mandelkraft_analysekit.ps1)."
				var gl: RefCounted = load(gl_path).new()
				var r_gl: Dictionary = {}
				if String(call.get("block", "")).strip_edges() != "":
					r_gl = gl.call("lint_source", String(call.get("block", "")), String(args.get("chemin", "bloc")))
				else:
					var chemin_gl: String = String(args.get("chemin", "")).strip_edges()
					if chemin_gl == "":
						return "ERROR: arg attendu chemin=<fichier .gd> ou bloc = source a analyser"
					r_gl = gl.call("lint_file", chemin_gl)
				if not bool(r_gl.get("ok", false)):
					return "ERROR: " + String(r_gl.get("error", ""))
				return "OK: " + String(gl.call("report", r_gl))
			"token_count":
				## v6.24 : estimation de tokens d un texte (module budgetkit).
				var tk_path: String = "res://addons/mandelkrafter/ai/core/token_budget.gd"
				if not ResourceLoader.exists(tk_path):
					return "ERROR: module budgetkit absent (executez build_mandelkraft_budgetkit.ps1)."
				var tk: RefCounted = load(tk_path).new()
				var texte_tk: String = String(call.get("block", "")).strip_edges()
				if texte_tk == "":
					texte_tk = String(args.get("texte", "")).strip_edges()
				if texte_tk == "":
					return "ERROR: bloc ou texte= attendu"
				var nb_tk: int = int(tk.call("estimate_tokens", texte_tk))
				var budget_tk: int = clampi(int(args.get("budget", 4096)), 16, 200000)
				var fit_tk: Dictionary = tk.call("fit_prompt", texte_tk, budget_tk)
				var marque_tk: String = "tient dans le budget"
				if bool(fit_tk.get("tronque", false)):
					marque_tk = "DEPASSE le budget, troncature par blocs conseillee"
				return "OK: environ " + str(nb_tk) + " token(s), " + marque_tk + " (" + str(budget_tk) + ")"
			"vram_check":
				## v6.24 : empreinte VRAM d un modele local (module budgetkit).
				var vb_path: String = "res://addons/mandelkrafter/ai/core/vram_budget.gd"
				if not ResourceLoader.exists(vb_path):
					return "ERROR: module budgetkit absent (executez build_mandelkraft_budgetkit.ps1)."
				var vb: RefCounted = load(vb_path).new()
				var nom_vb: String = String(args.get("nom", "")).strip_edges()
				if nom_vb == "":
					return "ERROR: arg attendu nom=<modele> [contexte=<512-32768>] [params_mds=<milliards>] [bits=<2-16>]"
				if not bool(vb.call("has_model", nom_vb)):
					var params_vb: float = maxf(float(args.get("params_mds", 0.0)), 0.1)
					var bits_vb: int = clampi(int(args.get("bits", 4)), 2, 16)
					var reg_vb: Dictionary = vb.call("register", nom_vb, params_vb, bits_vb)
					if not bool(reg_vb.get("ok", false)):
						return "ERROR: " + String(reg_vb.get("error", "")) + " (fournissez params_mds= et bits=)"
				var ctx_vb: int = int(args.get("contexte", 2048))
				var r_vb: Dictionary = vb.call("estimate", nom_vb, ctx_vb)
				if not bool(r_vb.get("ok", false)):
					return "ERROR: " + String(r_vb.get("error", ""))
				var verdict_vb: String = "tient dans le budget 1840 Mo"
				if not bool(vb.call("fits", nom_vb, ctx_vb, 1840)):
					verdict_vb = "DEPASSE le budget 1840 Mo, reduisez la quantification ou le contexte"
				return "OK: " + nom_vb + " : poids " + str(int(r_vb.get("poids_mo", 0))) + " Mo + cache KV " + str(int(r_vb.get("kv_mo", 0))) + " Mo + overhead 150 Mo = " + str(int(r_vb.get("total_mo", 0))) + " Mo, " + verdict_vb
			"ast_check":
				## v6.25 : analyse structurelle (arbre d indentations) d un script
				## GDScript avant ecriture (module astkit).
				var ast_path: String = "res://addons/mandelkrafter/ai/tools/ast_checker.gd"
				if not ResourceLoader.exists(ast_path):
					return "ERROR: module analysekit absent (executez build_mandelkraft_analysekit.ps1)."
				var ast_mod: RefCounted = load(ast_path).new()
				var ast_chemin: String = String(args.get("chemin", "")).strip_edges()
				var ast_bloc: String = String(call.get("block", ""))
				var r_ast: Dictionary = {}
				if ast_bloc != "":
					var nom_ast: String = "bloc"
					if ast_chemin != "":
						nom_ast = ast_chemin
					r_ast = ast_mod.call("check_source", ast_bloc, nom_ast)
				elif ast_chemin != "":
					r_ast = ast_mod.call("check_file", ast_chemin)
				else:
					return "ERROR: fournissez chemin=<res://...gd> ou un bloc de source"
				if bool(r_ast.get("ok", false)):
					return "OK: structure valide (" + str(int(r_ast.get("lignes", 0))) + " lignes, " + str(int(r_ast.get("blocs", 0))) + " blocs)"
				return "ERROR: " + String(ast_mod.call("report", r_ast))
			"history_list":
				## v6.26 : versions horodatees d un fichier (module historykit).
				var hs_path: String = "res://addons/mandelkrafter/ai/tools/history_store.gd"
				if not ResourceLoader.exists(hs_path):
					return "ERROR: module historykit absent (executez build_mandelkraft_historykit.ps1)."
				var hs_mod: RefCounted = load(hs_path).new()
				var hs_chemin: String = String(args.get("chemin", "")).strip_edges()
				if hs_chemin == "":
					return "ERROR: fournissez chemin=<res://...>"
				var hs_versions: Array = hs_mod.call("list_versions", hs_chemin)
				if hs_versions.is_empty():
					return "OK: aucune version enregistree pour " + hs_chemin
				var hs_lignes: Array = []
				for v in hs_versions:
					var vd: Dictionary = v as Dictionary
					hs_lignes.append(str(int(vd.get("horodatage", 0))) + " (" + str(int(vd.get("taille", 0))) + " octets)")
				return "OK: " + str(hs_versions.size()) + " version(s) : " + ", ".join(hs_lignes) + " ; TOOL history_restore chemin= horodatage= pour restituer"
			"history_restore":
				## v6.26 : restitue le contenu d une version SANS ecrire (historykit).
				var hr_path: String = "res://addons/mandelkrafter/ai/tools/history_store.gd"
				if not ResourceLoader.exists(hr_path):
					return "ERROR: module historykit absent (executez build_mandelkraft_historykit.ps1)."
				var hr_mod: RefCounted = load(hr_path).new()
				var hr_chemin: String = String(args.get("chemin", "")).strip_edges()
				var hr_quand: int = int(args.get("horodatage", 0))
				if hr_chemin == "" or hr_quand <= 0:
					return "ERROR: fournissez chemin=<res://...> et horodatage=<epoch>"
				var hr_r: Dictionary = hr_mod.call("restore", hr_chemin, hr_quand)
				if not bool(hr_r.get("ok", false)):
					return "ERROR: " + String(hr_r.get("error", "version introuvable"))
				return "OK: contenu de la version (a reinjecter via write_file si besoin) :\n" + String(hr_r.get("contenu", ""))
			"csv_parse":
				## v6.26 : analyse CSV machine a etats (module csvkit).
				var ck_path: String = "res://addons/mandelkrafter/ai/tools/csv_kit.gd"
				if not ResourceLoader.exists(ck_path):
					return "ERROR: module csvkit absent (executez build_mandelkraft_csvkit.ps1)."
				var ck_mod: RefCounted = load(ck_path).new()
				var ck_bloc: String = String(call.get("block", ""))
				if ck_bloc == "":
					return "ERROR: fournissez le texte CSV en bloc"
				var ck_delim: String = String(args.get("delimiteur", ","))
				var ck_r: Dictionary = ck_mod.call("parse", ck_bloc, ck_delim)
				if not bool(ck_r.get("ok", false)):
					return "ERROR: " + String(ck_r.get("error", ""))
				return "OK: " + str(int(ck_r.get("nb_lignes", 0))) + " ligne(s) ; donnees JSON :\n" + JSON.stringify(ck_r.get("lignes", []))
			"csv_serialize":
				## v6.26 : produit du CSV cite au besoin depuis des lignes JSON (csvkit).
				var cs_path: String = "res://addons/mandelkrafter/ai/tools/csv_kit.gd"
				if not ResourceLoader.exists(cs_path):
					return "ERROR: module csvkit absent (executez build_mandelkraft_csvkit.ps1)."
				var cs_mod: RefCounted = load(cs_path).new()
				var cs_bloc: String = String(call.get("block", "")).strip_edges()
				if cs_bloc == "":
					return "ERROR: fournissez un bloc JSON de lignes (tableau de tableaux)"
				var cs_donnees: Variant = JSON.parse_string(cs_bloc)
				if not (cs_donnees is Array):
					return "ERROR: le bloc doit etre un tableau JSON de lignes"
				var cs_r: Dictionary = cs_mod.call("serialize", cs_donnees, String(args.get("delimiteur", ",")))
				if not bool(cs_r.get("ok", false)):
					return "ERROR: " + String(cs_r.get("error", ""))
				return "OK: CSV produit :\n" + String(cs_r.get("texte", ""))
			"quota_status":
				## v6.26 : etat du quota d une categorie, sans consommer (quotakit).
				var ql_path: String = "res://addons/mandelkrafter/ai/core/rate_limiter.gd"
				if not ResourceLoader.exists(ql_path):
					return "ERROR: module quotakit absent (executez build_mandelkraft_routerkit.ps1)."
				var ql_mod: RefCounted = load(ql_path).new()
				var ql_cat: String = String(args.get("categorie", "")).strip_edges()
				if ql_cat == "":
					return "ERROR: fournissez categorie=<identifiant> (categories connues : " + ", ".join(ql_mod.call("categories")) + ")"
				var ql_u: Dictionary = ql_mod.call("usage", ql_cat)
				if not bool(ql_u.get("ok", false)):
					return "ERROR: " + String(ql_u.get("error", "categorie non configuree"))
				return "OK: " + ql_cat + " : minute " + str(int(ql_u.get("minute", 0))) + "/" + str(int(ql_u.get("max_minute", 0))) + ", heure " + str(int(ql_u.get("heure", 0))) + "/" + str(int(ql_u.get("max_heure", 0)))
			"quota_allow":
				## v6.26 : consomme une autorisation de quota (quotakit).
				var qa_path: String = "res://addons/mandelkrafter/ai/core/rate_limiter.gd"
				if not ResourceLoader.exists(qa_path):
					return "ERROR: module quotakit absent (executez build_mandelkraft_routerkit.ps1)."
				var qa_mod: RefCounted = load(qa_path).new()
				var qa_cat: String = String(args.get("categorie", "")).strip_edges()
				if qa_cat == "":
					return "ERROR: fournissez categorie=<identifiant>"
				var qa_r: Dictionary = qa_mod.call("allow", qa_cat)
				if not bool(qa_r.get("ok", false)):
					return "ERROR: quota epuise pour " + qa_cat + " : " + String(qa_r.get("error", ""))
				return "OK: autorisation consommee pour " + qa_cat
			"bookmark_add":
				## v6.26 : signet annote chemin + ligne + note (bookmarkkit).
				var bm_path: String = "res://addons/mandelkrafter/ai/core/bookmark_store.gd"
				if not ResourceLoader.exists(bm_path):
					return "ERROR: module bookmarkkit absent (executez build_mandelkraft_promptkit.ps1)."
				var bm_mod: RefCounted = load(bm_path).new()
				var bm_chemin: String = String(args.get("chemin", "")).strip_edges()
				var bm_ligne: int = int(args.get("ligne", 0))
				var bm_note: String = String(args.get("note", "")).strip_edges()
				if bm_chemin == "" or bm_ligne <= 0:
					return "ERROR: fournissez chemin=<res://...> et ligne=<numero>"
				var bm_r: Dictionary = bm_mod.call("add", bm_chemin, bm_ligne, bm_note)
				if not bool(bm_r.get("ok", false)):
					return "ERROR: " + String(bm_r.get("error", ""))
				return "OK: signet enregistre (" + str(int(bm_mod.call("count"))) + " au total)"
			"bookmark_list":
				## v6.26 : liste des signets, filtrable par fichier (bookmarkkit).
				var bm2_path: String = "res://addons/mandelkrafter/ai/core/bookmark_store.gd"
				if not ResourceLoader.exists(bm2_path):
					return "ERROR: module bookmarkkit absent (executez build_mandelkraft_promptkit.ps1)."
				var bm2_mod: RefCounted = load(bm2_path).new()
				var bm2_chemin: String = String(args.get("chemin", "")).strip_edges()
				var bm2_items: Array = bm2_mod.call("for_file", bm2_chemin) if bm2_chemin != "" else bm2_mod.call("list_all")
				if bm2_items.is_empty():
					return "OK: aucun signet."
				var bm2_lignes: Array = []
				for it in bm2_items:
					var id: Dictionary = it as Dictionary
					bm2_lignes.append(String(id.get("chemin", "")) + ":" + str(int(id.get("ligne", 0))) + " - " + String(id.get("note", "")))
				return "OK: " + str(bm2_items.size()) + " signet(s) :\n" + "\n".join(bm2_lignes)
			"bookmark_search":
				## v6.26 : recherche dans les notes de signets (bookmarkkit).
				var bs_path: String = "res://addons/mandelkrafter/ai/core/bookmark_store.gd"
				if not ResourceLoader.exists(bs_path):
					return "ERROR: module bookmarkkit absent (executez build_mandelkraft_promptkit.ps1)."
				var bs_mod: RefCounted = load(bs_path).new()
				var bs_mot: String = String(args.get("mot", "")).strip_edges()
				if bs_mot == "":
					return "ERROR: fournissez mot=<texte>"
				var bs_items: Array = bs_mod.call("search", bs_mot)
				if bs_items.is_empty():
					return "OK: aucun signet ne correspond."
				var bs_lignes: Array = []
				for it2 in bs_items:
					var id2: Dictionary = it2 as Dictionary
					bs_lignes.append(String(id2.get("chemin", "")) + ":" + str(int(id2.get("ligne", 0))) + " - " + String(id2.get("note", "")))
				return "OK: " + str(bs_items.size()) + " signet(s) :\n" + "\n".join(bs_lignes)
			"metrics_report":
				## v6.26 : metriques d activite de l IDE (metricskit).
				var ms_path: String = "res://addons/mandelkrafter/ai/core/metrics_store.gd"
				if not ResourceLoader.exists(ms_path):
					return "ERROR: module telemkit absent (executez build_mandelkraft_telemkit.ps1)."
				var ms_mod: RefCounted = load(ms_path).new()
				ms_mod.call("reload")
				var ms_top: Array = ms_mod.call("top", 10)
				if ms_top.is_empty():
					return "OK: aucun evenement enregistre."
				var ms_lignes: Array = []
				for e in ms_top:
					var ed: Dictionary = e as Dictionary
					ms_lignes.append(String(ed.get("evenement", "")) + " : " + str(int(ed.get("compte", 0))))
				return "OK: metriques d activite (top 10) :\n" + "\n".join(ms_lignes)
			"schema_check":
				## v6.27 : validation de schema JSON + detection de version obsolete
				## (module schemakit).
				var sc2_path: String = "res://addons/mandelkrafter/ai/tools/json_schema.gd"
				if not ResourceLoader.exists(sc2_path):
					return "ERROR: module schemakit absent (executez build_mandelkraft_validator.ps1)."
				var sc2_mod: RefCounted = load(sc2_path).new()
				var sc2_nom: String = String(args.get("nom", "")).strip_edges()
				if sc2_nom == "":
					return "ERROR: fournissez nom=<identifiant> (schemas connus : " + ", ".join(sc2_mod.call("schemas")) + ")"
				var sc2_chemin: String = String(args.get("chemin", "")).strip_edges()
				var sc2_bloc: String = String(call.get("block", "")).strip_edges()
				var sc2_r: Dictionary = {}
				if sc2_chemin != "":
					sc2_r = sc2_mod.call("check_file", sc2_chemin, sc2_nom)
				elif sc2_bloc != "":
					var sc2_donnees: Variant = JSON.parse_string(sc2_bloc)
					if typeof(sc2_donnees) != TYPE_DICTIONARY:
						return "ERROR: le bloc doit etre un objet JSON"
					sc2_r = sc2_mod.call("validate", sc2_nom, sc2_donnees as Dictionary)
				else:
					return "ERROR: fournissez chemin=<res://...json> ou un bloc de donnees JSON"
				if bool(sc2_r.get("ok", false)):
					return "OK: donnees conformes au schema " + sc2_nom + " (version " + str(int(sc2_r.get("version", 0))) + ")"
				return "ERROR: " + String(sc2_r.get("error", ""))
			"fsm_status":
				## v6.27 : etat de la machine a etats finis (module fsmkit).
				var fs_path: String = "res://addons/mandelkrafter/ai/core/mission_fsm.gd"
				if not ResourceLoader.exists(fs_path):
					return "ERROR: module fsmkit absent (executez build_mandelkraft_missionkit.ps1)."
				var fs_mod: RefCounted = load(fs_path).new()
				var fs_txt: String = String(fs_mod.call("report"))
				return "OK: " + fs_txt + " ; TOOL fsm_transition mission= etat= pour changer d etat"
			"fsm_transition":
				## v6.27 : transition de machine a etats finis (module fsmkit).
				var ft_path: String = "res://addons/mandelkrafter/ai/core/mission_fsm.gd"
				if not ResourceLoader.exists(ft_path):
					return "ERROR: module fsmkit absent (executez build_mandelkraft_missionkit.ps1)."
				var ft_mod: RefCounted = load(ft_path).new()
				var ft_mission: String = String(args.get("mission", "")).strip_edges()
				var ft_etat: String = String(args.get("etat", "")).strip_edges()
				if ft_etat == "":
					return "ERROR: fournissez etat=<idle|planification|code|test|valide|echec|arret>"
				var ft_r: Dictionary = {}
				if ft_mod.call("state") == "idle" and ft_mission != "":
					ft_r = ft_mod.call("start", ft_mission)
					if bool(ft_r.get("ok", false)) and ft_etat != "planification":
						ft_r = ft_mod.call("transition", ft_etat)
				else:
					ft_r = ft_mod.call("transition", ft_etat)
				if not bool(ft_r.get("ok", false)):
					return "ERROR: " + String(ft_r.get("error", "")) + " (etat courant : " + String(ft_mod.call("state")) + ")"
				return "OK: nouvel etat : " + String(ft_mod.call("state")) + " ; " + String(ft_mod.call("report"))
			"build_presets":
				## v6.27 : liste des presets d export (module buildkit).
				var bp_path: String = "res://addons/mandelkrafter/ai/tools/export_runner.gd"
				if not ResourceLoader.exists(bp_path):
					return "ERROR: module buildkit absent (executez build_mandelkraft_buildkit.ps1)."
				var bp_mod: RefCounted = load(bp_path).new()
				var bp_r: Dictionary = bp_mod.call("list_presets")
				if not bool(bp_r.get("ok", false)):
					return "ERROR: " + String(bp_r.get("error", ""))
				var bp_presets: Array = bp_r.get("presets", []) as Array
				if bp_presets.is_empty():
					return "OK: aucun preset dans export_presets.cfg."
				return "OK: presets disponibles : " + ", ".join(bp_presets) + " ; TOOL build_release preset= dest= pour builder (bloquant)"
			"build_release":
				## v6.27 : build de production headless (module buildkit).
				var br_path: String = "res://addons/mandelkrafter/ai/tools/export_runner.gd"
				if not ResourceLoader.exists(br_path):
					return "ERROR: module buildkit absent (executez build_mandelkraft_buildkit.ps1)."
				var br_mod: RefCounted = load(br_path).new()
				var br_preset: String = String(args.get("preset", "")).strip_edges()
				var br_dest: String = String(args.get("dest", "")).strip_edges()
				if br_preset == "" or br_dest == "":
					return "ERROR: fournissez preset=<nom> et dest=<fichier>"
				var br_r: Dictionary = br_mod.call("build_release", br_preset, br_dest)
				if not bool(br_r.get("ok", false)):
					return "ERROR: " + String(br_r.get("error", ""))
				return "OK: build produit : " + String(br_r.get("chemin", "")) + " (" + str(int(br_r.get("octets", 0))) + " octets, " + str(int(br_r.get("duree_s", 0))) + " s)"
			"import_scan":
				## v6.27 : metadonnees d importation (module importkit).
				var is2_path: String = "res://addons/mandelkrafter/ai/tools/import_cache.gd"
				if not ResourceLoader.exists(is2_path):
					return "ERROR: module importkit absent (executez build_mandelkraft_importkit.ps1)."
				var is2_mod: RefCounted = load(is2_path).new()
				var is2_racine: String = String(args.get("racine", "res://")).strip_edges()
				var is2_exts_raw: String = String(args.get("extensions", ".gd,.json,.tscn"))
				var is2_exts: PackedStringArray = PackedStringArray()
				for e in is2_exts_raw.split(",", false):
					var ext: String = String(e).strip_edges()
					if ext != "" and not ext.begins_with("."):
						ext = "." + ext
					is2_exts.append(ext)
				var is2_r: Dictionary = is2_mod.call("scan", is2_racine, is2_exts)
				if not bool(is2_r.get("ok", false)):
					return "ERROR: " + String(is2_r.get("error", ""))
				var is2_stale: Array = is2_mod.call("stale")
				var is2_fin: String = "OK: " + str(int(is2_r.get("scans", 0))) + " ressource(s) scannee(s) a partir de " + is2_racine
				if is2_stale.is_empty():
					return is2_fin + " ; cache synchronise avec le disque"
				return is2_fin + " ; " + str(is2_stale.size()) + " ressource(s) desynchronisee(s) : " + ", ".join(is2_stale)
			"import_preload":
				## v6.27 : prechargement asynchrone (module importkit).
				var ip_path: String = "res://addons/mandelkrafter/ai/tools/import_cache.gd"
				if not ResourceLoader.exists(ip_path):
					return "ERROR: module importkit absent (executez build_mandelkraft_importkit.ps1)."
				var ip_mod: RefCounted = load(ip_path).new()
				var ip_chemin: String = String(args.get("chemin", "")).strip_edges()
				var ip_bloc: String = String(call.get("block", "")).strip_edges()
				var ip_liste: Array = []
				if ip_chemin != "":
					ip_liste.append(ip_chemin)
				elif ip_bloc != "":
					var ip_donnees: Variant = JSON.parse_string(ip_bloc)
					if typeof(ip_donnees) == TYPE_ARRAY:
						ip_liste = ip_donnees as Array
				if ip_liste.is_empty():
					return "ERROR: fournissez chemin=<res://...> ou un bloc JSON de chemins"
				var ip_r: Dictionary = ip_mod.call("precharger", ip_liste)
				if not bool(ip_r.get("ok", false)):
					return "ERROR: " + String(ip_r.get("error", ""))
				return "OK: " + str(int(ip_r.get("demandes", 0))) + " prechargement(s) demande(s), " + str(int(ip_r.get("refus", 0))) + " refuse(s) ; TOOL import_preload a nouveau pour collecter par poll"
			"crash_snapshot":
				## v6.27 : garde d etat critique (module crashkit).
				var csn_path: String = "res://addons/mandelkrafter/ai/core/crash_shield.gd"
				if not ResourceLoader.exists(csn_path):
					return "ERROR: module crashkit absent (executez build_mandelkraft_crashkit.ps1)."
				var csn_mod: RefCounted = load(csn_path).new()
				csn_mod.call("record_anomalie", "snapshot", "snapshot demande par l agent")
				var csn_r: Dictionary = csn_mod.call("snapshot")
				if not bool(csn_r.get("ok", false)):
					return "ERROR: " + String(csn_r.get("error", ""))
				return "OK: etat critique capture (" + str(int(csn_r.get("cles", 0))) + " cles, " + str(int(csn_r.get("octets", 0))) + " octets) ; " + String(csn_mod.call("report"))
			"env_report":
				## v6.28 : diagnostic d environnement (module debug, fusionne v6.39).
				var ec_path: String = "res://addons/mandelkrafter/ai/tools/env_check.gd"
				if not ResourceLoader.exists(ec_path):
					return "ERROR: module debug absent (executez build_mandelkraft_debug.ps1, fusion v6.39)."
				var ec_mod: RefCounted = load(ec_path).new()
				var ec_r: Dictionary = ec_mod.call("run_all")
				if not bool(ec_r.get("ok", false)):
					return "ERROR: environnement deficient (" + str(int(ec_r.get("echecs", 0))) + " echec(s)) :\n" + String(ec_mod.call("report", ec_r))
				return "OK: environnement sain :\n" + String(ec_mod.call("report", ec_r))
			"mod_pack":
				## v6.28 : empaquetage ZIP d un dossier (module packmod).
				var mp_dossier: String = String(args.get("dossier", ""))
				var mp_zip: String = String(args.get("zip", ""))
				var mp_nom: String = String(args.get("nom", ""))
				if mp_dossier == "" or mp_zip == "" or mp_nom == "":
					return "ERROR: mod_pack exige dossier= zip= nom="
				var mp_path: String = "res://addons/mandelkrafter/ai/tools/mod_packer.gd"
				if not ResourceLoader.exists(mp_path):
					return "ERROR: module packmod absent (executez build_mandelkraft_buildkit.ps1)."
				var mp_mod: RefCounted = load(mp_path).new()
				var mp_r: Dictionary = mp_mod.call("pack", mp_dossier, mp_zip, mp_nom)
				if not bool(mp_r.get("ok", false)):
					return "ERROR: " + String(mp_r.get("error", ""))
				return "OK: paquet cree (" + str(int(mp_r.get("fichiers", 0))) + " fichiers, " + str(int(mp_r.get("octets", 0))) + " octets) ; verification : " + String(mp_mod.call("report", mp_r))
			"rollback_snapshot":
				## v6.28 : instantane avant modification (module rollbackkit).
				var rb_chemin: String = String(args.get("chemin", ""))
				var rb_bloc: String = String(call.get("block", "")).strip_edges()
				if rb_chemin == "" or rb_bloc == "":
					return "ERROR: rollback_snapshot exige chemin= et le contenu courant en bloc"
				var rb_path: String = "res://addons/mandelkrafter/ai/core/rollback_store.gd"
				if not ResourceLoader.exists(rb_path):
					return "ERROR: module rollbackkit absent (executez build_mandelkraft_rollbackkit.ps1)."
				var rb_mod: RefCounted = load(rb_path).new()
				var rb_s: Dictionary = rb_mod.call("snapshot", rb_chemin, rb_bloc)
				if not bool(rb_s.get("ok", false)):
					return "ERROR: " + String(rb_s.get("error", ""))
				return "OK: instantane enregistre (" + str(int(rb_s.get("profondeur", 0))) + " dans la pile) ; TOOL rollback_restore chemin=" + rb_chemin + " pour revenir en arriere apres 3 essais en echec"
			"rollback_restore":
				## v6.28 : retour arriere (module rollbackkit).
				var rb2_chemin: String = String(args.get("chemin", ""))
				if rb2_chemin == "":
					return "ERROR: rollback_restore exige chemin="
				var rb2_path: String = "res://addons/mandelkrafter/ai/core/rollback_store.gd"
				if not ResourceLoader.exists(rb2_path):
					return "ERROR: module rollbackkit absent (executez build_mandelkraft_rollbackkit.ps1)."
				var rb2_mod: RefCounted = load(rb2_path).new()
				var rb2_r: Dictionary = rb2_mod.call("restore", rb2_chemin)
				if not bool(rb2_r.get("ok", false)):
					return "ERROR: " + String(rb2_r.get("error", "")) + " (les instantanes ne survivent pas a la session : faites rollback_snapshot AVANT modification)"
				return "==DEBUT==\n" + String(rb2_r.get("contenu", "")) + "\n==FIN=="
			"shader_warm":
				## v6.28 : pre-compilation des shaders (module shaderwarm).
				var sw_path: String = "res://addons/mandelkrafter/ai/tools/shader_warm.gd"
				if not ResourceLoader.exists(sw_path):
					return "ERROR: module shaderwarm absent (executez build_mandelkraft_perf.ps1)."
				var sw_mod: RefCounted = load(sw_path).new()
				var sw_r: Dictionary = sw_mod.call("warm_sync")
				if not bool(sw_r.get("ok", false)):
					return "ERROR: " + String(sw_r.get("error", "")) + " ; " + String(sw_mod.call("report"))
				return "OK: shaders pre-compilees (" + str(int(sw_r.get("charges", 0))) + " charges, " + str(int(sw_r.get("echecs", 0))) + " echec(s)) ; " + String(sw_mod.call("report"))
			"account_register":
				## v6.28 : comptes multi-utilisateurs (module netkit).
				var ac_nom: String = String(args.get("nom", ""))
				var ac_mdp: String = String(args.get("motdepasse", ""))
				if ac_nom == "" or ac_mdp == "":
					return "ERROR: account_register exige nom= motdepasse="
				var ac_path: String = "res://addons/mandelkrafter/ai/net/account_store.gd"
				if not ResourceLoader.exists(ac_path):
					return "ERROR: module accountkit absent (executez build_mandelkraft_accountkit.ps1)."
				var ac_mod: RefCounted = load(ac_path).new()
				var ac_r: Dictionary = ac_mod.call("register_account", ac_nom, ac_mdp)
				if not bool(ac_r.get("ok", false)):
					return "ERROR: " + String(ac_r.get("error", ""))
				return "OK: compte enregistre (" + str(int(ac_mod.call("count"))) + " compte(s)) ; injectez l AccountStore dans NetPeer.comptes avant start_server pour activer le login par compte"
			"account_login":
				## v6.28 : verification d un couple nom / mot de passe (module netkit).
				var ac2_nom: String = String(args.get("nom", ""))
				var ac2_mdp: String = String(args.get("motdepasse", ""))
				if ac2_nom == "" or ac2_mdp == "":
					return "ERROR: account_login exige nom= motdepasse="
				var ac2_path: String = "res://addons/mandelkrafter/ai/net/account_store.gd"
				if not ResourceLoader.exists(ac2_path):
					return "ERROR: module accountkit absent (executez build_mandelkraft_accountkit.ps1)."
				var ac2_mod: RefCounted = load(ac2_path).new()
				if bool(ac2_mod.call("verify", ac2_nom, ac2_mdp)):
					return "OK: couple accepte pour " + ac2_nom
				return "ERROR: compte inconnu ou mot de passe refuse"
			"notify_send":
				## v6.29 : notification priorisee de l agent (module notifykit).
				var nt_titre: String = String(args.get("titre", ""))
				if nt_titre == "":
					return "ERROR: notify_send exige titre="
				var nt_path: String = "res://addons/mandelkrafter/ai/core/notification_center.gd"
				if not ResourceLoader.exists(nt_path):
					return "ERROR: module notifykit absent (executez build_mandelkraft_notifykit.ps1)."
				var nt_mod: RefCounted = load(nt_path).new()
				var nt_detail: String = String(args.get("detail", ""))
				if nt_detail == "" and call != null and String(call.get("block", "")) != "":
					nt_detail = String(call.get("block", ""))
				var nt_r: Dictionary = nt_mod.call("notify", nt_titre, nt_detail, String(args.get("priorite", "info")), String(args.get("categorie", "agent")))
				if not bool(nt_r.get("ok", false)):
					return "ERROR: " + String(nt_r.get("error", ""))
				return "OK: notification #" + str(int(nt_r.get("id", 0))) + " emise (" + String(nt_r.get("priorite", "")) + ") ; non lues : " + str(int(nt_mod.call("non_lues"))) + " ; TOOL notify_list pour lister"
			"notify_list":
				## v6.29 : liste des notifications (module notifykit).
				var nt2_path: String = "res://addons/mandelkrafter/ai/core/notification_center.gd"
				if not ResourceLoader.exists(nt2_path):
					return "ERROR: module notifykit absent (executez build_mandelkraft_notifykit.ps1)."
				var nt2_mod: RefCounted = load(nt2_path).new()
				var nt2_list: Array = nt2_mod.call("list", String(args.get("categorie", "")), String(args.get("priorite", "")), String(args.get("lues", "")) == "1")
				if nt2_list.is_empty():
					return "OK: aucune notification pour ces filtres ; " + String(nt2_mod.call("report"))
				var nt2_txt: Array = []
				for n in nt2_list:
					var nd: Dictionary = n
					nt2_txt.append("#" + str(int(nd.get("id", 0))) + " [" + String(nd.get("priorite", "")) + "] " + String(nd.get("titre", "")) + (String(nd.get("detail", "")) if String(nd.get("detail", "")) != "" else ""))
				return "OK: " + str(nt2_list.size()) + " notification(s) ; " + " | ".join(nt2_txt)
			"keybind_set":
				## v6.29 : raccourci clavier reassignable (module themekit).
				var kb_action: String = String(args.get("action", ""))
				var kb_racc: String = String(args.get("raccourci", ""))
				if kb_action == "" or kb_racc == "":
					return "ERROR: keybind_set exige action= raccourci= (ex : raccourci=Ctrl+Alt+P)"
				var kb_path: String = "res://addons/mandelkrafter/ai/ui/shortcut_hub.gd"
				if not ResourceLoader.exists(kb_path):
					return "ERROR: module themekit absent (executez build_mandelkraft_themekit.ps1)."
				var kb_mod: RefCounted = load(kb_path).new()
				var kb_r: Dictionary = kb_mod.call("bind", kb_action, kb_racc)
				if not bool(kb_r.get("ok", false)):
					return "ERROR: " + String(kb_r.get("error", ""))
				return "OK: " + kb_action + " = " + String(kb_r.get("raccourci", "")) + " ; TOOL keybind_list pour tout lister"
			"keybind_list":
				## v6.29 : liste des raccourcis clavier (module themekit).
				var kb2_path: String = "res://addons/mandelkrafter/ai/ui/shortcut_hub.gd"
				if not ResourceLoader.exists(kb2_path):
					return "ERROR: module themekit absent (executez build_mandelkraft_themekit.ps1)."
				var kb2_mod: RefCounted = load(kb2_path).new()
				return "OK: " + String(kb2_mod.call("report"))
			"fmt_source":
				## v6.30 : formattage GDScript avant ecriture (module fmtkit).
				var fm_path: String = "res://addons/mandelkrafter/ai/tools/gd_formatter.gd"
				if not ResourceLoader.exists(fm_path):
					return "ERROR: module fmtkit absent (executez build_mandelkraft_fmtkit.ps1)."
				var fm_mod: RefCounted = load(fm_path).new()
				var fm_source: String = String(args.get("texte", ""))
				var fm_chemin: String = String(args.get("chemin", "")).strip_edges()
				var fm_r: Dictionary = {}
				if fm_chemin != "":
					fm_r = fm_mod.call("format_file", fm_chemin)
				elif String(call.get("block", "")) != "":
					fm_r = fm_mod.call("format_source", String(call.get("block", "")))
				else:
					return "ERROR: fmt_source exige chemin= ou un bloc de source"
				if not bool(fm_r.get("ok", false)):
					return "ERROR: " + String(fm_r.get("error", ""))
				if fm_chemin != "":
					return "OK: " + String(fm_mod.call("report", fm_r))
				return "OK: source formatee\n" + String(fm_r.get("texte", ""))
			"docgen_generate":
				## v6.30 : documentation markdown de reference (module docgenkit).
				var dg_racine: String = String(args.get("racine", "")).strip_edges()
				if dg_racine == "":
					return "ERROR: docgen_generate exige racine= (ex : res://addons/mandelkrafter)"
				var dg_path: String = "res://addons/mandelkrafter/ai/tools/doc_gen.gd"
				if not ResourceLoader.exists(dg_path):
					return "ERROR: module docgenkit absent (executez build_mandelkraft_docgenkit.ps1)."
				var dg_mod: RefCounted = load(dg_path).new()
				var dg_r: Dictionary = dg_mod.call("generate", dg_racine, String(args.get("sortie", "")))
				if not bool(dg_r.get("ok", false)):
					return "ERROR: " + String(dg_r.get("error", ""))
				return "OK: " + String(dg_mod.call("report", dg_r))
			"clip_push":
				## v6.30 : presse-papiers partage editeur / agent (module clipkit).
				var cl_texte: String = String(args.get("texte", ""))
				if cl_texte == "" and String(call.get("block", "")) != "":
					cl_texte = String(call.get("block", ""))
				if cl_texte == "":
					return "ERROR: clip_push exige un bloc ou texte="
				var cl_path: String = "res://addons/mandelkrafter/ai/core/clipboard_store.gd"
				if not ResourceLoader.exists(cl_path):
					return "ERROR: module clipkit absent (executez build_mandelkraft_clipkit.ps1)."
				var cl_mod: RefCounted = load(cl_path).new()
				var cl_r: Dictionary = cl_mod.call("push", cl_texte)
				if not bool(cl_r.get("ok", false)):
					return "ERROR: " + String(cl_r.get("error", ""))
				return "OK: bloc #" + str(int(cl_r.get("id", 0))) + " ajoute" + (" (doublon consecutif fusionne)" if bool(cl_r.get("doublon", false)) else "") + " ; TOOL clip_list pour lister"
			"clip_list":
				## v6.30 : liste du presse-papiers partage (module clipkit).
				var cl2_path: String = "res://addons/mandelkrafter/ai/core/clipboard_store.gd"
				if not ResourceLoader.exists(cl2_path):
					return "ERROR: module clipkit absent (executez build_mandelkraft_clipkit.ps1)."
				var cl2_mod: RefCounted = load(cl2_path).new()
				var cl2_items: Array = cl2_mod.call("search", String(args.get("mot", "")))
				if cl2_items.is_empty():
					return "OK: presse-papiers vide pour ce filtre ; " + String(cl2_mod.call("report"))
				var cl2_txt: Array = []
				for e in cl2_items:
					var ed: Dictionary = e
					cl2_txt.append("#" + str(int(ed.get("id", 0))) + " " + String(ed.get("texte", "")).substr(0, 120))
				return "OK: " + str(cl2_items.size()) + " bloc(s) ; " + " | ".join(cl2_txt)
			"changelog_add":
				## v6.31 : journal des livraisons (module journalkit, fusionne v6.39).
				var cg_version: String = String(args.get("version", ""))
				var cg_titre: String = String(args.get("titre", ""))
				var cg_detail: String = String(call.get("block", ""))
				if cg_version == "" or cg_titre == "":
					return "ERROR: changelog_add exige version= titre= (detail en bloc optionnel)"
				var cg_path: String = "res://addons/mandelkrafter/ai/core/changelog_store.gd"
				if not ResourceLoader.exists(cg_path):
					return "ERROR: module journalkit absent (executez build_mandelkraft_journalkit.ps1, fusion v6.39)."
				var cg_mod: RefCounted = load(cg_path).new()
				var cg_r: Dictionary = cg_mod.call("add_entry", cg_version, cg_titre, cg_detail)
				if not bool(cg_r.get("ok", false)):
					return "ERROR: " + String(cg_r.get("error", ""))
				var cg_s: Dictionary = cg_mod.call("save")
				if not bool(cg_s.get("ok", false)):
					return "ERROR: " + String(cg_s.get("error", ""))
				return "OK: entree journal ajoutee (" + cg_version + ") ; TOOL changelog_list pour lister"
			"changelog_list":
				## v6.31 : liste du journal des livraisons (module journalkit, fusionne v6.39).
				var cg2_path: String = "res://addons/mandelkrafter/ai/core/changelog_store.gd"
				if not ResourceLoader.exists(cg2_path):
					return "ERROR: module journalkit absent (executez build_mandelkraft_journalkit.ps1, fusion v6.39)."
				var cg2_mod: RefCounted = load(cg2_path).new()
				cg2_mod.call("load")
				var cg2_items: Array = cg2_mod.call("list", String(args.get("version", "")))
				if cg2_items.is_empty():
					return "OK: journal vide pour ce filtre ; " + String(cg2_mod.call("report"))
				var cg2_txt: Array = []
				var cg2_n: int = 0
				for e in cg2_items:
					if cg2_n >= 10:
						break
					var ed: Dictionary = e
					cg2_txt.append("[" + String(ed.get("version", "")) + "] " + String(ed.get("date", "")) + " " + String(ed.get("titre", "")))
					cg2_n += 1
				return "OK: " + str(cg2_items.size()) + " entree(s) (10 premieres) ; " + " | ".join(cg2_txt)
			"mermaid_export":
				## v6.31 : export mermaid pur (module mermaidkit).
				var me_bloc: String = String(call.get("block", ""))
				if me_bloc == "":
					me_bloc = String(args.get("bilan", ""))
				if me_bloc == "":
					return "ERROR: mermaid_export exige un bloc json (bilan ou graphe noeuds/aretes)"
				var me_path: String = "res://addons/mandelkrafter/ai/tools/mermaid_export.gd"
				if not ResourceLoader.exists(me_path):
					return "ERROR: module mermaidkit absent (executez build_mandelkraft_docgenkit.ps1)."
				var me_mod: RefCounted = load(me_path).new()
				var me_data: Variant = JSON.parse_string(me_bloc)
				var me_r: Dictionary = {"ok": false, "error": "bloc json illisible", "mermaid": ""}
				if me_data is Dictionary and (me_data as Dictionary).has("noeuds") and (me_data as Dictionary).has("aretes"):
					me_r = me_mod.call("from_edges", (me_data as Dictionary).get("noeuds"), (me_data as Dictionary).get("aretes"))
				elif me_data is Dictionary and (me_data as Dictionary).has("total"):
					me_r = me_mod.call("from_bilan", me_data)
				else:
					me_r = me_mod.call("graph_from_json", me_bloc)
				if not bool(me_r.get("ok", false)):
					return "ERROR: " + String(me_r.get("error", ""))
				return "OK: mermaid genere ; " + String(me_r.get("mermaid", ""))
			"backoff_plan":
				## v6.31 : plan de replis exponentiels (module routerkit).
				var bk_essais: int = int(String(args.get("essais", "6")))
				if bk_essais <= 0:
					return "ERROR: backoff_plan exige essais=<entier> (1 a 32)"
				var bk_delai: int = int(String(args.get("delai", "500")))
				var bk_plafond: int = int(String(args.get("plafond", "30000")))
				var bk_path: String = "res://addons/mandelkrafter/ai/net/backoff_policy.gd"
				if not ResourceLoader.exists(bk_path):
					return "ERROR: module routerkit absent (executez build_mandelkraft_routerkit.ps1)."
				var bk_mod: RefCounted = load(bk_path).new()
				var bk_plan: Array = bk_mod.call("plan", bk_essais, bk_delai, bk_plafond)
				var bk_txt: Array = []
				for d in bk_plan:
					bk_txt.append(str(int(d)))
				return "OK: " + String(bk_mod.call("report", bk_essais, bk_delai, bk_plafond)) + " ; delais ms : " + ", ".join(bk_txt)
			"backup_now":
				## v6.35 : snapshot horodate avec rotation (module backupkit).
				var bn_dossier: String = String(args.get("dossier", "res://"))
				var bn_nom: String = String(args.get("nom", "mandelkrafter"))
				var bn_path: String = "res://addons/mandelkrafter/ai/tools/backup_rotator.gd"
				if not ResourceLoader.exists(bn_path):
					return "ERROR: module backupkit absent (executez build_mandelkraft_backupkit.ps1)."
				var bn_mod: RefCounted = load(bn_path).new()
				var bn_r: Dictionary = bn_mod.call("snapshot", bn_dossier, bn_nom)
				if not bool(bn_r.get("ok", false)):
					return "ERROR: " + String(bn_r.get("error", ""))
				return "OK: snapshot " + String(bn_r.get("stamp", "")) + " (" + str(int(bn_r.get("fichiers", 0))) + " fichiers) ; liste via TOOL backup_list"
			"backup_list":
				## v6.35 : liste des sauvegardes horodatees d un nom (module backupkit).
				var bl_nom: String = String(args.get("nom", "mandelkrafter"))
				var bl_path: String = "res://addons/mandelkrafter/ai/tools/backup_rotator.gd"
				if not ResourceLoader.exists(bl_path):
					return "ERROR: module backupkit absent (executez build_mandelkraft_backupkit.ps1)."
				var bl_mod: RefCounted = load(bl_path).new()
				var bl_liste: Array = bl_mod.call("list", bl_nom)
				if bl_liste.is_empty():
					return "OK: aucune sauvegarde pour " + bl_nom
				return "OK: sauvegardes de " + bl_nom + " : " + ", ".join(PackedStringArray(bl_liste))
			"backup_restore":
				## v6.35 : restauration d un snapshot (module backupkit).
				var br_nom: String = String(args.get("nom", "mandelkrafter"))
				var br_stamp: String = String(args.get("stamp", ""))
				var br_dest: String = String(args.get("dest", "res://"))
				var br_path: String = "res://addons/mandelkrafter/ai/tools/backup_rotator.gd"
				if br_stamp == "":
					return "ERROR: backup_restore exige stamp=<horodatage> (voir TOOL backup_list)"
				if not ResourceLoader.exists(br_path):
					return "ERROR: module backupkit absent (executez build_mandelkraft_backupkit.ps1)."
				var br_mod: RefCounted = load(br_path).new()
				var br_r: Dictionary = br_mod.call("restore", br_nom, br_stamp, br_dest)
				if not bool(br_r.get("ok", false)):
					return "ERROR: " + String(br_r.get("error", ""))
				return "OK: snapshot " + br_stamp + " restaure vers " + br_dest
			"dir_diff":
				## v6.35 : comparaison de deux arborescences (module dirkit).
				var dd_a: String = String(args.get("a", ""))
				var dd_b: String = String(args.get("b", ""))
				var dd_path: String = "res://addons/mandelkrafter/ai/tools/dir_compare.gd"
				if dd_a == "" or dd_b == "":
					return "ERROR: dir_diff exige a=<chemin> b=<chemin>"
				if not ResourceLoader.exists(dd_path):
					return "ERROR: module dirkit absent (executez build_mandelkraft_dirkit.ps1)."
				var dd_mod: RefCounted = load(dd_path).new()
				var dd_res: Dictionary = dd_mod.call("compare", dd_a, dd_b)
				if not bool(dd_res.get("ok", false)):
					return "ERROR: " + String(dd_res.get("error", ""))
				return "OK: " + String(dd_mod.call("report", dd_res))
			"journal_add":
				## v6.35 : entree de journal horodatee avec tags (module journalkit).
				var ja_texte: String = String(args.get("texte", ""))
				var ja_tags: String = String(args.get("tags", ""))
				var ja_path: String = "res://addons/mandelkrafter/ai/core/journal_store.gd"
				if ja_texte == "":
					return "ERROR: journal_add exige texte=<texte> [tags=tag1,tag2]"
				if not ResourceLoader.exists(ja_path):
					return "ERROR: module journalkit absent (executez build_mandelkraft_journalkit.ps1)."
				var ja_mod: RefCounted = load(ja_path).new()
				var ja_r: Dictionary = ja_mod.call("add", ja_texte, ja_tags)
				if not bool(ja_r.get("ok", false)):
					return "ERROR: " + String(ja_r.get("error", ""))
				return "OK: entree #" + str(int(ja_r.get("id", 0))) + " journalisee ; liste via TOOL journal_list"
			"journal_list":
				## v6.35 : liste des dernieres entrees du journal (module journalkit).
				var jl_n: int = int(String(args.get("n", "20")))
				var jl_path: String = "res://addons/mandelkrafter/ai/core/journal_store.gd"
				if not ResourceLoader.exists(jl_path):
					return "ERROR: module journalkit absent (executez build_mandelkraft_journalkit.ps1)."
				var jl_mod: RefCounted = load(jl_path).new()
				var jl_liste: Array = jl_mod.call("list", jl_n)
				if jl_liste.is_empty():
					return "OK: journal vide"
				var jl_txt: Array = []
				for entree in jl_liste:
					var jl_e: Dictionary = entree
					jl_txt.append("#" + str(int(jl_e.get("id", 0))) + " " + String(jl_e.get("texte", "")).substr(0, 80))
				return "OK: " + str(jl_liste.size()) + " entrees : " + " | ".join(PackedStringArray(jl_txt))
			"stat_record":
				## v6.35 : enregistrement d une mesure (module statkit).
				var sr_cle: String = String(args.get("cle", ""))
				var sr_val: float = float(String(args.get("valeur", "0")))
				var sr_path: String = "res://addons/mandelkrafter/ai/tools/stat_aggregator.gd"
				if sr_cle == "":
					return "ERROR: stat_record exige cle=<nom> valeur=<nombre>"
				if not ResourceLoader.exists(sr_path):
					return "ERROR: module statkit absent (executez build_mandelkraft_statkit.ps1)."
				var sr_mod: RefCounted = load(sr_path).new()
				var sr_r: Dictionary = sr_mod.call("record", sr_cle, sr_val)
				if not bool(sr_r.get("ok", false)):
					return "ERROR: " + String(sr_r.get("error", ""))
				return "OK: mesure " + sr_cle + " = " + str(sr_val) + " ; rapport via TOOL stat_report cle=" + sr_cle
			"stat_report":
				## v6.35 : resume statistique (min, max, moyenne, percentiles) (module statkit).
				var sp_cle: String = String(args.get("cle", ""))
				var sp_path: String = "res://addons/mandelkrafter/ai/tools/stat_aggregator.gd"
				if not ResourceLoader.exists(sp_path):
					return "ERROR: module statkit absent (executez build_mandelkraft_statkit.ps1)."
				var sp_mod: RefCounted = load(sp_path).new()
				return "OK: " + String(sp_mod.call("report", sp_cle))
			"tpl_render":
				## v6.35 : rendu d un gabarit a variables (module templatekit).
				var tr_nom: String = String(args.get("nom", ""))
				var tr_vars: String = String(args.get("vars", ""))
				var tr_path: String = "res://addons/mandelkrafter/ai/tools/template_store.gd"
				if tr_nom == "":
					return "ERROR: tpl_render exige nom=<gabarit> [vars=cle1=val1;cle2=val2]"
				if not ResourceLoader.exists(tr_path):
					return "ERROR: module templatekit absent (executez build_mandelkraft_templatekit.ps1)."
				var tr_mod: RefCounted = load(tr_path).new()
				var tr_dico: Dictionary = {}
				if tr_vars != "":
					for paire in tr_vars.split(";", false):
						var tr_kv: PackedStringArray = String(paire).split("=", true, 1)
						if tr_kv.size() == 2:
							tr_dico[tr_kv[0]] = tr_kv[1]
				var tr_r: Dictionary = tr_mod.call("render", tr_nom, tr_dico)
				if not bool(tr_r.get("ok", false)):
					return "ERROR: " + String(tr_r.get("error", ""))
				return "OK: rendu de " + tr_nom + " :\\n" + String(tr_r.get("texte", ""))
			"tpl_list":
				## v6.35 : liste des gabarits disponibles (module templatekit).
				var tl_path: String = "res://addons/mandelkrafter/ai/tools/template_store.gd"
				if not ResourceLoader.exists(tl_path):
					return "ERROR: module templatekit absent (executez build_mandelkraft_templatekit.ps1)."
				var tl_mod: RefCounted = load(tl_path).new()
				var tl_liste: Array = tl_mod.call("list")
				if tl_liste.is_empty():
					return "OK: aucun gabarit (ajoutez-en via le module templatekit)"
				return "OK: gabarits : " + ", ".join(PackedStringArray(tl_liste))
			"grep_search":
				## v6.36 : recherche regex multi-fichiers (module grepkit).
				var gr_motif: String = String(args.get("motif", ""))
				var gr_dossier: String = String(args.get("dossier", "res://"))
				var gr_casse: bool = String(args.get("casse", "0")) == "1"
				var gr_path: String = "res://addons/mandelkrafter/ai/tools/grep_engine.gd"
				if gr_motif == "":
					return "ERROR: grep_search exige motif=<regex> [dossier=<chemin>] [casse=0|1]"
				if not ResourceLoader.exists(gr_path):
					return "ERROR: module grepkit absent (executez build_mandelkraft_grepkit.ps1)."
				var gr_mod: RefCounted = load(gr_path).new()
				var gr_r: Dictionary = gr_mod.call("search", gr_motif, gr_dossier, gr_casse)
				if not bool(gr_r.get("ok", false)):
					return "ERROR: " + String(gr_r.get("error", ""))
				return "OK: " + String(gr_mod.call("report", gr_r))
			"todo_scan":
				## v6.36 : marqueurs TODO / FIXME / NOTE / HACK / XXX (module todokit).
				var td_dossier: String = String(args.get("dossier", "res://"))
				var td_marque: String = String(args.get("marque", ""))
				var td_path: String = "res://addons/mandelkrafter/ai/tools/todo_scanner.gd"
				if not ResourceLoader.exists(td_path):
					return "ERROR: module todokit absent (executez build_mandelkraft_todokit.ps1)."
				var td_mod: RefCounted = load(td_path).new()
				var td_r: Dictionary = td_mod.call("scan", td_dossier, td_marque)
				if not bool(td_r.get("ok", false)):
					return "ERROR: " + String(td_r.get("error", ""))
				return "OK: " + String(td_mod.call("report", td_r))
			"loc_count":
				## v6.36 : statistiques de lignes de code par extension (module loccountkit).
				var lc_dossier: String = String(args.get("dossier", "res://"))
				var lc_path: String = "res://addons/mandelkrafter/ai/tools/loc_counter.gd"
				if not ResourceLoader.exists(lc_path):
					return "ERROR: module loccountkit absent (executez build_mandelkraft_loccountkit.ps1)."
				var lc_mod: RefCounted = load(lc_path).new()
				var lc_r: Dictionary = lc_mod.call("count", lc_dossier)
				if not bool(lc_r.get("ok", false)):
					return "ERROR: " + String(lc_r.get("error", ""))
				return "OK: " + String(lc_mod.call("report", lc_r))
			"quick_find":
				## v6.36 : ouverture rapide par fragment de nom (module quickopenkit).
				var qk_fragment: String = String(args.get("fragment", ""))
				var qk_dossier: String = String(args.get("dossier", "res://"))
				var qk_path: String = "res://addons/mandelkrafter/ai/tools/quick_open.gd"
				if qk_fragment == "":
					return "ERROR: quick_find exige fragment=<texte> [dossier=<chemin>]"
				if not ResourceLoader.exists(qk_path):
					return "ERROR: module quickopenkit absent (executez build_mandelkraft_quickopenkit.ps1)."
				var qk_mod: RefCounted = load(qk_path).new()
				var qk_ix: Dictionary = qk_mod.call("index", qk_dossier)
				if not bool(qk_ix.get("ok", false)):
					return "ERROR: " + String(qk_ix.get("error", ""))
				var qk_r: Dictionary = qk_mod.call("find", qk_fragment)
				if not bool(qk_r.get("ok", false)):
					return "ERROR: " + String(qk_r.get("error", ""))
				return "OK: " + String(qk_mod.call("report", qk_r))
			"alias_set":
				## v6.36 : definition d un alias de commande (module aliaskit).
				var as_nom: String = String(args.get("nom", ""))
				var as_exp: String = String(args.get("expansion", ""))
				var as_path: String = "res://addons/mandelkrafter/ai/core/alias_store.gd"
				if as_nom == "" or as_exp == "":
					return "ERROR: alias_set exige nom=<nom> expansion=<commande>"
				if not ResourceLoader.exists(as_path):
					return "ERROR: module aliaskit absent (executez build_mandelkraft_aliaskit.ps1)."
				var as_mod: RefCounted = load(as_path).new()
				var as_r: Dictionary = as_mod.call("set_alias", as_nom, as_exp)
				if not bool(as_r.get("ok", false)):
					return "ERROR: " + String(as_r.get("error", ""))
				return "OK: alias " + as_nom + " -> " + as_exp + " ; liste via TOOL alias_list"
			"alias_list":
				## v6.36 : liste des alias de commandes (module aliaskit).
				var as2_path: String = "res://addons/mandelkrafter/ai/core/alias_store.gd"
				if not ResourceLoader.exists(as2_path):
					return "ERROR: module aliaskit absent (executez build_mandelkraft_aliaskit.ps1)."
				var as2_mod: RefCounted = load(as2_path).new()
				return "OK: " + String(as2_mod.call("report"))
			"recent_list":
				## v6.37 : fichiers recemment ouverts (module historykit, fusionne v6.39).
				var rc_path: String = "res://addons/mandelkrafter/ai/core/recent_files.gd"
				if not ResourceLoader.exists(rc_path):
					return "ERROR: module historykit absent (executez build_mandelkraft_historykit.ps1, fusion v6.39)."
				var rc_mod: RefCounted = load(rc_path).new()
				rc_mod.call("load_store")
				return "OK: " + String(rc_mod.call("report"))
			"calc_eval":
				## v6.37 : evaluation arithmetique sure (module calcit).
				var cc_expr: String = String(args.get("expr", ""))
				var cc_path: String = "res://addons/mandelkrafter/ai/tools/calc_tool.gd"
				if cc_expr == "":
					return "ERROR: calc_eval exige expr=<expression>"
				if not ResourceLoader.exists(cc_path):
					return "ERROR: module calcit absent (executez build_mandelkraft_calcit.ps1)."
				var cc_mod: RefCounted = load(cc_path).new()
				var cc_r: Dictionary = cc_mod.call("evaluate", cc_expr)
				if not bool(cc_r.get("ok", false)):
					return "ERROR: " + String(cc_r.get("error", ""))
				return "OK: " + String(cc_mod.call("report", cc_r))
			"json_get":
				## v6.37 : lecture pointee d un fichier JSON (module jsonpathkit).
				var jp_fichier: String = String(args.get("fichier", ""))
				var jp_chemin: String = String(args.get("chemin", ""))
				var jp_path: String = "res://addons/mandelkrafter/ai/tools/json_path.gd"
				if jp_fichier == "" or jp_chemin == "":
					return "ERROR: json_get exige fichier=<chemin> chemin=<a.b.0.c>"
				if not ResourceLoader.exists(jp_path):
					return "ERROR: module jsonpathkit absent (executez build_mandelkraft_jsonpathkit.ps1)."

				var jp_mod: RefCounted = load(jp_path).new()
				var jp_p: Dictionary = jp_mod.call("parse", jp_fichier)
				if not bool(jp_p.get("ok", false)):
					return "ERROR: " + String(jp_p.get("error", ""))
				var jp_r: Dictionary = jp_mod.call("get_valeur", jp_p.get("data"), jp_chemin)
				if not bool(jp_r.get("ok", false)):
					return "ERROR: " + String(jp_r.get("error", ""))
				return "OK: " + String(jp_mod.call("report", jp_r))
			"b64_encode":
				## v6.37 : encodage base64 (module cryptkit, fusionne v6.39).
				var b6_texte: String = String(args.get("texte", ""))
				var b6_path: String = "res://addons/mandelkrafter/ai/tools/b64_tool.gd"
				if b6_texte == "":
					return "ERROR: b64_encode exige texte=<texte> (ou un bloc)"
				if not ResourceLoader.exists(b6_path):
					return "ERROR: module cryptkit absent (executez build_mandelkraft_cryptkit.ps1, fusion v6.39)."
				var b6_mod: RefCounted = load(b6_path).new()
				var b6_r: Dictionary = b6_mod.call("encode_texte", b6_texte)
				if not bool(b6_r.get("ok", false)):
					return "ERROR: " + String(b6_r.get("error", ""))
				return "OK: " + String(b6_mod.call("report", b6_r, "encode"))
			"b64_decode":
				## v6.37 : decodage base64 (module cryptkit, fusionne v6.39).
				var b62_texte: String = String(args.get("texte", ""))
				var b62_path: String = "res://addons/mandelkrafter/ai/tools/b64_tool.gd"
				if b62_texte == "":
					return "ERROR: b64_decode exige texte=<base64> (ou un bloc)"
				if not ResourceLoader.exists(b62_path):
					return "ERROR: module cryptkit absent (executez build_mandelkraft_cryptkit.ps1, fusion v6.39)."
				var b62_mod: RefCounted = load(b62_path).new()
				var b62_r: Dictionary = b62_mod.call("decode_texte", b62_texte)
				if not bool(b62_r.get("ok", false)):
					return "ERROR: " + String(b62_r.get("error", ""))
				return "OK: " + String(b62_mod.call("report", b62_r, "decode"))
			"time_report":
				## v6.37 : temps passe par tache (module schedkit, fusionne v6.39).
				var tt_path: String = "res://addons/mandelkrafter/ai/core/time_tracker.gd"
				if not ResourceLoader.exists(tt_path):
					return "ERROR: module schedkit absent (executez build_mandelkraft_schedkit.ps1, fusion v6.39)."
				var tt_mod: RefCounted = load(tt_path).new()
				tt_mod.call("load_store")
				return "OK: " + String(tt_mod.call("report"))
			"color_contrast":
				## v6.38 : contraste et lisibilite de couleurs (module colorkit).
				var cl_a: String = String(args.get("hex_a", ""))
				var cl_b: String = String(args.get("hex_b", ""))
				var cl_path: String = "res://addons/mandelkrafter/ai/tools/color_tool.gd"
				if cl_a == "" or cl_b == "":
					return "ERROR: color_contrast exige hex_a=<hex> hex_b=<hex>"
				if not ResourceLoader.exists(cl_path):
					return "ERROR: module colorkit absent (executez build_mandelkraft_colorkit.ps1)."
				var cl_mod: RefCounted = load(cl_path).new()
				return "OK: " + String(cl_mod.call("report", cl_a, cl_b))
			"pass_gen":
				## v6.38 : jeton deterministe par graine (module passkit).
				var pg_graine: int = int(args.get("graine", 0))
				var pg_long: int = int(args.get("longueur", 16))
				var pg_path: String = "res://addons/mandelkrafter/ai/tools/pass_gen.gd"
				if not ResourceLoader.exists(pg_path):
					return "ERROR: module passkit absent (executez build_mandelkraft_passkit.ps1)."
				var pg_mod: RefCounted = load(pg_path).new()
				var pg_r: Dictionary = pg_mod.call("generate", pg_graine, pg_long, String(args.get("minuscules", "1")) != "0", String(args.get("majuscules", "1")) != "0", String(args.get("chiffres", "1")) != "0", String(args.get("symboles", "0")) == "1", String(args.get("sans_ambigus", "1")) != "0")
				if not bool(pg_r.get("ok", false)):
					return "ERROR: " + String(pg_r.get("error", ""))
				return "OK: " + String(pg_mod.call("report", pg_r))
			"unit_conv":
				## v6.38 : conversion d unites (module unitconvkit).
				var uc_val: float = float(args.get("valeur", 0.0))
				var uc_de: String = String(args.get("de", ""))
				var uc_vers: String = String(args.get("vers", ""))
				var uc_dom: String = String(args.get("domaine", "octets"))
				var uc_path: String = "res://addons/mandelkrafter/ai/tools/unit_conv.gd"
				if uc_de == "" or uc_vers == "":
					return "ERROR: unit_conv exige valeur=<float> de=<unite> vers=<unite> [domaine=octets|durees]"
				if not ResourceLoader.exists(uc_path):
					return "ERROR: module unitconvkit absent (executez build_mandelkraft_unitconvkit.ps1)."
				var uc_mod: RefCounted = load(uc_path).new()
				var uc_r: Dictionary = uc_mod.call("convert", uc_val, uc_de, uc_vers, uc_dom)
				if not bool(uc_r.get("ok", false)):
					return "ERROR: " + String(uc_r.get("error", ""))
				return "OK: " + String(uc_mod.call("report", uc_r, uc_de, uc_vers))
			"word_count":
				## v6.38 : comptage de texte (module wordcountkit).
				var wc_fic: String = String(args.get("fichier", ""))
				var wc_path: String = "res://addons/mandelkrafter/ai/tools/word_count.gd"
				if wc_fic == "":
					return "ERROR: word_count exige fichier=<chemin>"
				if not ResourceLoader.exists(wc_path):
					return "ERROR: module wordcountkit absent (executez build_mandelkraft_wordcountkit.ps1)."
				var wc_mod: RefCounted = load(wc_path).new()
				var wc_r: Dictionary = wc_mod.call("count_fichier", wc_fic)
				if not bool(wc_r.get("ok", false)):
					return "ERROR: " + String(wc_r.get("error", ""))
				return "OK: " + String(wc_mod.call("report", wc_r))
			"slugify":
				## v6.38 : slug sur pour noms de fichiers (module slugkit).
				var sl_txt: String = String(args.get("texte", ""))
				var sl_max: int = int(args.get("max_len", 64))
				var sl_sep: String = String(args.get("sep", "-"))
				var sl_path: String = "res://addons/mandelkrafter/ai/tools/slug_tool.gd"
				if sl_txt == "":
					return "ERROR: slugify exige texte=<texte>"
				if not ResourceLoader.exists(sl_path):
					return "ERROR: module slugkit absent (executez build_mandelkraft_slugkit.ps1)."
				var sl_mod: RefCounted = load(sl_path).new()
				var sl_r: Dictionary = sl_mod.call("slugify", sl_txt, sl_max, sl_sep)
				if not bool(sl_r.get("ok", false)):
					return "ERROR: " + String(sl_r.get("error", ""))
				return "OK: " + String(sl_mod.call("report", sl_r))
			"rand_gen":
				## v6.39 : aleatoire deterministe par graine (module randkit).
				var rd_graine: int = int(args.get("graine", 0))
				var rd_path: String = "res://addons/mandelkrafter/ai/tools/rand_tool.gd"
				if not ResourceLoader.exists(rd_path):
					return "ERROR: module hexkit absent (executez build_mandelkraft_hexkit.ps1, qui genere aussi rand_tool)."
				var rd_mod: RefCounted = load(rd_path).new()
				var rd_choix: String = String(args.get("choix", ""))
				if rd_choix != "":
					var rd_liste: PackedStringArray = rd_choix.split(",")
					var rd_r: Dictionary = rd_mod.call("choix", rd_graine, rd_liste)
					if not bool(rd_r.get("ok", false)):
						return "ERROR: " + String(rd_r.get("error", ""))
					return "OK: " + String(rd_mod.call("report", rd_r))
				if String(args.get("melange", "0")) == "1":
					var rd_liste2: PackedStringArray = String(args.get("liste", "")).split(",")
					var rd_m: Array = rd_mod.call("melange", rd_graine, rd_liste2)
					return "OK: rand : " + str(rd_m)
				var rd_mini: int = int(args.get("mini", 0))
				var rd_maxi: int = int(args.get("maxi", 100))
				var rd_r2: Dictionary = rd_mod.call("int_borne", rd_graine, rd_mini, rd_maxi)
				if not bool(rd_r2.get("ok", false)):
					return "ERROR: " + String(rd_r2.get("error", ""))
				return "OK: " + String(rd_mod.call("report", rd_r2))
			"hex_dump":
				## v6.39 : dump hexadecimal (module hexkit).
				var hx_txt: String = String(args.get("texte", ""))
				var hx_largeur: int = int(args.get("largeur", 16))
				var hx_path: String = "res://addons/mandelkrafter/ai/tools/hex_tool.gd"
				if hx_txt == "":
					return "ERROR: hex_dump exige texte=<texte>"
				if not ResourceLoader.exists(hx_path):
					return "ERROR: module hexkit absent (executez build_mandelkraft_hexkit.ps1)."
				var hx_mod: RefCounted = load(hx_path).new()
				var hx_r: Dictionary = hx_mod.call("dump_hex", hx_txt, hx_largeur)
				if not bool(hx_r.get("ok", false)):
					return "ERROR: " + String(hx_r.get("error", ""))
				return "OK: " + String(hx_mod.call("report", hx_r))
			"uuid_gen":
				## v6.39 : identifiants deterministes (module uuidkit).
				var uu_graine: int = int(args.get("graine", 0))
				var uu_lot: int = int(args.get("lot", 1))
				var uu_path: String = "res://addons/mandelkrafter/ai/tools/uuid_tool.gd"
				if not ResourceLoader.exists(uu_path):
					return "ERROR: module hexkit absent (executez build_mandelkraft_hexkit.ps1, qui genere aussi uuid_tool)."
				var uu_mod: RefCounted = load(uu_path).new()
				if uu_lot > 1:
					var uu_r: Dictionary = uu_mod.call("genere_lot", uu_graine, uu_lot)
					if not bool(uu_r.get("ok", false)):
						return "ERROR: " + String(uu_r.get("error", ""))
					return "OK: " + String(uu_mod.call("report", uu_r))
				return "OK: uuid : " + String(uu_mod.call("genere", uu_graine))
			"table_render":
				## v6.39 : tableaux texte (module tablekit).
				var tb_entetes: String = String(args.get("entetes", ""))
				var tb_lignes: String = String(args.get("bloc", ""))
				var tb_path: String = "res://addons/mandelkrafter/ai/tools/table_tool.gd"
				if tb_entetes == "" or tb_lignes == "":
					return "ERROR: table_render exige entetes=<a,b,c> et bloc=<lignes |>"
				if not ResourceLoader.exists(tb_path):
					return "ERROR: module tablekit absent (executez build_mandelkraft_tablekit.ps1)."
				var tb_mod: RefCounted = load(tb_path).new()
				var tb_cols: PackedStringArray = tb_entetes.split(",")
				var tb_rows: Array = []
				for ligne: String in tb_lignes.split("\n", false):
					tb_rows.append(ligne.split("|", false))
				var tb_r: Dictionary = tb_mod.call("render", tb_cols, tb_rows)
				if not bool(tb_r.get("ok", false)):
					return "ERROR: " + String(tb_r.get("error", ""))
				return "OK: " + String(tb_mod.call("report", tb_r))
			"semver_cmp":
				## v6.39 : comparaison de versions (module semverkit).
				var sv_a: String = String(args.get("a", ""))
				var sv_b: String = String(args.get("b", ""))
				var sv_path: String = "res://addons/mandelkrafter/ai/tools/semver_tool.gd"
				if sv_a == "" or sv_b == "":
					return "ERROR: semver_cmp exige a=<version> b=<version>"
				if not ResourceLoader.exists(sv_path):
					return "ERROR: module semverkit absent (executez build_mandelkraft_semverkit.ps1)."
				var sv_mod: RefCounted = load(sv_path).new()
				var sv_r: Dictionary = sv_mod.call("compare", sv_a, sv_b)
				if not bool(sv_r.get("ok", false)):
					return "ERROR: " + String(sv_r.get("error", ""))
				return "OK: " + sv_a + " " + String(sv_mod.call("report", sv_r)).replace("semver : comparaison ", "est ") + " a " + sv_b
			"md_render":
				## v6.40 : rendu markdown minimal (module markdownkit).
				var md_txt: String = String(args.get("texte", ""))
				var md_path: String = "res://addons/mandelkrafter/ai/tools/markdown_tool.gd"
				if md_txt == "":
					return "ERROR: md_render exige texte=<markdown>"
				if not ResourceLoader.exists(md_path):
					return "ERROR: module markdownkit absent (executez build_mandelkraft_markdownkit.ps1)."
				var md_mod: RefCounted = load(md_path).new()
				var md_r: Dictionary = md_mod.call("render", md_txt)
				if not bool(md_r.get("ok", false)):
					return "ERROR: " + String(md_r.get("error", ""))
				return "OK: " + String(md_mod.call("report", md_r)) + "\n" + String(md_r.get("out", ""))
			"path_norm":
				## v6.40 : normalisation de chemin (module pathkit).
				var pt_chemin: String = String(args.get("chemin", ""))
				var pt_base: String = String(args.get("base", "res://"))
				var pt_path: String = "res://addons/mandelkrafter/ai/tools/path_tool.gd"
				if pt_chemin == "":
					return "ERROR: path_norm exige chemin=<chemin>"
				if not ResourceLoader.exists(pt_path):
					return "ERROR: module pathkit absent (executez build_mandelkraft_pathkit.ps1)."
				var pt_mod: RefCounted = load(pt_path).new()
				var pt_r: Dictionary = pt_mod.call("norm", pt_chemin, pt_base)
				if not bool(pt_r.get("ok", false)):
					return "ERROR: " + String(pt_r.get("error", ""))
				return "OK: " + String(pt_mod.call("report", pt_r))
			"cron_next":
				## v6.40 : prochaines occurrences crontab (module cronkit).
				var cr_regle: String = String(args.get("regle", ""))
				var cr_nb: int = int(args.get("nb", 3))
				var cr_path: String = "res://addons/mandelkrafter/ai/tools/cron_tool.gd"
				if cr_regle == "":
					return "ERROR: cron_next exige regle=<min heure jour mois jsemaine>"
				if not ResourceLoader.exists(cr_path):
					return "ERROR: module cronkit absent (executez build_mandelkraft_cronkit.ps1)."
				var cr_mod: RefCounted = load(cr_path).new()
				var cr_r: Dictionary = cr_mod.call("prochaines", cr_regle, cr_nb)
				if not bool(cr_r.get("ok", false)):
					return "ERROR: " + String(cr_r.get("error", ""))
				return "OK: " + String(cr_mod.call("report", cr_r))
			"num_format":
				## v6.40 : formatage de nombres (module numkit).
				var nm_txt: String = String(args.get("nombre", ""))
				var nm_mode: String = String(args.get("mode", "milliers"))
				var nm_dec: int = int(args.get("dec", 2))
				var nm_path: String = "res://addons/mandelkrafter/ai/tools/num_tool.gd"
				if nm_txt == "":
					return "ERROR: num_format exige nombre=<nombre>"
				if not ResourceLoader.exists(nm_path):
					return "ERROR: module numkit absent (executez build_mandelkraft_numkit.ps1)."
				var nm_mod: RefCounted = load(nm_path).new()
				var nm_r: Dictionary = nm_mod.call("format", nm_txt, nm_mode, nm_dec)
				if not bool(nm_r.get("ok", false)):
					return "ERROR: " + String(nm_r.get("error", ""))
				return "OK: " + String(nm_mod.call("report", nm_r))
			"uniq_lines":
				## v6.40 : dedoublonnage de lignes (module uniqkit).
				var uq_txt: String = String(args.get("texte", "")).replace("\\n", "\n")
				var uq_casse: bool = String(args.get("casse", "0")) == "1"
				var uq_compte: bool = String(args.get("compte", "0")) == "1"
				var uq_tri: bool = String(args.get("tri", "0")) == "1"
				var uq_path: String = "res://addons/mandelkrafter/ai/tools/uniq_tool.gd"
				if uq_txt == "":
					return "ERROR: uniq_lines exige texte=<lignes separees par \n>"
				if not ResourceLoader.exists(uq_path):
					return "ERROR: module uniqkit absent (executez build_mandelkraft_uniqkit.ps1)."
				var uq_mod: RefCounted = load(uq_path).new()
				var uq_r: Dictionary = uq_mod.call("dedoublonne", uq_txt, uq_casse, uq_compte, uq_tri)
				if not bool(uq_r.get("ok", false)):
					return "ERROR: " + String(uq_r.get("error", ""))
				return "OK: " + String(uq_mod.call("report", uq_r)) + "\n" + str(uq_r.get("lignes", []))
			"help_query":
				## v6.41 : aide vivante (autoload HelpDoc, monolithe helpdockit).
				var hq_req: String = String(args.get("requete", ""))
				var hq_add: String = String(args.get("ajout", ""))
				var hq_cle: String = String(args.get("cle", ""))
				var hq_doc: Node = get_node_or_null("/root/HelpDoc")
				if hq_doc == null:
					return "ERROR: autoload HelpDoc absent (executez build_mandelkraft_helpdockit.ps1)."
				if hq_add == "1":
					if hq_cle == "" or hq_req == "":
						return "ERROR: help_query ajout=1 exige cle=<cle> et requete=<texte>"
					return "OK: " + String(hq_doc.call("ajouter", hq_cle, hq_req))
				if hq_req == "":
					return "OK: " + String(hq_doc.call("summary"))
				var hq_res: Array = hq_doc.call("chercher", hq_req, 5)
				if hq_res.is_empty():
					return "OK: aucune entree d aide pour : " + hq_req
				var hq_out: String = "OK: aide\n"
				for hq_k in hq_res:
					hq_out += "- " + String(hq_k) + " : " + String(hq_doc.call("voir", String(hq_k))) + "\n"
				return hq_out
			"tooltip_set":
				## v6.41 : infobulle localisee (autoload TooltipDoc, monolithe tooltipkit).
				var tt_path: String = String(args.get("chemin", ""))
				var tt_fr: String = String(args.get("fr", ""))
				var tt_en: String = String(args.get("en", ""))
				var tt_doc: Node = get_node_or_null("/root/TooltipDoc")
				if tt_doc == null:
					return "ERROR: autoload TooltipDoc absent (executez build_mandelkraft_tooltipkit.ps1)."
				if tt_path == "":
					return "OK: " + String(tt_doc.call("summary"))
				return "OK: " + String(tt_doc.call("definir", tt_path, tt_fr, tt_en))
			"test_report":
				## v6.41 : verdict du banc headless (module testreportkit).
				var tr_out: String = String(args.get("sortie", "")).replace("\\n", "\n")
				var tr_cle: String = String(args.get("cle", "patch_courant"))
				var tr_path: String = "res://addons/mandelkrafter/ai/tools/test_report.gd"
				if tr_out == "":
					return "ERROR: test_report exige sortie=<sortie du banc>"
				if not ResourceLoader.exists(tr_path):
					return "ERROR: module testreportkit absent (executez build_mandelkraft_testreportkit.ps1)."
				var tr_mod: RefCounted = load(tr_path).new()
				var tr_r: Dictionary = tr_mod.call("parse", tr_out)
				var tr_n: int = tr_mod.call("enregistrer", tr_cle, bool(tr_r.get("ok", false)))
				var tr_txt: String = String(tr_mod.call("verdict_texte", tr_r))
				if bool(tr_r.get("ok", false)):
					return "OK: " + tr_txt
				if tr_mod.call("strategie_alternative", tr_cle):
					tr_txt += "\nAVERTISSEMENT: " + str(tr_n) + " echecs pour " + tr_cle + " : imposer une strategie alternative (reecriture complete)."
				return tr_txt
			"enet_status":
				## v6.41 : etat du hub ENet (autoload EnetHub, monolithe enethubkit).
				var es_hub: Node = get_node_or_null("/root/EnetHub")
				if es_hub == null:
					return "ERROR: autoload EnetHub absent (executez build_mandelkraft_enethubkit.ps1)."
				var es_e: Dictionary = es_hub.call("etat")
				return "OK: enet actif=" + str(bool(es_e.get("actif", false))) + " serveur=" + str(bool(es_e.get("serveur", false))) + " pairs=" + str(int(es_e.get("pairs", 0)))
			"chunk_wrap":
				## v6.41 : decoupage / reassemblage base64 (module chunkkit).
				var cw_txt: String = String(args.get("texte", "")).replace("\\n", "\n")
				var cw_taille: int = int(args.get("taille", 49152))
				var cw_mode: String = String(args.get("mode", "decoupe"))
				var cw_blocs_json: String = String(args.get("blocs", "")).replace("\\n", "\n")
				var cw_path: String = "res://addons/mandelkrafter/ai/tools/chunk_tool.gd"
				if not ResourceLoader.exists(cw_path):
					return "ERROR: module chunkkit absent (executez build_mandelkraft_chunkkit.ps1)."
				var cw_mod: RefCounted = load(cw_path).new()
				if cw_mode == "decoupe":
					if cw_txt == "":
						return "ERROR: chunk_wrap decoupe exige texte=<texte>"
					return "OK: " + str(cw_mod.call("decoupe", cw_txt, cw_taille))
				if cw_mode == "reassemble":
					if cw_blocs_json == "":
						return "ERROR: chunk_wrap reassemble exige blocs=<json du tableau de blocs>"
					var cw_d: Variant = JSON.parse_string(cw_blocs_json)
					if typeof(cw_d) != TYPE_ARRAY:
						return "ERROR: blocs : tableau JSON attendu"
					var cw_r: Dictionary = cw_mod.call("reassemble", cw_d)
					if not bool(cw_r.get("ok", false)):
						return "ERROR: " + String(cw_r.get("erreur", ""))
					return "OK: " + String(cw_mod.call("report", cw_r)) + "\n" + String(cw_r.get("texte", ""))
				return "ERROR: mode inconnu : " + cw_mode + " (decoupe|reassemble)"
			"sandbox_check":
				## v6.42 : isolation des chemins (module sandboxkit).
				var sb_path: String = String(args.get("chemin", ""))
				var sb_mission: String = String(args.get("mission", ""))
				var sb_path_mod: String = "res://addons/mandelkrafter/ai/tools/sandbox.gd"
				if sb_path == "":
					return "ERROR: sandbox_check exige chemin=<chemin candidat>"
				if not ResourceLoader.exists(sb_path_mod):
					return "ERROR: module sandboxkit absent (executez build_mandelkraft_sandboxkit.ps1)."
				var sb_mod: RefCounted = load(sb_path_mod).new()
				if sb_mission != "":
					return String(sb_mod.call("report", sb_mod.call("verifie_mission", sb_path, sb_mission)))
				return String(sb_mod.call("report", sb_mod.call("verifie", sb_path)))
			"lock_check":
				## v6.42 : verrous d ecriture (module writelockkit).
				var lck_path: String = String(args.get("chemin", ""))
				var lck_agent: String = String(args.get("agent", "agent_courant"))
				var lck_action: String = String(args.get("action", "acquire"))
				var lck_mod_path: String = "res://addons/mandelkrafter/ai/core/write_lock.gd"
				if not ResourceLoader.exists(lck_mod_path):
					return "ERROR: module selfmod absent (executez build_mandelkraft_selfmod.ps1, qui genere write_lock)."
				var lck_mod: RefCounted = load(lck_mod_path).new()
				if lck_action == "acquire":
					if lck_path == "":
						return "ERROR: lock_check acquire exige chemin=<fichier>"
					return "OK: " + String(lck_mod.call("acquire", lck_path, lck_agent))
				if lck_action == "release":
					return "OK: " + String(lck_mod.call("release", lck_path, lck_agent))
				return "OK: " + String(lck_mod.call("summary"))
			"context_compact":
				## v6.42 : anti-derive (module contextkit).
				var cc_obj: String = String(args.get("objectif", ""))
				var cc_hist: String = String(args.get("historique", "")).replace("\\n", "\n")
				var cc_mod_path: String = "res://addons/mandelkrafter/ai/tools/context_compactor.gd"
				if cc_obj == "":
					return "ERROR: context_compact exige objectif=<objectif de la mission>"
				if not ResourceLoader.exists(cc_mod_path):
					return "ERROR: module vaultkit absent (executez build_mandelkraft_vaultkit.ps1, qui genere context_compactor)."
				var cc_mod: RefCounted = load(cc_mod_path).new()
				var cc_hist_arr: Array = []
				if cc_hist != "":
					cc_hist_arr = cc_hist.split("\n")
				var cc_r: Dictionary = cc_mod.call("compacte", cc_obj, cc_hist_arr)
				if not bool(cc_r.get("ok", false)):
					return "ERROR: " + String(cc_r.get("erreur", ""))
				return "OK: " + String(cc_mod.call("report", cc_r)) + "\n" + String(cc_r.get("texte", ""))
			"tts_say":
				## v6.42 : file vocale sequentielle (module ttsqueuekit).
				var tq_txt: String = String(args.get("texte", ""))
				var tq_action: String = String(args.get("action", "pousser"))
				var tq_mod_path: String = "res://addons/mandelkrafter/ai/tools/tts_queue.gd"
				if not ResourceLoader.exists(tq_mod_path):
					return "ERROR: module ttsqueuekit absent (executez build_mandelkraft_ttsqueuekit.ps1)."
				var tq_mod: RefCounted = load(tq_mod_path).new()
				if tq_action == "pousser":
					if tq_txt == "":
						return "ERROR: tts_say pousser exige texte=<segment>"
					return "OK: " + String(tq_mod.call("pousser", tq_txt)) + " - " + String(tq_mod.call("summary"))
				if tq_action == "suivant":
					return "OK: " + String(tq_mod.call("suivant"))
				return "OK: " + String(tq_mod.call("summary"))
			"tour_next":
				## v6.42 : visite guidee (module pointerkit).
				var tn_action: String = String(args.get("action", "etat"))
				var tn_path: String = "res://addons/mandelkrafter/ai/ui/tour_pointer.gd"
				if not ResourceLoader.exists(tn_path):
					return "ERROR: module pointerkit absent (executez build_mandelkraft_pointerkit.ps1)."
				var tn_mod: RefCounted = load(tn_path).new()
				if tn_action == "avancer":
					tn_mod.call("avancer")
				return "OK: " + String(tn_mod.call("summary"))
			"auth_check":
				## v6.43 : authentification locale (module authkit).
				var au_path: String = "res://addons/mandelkrafter/ai/core/auth_kit.gd"
				if not ResourceLoader.exists(au_path):
					return "ERROR: module authkit absent (executez build_mandelkraft_authkit.ps1)."
				var au_mod: RefCounted = load(au_path).new()
				var au_action: String = String(args.get("action", "etat"))
				if au_action == "definir":
					return "OK: " + String(au_mod.call("definir_pin", String(args.get("pin", ""))).get("erreur", ""))
				if au_action == "verifier":
					var au_r: Dictionary = au_mod.call("verifier_pin", String(args.get("pin", "")), Time.get_ticks_msec())
					return ("OK: " if bool(au_r.get("ok", false)) else "ERROR: ") + String(au_r.get("erreur", ""))
				return "OK: " + String(au_mod.call("rapport"))
			"binds_manage":
				## v6.43 : raccourcis clavier (module keybindkit).
				var kb2_path: String = "res://addons/mandelkrafter/ai/core/keybinds.gd"
				if not ResourceLoader.exists(kb2_path):
					return "ERROR: module keybindkit absent (executez build_mandelkraft_keybindkit.ps1)."
				var kb2_mod: RefCounted = load(kb2_path).new()
				var kb2_action: String = String(args.get("action", "liste"))
				if kb2_action == "definir":
					var kb2_r: Dictionary = kb2_mod.call("definir", String(args.get("action_cle", "")), String(args.get("raccourci", "")))
					return ("OK: " if bool(kb2_r.get("ok", false)) else "ERROR: ") + String(kb2_r.get("erreur", ""))
				return "OK: " + String(kb2_mod.call("rapport"))
			"plugin_list":
				## v6.43 : plugins (module pluginkit).
				var plg_path: String = "res://addons/mandelkrafter/ai/core/plugin_loader.gd"
				if not ResourceLoader.exists(plg_path):
					return "ERROR: module pluginkit absent (executez build_mandelkraft_pluginkit.ps1)."
				var plg_mod: RefCounted = load(plg_path).new()
				var plg_action: String = String(args.get("action", "liste"))
				if plg_action == "activer":
					var plg_r: Dictionary = plg_mod.call("activer", String(args.get("nom", "")), bool(args.get("etat", true)))
					return ("OK: " if bool(plg_r.get("ok", false)) else "ERROR: ") + String(plg_r.get("erreur", ""))
				return "OK: " + String(plg_mod.call("rapport"))
			"update_scan":
				## v6.43 : detection d obsolescence (module updatekit).
				var up_path: String = "res://addons/mandelkrafter/ai/tools/update_checker.gd"
				if not ResourceLoader.exists(up_path):
					return "ERROR: module updatekit absent (executez build_mandelkraft_updatekit.ps1)."
				var up_mod: RefCounted = load(up_path).new()
				return "OK: " + String(up_mod.call("rapport"))
			"mbench_run":
				## v6.43 : banc de generation (module modelbenchkit).
				var mb_path: String = "res://addons/mandelkrafter/ai/tools/model_bench.gd"
				if not ResourceLoader.exists(mb_path):
					return "ERROR: module modelbenchkit absent (executez build_mandelkraft_modelbenchkit.ps1)."
				var mb_mod: RefCounted = load(mb_path).new()
				var mb_action: String = String(args.get("action", "rapport"))
				if mb_action == "purger":
					mb_mod.call("purger")
					return "OK: historique du banc purge"
				return "OK: " + String(mb_mod.call("rapport"))
			"macro_run":
				## v6.44 : macros de commandes (module macrokit).
				var mc_path: String = "res://addons/mandelkrafter/ai/tools/macro_store.gd"
				if not ResourceLoader.exists(mc_path):
					return "ERROR: module macrokit absent (executez build_mandelkraft_macrokit.ps1)."
				var mc_mod: RefCounted = load(mc_path).new()
				var mc_action: String = String(args.get("action", "liste"))
				if mc_action == "enregistrer":
					var mc_r: Dictionary = mc_mod.call("enregistrer", String(args.get("nom", "")), args.get("pas", []))
					return ("OK: " if bool(mc_r.get("ok", false)) else "ERROR: ") + String(mc_r.get("erreur", ""))
				return "OK: " + String(mc_mod.call("rapport"))
			"share_export":
				## v6.44 : paquet de configuration (module sharekit).
				var sh_path: String = "res://addons/mandelkrafter/ai/tools/share_pack.gd"
				if not ResourceLoader.exists(sh_path):
					return "ERROR: module sharekit absent (executez build_mandelkraft_sharekit.ps1)."
				var sh_mod: RefCounted = load(sh_path).new()
				var sh_action: String = String(args.get("action", "liste"))
				if sh_action == "exporter":
					var sh_r: Dictionary = sh_mod.call("exporter", String(args.get("nom", "")), args.get("fichiers", {}))
					return ("OK: " if bool(sh_r.get("ok", false)) else "ERROR: ") + String(sh_r.get("erreur", ""))
				if sh_action == "verifier":
					var sh_r2: Dictionary = sh_mod.call("verifier", String(args.get("nom", "")))
					return ("OK: " if bool(sh_r2.get("ok", false)) else "ERROR: ") + String(sh_r2.get("erreur", ""))
				return "OK: " + String(sh_mod.call("rapport"))
			"log_view":
				## v6.44 : visionneuse de journal (module logviewkit).
				var lv_path: String = "res://addons/mandelkrafter/ai/tools/log_viewer.gd"
				if not ResourceLoader.exists(lv_path):
					return "ERROR: module logviewkit absent (executez build_mandelkraft_logviewkit.ps1)."
				var lv_mod: RefCounted = load(lv_path).new()
				var lv_action: String = String(args.get("action", "rapport"))
				if lv_action == "filtrer":
					var lv_l: PackedStringArray = lv_mod.call("filtrer", String(args.get("mot", "")))
					return "OK: " + str(lv_l.size()) + " ligne(s) : " + "\n".join(lv_l.slice(0, 20))
				return "OK: " + String(lv_mod.call("rapport"))
			"focus_set":
				## v6.44 : mode concentration (module focuskit).
				var fc_path: String = "res://addons/mandelkrafter/ai/core/focus_mode.gd"
				if not ResourceLoader.exists(fc_path):
					return "ERROR: module focuskit absent (executez build_mandelkraft_focuskit.ps1)."
				var fc_mod: RefCounted = load(fc_path).new()
				var fc_action: String = String(args.get("action", "etat"))
				if fc_action == "activer":
					var fc_r: Dictionary = fc_mod.call("activer", int(args.get("tours", 10)), Time.get_ticks_msec())
					return ("OK: " if bool(fc_r.get("ok", false)) else "ERROR: ") + String(fc_r.get("erreur", ""))
				if fc_action == "desactiver":
					var fc_r2: Dictionary = fc_mod.call("desactiver", Time.get_ticks_msec())
					return ("OK: " if bool(fc_r2.get("ok", false)) else "ERROR: ") + String(fc_r2.get("erreur", ""))
				return "OK: " + String(fc_mod.call("rapport"))
			"onboarding":
				## v6.44 : parcours de premier demarrage (module onboardkit).
				var ob_path: String = "res://addons/mandelkrafter/ai/tools/onboarding.gd"
				if not ResourceLoader.exists(ob_path):
					return "ERROR: module onboardkit absent (executez build_mandelkraft_onboardkit.ps1)."
				var ob_mod: RefCounted = load(ob_path).new()
				var ob_action: String = String(args.get("action", "rapport"))
				if ob_action == "cocher":
					var ob_r: Dictionary = ob_mod.call("cocher", String(args.get("etape", "")), bool(args.get("etat", true)))
					return ("OK: " if bool(ob_r.get("ok", false)) else "ERROR: ") + String(ob_r.get("erreur", ""))
				return "OK: " + String(ob_mod.call("rapport"))
			"arena_alloc":
				## v6.55 : arene zero-allocation (module zerokit).
				var za_path: String = "res://addons/mandelkrafter/ai/core/mem_arena.gd"
				if not ResourceLoader.exists(za_path):
					return "ERROR: module zerokit absent (executez build_mandelkraft_zerokit.ps1)."
				if _zk_arena == null:
					_zk_arena = load(za_path).new()
				var za_r: Dictionary = _zk_arena.call("allouer", int(args.get("taille", 16)))
				if not bool(za_r.get("ok", false)):
					return "ERROR: " + String(za_r.get("error", ""))
				return "OK: offset " + str(int(za_r.get("offset", -1))) + " ; TOOL arena_reset pour liberer d un coup"
			"arena_reset":
				## v6.55 : remise a zero de l arene (module zerokit).
				var zr_path: String = "res://addons/mandelkrafter/ai/core/mem_arena.gd"
				if not ResourceLoader.exists(zr_path):
					return "ERROR: module zerokit absent (executez build_mandelkraft_zerokit.ps1)."
				if _zk_arena == null:
					_zk_arena = load(zr_path).new()
				_zk_arena.call("reinitialiser")
				return "OK: " + str(_zk_arena.call("stats"))
			"queue_push":
				## v6.55 : file SPSC (module zerokit).
				var zp_path: String = "res://addons/mandelkrafter/ai/core/spsc_queue.gd"
				if not ResourceLoader.exists(zp_path):
					return "ERROR: module zerokit absent (executez build_mandelkraft_zerokit.ps1)."
				if _zk_queue == null:
					_zk_queue = load(zp_path).new()
				if not bool(_zk_queue.call("push", int(args.get("valeur", 0)))):
					return "ERROR: file pleine"
				return "OK: " + str(_zk_queue.call("stats"))
			"queue_pop":
				## v6.55 : file SPSC (module zerokit).
				var zo_path: String = "res://addons/mandelkrafter/ai/core/spsc_queue.gd"
				if not ResourceLoader.exists(zo_path):
					return "ERROR: module zerokit absent (executez build_mandelkraft_zerokit.ps1)."
				if _zk_queue == null:
					_zk_queue = load(zo_path).new()
				var zo_r: Dictionary = _zk_queue.call("pop")
				if not bool(zo_r.get("ok", false)):
					return "ERROR: file vide"
				return "OK: valeur " + str(int(zo_r.get("valeur", 0)))
			"json_inplace":
				## v6.55 : parse JSON direct sur octets (module zerokit).
				var zj_path: String = "res://addons/mandelkrafter/ai/tools/json_inplace.gd"
				if not ResourceLoader.exists(zj_path):
					return "ERROR: module zerokit absent (executez build_mandelkraft_zerokit.ps1)."
				var zj_bloc: String = String(call.get("block", "")).strip_edges()
				if zj_bloc == "":
					return "ERROR: fournissez le JSON dans le bloc ==DEBUT== / ==FIN=="
				var zj_mod: RefCounted = load(zj_path).new()
				var zj_r: Dictionary = zj_mod.call("parse_texte", zj_bloc)
				if not bool(zj_r.get("ok", false)):
					return "ERROR: " + String(zj_r.get("error", "")) + " (octets lus : " + str(int(zj_r.get("octets_lus", 0))) + ")"
				var zj_v: Variant = zj_r.get("valeur", null)
				var zj_resume: String = "type " + str(typeof(zj_v))
				if typeof(zj_v) == TYPE_DICTIONARY:
					zj_resume += ", " + str((zj_v as Dictionary).size()) + " cle(s)"
				elif typeof(zj_v) == TYPE_ARRAY:
					zj_resume += ", " + str((zj_v as Array).size()) + " element(s)"
				return "OK: JSON valide (" + zj_resume + ")"
			"img_gen":
				## v6.55 : generateur d images etendu (module imggenkit).
				var ig_format: String = String(args.get("format", "voronoi"))
				var ig_largeur: int = int(args.get("largeur", 64))
				var ig_hauteur: int = int(args.get("hauteur", 64))
				var ig_r: Dictionary = {}
				if ig_format == "voronoi":
					var igv_path: String = "res://addons/mandelkrafter/ai/tools/voronoi_tool.gd"
					if not ResourceLoader.exists(igv_path):
						return "ERROR: module imggenkit absent (executez build_mandelkraft_imggenkit.ps1)."
					var igv_mod: RefCounted = load(igv_path).new()
					ig_r = igv_mod.call("generer", ig_largeur, ig_hauteur, int(args.get("sites", 8)), int(args.get("graine", 1)))
				elif ig_format == "lignes" or ig_format == "damier" or ig_format == "points":
					var igt_path: String = "res://addons/mandelkrafter/ai/tools/trame_tool.gd"
					if not ResourceLoader.exists(igt_path):
						return "ERROR: module imggenkit absent (executez build_mandelkraft_imggenkit.ps1)."
					var igt_mod: RefCounted = load(igt_path).new()
					if ig_format == "lignes":
						ig_r = igt_mod.call("lignes", ig_largeur, ig_hauteur, int(args.get("espacement", 4)), int(args.get("epaisseur", 1)), bool(args.get("vertical", false)))
					elif ig_format == "damier":
						ig_r = igt_mod.call("damier", ig_largeur, ig_hauteur, int(args.get("case", 2)))
					else:
						ig_r = igt_mod.call("points", ig_largeur, ig_hauteur, int(args.get("pas", 3)))
				else:
					return "ERROR: format inconnu (voronoi, lignes, damier, points)"
				if not bool(ig_r.get("ok", false)):
					return "ERROR: " + String(ig_r.get("error", ""))
				var ig_pixels: PackedByteArray = ig_r.get("pixels", null) as PackedByteArray
				var ig_dest: String = String(args.get("dest", "")).strip_edges()
				if ig_dest == "":
					return "OK: texture generee (" + str(ig_largeur) + "x" + str(ig_hauteur) + ", " + str(ig_pixels.size()) + " octets) ; fournissez dest=user://... pour l enregistrer"
				var ig_img: Image = Image.create_from_data(ig_largeur, ig_hauteur, false, Image.FORMAT_L8, ig_pixels)
				var ig_err: int = ig_img.save_png(ig_dest)
				if ig_err != OK:
					return "ERROR: save_png a echoue (code " + str(ig_err) + "), utilisez dest=user://..."
				return "OK: image enregistree : " + ig_dest
			"mermaid_gen":
				## v6.56 : diagramme mermaid depuis du texte (module diagramkit).
				var mg_titre: String = String(args.get("titre", "diagramme"))
				var mg_type: String = String(args.get("type", "flowchart"))
				var mg_lignes: String = String(args.get("lignes", "")).replace("\\n", "\n")
				if mg_lignes == "" and String(call["block"]) != "":
					mg_lignes = String(call["block"]).replace("\\n", "\n")
				var mg_path: String = "res://addons/mandelkrafter/ai/tools/mermaid_gen.gd"
				if mg_lignes == "":
					return "ERROR: mermaid_gen exige lignes=<A -> B ; B -> C> ou un bloc"
				if not ResourceLoader.exists(mg_path):
					return "ERROR: module diagramkit absent (executez build_mandelkraft_diagramkit.ps1)."
				var mg_mod: RefCounted = load(mg_path).new()
				var mg_r: Dictionary = {}
				if mg_type == "states":
					mg_r = mg_mod.call("stategraph", mg_titre, mg_lignes)
				else:
					mg_r = mg_mod.call("flowchart", mg_titre, mg_lignes)
				if not bool(mg_r.get("ok", false)):
					return "ERROR: " + String(mg_r.get("error", ""))
				return "OK: " + String(mg_mod.call("report", mg_r)) + "\n" + String(mg_r.get("mermaid", ""))
			"fsm_simulate":
				## v6.56 : simulation d automate a etats finis (module automatakit).
				var fs_modele: String = String(args.get("modele", "")).replace("\\n", "\n")
				if fs_modele == "" and String(call["block"]) != "":
					fs_modele = String(call["block"]).replace("\\n", "\n")
				var fs_evts: String = String(args.get("evenements", "")).replace("\\n", "\n")
				var fs_path: String = "res://addons/mandelkrafter/ai/tools/fsm_sim.gd"
				if fs_modele == "" or fs_evts == "":
					return "ERROR: fsm_simulate exige modele=<texte ou bloc> evenements=<evt1,evt2,...>"
				if not ResourceLoader.exists(fs_path):
					return "ERROR: module automatakit absent (executez build_mandelkraft_automatakit.ps1)."
				var fs_mod: RefCounted = load(fs_path).new()
				var fs_r: Dictionary = fs_mod.call("simule_texte", fs_modele, fs_evts)
				if not bool(fs_r.get("ok", false)):
					return "ERROR: " + String(fs_r.get("error", ""))
				return "OK: " + String(fs_mod.call("report", fs_r))
			"radix_convert":
				## v6.56 : conversion de bases numeriques (module radixkit).
				var rx_val: String = String(args.get("valeur", ""))
				var rx_de: int = int(args.get("de", 10))
				var rx_vers: int = int(args.get("vers", 16))
				var rx_path: String = "res://addons/mandelkrafter/ai/tools/radix_tool.gd"
				if rx_val == "":
					return "ERROR: radix_convert exige valeur=<nombre> [de=<2-36>] [vers=<2-36>]"
				if not ResourceLoader.exists(rx_path):
					return "ERROR: module radixkit absent (executez build_mandelkraft_radixkit.ps1)."
				var rx_mod: RefCounted = load(rx_path).new()
				var rx_r: Dictionary = rx_mod.call("convert", rx_val, rx_de, rx_vers)
				if not bool(rx_r.get("ok", false)):
					return "ERROR: " + String(rx_r.get("error", ""))
				return "OK: " + String(rx_mod.call("report", rx_r))
			"radix_roman":
				## v6.56 : chiffres romains (module radixkit).
				var rr_val: int = int(args.get("valeur", 0))
				var rr_path: String = "res://addons/mandelkrafter/ai/tools/radix_tool.gd"
				if not ResourceLoader.exists(rr_path):
					return "ERROR: module radixkit absent (executez build_mandelkraft_radixkit.ps1)."
				var rr_mod: RefCounted = load(rr_path).new()
				var rr_r: Dictionary = rr_mod.call("romain", rr_val)
				if not bool(rr_r.get("ok", false)):
					return "ERROR: " + String(rr_r.get("error", ""))
				return "OK: " + str(rr_val) + " en romain : " + String(rr_r.get("resultat", ""))
			"radix_deroman":
				## v6.56 : lecture de chiffres romains (module radixkit).
				var rdn_val: String = String(args.get("valeur", ""))
				var rdn_path: String = "res://addons/mandelkrafter/ai/tools/radix_tool.gd"
				if rdn_val == "":
					return "ERROR: radix_deroman exige valeur=<ROMAIN>"
				if not ResourceLoader.exists(rdn_path):
					return "ERROR: module radixkit absent (executez build_mandelkraft_radixkit.ps1)."
				var rdn_mod: RefCounted = load(rdn_path).new()
				var rdn_r: Dictionary = rdn_mod.call("depuis_romain", rdn_val)
				if not bool(rdn_r.get("ok", false)):
					return "ERROR: " + String(rdn_r.get("error", ""))
				return "OK: " + rdn_val + " = " + str(int(rdn_r.get("resultat", 0)))
			"fin":
				return "OK: fin demandee"
			_:
				return "ERROR: outil inconnu : " + tool

	# --- fin de tache ----------------------------------------------------------------

	func _finish_task(final_result: String) -> void:
		var id: String = String(active_task.get("id", ""))
		_disconnect_clients()
		is_processing = false
		var mem: Node = get_node_or_null("/root/AIMemoryStore")
		if mem != null and id != "":
			mem.append_task_report(id, final_result.substr(0, 2000))
		var deb: Node = get_node_or_null("/root/AIDebogger")
		if deb != null and id != "":
			deb.log_project("tache terminee (" + id + ") : " + final_result.substr(0, 200))
		active_task = {}
		current_turn = 0
		if id != "":
			task_finished.emit(id, final_result)
		_process_next()

	func _disconnect_clients() -> void:
		var ollama: Node = get_node_or_null("/root/OllamaClient")
		var gem: Node = get_node_or_null("/root/SagaClient")
		var clients: Array = []
		if ollama != null:
			clients.append(ollama)
		if gem != null:
			clients.append(gem)
		for c in clients:
			var cn: Node = c
			if cn.response_received.is_connected(_on_response):
				cn.response_received.disconnect(_on_response)
			if cn.error_occurred.is_connected(_on_error):
				cn.error_occurred.disconnect(_on_error)

class MetierAgentcore2:
	##  - summarize(history) : nombre d entrees, repartition par type
	##    (plan, agent, observation, review), volume de caracteres ;
	##  - tool_score(history) : taux de succes des outils d apres les
	##    observations ("outil X -> OK/ERROR"), -1.0 si aucune observation
	##    exploitable ;
	##  - report(history) : texte lisible.
	## autonome : pur traitement de donnees, aucune dependance vers les
	## autoloads. ascii pur, typage strict, tabs, testable headless.

	const MAX_TYPES: int = 16

	func summarize(history: Array) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "entrees": 0, "par_type": {}, "caracteres": 0}
		if history.is_empty():
			out["error"] = "historique vide"
			return out
		var par_type: Dictionary = {}
		for h in history:
			var hd: Dictionary = h
			var kind: String = String(hd.get("kind", "?"))
			if par_type.has(kind):
				par_type[kind] = int(par_type[kind]) + 1
			elif par_type.size() < MAX_TYPES:
				par_type[kind] = 1
			out["entrees"] = int(out["entrees"]) + 1
			out["caracteres"] = int(out["caracteres"]) + String(hd.get("text", "")).length()
		out["par_type"] = par_type
		out["ok"] = true
		return out

	func tool_score(history: Array) -> float:
		var ok: int = 0
		var ko: int = 0
		for h in history:
			var hd: Dictionary = h
			if String(hd.get("kind", "")) != "observation":
				continue
			for line in String(hd.get("text", "")).split("\n"):
				var l: String = String(line)
				if not l.begins_with("outil "):
					continue
				if l.contains(" -> ERROR"):
					ko += 1
				else:
					ok += 1
		var total: int = ok + ko
		if total == 0:
			return -1.0
		return float(ok) / float(total)

	func report(history: Array) -> String:
		var s: Dictionary = summarize(history)
		if not bool(s.get("ok", false)):
			return "metriques impossibles : " + String(s.get("error", ""))
		var lignes: Array = []
		lignes.append("tache : " + str(int(s.get("entrees", 0))) + " entree(s), " + str(int(s.get("caracteres", 0))) + " caracteres")
		var par_type: Dictionary = s.get("par_type", {}) as Dictionary
		var cles: Array = par_type.keys()
		cles.sort()
		for k in cles:
			lignes.append("  " + String(k) + " : " + str(int(par_type[k])))
		var ts: float = tool_score(history)
		if ts >= 0.0:
			lignes.append("outils : " + str(roundi(ts * 100.0)) + " % de succes")
		else:
			lignes.append("outils : aucun appel exploitable")
		return "\n".join(lignes)

class MetierAgentcore3:
	## journal, filtre(kind) les evenements d un type, compte(kind) leur
	## nombre, total() la taille actuelle. au-dela de la capacite, les
	## plus anciens sont evinces. complement de AgentMetrics qui lit
	## l historique brut. ascii pur, typage strict, tabs, plafonds
	## bornes, aucun reseau : testable headless.

	const CAPACITE_MAX: int = 512

	var capacite: int = 128
	var _events: Array = []
	var _rang: int = 0

	func set_capacite(c: int) -> void:
		capacite = clampi(c, 8, CAPACITE_MAX)
		while (_events as Array).size() > capacite:
			(_events as Array).pop_front()

	func push(kind: String, texte: String) -> void:
		_rang += 1
		(_events as Array).append({"kind": kind, "texte": texte, "rang": _rang})
		while (_events as Array).size() > capacite:
			(_events as Array).pop_front()

	func derniers(n: int) -> Array:
		var out: Array = []
		var total: int = (_events as Array).size()
		var debut: int = maxi(0, total - maxi(0, n))
		for i in range(debut, total):
			(out as Array).append(_events[i])
		return out

	func filtre(kind: String) -> Array:
		var out: Array = []
		for e in (_events as Array):
			var ed: Dictionary = e
			if String(ed.get("kind", "")) == kind:
				(out as Array).append(ed)
		return out

	func compte(kind: String) -> int:
		return filtre(kind).size()

	func total() -> int:
		return (_events as Array).size()


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_agentcore_run(args: Dictionary) -> Dictionary:
	var met: MetierAgentcore = MetierAgentcore.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("agentcore_run : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "agentcore_run : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_agentcore_bilan(args: Dictionary) -> Dictionary:
	var met: MetierAgentcore2 = MetierAgentcore2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("agentcore_bilan : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "agentcore_bilan : " + rn + " = " + String(r[rk[ri]])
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
	lignes.append("action principale : agentcore_run")
	lignes.append("bilan : agentcore_bilan")
	lignes.append("metier conserve : MetierAgentcore")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var ra: Dictionary = run({"action": "agentcore_run"})
	var rb: Dictionary = run({"action": "agentcore_bilan"})
	if not bool(ra.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : agentcore_run refuse"}
	if not bool(rb.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : agentcore_bilan refuse"}
	var va: String = String(ra.get("resultat", ""))
	var vb: String = String(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("agentcore_run : " + str(va.length()) + " caracteres")
	lignes.append("agentcore_bilan : " + str(vb.length()) + " caracteres")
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
const ACTIONS: Array = ["agentcore_run", "agentcore_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"agentcore_run": "_t_agentcore_run", "agentcore_bilan": "_t_agentcore_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "agentcorekit v18b-1008"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("agentcore_run : action principale du domaine")
	lignes.append("agentcore_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance agentcore_run puis agentcore_bilan et verifie")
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
	lignes.append("Agentcore v18b-1008")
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
	var plan: Array = [[{"action": "agentcore_run"}, true], [{"action": "agentcore_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "agentcore_run"})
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

$AgentcoreTest = @'
extends RefCounted
func test_agentcore_run() -> String:
	var k: Agentcore = Agentcore.new()
	var r: Dictionary = k.run({"action": "agentcore_run"})
	if not bool(r.get("ok", false)): return "agentcore_run : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).strip_edges() == "":
		return "agentcore_run : resultat vide"
	return ""
func test_agentcore_bilan() -> String:
	var k: Agentcore = Agentcore.new()
	var r: Dictionary = k.run({"action": "agentcore_bilan"})
	if not bool(r.get("ok", false)): return "agentcore_bilan : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).strip_edges() == "":
		return "agentcore_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Agentcore = Agentcore.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Agentcore = Agentcore.new()
	k.run({"action": "agentcore_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Agentcore = Agentcore.new()
	k.run({"action": "agentcore_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v18b-1008"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Agentcore = Agentcore.new()
	k.run({"action": "agentcore_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Agentcore = Agentcore.new()
	k.run({"action": "agentcore_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "agentcore_run"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("agentcore_run"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Agentcore = Agentcore.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Agentcore = Agentcore.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v18b-1008"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Agentcore = Agentcore.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["agentcore_run", "agentcore_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Agentcore = Agentcore.new()
	k.run({"action": "agentcore_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Agentcore = Agentcore.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Agentcore = Agentcore.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Agentcore = Agentcore.new()
	k.run({"action": "agentcore_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Agentcore = Agentcore.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Agentcore = Agentcore.new()
	var r1: Dictionary = k1.run({"action": "agentcore_run"})
	var k2: Agentcore = Agentcore.new()
	var r2: Dictionary = k2.run({"action": "agentcore_run"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Agentcore = Agentcore.new()
	k.run({"action": "agentcore_run"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Agentcore = Agentcore.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Agentcore = Agentcore.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + String(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Agentcore = Agentcore.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + String(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Agentcore = Agentcore.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + String(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Agentcore = Agentcore.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + String(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Agentcore = Agentcore.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Agentcore = Agentcore.new()
	for a: String in ["agentcore_run", "agentcore_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if not bool(r.get("ok", false)):
			return "action " + a + " en echec : " + String(r.get("error", ""))
	return ""
func test_plafond() -> String:
	var k: Agentcore = Agentcore.new()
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
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/agentcorekit.gd" $Agentcore
Write-FileUtf8 "tests/agentcorekit_test.gd" $AgentcoreTest

$AllScripts = @($Agentcore, $AgentcoreTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[AGENTCOREKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[AGENTCOREKIT] err walrus" } }
$noutils = ([regex]::Matches($Agentcore, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[AGENTCOREKIT] err outils ($noutils < 13)" }
if (-not $Agentcore.Contains("class_name Agentcore")) { $problemes++; Write-Host "[AGENTCOREKIT] err class_name" }
if (-not $Agentcore.Contains("extends RefCounted") -or -not $AgentcoreTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[AGENTCOREKIT] err heritage" }
if (-not $Agentcore.Contains("func run(") -or -not $Agentcore.Contains("func rapport(") -or -not $Agentcore.Contains("func self_test(")) { $problemes++; Write-Host "[AGENTCOREKIT] err squelette" }
if (-not $Agentcore.Contains("class MetierAgentcore:")) { $problemes++; Write-Host "[AGENTCOREKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Agentcore.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[AGENTCOREKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($AgentcoreTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[AGENTCOREKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[AGENTCOREKIT] v18b-1008 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[AGENTCOREKIT] v18b-1008 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
