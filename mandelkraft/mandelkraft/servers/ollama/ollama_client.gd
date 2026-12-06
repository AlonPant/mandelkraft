extends Node
## OllamaClient : client http de l ia locale (port 11434).
## Generation en flux via httpclient non bloquant : chaque token est
## emis par token_received, la reponse complete par response_received.
## Ollama envoie du json ligne par ligne (ndjson) ; on decoupe le flux
## sur les fins de ligne, jamais au milieu d une sequence utf8.
## Liaison processus : si ollama ne repond pas au demarrage, le projet
## lance "ollama serve" lui-meme (profil eco : num_parallel=1,
## keep_alive=5m, host 127.0.0.1:11434), le sonde toutes les 2 s et
## s y connecte des qu il repond. stop_server l arrete si il est a nous.
## v6.4.2 anti-orphelins : un seul processus lance par le projet a la fois.
## un relancement reutilise le processus vivant (nouvelle fenetre d attente)
## ou nettoie un processus mort avant d en creer un autre (sonde de vie
## OS.is_process_running sur le pid de create_process). hote 127.0.0.1
## explicite : localhost peut resoudre en ipv6 ::1, non ecoute par ollama.

signal response_received(prompt_id: String, content: String)
signal error_occurred(error_msg: String)
signal models_listed(models: PackedStringArray)
signal state_changed(alive: bool, detail: String)
signal token_received(prompt_id: String, chunk: String)

@export var host: String = "http://127.0.0.1:11434"
@export var default_model: String = "qwen2.5-coder:1.5b"
@export var request_timeout: float = 30.0
@export var idle_timeout: float = 600.0
@export var auto_start_server: bool = true
@export var server_start_timeout: float = 45.0

var alive: bool = false

var _http: HTTPClient = null
var _state: String = "idle"
var _busy: bool = false
var _prompt_id: String = ""
var _model: String = ""
var _prompt: String = ""
var _full: String = ""
var _idle: float = 0.0
var _buffer: PackedByteArray = PackedByteArray()
var _server_pid: int = -1
var _waiting_server: bool = false
var _wait_elapsed: float = 0.0
var _probe_timer: Timer

func _ready() -> void:
	_probe_timer = Timer.new()
	_probe_timer.wait_time = 2.0
	_probe_timer.timeout.connect(_on_probe_tick)
	add_child(_probe_timer)
	refresh_models()

func _process(delta: float) -> void:
	if not _busy:
		return
	_idle += delta
	if _idle > idle_timeout:
		_fail("delai depasse sans donnee ollama (" + str(int(idle_timeout)) + " s).")
		return
	match _state:
		"connecting":
			_poll_connecting()
		"requesting":
			_poll_requesting()
		"reading":
			_poll_reading()

## ---- liaison du serveur ollama au projet ----

func ensure_server() -> void:
	if alive:
		refresh_models()
		return
	if not _waiting_server:
		start_server()

func start_server() -> void:
	if _server_pid != -1:
		if OS.is_process_running(_server_pid):
			_waiting_server = true
			_wait_elapsed = 0.0
			_probe_timer.start()
			state_changed.emit(false, "serveur ollama deja lance par le projet (pid " + str(_server_pid) + "), nouvelle fenetre d attente...")
			var deb0: Node = get_node_or_null("/root/AIDebogger")
			if deb0 != null:
				deb0.log_project("ollama deja lance par le projet (pid " + str(_server_pid) + "), nouvelle fenetre d attente, aucun nouveau processus cree.")
			return
		OS.kill(_server_pid)
		_server_pid = -1
	var num_parallel: String = OS.get_environment("MK_NUM_PARALLEL")
	if num_parallel == "":
		num_parallel = "1"
	var keep_alive: String = OS.get_environment("MK_KEEP_ALIVE")
	if keep_alive == "":
		keep_alive = "5m"
	OS.set_environment("OLLAMA_NUM_PARALLEL", num_parallel)
	OS.set_environment("OLLAMA_KEEP_ALIVE", keep_alive)
	OS.set_environment("OLLAMA_HOST", "127.0.0.1:11434")
	var exe: String = "ollama"
	if OS.has_feature("windows"):
		exe = "ollama.exe"
	var args: PackedStringArray = PackedStringArray(["serve"])
	_server_pid = OS.create_process(exe, args)
	if _server_pid == -1:
		state_changed.emit(false, "lancement d ollama impossible (installe et dans le path ?)")
		var deb: Node = get_node_or_null("/root/AIDebogger")
		if deb != null:
			deb.log_error("ollama introuvable : create_process a echoue.")
		return
	_waiting_server = true
	_wait_elapsed = 0.0
	_probe_timer.start()
	state_changed.emit(false, "ollama lance par le projet (pid " + str(_server_pid) + "), attente de reponse...")
	var deb2: Node = get_node_or_null("/root/AIDebogger")
	if deb2 != null:
		deb2.log_project("ollama lance par le projet (pid " + str(_server_pid) + ").")

