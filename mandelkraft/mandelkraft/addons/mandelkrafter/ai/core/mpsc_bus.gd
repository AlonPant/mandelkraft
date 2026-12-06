class_name MpscBus
extends RefCounted

## Bus multi-producteurs / consommateur unique sans verrou. Chaque
## producteur possede son propre anneau pre-alloue : les producteurs ne
## partagent AUCUN tampon d ecriture (pas de mutex necessaire), le
## consommateur unique draine les anneaux a tour de role. Complete
## AgentEventBus (multiagent) cote moteur sans allocation.

const MAX_PRODUCTEURS: int = 8
const MAX_ANNEAU: int = 64
const MSG_MAX: int = 512
var _noms: PackedStringArray = PackedStringArray()
var _anneaux: Array = []
var _tetes: PackedInt32Array = PackedInt32Array()
var _nb: PackedInt32Array = PackedInt32Array()
var _tour: int = 0
var _publies: int = 0
var _consommes: int = 0
var _perdus: int = 0

func _init() -> void:
	_noms.resize(MAX_PRODUCTEURS)
	_tetes.resize(MAX_PRODUCTEURS)
	_nb.resize(MAX_PRODUCTEURS)
	for i: int in range(MAX_PRODUCTEURS):
		_noms[i] = ""
		_tetes[i] = 0
		_nb[i] = 0
		_anneaux.append(PackedStringArray())

func _slot(producteur: String) -> int:
	var p: String = producteur.strip_edges()
	if p == "" or p.length() > 16:
		return -1
	for i: int in range(MAX_PRODUCTEURS):
		if _noms[i] == p:
			return i
	for i: int in range(MAX_PRODUCTEURS):
		if _noms[i] == "":
			_noms[i] = p
			_anneaux[i].resize(MAX_ANNEAU)
			for k: int in range(MAX_ANNEAU):
				_anneaux[i][k] = ""
			return i
	return -1

func publier(producteur: String, donnees: String) -> bool:
	## publie un message dans l anneau du producteur (ecrasement du plus
	## ancien si sature). retourne false si producteur invalide.
	var s: int = _slot(producteur)
	if s < 0:
		return false
	var d: String = donnees.strip_edges()
	if d == "":
		return false
	if d.length() > MSG_MAX:
		d = d.substr(0, MSG_MAX)
	_anneaux[s][_tetes[s]] = d
	_tetes[s] = (_tetes[s] + 1) % MAX_ANNEAU
	if _nb[s] < MAX_ANNEAU:
		_nb[s] += 1
	else:
		_perdus += 1
	_publies += 1
	return true

func consommer(limite: int = 16) -> PackedStringArray:
	## draine jusqu a limite messages, anneaux servis a tour de role.
	var l: int = clampi(limite, 1, 256)
	var sorties: PackedStringArray = PackedStringArray()
	var passes: int = 0
	while sorties.size() < l and passes < MAX_PRODUCTEURS * 2:
		var s: int = _tour % MAX_PRODUCTEURS
		_tour += 1
		passes += 1
		if _nb[s] > 0:
			var idx: int = (_tetes[s] - _nb[s] + MAX_ANNEAU * 2) % MAX_ANNEAU
			sorties.append(_noms[s] + ">" + _anneaux[s][idx])
			_anneaux[s][idx] = ""
			_nb[s] -= 1
			_consommes += 1
	return sorties

func en_attente() -> int:
	var total: int = 0
	for i: int in range(MAX_PRODUCTEURS):
		total += _nb[i]
	return total

func producteurs() -> PackedStringArray:
	var sortis: PackedStringArray = PackedStringArray()
	for i: int in range(MAX_PRODUCTEURS):
		if _noms[i] != "":
			sortis.append(_noms[i])
	return sortis

func stats() -> Dictionary:
	return {"publies": _publies, "consommes": _consommes, "perdus": _perdus, "en_attente": en_attente()}

func reset() -> void:
	for i: int in range(MAX_PRODUCTEURS):
		_noms[i] = ""
		_tetes[i] = 0
		_nb[i] = 0
		for k: int in range(_anneaux[i].size()):
			_anneaux[i][k] = ""
	_tour = 0
	_publies = 0
	_consommes = 0
	_perdus = 0

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	## _anneaux est un tableau d anneaux : chaque anneau devient un tableau.
	var d: Dictionary = {"marqueur": "v6-50"}
	d["_noms"] = Array(_noms)
	var anneaux: Array = Array()
	for i: int in range(_anneaux.size()):
		anneaux.append(Array(_anneaux[i]))
	d["_anneaux"] = anneaux
	d["_tetes"] = Array(_tetes)
	d["_nb"] = Array(_nb)
	d["_tour"] = _tour
	d["_publies"] = _publies
	d["_consommes"] = _consommes
	d["_perdus"] = _perdus
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if str(d.get("marqueur", "")) != "v6-50":
		return false
	var n: Variant = d.get("_noms", null)
	if typeof(n) != TYPE_ARRAY and typeof(n) != TYPE_PACKED_STRING_ARRAY:
		return false
	var an: Variant = d.get("_anneaux", null)
	if typeof(an) != TYPE_ARRAY:
		return false
	var t: Variant = d.get("_tetes", null)
	var nb: Variant = d.get("_nb", null)
	if typeof(t) != TYPE_ARRAY and typeof(t) != TYPE_PACKED_INT32_ARRAY:
		return false
	if typeof(nb) != TYPE_ARRAY and typeof(nb) != TYPE_PACKED_INT32_ARRAY:
		return false
	var ints: Array = ["_tour", "_publies", "_consommes", "_perdus"]
	for k: String in ints:
		if typeof(d.get(k, null)) != TYPE_INT:
			return false
	var nn: int = _conv_i32(t).size()
	if _conv_i32(nb).size() != nn or _conv_str(n).size() != nn or an.size() != nn:
		return false
	_noms = _conv_str(n)
	var anew: Array = Array()
	for i2: int in range(an.size()):
		if typeof(an[i2]) != TYPE_ARRAY and typeof(an[i2]) != TYPE_PACKED_STRING_ARRAY:
			return false
		anew.append(_conv_str(an[i2]))
	_anneaux = anew
	_tetes = _conv_i32(t)
	_nb = _conv_i32(nb)
	_tour = int(d.get("_tour"))
	_publies = int(d.get("_publies"))
	_consommes = int(d.get("_consommes"))
	_perdus = int(d.get("_perdus"))
	return true

func _conv_i32(a: Variant) -> PackedInt32Array:
	var r: PackedInt32Array = PackedInt32Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = int(a[i])
	return r

func _conv_str(a: Variant) -> PackedStringArray:
	var r: PackedStringArray = PackedStringArray()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = str(a[i])
	return r
func rapport() -> String:
	return "bus mpsc : " + str(en_attente()) + " message(s) en attente, " + str(_publies) + " publie(s), " + str(_consommes) + " consomme(s), " + str(_perdus) + " perdu(s)"