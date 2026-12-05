extends Node
## SagaClient : connecteur cloud multi-fournisseur (api google Gemini,
## protocol generatecontent, reponse complete, pas de flux ndjson). memes
## signaux qu ollamaclient (response_received, error_occurred,
## token_received, state_changed) : le moteur agent bascule dessus quand le
## modele actif commence par "gemini". fenetre de contexte massive : les
## taches d architecture lourde peuvent partir en cloud, le repetitif reste
## en local. la cle vient de la propriete api_key ou de la variable
## d environnement SAGA_API_KEY. pas de class_name : autoload, acces par
## /root/SagaClient (un class_name du meme nom cacherait l autoload).

signal response_received(prompt_id: String, content: String)
signal error_occurred(error_msg: String)
signal token_received(prompt_id: String, chunk: String)
signal state_changed(active: bool, detail: String)

@export var api_key: String = ""
@export var default_model: String = "gemini-2.0-flash"
@export var request_timeout: float = 60.0

## v6.25 : catalogue des modeles Gemini (api google) connus du connecteur.
## convention de nommage : la societe et ses modeles gardent le nom Gemini ;
## Saga ne designe que le connecteur du projet (commande /saga, cle
## SAGA_API_KEY, autoload SagaClient). un modele hors catalogue reste
## utilisable : de nouveaux modeles Gemini sortent regulierement.
const KNOWN_MODELS: Array = [
	"gemini-flash-latest",
	"gemini-2.0-flash",
	"gemini-2.0-flash-lite",
	"gemini-2.5-flash",
	"gemini-2.5-flash-lite",
	"gemini-2.5-pro",
	"gemini-3.8-flash",
	"gemini-3.6-flash",
	"gemini-3.5-flash-lite",
	"gemini-4-carbon",
	"gemini-4-argon",
]

func list_models() -> Array:
	return KNOWN_MODELS.duplicate()

func is_known_model(nom: String) -> bool:
	return KNOWN_MODELS.has(nom)

var _busy: bool = false
var _prompt_id: String = ""

func generate_completion(prompt_id: String, prompt: String, model: String = "") -> void:
	if _busy:
		error_occurred.emit("client saga occupe : une requete est deja en cours.")
		return
	var key: String = api_key
	if key == "":
		key = OS.get_environment("SAGA_API_KEY")
	if key == "":
		key = OS.get_environment("GEMINI_API_KEY")
	if key == "":
		state_changed.emit(false, "cle saga absente (api_key ou SAGA_API_KEY)")
		error_occurred.emit("ERROR: cle api saga absente : remplissez /saga <cle> ou la variable d environnement SAGA_API_KEY.")
		return
	var chosen: String = default_model
	if model != "":
		chosen = model
	_prompt_id = prompt_id
	_busy = true
	state_changed.emit(true, "saga : requete vers " + chosen + "...")
	var url: String = "https://generativelanguage.googleapis.com/v1beta/models/" + chosen + ":generateContent?key=" + key
	var payload: Dictionary = {
		"contents": [
			{"role": "user", "parts": [{"text": prompt}]}
		],
		"generationConfig": {"temperature": 0.2, "maxOutputTokens": 8192}
	}
	var headers: PackedStringArray = PackedStringArray(["Content-Type: application/json"])
	var req: HTTPRequest = HTTPRequest.new()
	req.timeout = request_timeout
	add_child(req)
	req.request_completed.connect(_on_done.bind(req))
	var err: int = req.request(url, headers, HTTPClient.METHOD_POST, JSON.stringify(payload))
	if err != OK:
		_busy = false
		req.queue_free()
		state_changed.emit(false, "envoi saga impossible")
		error_occurred.emit("ERROR: envoi de la requete saga impossible (" + str(err) + ").")

func _on_done(_result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, req: HTTPRequest) -> void:
	req.queue_free()
	_busy = false
	if code != 200:
		state_changed.emit(false, "saga http " + str(code))
		error_occurred.emit("ERROR: saga http " + str(code) + " : " + body.get_string_from_utf8().substr(0, 300))
		return
	var json: JSON = JSON.new()
	if json.parse(body.get_string_from_utf8()) != OK:
		error_occurred.emit("ERROR: reponse saga illisible.")
		return
	var root: Dictionary = {}
	var parsed: Variant = json.data
	if parsed is Dictionary:
		root = parsed
	var text_out: String = ""
	var candidates: Array = root.get("candidates", [])
	if candidates.size() > 0:
		var cand: Dictionary = candidates[0]
		var content: Dictionary = {}
		var cval: Variant = cand.get("content", {})
		if cval is Dictionary:
			content = cval
		var parts: Array = content.get("parts", [])
		if parts.size() > 0:
			var part: Dictionary = parts[0]
			text_out = str(part.get("text", ""))
	state_changed.emit(true, "saga en ligne")
	token_received.emit(_prompt_id, text_out)
	response_received.emit(_prompt_id, text_out)