func stop_server() -> void:
	_probe_timer.stop()
	_waiting_server = false
	if _server_pid != -1:
		OS.kill(_server_pid)
		_server_pid = -1
		alive = false
		state_changed.emit(false, "serveur ollama arrete par le projet.")
		var deb: Node = get_node_or_null("/root/AIDebogger")
		if deb != null:
			deb.log_project("serveur ollama arrete par le projet.")

func is_server_owned() -> bool:
	return _server_pid != -1

func _on_server_down() -> void:
	if auto_start_server and not _waiting_server:
		start_server()

func _on_probe_tick() -> void:
	_wait_elapsed += _probe_timer.wait_time
	if _wait_elapsed >= server_start_timeout:
		_waiting_server = false
		_probe_timer.stop()
		if _server_pid != -1 and not OS.is_process_running(_server_pid):
			state_changed.emit(false, "processus ollama arrete tout seul (pid " + str(_server_pid) + ") : port occupe ou binaire absent.")
			var debm: Node = get_node_or_null("/root/AIDebogger")
			if debm != null:
				debm.log_project("processus ollama (pid " + str(_server_pid) + ") arrete tout seul, une nouvelle tentative repartira proprement.")
			_server_pid = -1
		state_changed.emit(false, "ollama ne repond pas apres " + str(int(server_start_timeout)) + " s (lancez start_ollama.bat a la main ?).")
		var deb: Node = get_node_or_null("/root/AIDebogger")
		if deb != null:
			deb.log_project("ollama ne repond pas apres " + str(int(server_start_timeout)) + " s.")
		return
	refresh_models()

## ---- generation en flux ----

func generate_completion(prompt_id: String, prompt: String, model: String = "") -> void:
	if _busy:
		error_occurred.emit("client ollama occupe : une requete est deja en cours.")
		return
	var chosen: String = default_model
	if model != "":
		chosen = model
	var parsed: Array = _parse_host()
	var host_name: String = str(parsed[0])
	var host_port: int = int(parsed[1])
	_http = HTTPClient.new()
	var err: int = _http.connect_to_host(host_name, host_port)
	if err != OK:
		alive = false
		state_changed.emit(false, "connexion ollama impossible (" + str(err) + ")")
		error_occurred.emit("connexion ollama impossible (" + str(err) + ").")
		_http = null
		return
	_prompt_id = prompt_id
	_model = chosen
	_prompt = prompt
	_full = ""
	_idle = 0.0
	_buffer = PackedByteArray()
	_busy = true
	_state = "connecting"

func _parse_host() -> Array:
	var raw: String = host
	if raw.begins_with("http://"):
		raw = raw.substr(7)
	elif raw.begins_with("https://"):
		raw = raw.substr(8)
	var bits: PackedStringArray = raw.split(":", false)
	var host_name: String = "127.0.0.1"
	var host_port: int = 11434
	if bits.size() >= 2:
		host_name = bits[0]
		var port_val: int = int(bits[1])
		if port_val > 0:
			host_port = port_val
	elif bits.size() == 1:
		host_name = bits[0]
	return [host_name, host_port]

func _poll_connecting() -> void:
	var st: int = _http.get_status()
	if st == HTTPClient.STATUS_CONNECTED:
		_send_request()
	elif st == HTTPClient.STATUS_CONNECTING or st == HTTPClient.STATUS_RESOLVING:
		_http.poll()
	else:
		_fail("connexion ollama refusee (statut " + str(st) + ").")

