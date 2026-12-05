extends Node
## SagaStream : connecteur cloud saga en flux (server-sent events).
## ce script remplace le fichier derriere l autoload SagaClient via
## build_mandelkraft_saga.ps1 : memes signaux et memes proprietes que
## saga_client.gd (response_received, error_occurred, token_received,
## state_changed ; api_key, default_model, request_timeout,
## generate_completion(prompt_id, prompt, model)). le flux sse envoie une
## ligne data: {json} par fragment ; chaque fragment apporte un delta de
## texte emis par token_received, la reponse complete par response_received
## a la fin du flux. httpclient non bloquant + tls (tls_options.client()),
## poll par frame, decoupage du tampon sur les fins de ligne (octet 10,
## jamais au milieu d une sequence utf8), delai d inactivite 600 s remis a
## zero a chaque fragment. pas de class_name : autoload, acces par
## /root/SagaClient (un class_name du meme nom cacherait l autoload).

signal response_received(prompt_id: String, content: String)
signal error_occurred(error_msg: String)
signal token_received(prompt_id: String, chunk: String)
signal state_changed(active: bool, detail: String)

@export var api_key: String = ""
@export var default_model: String = "gemini-2.0-flash"
@export var request_timeout: float = 60.0
@export var idle_timeout: float = 600.0

const API_HOST: String = "generativelanguage.googleapis.com"
const API_PORT: int = 443
const API_PATH: String = "/v1beta/models/"

var _http: HTTPClient = null
var _state: String = "idle"
var _busy: bool = false
var _prompt_id: String = ""
var _model: String = ""
var _prompt: String = ""
var _key: String = ""
var _full: String = ""
var _idle: float = 0.0
var _buffer: PackedByteArray = PackedByteArray()

func _process(delta: float) -> void:
	if not _busy:
		return
	_idle += delta
	if _idle > idle_timeout:
		_fail("delai depasse sans donnee saga (" + str(int(idle_timeout)) + " s).")
		return
	match _state:
		"connecting":
			_poll_connecting()
		"requesting":
			_poll_requesting()
		"reading":
			_poll_reading()

func generate_completion(prompt_id: String, prompt: String, model: String = "") -> void:
	if _busy:
		error_occurred.emit("client saga occupe : une requete est deja en cours.")
		return
	var key: String = _pick_key()
	if key == "":
		state_changed.emit(false, "cle saga absente (api_key ou SAGA_API_KEY)")
		error_occurred.emit("ERROR: cle api saga absente : remplissez /saga <cle> ou la variable d environnement SAGA_API_KEY.")
		return
	var chosen: String = default_model
	if model != "":
		chosen = model
	var tls: TLSOptions = TLSOptions.client()
	_http = HTTPClient.new()
	var err: int = _http.connect_to_host(API_HOST, API_PORT, tls)
	if err != OK:
		_http = null
		state_changed.emit(false, "connexion saga impossible (" + str(err) + ")")
		error_occurred.emit("ERROR: connexion saga impossible (" + str(err) + ").")
		return
	_prompt_id = prompt_id
	_model = chosen
	_prompt = prompt
	_key = key
	_full = ""
	_idle = 0.0
	_buffer = PackedByteArray()
	_busy = true
	_state = "connecting"
	state_changed.emit(true, "saga : requete en flux vers " + chosen + "...")

func _pick_key() -> String:
	if api_key != "":
		return api_key
	var key: String = OS.get_environment("SAGA_API_KEY")
	if key == "":
		key = OS.get_environment("GEMINI_API_KEY")
	return key

func _poll_connecting() -> void:
	var st: int = _http.get_status()
	if st == HTTPClient.STATUS_CONNECTED:
		_send_request()
	elif st == HTTPClient.STATUS_CONNECTING or st == HTTPClient.STATUS_RESOLVING:
		_http.poll()
	else:
		_fail("connexion saga refusee (statut " + str(st) + ").")

func _build_request_path(model: String, key: String) -> String:
	return API_PATH + model + ":streamGenerateContent?alt=sse&key=" + key

func _send_request() -> void:
	var path: String = _build_request_path(_model, _key)
	var payload: Dictionary = {
		"contents": [
			{"role": "user", "parts": [{"text": _prompt}]}
		],
		"generationConfig": {"temperature": 0.2, "maxOutputTokens": 8192}
	}
	var headers: PackedStringArray = PackedStringArray(["Content-Type: application/json", "Accept: text/event-stream"])
	var err: int = _http.request(HTTPClient.METHOD_POST, path, headers, JSON.stringify(payload))
	if err != OK:
		_fail("envoi de la requete saga impossible (" + str(err) + ").")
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
			_fail("saga http " + str(code) + " (cle valide ? modele existant ?).")
			return
		_idle = 0.0
		_state = "reading"
		return
	_fail("requete saga interrompue (statut " + str(st) + ").")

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
		var info: Dictionary = parse_sse_line(line)
		if not bool(info.get("valid", false)):
			continue
		var delta: String = str(info.get("text", ""))
		if delta != "":
			_full += delta
			token_received.emit(_prompt_id, delta)
		if bool(info.get("done", false)):
			_complete_response()
			return

func parse_sse_line(line: String) -> Dictionary:
	## extrait {"valid": bool, "text": String, "done": bool} d une ligne sse.
	## methode pure : testee sans reseau par tests/saga_stream_test.gd.
	var trimmed: String = line.strip_edges()
	if not trimmed.begins_with("data:"):
		return {"valid": false, "text": "", "done": false}
	var raw: String = trimmed.substr(5).strip_edges()
	if raw == "":
		return {"valid": false, "text": "", "done": false}
	var json: JSON = JSON.new()
	if json.parse(raw) != OK:
		return {"valid": false, "text": "", "done": false}
	var root: Dictionary = {}
	var parsed: Variant = json.data
	if not (parsed is Dictionary):
		return {"valid": false, "text": "", "done": false}
	root = parsed
	var delta: String = ""
	var done: bool = false
	var candidates: Array = root.get("candidates", [])
	if candidates.size() > 0:
		var cand: Dictionary = {}
		var cval: Variant = candidates[0]
		if cval is Dictionary:
			cand = cval
			var finish: String = str(cand.get("finishReason", ""))
			if finish != "":
				done = true
			var content: Dictionary = {}
			var cval2: Variant = cand.get("content", {})
			if cval2 is Dictionary:
				content = cval2
				var parts: Array = content.get("parts", [])
				for p in parts:
					var part: Dictionary = {}
					if p is Dictionary:
						part = p
						delta += str(part.get("text", ""))
	return {"valid": true, "text": delta, "done": done}

func _flush_buffer() -> void:
	if _buffer.size() == 0:
		return
	var text: String = _buffer.get_string_from_utf8()
	_buffer = PackedByteArray()
	var info: Dictionary = parse_sse_line(text)
	if bool(info.get("valid", false)):
		var delta: String = str(info.get("text", ""))
		if delta != "":
			_full += delta
			token_received.emit(_prompt_id, delta)

func _complete_response() -> void:
	if not _busy:
		return
	_busy = false
	_state = "idle"
	_http = null
	state_changed.emit(true, "saga en ligne")
	response_received.emit(_prompt_id, _full)

func _fail(msg: String) -> void:
	if not _busy:
		return
	_busy = false
	_state = "idle"
	_http = null
	state_changed.emit(false, msg)
	error_occurred.emit(msg)
