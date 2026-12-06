class_name NetHeartbeat
extends RefCounted

## battement de coeur du hub ENet : ping / pong periodiques, detection de
## rupture par delai d inactivite, purge des pairs muets. horloge injectable
## (Callable rendant des millisecondes) pour des tests deterministes, temps
## reel par defaut. aucun reseau propre, aucun arbre de scene.
## typage strict, ascii pur.

const DEFAULT_TIMEOUT_MS: int = 15000
const MAX_PEERS: int = 64

static var _shared_inst: NetHeartbeat = null

static func shared() -> NetHeartbeat:
	## instance unique partagee (motif telemetry) : l interface, le TOOL
	## heart_status et la couche reseau voient le MEME etat de surveillance.
	if _shared_inst == null:
		_shared_inst = NetHeartbeat.new()
	return _shared_inst

var timeout_ms: int = DEFAULT_TIMEOUT_MS:
	set(value):
		## delai borne (clampi 1000-120000) : une valeur absurde ne desactive
		## jamais la detection de rupture.
		timeout_ms = clampi(value, 1000, 120000)
var clock: Callable = Callable()

var _peers: Dictionary = {}

func _now() -> int:
	if clock.is_valid():
		return int(clock.call())
	return Time.get_ticks_msec()

func register_peer(id: String) -> Dictionary:
	## enregistre un pair surveille. doublon refuse, plafond 64.
	var out: Dictionary = {"ok": false, "error": ""}
	if id == "":
		out["error"] = "identifiant de pair vide"
		return out
	if _peers.has(id):
		out["error"] = "pair deja enregistre : " + id
		return out
	if _peers.size() >= MAX_PEERS:
		out["error"] = "plafond de pairs atteint (" + str(MAX_PEERS) + ")"
		return out
	var t: int = _now()
	_peers[id] = {"ping": t, "pong": -1}
	out["ok"] = true
	return out

func unregister_peer(id: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	if not _peers.has(id):
		out["error"] = "pair inconnu : " + id
		return out
	_peers.erase(id)
	out["ok"] = true
	return out

func peer_count() -> int:
	return _peers.size()

func mark_ping(id: String) -> Dictionary:
	## note l envoi d un ping vers le pair.
	return _mark(id, "ping")

func mark_pong(id: String) -> Dictionary:
	## note la reception d un pong du pair.
	return _mark(id, "pong")

func mark_ping_all() -> int:
	## note un ping vers TOUS les pairs surveilles (envoi periodique de la
	## couche reseau) ; rend le nombre de pairs marques.
	var n: int = 0
	for id in _peers.keys():
		var p: Dictionary = _peers[id]
		p["ping"] = _now()
		n += 1
	return n

func is_alive(id: String) -> bool:
	## vivant si le dernier signal du pair date de moins de timeout_ms.
	## un pair jamais repondu reste vivant pendant le delai apres son
	## dernier ping (grace du demarrage).
	if not _peers.has(id):
		return false
	var p: Dictionary = _peers[id]
	var t: int = _now()
	var dernier: int = int(p.get("ping", t))
	var pong: int = int(p.get("pong", -1))
	if pong >= 0:
		dernier = maxi(dernier, pong)
	return (t - dernier) <= timeout_ms

func dead_peers() -> Array:
	## identifiants des pairs muets depuis plus de timeout_ms.
	var morts: Array = []
	for id in _peers.keys():
		if not is_alive(str(id)):
			morts.append(str(id))
	morts.sort()
	return morts

func purge_dead() -> Array:
	## retire tous les pairs muets et rend la liste de leurs identifiants.
	var morts: Array = dead_peers()
	for id in morts:
		_peers.erase(id)
	return morts

func stats() -> Dictionary:
	## {pairs, vivants, morts, timeout_ms}.
	var vivants: int = 0
	for id in _peers.keys():
		if is_alive(str(id)):
			vivants += 1
	return {"pairs": _peers.size(), "vivants": vivants, "morts": _peers.size() - vivants, "timeout_ms": timeout_ms}

func _mark(id: String, champ: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	if not _peers.has(id):
		out["error"] = "pair inconnu : " + id
		return out
	var p: Dictionary = _peers[id]
	p[champ] = _now()
	out["ok"] = true
	return out
