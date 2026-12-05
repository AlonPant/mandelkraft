class_name HealthWebhooks
extends RefCounted
## HealthWebhooks : webhooks de sante des deploiements.
##  - register(nom, url, events) : abonne un webhook a des evenements
##    (deploy, crash, health, mission) ; plafond 8, doublon refuse ;
##  - build_payload(evenement, donnees) : charge utile normalisee (pure) ;
##  - notify(evenement, donnees) : corps JSON par webhook abonne ; sender
##    injectable (Callable (url, corps) -> Dictionary), sinon mise en file
##    sortante plafonnee a 32 (take_outgoing) ;
##  - history plafonnee 32, stats, clear_history.
## typage strict, ascii : AUCUN appel reseau direct dans ce module.

var sender: Callable = Callable()

const MAX_WEBHOOKS: int = 8
const MAX_HISTORY: int = 32
const MAX_OUT: int = 32
const EVENTS: Array = ["deploy", "crash", "health", "mission"]

var _hooks: Dictionary = {}
var _history: Array = []
var _out: Array = []

static var _shared_inst: RefCounted = null

static func shared() -> RefCounted:
	if _shared_inst == null:
		_shared_inst = load("res://addons/mandelkrafter/ai/net/health_webhook.gd").new()
	return _shared_inst

func _nom_valide(nom: String) -> bool:
	if nom.is_empty() or nom.length() > 32:
		return false
	var rx: RegEx = RegEx.new()
	rx.compile("^[a-z0-9_]+$")
	return rx.search(nom) != null

func register(nom: String, url: String, events: Array) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	if not _nom_valide(nom):
		out["error"] = "nom de webhook invalide (a-z, 0-9, _ ; 32 maximum)"
		return out
	var u: String = url.strip_edges()
	if not (u.begins_with("http://") or u.begins_with("https://")) or u.length() > 256:
		out["error"] = "url invalide (http ou https, 256 caracteres maximum)"
		return out
	if _hooks.has(nom):
		out["error"] = "webhook deja enregistre : " + nom
		return out
	if _hooks.size() >= MAX_WEBHOOKS:
		out["error"] = "plafond de webhooks atteint (" + str(MAX_WEBHOOKS) + ")"
		return out
	var abonnements: Array = []
	for e in events:
		var ev: String = str(e)
		if not (EVENTS as Array).has(ev):
			out["error"] = "evenement inconnu : " + ev
			return out
		if not (abonnements as Array).has(ev):
			abonnements.append(ev)
	if (abonnements as Array).is_empty():
		out["error"] = "au moins un evenement est requis"
		return out
	_hooks[nom] = {"url": u, "events": abonnements}
	out["ok"] = true
	return out

func unregister(nom: String) -> bool:
	return _hooks.erase(nom)

func list_webhooks() -> Array:
	var out: Array = []
	for k in _hooks:
		out.append(str(k))
	out.sort()
	return out

func subscribed(evenement: String) -> Array:
	var out: Array = []
	for k in _hooks:
		var h: Dictionary = _hooks[k]
		if (h.get("events", []) as Array).has(evenement):
			out.append(str(k))
	out.sort()
	return out

func build_payload(evenement: String, donnees: Variant) -> Dictionary:
	return {"evenement": evenement, "horodatage": Time.get_datetime_string_from_system(true), "donnees": donnees, "source": "mandelkraft"}

func notify(evenement: String, donnees: Variant) -> Array:
	var resultats: Array = []
	for nom in subscribed(evenement):
		var h: Dictionary = _hooks[nom]
		var url: String = str(h.get("url", ""))
		var corps: String = JSON.stringify(build_payload(evenement, donnees))
		var entree: Dictionary = {"nom": nom, "url": url, "evenement": evenement, "ok": false, "erreur": ""}
		if sender.is_valid():
			var r: Variant = sender.call(url, corps)
			if r is Dictionary:
				var rd: Dictionary = r
				entree["ok"] = bool(rd.get("ok", false))
				entree["erreur"] = str(rd.get("error", ""))
			else:
				entree["ok"] = bool(r)
		else:
			if _out.size() < MAX_OUT:
				_out.append({"nom": nom, "url": url, "corps": corps})
			entree["erreur"] = "mise en file sortante (aucun sender injecte)"
		resultats.append(entree)
		_history.append(entree)
		while _history.size() > MAX_HISTORY:
			_history.remove_at(0)
	return resultats

func take_outgoing() -> Array:
	var copie: Array = _out.duplicate(true)
	_out.clear()
	return copie

func history() -> Array:
	return _history.duplicate(true)

func clear_history() -> void:
	_history.clear()

func stats() -> Dictionary:
	return {"webhooks": _hooks.size(), "decisions": _history.size(), "en_file": _out.size()}
