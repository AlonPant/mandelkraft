class_name JsonInplace
extends RefCounted
## JsonInplace : parseur JSON direct sur PackedByteArray (automate a
## etats, descente recursive). la structure est parcourue octet par octet
## sans chaine intermediaire ; seules les chaines JSON sont extraites en
## une copie bornee. plafonds : profondeur 32, cles 1024 par objet,
## elements 4096 par tableau, chaines 4096 octets.

const MAX_PROFONDEUR: int = 32
const MAX_CLES: int = 1024
const MAX_ELEMENTS: int = 4096
const MAX_CHAINE: int = 4096

var _octets: PackedByteArray = PackedByteArray()
var _pos: int = 0
var _erreur: String = ""

func parse(octets: PackedByteArray) -> Dictionary:
	_octets = octets
	_pos = 0
	_erreur = ""
	_sauter_blancs()
	var valeur: Variant = _valeur(0)
	if _erreur != "":
		return {"ok": false, "valeur": null, "error": _erreur, "octets_lus": _pos}
	_sauter_blancs()
	if _pos < _octets.size():
		return {"ok": false, "valeur": null, "error": "donnees apres la valeur principale", "octets_lus": _pos}
	return {"ok": true, "valeur": valeur, "error": "", "octets_lus": _pos}

func parse_texte(texte: String) -> Dictionary:
	return parse(texte.to_utf8_buffer())

func _sauter_blancs() -> void:
	while _pos < _octets.size():
		var c: int = _octets[_pos]
		if c == 32 or c == 9 or c == 10 or c == 13:
			_pos += 1
		else:
			break

func _valeur(profondeur: int) -> Variant:
	if profondeur > MAX_PROFONDEUR:
		_erreur = "profondeur maximale depassee"
		return null
	if _pos >= _octets.size():
		_erreur = "fin inattendue"
		return null
	var c: int = _octets[_pos]
	if c == 123:
		return _objet(profondeur)
	if c == 91:
		return _tableau(profondeur)
	if c == 34:
		return _chaine()
	if c == 116:
		return _mot("true", true)
	if c == 102:
		return _mot("false", false)
	if c == 110:
		return _mot("null", null)
	return _nombre()

func _mot(attendu: String, valeur: Variant) -> Variant:
	var n: int = attendu.length()
	if _pos + n > _octets.size():
		_erreur = "mot incomplet : " + attendu
		return null
	for i: int in n:
		if _octets[_pos + i] != attendu.unicode_at(i):
			_erreur = "mot attendu : " + attendu
			return null
	_pos += n
	return valeur

func _chaine() -> String:
	_pos += 1
	var octets: PackedByteArray = PackedByteArray()
	while _pos < _octets.size():
		var c: int = _octets[_pos]
		if c == 34:
			_pos += 1
			return octets.get_string_from_utf8()
		if c == 92:
			if _pos + 1 >= _octets.size():
				break
			var e: int = _octets[_pos + 1]
			if e == 34 or e == 92 or e == 47:
				octets.append(e)
				_pos += 2
			elif e == 110:
				octets.append(10)
				_pos += 2
			elif e == 116:
				octets.append(9)
				_pos += 2
			elif e == 114:
				octets.append(13)
				_pos += 2
			elif e == 117 and _pos + 5 < _octets.size():
				var code: int = _hex_code(_pos + 2)
				if code < 0:
					return ""
				_utf8(octets, code)
				_pos += 6
			else:
				_erreur = "echappement inconnu"
				return ""
		else:
			octets.append(c)
			_pos += 1
		if octets.size() > MAX_CHAINE:
			_erreur = "chaine trop longue"
			return ""
	_erreur = "guillemet fermant manquant"
	return ""

func _hex_code(depart: int) -> int:
	var code: int = 0
	for i: int in 4:
		var c: int = _octets[depart + i]
		var d: int = -1
		if c >= 48 and c <= 57:
			d = c - 48
		elif c >= 97 and c <= 102:
			d = c - 87
		elif c >= 65 and c <= 70:
			d = c - 55
		if d < 0:
			_erreur = "chiffre hexa invalide"
			return -1
		code = code * 16 + d
	return code

func _utf8(octets: PackedByteArray, code: int) -> void:
	if code <= 127:
		octets.append(code)
	elif code <= 2047:
		octets.append(192 + (code >> 6))
		octets.append(128 + (code & 63))
	else:
		octets.append(224 + (code >> 12))
		octets.append(128 + ((code >> 6) & 63))
		octets.append(128 + (code & 63))

func _nombre() -> Variant:
	var depart: int = _pos
	if _pos < _octets.size() and (_octets[_pos] == 45 or _octets[_pos] == 43):
		_pos += 1
	var entier: bool = true
	while _pos < _octets.size():
		var c: int = _octets[_pos]
		if c >= 48 and c <= 57:
			_pos += 1
		elif c == 46 or c == 101 or c == 69 or c == 45 or c == 43:
			entier = false
			_pos += 1
		else:
			break
	if _pos == depart:
		_erreur = "valeur inattendue"
		return null
	var texte: String = _octets.slice(depart, _pos).get_string_from_utf8()
	if entier:
		return int(texte)
	return texte.to_float()

func _objet(profondeur: int) -> Dictionary:
	_pos += 1
	var sortie: Dictionary = {}
	var compteur: int = 0
	_sauter_blancs()
	if _pos < _octets.size() and _octets[_pos] == 125:
		_pos += 1
		return sortie
	while _pos < _octets.size():
		compteur += 1
		if compteur > MAX_CLES:
			_erreur = "trop de cles"
			return {}
		_sauter_blancs()
		if _pos >= _octets.size() or _octets[_pos] != 34:
			_erreur = "cle attendue"
			return {}
		var cle: String = _chaine()
		if _erreur != "":
			return {}
		_sauter_blancs()
		if _pos >= _octets.size() or _octets[_pos] != 58:
			_erreur = "deux-points attendu"
			return {}
		_pos += 1
		_sauter_blancs()
		sortie[cle] = _valeur(profondeur + 1)
		if _erreur != "":
			return {}
		_sauter_blancs()
		if _pos < _octets.size() and _octets[_pos] == 44:
			_pos += 1
			continue
		if _pos < _octets.size() and _octets[_pos] == 125:
			_pos += 1
			return sortie
		_erreur = "virgule ou accolade fermante attendue"
		return {}
	_erreur = "accolade fermante manquante"
	return {}

func _tableau(profondeur: int) -> Array:
	_pos += 1
	var sortie: Array = []
	_sauter_blancs()
	if _pos < _octets.size() and _octets[_pos] == 93:
		_pos += 1
		return sortie
	while _pos < _octets.size():
		if sortie.size() >= MAX_ELEMENTS:
			_erreur = "trop d elements"
			return []
		_sauter_blancs()
		sortie.append(_valeur(profondeur + 1))
		if _erreur != "":
			return []
		_sauter_blancs()
		if _pos < _octets.size() and _octets[_pos] == 44:
			_pos += 1
			continue
		if _pos < _octets.size() and _octets[_pos] == 93:
			_pos += 1
			return sortie
		_erreur = "virgule ou crochet fermant attendu"
		return []
	_erreur = "crochet fermant manquant"
	return []
