class_name MuxTcpMux
extends RefCounted

## Multiplexeur de trames TCP non bloquant. Une trame = canal (1 octet),
## sequence (2 octets), longueur (2 octets), charge. L emission encode la
## trame d un coup ; la reception suit le motif poll : on alimente le
## tampon avec les octets arrives puis on extrait TOUTES les trames
## completes sans jamais bloquer (trame incomplete = reste en tampon).
## Aucun socket ici : le transport reste NetPeer / EnetHub.

const TETE: int = 5
const CANAL_MAX: int = 255
const SEQ_MAX: int = 65535

var _tampon: PackedByteArray = PackedByteArray()
var _octets_recus: int = 0
var _trames_recues: int = 0
var _trames_emises: int = 0
var _erreurs: int = 0

func encoder(canal: int, seq: int, charge: PackedByteArray) -> PackedByteArray:
	## encode une trame complete. canal 0-255, seq 0-65535,
	## charge 0-65535 octets. argument invalide = tampon vide.
	var c: int = clampi(canal, 0, CANAL_MAX)
	if canal < 0 or canal > CANAL_MAX:
		return PackedByteArray()
	var q: int = clampi(seq, 0, SEQ_MAX)
	if seq < 0 or seq > SEQ_MAX:
		return PackedByteArray()
	if charge.size() > 65535:
		return PackedByteArray()
	var trame: PackedByteArray = PackedByteArray()
	trame.resize(TETE + charge.size())
	trame[0] = c
	trame[1] = (q >> 8) & 255
	trame[2] = q & 255
	trame[3] = (charge.size() >> 8) & 255
	trame[4] = charge.size() & 255
	for i: int in range(charge.size()):
		trame[TETE + i] = charge[i]
	_trames_emises += 1
	return trame

func alimente(octets: PackedByteArray) -> void:
	## ajoute les octets arrives au tampon de reception.
	if octets.size() == 0:
		return
	_tampon.append_array(octets)
	_octets_recus += octets.size()

func extraire() -> Array:
	## extrait toutes les trames completes du tampon (motif poll).
	## retour : tableau de {canal, seq, charge}.
	var sorties: Array = []
	while _tampon.size() >= TETE:
		var longueur: int = (_tampon[3] << 8) | _tampon[4]
		if _tampon.size() < TETE + longueur:
			break
		var canal: int = _tampon[0]
		var seq: int = (_tampon[1] << 8) | _tampon[2]
		var charge: PackedByteArray = PackedByteArray()
		if longueur > 0:
			charge = _tampon.slice(TETE, TETE + longueur)
		sorties.append({"canal": canal, "seq": seq, "charge": charge})
		_trames_recues += 1
		var reste: PackedByteArray = PackedByteArray()
		if _tampon.size() > TETE + longueur:
			reste = _tampon.slice(TETE + longueur, _tampon.size())
		_tampon = reste
	return sorties

func en_attente_octets() -> int:
	return _tampon.size()

func trame_incomplete() -> bool:
	## vrai si le tampon contient une tete dont la charge n est pas
	## encore arrivee (le poll la laissera en place).
	if _tampon.size() < TETE:
		return _tampon.size() > 0
	var longueur: int = (_tampon[3] << 8) | _tampon[4]
	return _tampon.size() < TETE + longueur

func stats() -> Dictionary:
	return {"emises": _trames_emises, "recues": _trames_recues, "erreurs": _erreurs, "octets_recus": _octets_recus}

func reset() -> void:
	_tampon = PackedByteArray()
	_octets_recus = 0
	_trames_recues = 0
	_trames_emises = 0
	_erreurs = 0

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	var d: Dictionary = {"marqueur": "v6-50"}
	var octets: PackedInt64Array = PackedInt64Array()
	for i: int in range(_tampon.size()):
		octets.append(int(_tampon[i]))
	d["_tampon"] = Array(octets)
	d["_octets_recus"] = _octets_recus
	d["_trames_recues"] = _trames_recues
	d["_trames_emises"] = _trames_emises
	d["_erreurs"] = _erreurs
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if str(d.get("marqueur", "")) != "v6-50":
		return false
	var v: Variant = d.get("_tampon", null)
	if typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_PACKED_INT64_ARRAY:
		return false
	var ints: Array = ["_octets_recus", "_trames_recues", "_trames_emises", "_erreurs"]
	for k: String in ints:
		if typeof(d.get(k, null)) != TYPE_INT:
			return false
	_tampon = PackedByteArray()
	var conv: PackedInt64Array = _conv_i64(v)
	for i: int in range(conv.size()):
		_tampon.append(conv[i] & 0xFF)
	_octets_recus = int(d.get("_octets_recus"))
	_trames_recues = int(d.get("_trames_recues"))
	_trames_emises = int(d.get("_trames_emises"))
	_erreurs = int(d.get("_erreurs"))
	return true

func _conv_i64(a: Variant) -> PackedInt64Array:
	var r: PackedInt64Array = PackedInt64Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = int(a[i])
	return r
func rapport() -> String:
	return "mux tcp : " + str(_trames_emises) + " trame(s) emise(s), " + str(_trames_recues) + " recue(s), " + str(_tampon.size()) + " octet(s) en attente"