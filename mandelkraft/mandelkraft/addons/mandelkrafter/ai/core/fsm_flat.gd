class_name FsmFlat
extends RefCounted
## FsmFlat : machine a etats finie en table plate PackedInt32Array.
## transitions[etat * nb_events + event] = cible, -1 = transition
## interdite. aucune allocation apres construit(). plafonds 256 etats
## et 64 events.

const MAX_ETATS: int = 256
const MAX_EVENTS: int = 64

var _table: PackedInt32Array = PackedInt32Array()
var _nb_etats: int = 0
var _nb_events: int = 0

func construit(nb_etats: int, nb_events: int, transitions: Array) -> Dictionary:
	if nb_etats <= 0 or nb_etats > MAX_ETATS or nb_events <= 0 or nb_events > MAX_EVENTS:
		return {"ok": false, "error": "dimensions invalides (max 256 etats, 64 events)"}
	_nb_etats = nb_etats
	_nb_events = nb_events
	_table = PackedInt32Array()
	_table.resize(nb_etats * nb_events)
	for i: int in _table.size():
		_table[i] = -1
	for t: Variant in transitions:
		var tr: Array = t as Array
		if tr == null or tr.size() != 3:
			_nb_etats = 0
			return {"ok": false, "error": "transition mal formee (etat, event, cible)"}
		var e: int = int(tr[0])
		var v: int = int(tr[1])
		var c: int = int(tr[2])
		if e < 0 or e >= nb_etats or v < 0 or v >= nb_events or c < 0 or c >= nb_etats:
			_nb_etats = 0
			return {"ok": false, "error": "transition hors bornes"}
		_table[e * nb_events + v] = c
	return {"ok": true, "error": ""}

func avance(etat: int, event: int) -> Dictionary:
	if _nb_etats == 0:
		return {"ok": false, "etat": -1, "error": "machine non construite"}
	if etat < 0 or etat >= _nb_etats or event < 0 or event >= _nb_events:
		return {"ok": false, "etat": -1, "error": "etat ou event hors bornes"}
	var c: int = _table[etat * _nb_events + event]
	if c < 0:
		return {"ok": false, "etat": -1, "error": "transition interdite"}
	return {"ok": true, "etat": c, "error": ""}

func nb_etats() -> int:
	return _nb_etats

func nb_events() -> int:
	return _nb_events