func _send_request() -> void:
	var payload: Dictionary = {"model": _model, "prompt": _prompt, "stream": true}
	var headers: PackedStringArray = PackedStringArray(["Content-Type: application/json", "Accept: application/x-ndjson"])
	var body: String = JSON.stringify(payload)
	var err: int = _http.request(HTTPClient.METHOD_POST, "/api/generate", headers, body)
	if err != OK:
		_fail("envoi de la requete ollama impossible (" + str(err) + ").")
		return
	_state = "requesting"

func _poll_requesting() -> void:
	var st: int = _http.get_status()
	if st == HTTPClient.STATUS_REQUESTING:
		_http.poll()
		return
	if st == HTTPClient.STATUS_BODY:
		var code: int = _http.get_response_code()
		if code != 200:
			_fail("ollama http " + str(code) + " (serveur lance ? modele installe ?).")
			return
		_idle = 0.0
		_state = "reading"
		return
	_fail("requete ollama interrompue (statut " + str(st) + ").")

func _poll_reading() -> void:
	_http.poll()
	var chunk: PackedByteArray = _http.read_response_body_chunk()
	if chunk.size() > 0:
		_idle = 0.0
		_consume(chunk)
	if not _busy:
		return
	var st: int = _http.get_status()
	if st != HTTPClient.STATUS_BODY:
		_flush_buffer()
		_complete_response()

func _consume(chunk: PackedByteArray) -> void:
	_buffer.append_array(chunk)
	var newline_pos: int = _buffer.rfind(10)
	if newline_pos < 0:
		return
	var usable: PackedByteArray = _buffer.slice(0, newline_pos + 1)
	_buffer = _buffer.slice(newline_pos + 1)
	var text: String = usable.get_string_from_utf8()
	var lines: PackedStringArray = text.split("\n", false)
	for line in lines:
		if not _busy:
			break
		_parse_stream_line(line)

func _parse_stream_line(line: String) -> void:
	var trimmed: String = line.strip_edges()
	if trimmed.is_empty():
		return
	var json: JSON = JSON.new()
	if json.parse(trimmed) != OK:
		return
	var data: Dictionary = {}
	var parsed: Variant = json.data
	if parsed is Dictionary:
		data = parsed
	var token: String = str(data.get("response", ""))
	if token != "":
		_full += token
		token_received.emit(_prompt_id, token)
	if bool(data.get("done", false)):
		_complete_response()

func _flush_buffer() -> void:
	if _buffer.size() == 0:
		return
	var text: String = _buffer.get_string_from_utf8()
	_buffer = PackedByteArray()
	_parse_stream_line(text)

func _complete_response() -> void:
	if not _busy:
		return
	_busy = false
	_state = "idle"
	_http = null
	alive = true
	state_changed.emit(true, "ollama en ligne")
	response_received.emit(_prompt_id, _full)

func _fail(msg: String) -> void:
	if not _busy:
		return
	_busy = false
	_state = "idle"
	_http = null
	alive = false
	state_changed.emit(false, msg)
	error_occurred.emit(msg)

func refresh_models() -> void:
	var req: HTTPRequest = HTTPRequest.new()
	req.timeout = request_timeout
	add_child(req)
	req.request_completed.connect(_on_models_done.bind(req))
	var err: int = req.request(host + "/api/tags")
	if err != OK:
		alive = false
		state_changed.emit(false, "ollama injoignable (" + str(err) + ")")
		req.queue_free()
		_on_server_down()

func _on_models_done(_result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, node: HTTPRequest) -> void:
	node.queue_free()
	if code != 200:
		alive = false
		state_changed.emit(false, "ollama injoignable (" + str(code) + ")")
		_on_server_down()
		return
	alive = true
	if _waiting_server:
		_waiting_server = false
		_wait_elapsed = 0.0
		_probe_timer.stop()
		state_changed.emit(true, "ollama en ligne (lie au projet)")
		var deb: Node = get_node_or_null("/root/AIDebogger")
		if deb != null:
			deb.log_project("ollama en ligne, liaison du processus reussie.")
	else:
		state_changed.emit(true, "ollama en ligne")
	var json: JSON = JSON.new()
	if json.parse(body.get_string_from_utf8()) != OK:
		return
	var data: Dictionary = {}
	var parsed: Variant = json.data
	if parsed is Dictionary:
		data = parsed
	var names: PackedStringArray = PackedStringArray()
	var models: Array = data.get("models", [])
	for m in models:
		var md: Dictionary = m
		names.append(str(md.get("name", "")))
	models_listed.emit(names)
