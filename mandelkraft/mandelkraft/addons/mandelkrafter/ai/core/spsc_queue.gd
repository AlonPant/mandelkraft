class_name SpscQueue
extends RefCounted
## SpscQueue : file circulaire d entiers pre-allouee (PackedInt64Array),
## producteur unique / consommateur unique. push/pop en O(1), aucune
## reallocation apres construction. refus comptes (plein, vide).

const MIN_CAPACITE: int = 2
const MAX_CAPACITE: int = 65536

var _cases: PackedInt64Array = PackedInt64Array()
var _capacite: int = 0
var _tete: int = 0
var _queue: int = 0
var _taille: int = 0
var _refus_plein: int = 0
var _refus_vide: int = 0

func _init(capacite: int = 256) -> void:
	var c: int = capacite
	if c < MIN_CAPACITE:
		c = MIN_CAPACITE
	if c > MAX_CAPACITE:
		c = MAX_CAPACITE
	_capacite = c
	_cases.resize(c)

func push(valeur: int) -> bool:
	if _taille >= _capacite:
		_refus_plein += 1
		return false
	_cases[_queue] = valeur
	_queue = (_queue + 1) % _capacite
	_taille += 1
	return true

func pop() -> Dictionary:
	if _taille <= 0:
		_refus_vide += 1
		return {"ok": false, "valeur": 0, "error": "file vide"}
	var v: int = _cases[_tete]
	_tete = (_tete + 1) % _capacite
	_taille -= 1
	return {"ok": true, "valeur": v, "error": ""}

func taille() -> int:
	return _taille

func capacite() -> int:
	return _capacite

func stats() -> Dictionary:
	return {"capacite": _capacite, "taille": _taille, "refus_plein": _refus_plein, "refus_vide": _refus_vide}
