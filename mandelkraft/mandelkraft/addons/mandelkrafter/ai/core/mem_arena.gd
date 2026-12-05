class_name MemArena
extends RefCounted
## MemArena : arene memoire contigue pre-allouee (PackedByteArray) avec
## bump pointer. allouer() avance le curseur et renvoie un offset aligne,
## ecrire()/lire() copient des octets bornes, reinitialiser() remet le
## curseur a zero sans desallouer. aucun reseau, aucun fichier, plafonds.

const MIN_CAPACITE: int = 256
const MAX_CAPACITE: int = 4194304
const ALIGNEMENT: int = 8

var _octets: PackedByteArray = PackedByteArray()
var _capacite: int = 0
var _curseur: int = 0
var _allocations: int = 0
var _reinitialisations: int = 0

func _init(capacite: int = 65536) -> void:
	var c: int = capacite
	if c < MIN_CAPACITE:
		c = MIN_CAPACITE
	if c > MAX_CAPACITE:
		c = MAX_CAPACITE
	_capacite = c
	_octets.resize(c)

func allouer(taille: int) -> Dictionary:
	if taille <= 0 or taille > _capacite:
		return {"ok": false, "offset": -1, "error": "taille invalide : " + str(taille)}
	var depart: int = _curseur
	var reste: int = depart % ALIGNEMENT
	if reste != 0:
		depart += ALIGNEMENT - reste
	if depart + taille > _capacite:
		return {"ok": false, "offset": -1, "error": "arene pleine"}
	_curseur = depart + taille
	_allocations += 1
	return {"ok": true, "offset": depart, "error": ""}

func ecrire(offset: int, donnees: PackedByteArray) -> bool:
	if offset < 0 or offset + donnees.size() > _capacite:
		return false
	for i: int in donnees.size():
		_octets[offset + i] = donnees[i]
	return true

func lire(offset: int, taille: int) -> PackedByteArray:
	if offset < 0 or taille <= 0 or offset + taille > _capacite:
		return PackedByteArray()
	return _octets.slice(offset, offset + taille)

func reinitialiser() -> void:
	_curseur = 0
	_reinitialisations += 1

func stats() -> Dictionary:
	return {"capacite": _capacite, "utilise": _curseur, "libre": _capacite - _curseur, "allocations": _allocations, "reinitialisations": _reinitialisations}
