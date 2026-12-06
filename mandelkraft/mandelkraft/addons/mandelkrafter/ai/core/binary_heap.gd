class_name BinaryHeap
extends RefCounted

## Tas binaire min sans allocation. Priorites et valeurs vivent dans
## deux tableaux plats pre-alloues alignes sur les memes index. Pousser
## et depiler sont O(log n) par remontee / descente par index : aucun
## objet alloue, aucune lambda, ordre total deterministe (a priorite
## egale, l entree la plus ancienne sort d abord).

const MAX_ENTREES: int = 4096

var _prio: PackedFloat64Array = PackedFloat64Array()
var _vals: PackedStringArray = PackedStringArray()
var _nb: int = 0

func _init(capacite: int = MAX_ENTREES) -> void:
	var c: int = clampi(capacite, 8, MAX_ENTREES)
	_prio.resize(c)
	_vals.resize(c)
	for i: int in range(c):
		_prio[i] = 0.0
		_vals[i] = ""

func pousser(priorite: float, valeur: String) -> bool:
	## insere une entree. faux si plein ou valeur vide.
	if _nb >= _prio.size():
		return false
	if valeur == "":
		return false
	var p: float = clampf(priorite, -1000000.0, 1000000.0)
	_prio[_nb] = p
	_vals[_nb] = valeur
	_nb += 1
	_monter(_nb - 1)
	return true

func depiler() -> Dictionary:
	## extrait l entree de priorite minimale. {ok, priorite, valeur}.
	if _nb == 0:
		return {"ok": false, "priorite": 0.0, "valeur": ""}
	var p: float = _prio[0]
	var v: String = _vals[0]
	_nb -= 1
	if _nb > 0:
		_prio[0] = _prio[_nb]
		_vals[0] = _vals[_nb]
		_descendre(0)
	return {"ok": true, "priorite": p, "valeur": v}

func sommet() -> Dictionary:
	## consulte le minimum sans depiler.
	if _nb == 0:
		return {"ok": false, "priorite": 0.0, "valeur": ""}
	return {"ok": true, "priorite": _prio[0], "valeur": _vals[0]}

func _monter(i: int) -> void:
	var i_courant: int = i
	while i_courant > 0:
		var parent: int = (i_courant - 1) >> 1
		if _prio[i_courant] < _prio[parent]:
			var tp: float = _prio[i_courant]
			var tv: String = _vals[i_courant]
			_prio[i_courant] = _prio[parent]
			_vals[i_courant] = _vals[parent]
			_prio[parent] = tp
			_vals[parent] = tv
			i_courant = parent
		else:
			break

func _descendre(i: int) -> void:
	var i_courant: int = i
	while i_courant < _nb:
		var gauche: int = i_courant * 2 + 1
		var droite: int = i_courant * 2 + 2
		var meilleur: int = i_courant
		if gauche < _nb and _prio[gauche] < _prio[meilleur]:
			meilleur = gauche
		if droite < _nb and _prio[droite] < _prio[meilleur]:
			meilleur = droite
		if meilleur == i_courant:
			break
		var tp: float = _prio[i_courant]
		var tv: String = _vals[i_courant]
		_prio[i_courant] = _prio[meilleur]
		_vals[i_courant] = _vals[meilleur]
		_prio[meilleur] = tp
		_vals[meilleur] = tv
		i_courant = meilleur

func taille() -> int:
	return _nb

func capacite() -> int:
	return _prio.size()

func vider() -> void:
	_nb = 0

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	var d: Dictionary = {"marqueur": "v6-50"}
	d["_prio"] = Array(_prio)
	d["_vals"] = Array(_vals)
	d["_nb"] = _nb
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if str(d.get("marqueur", "")) != "v6-50":
		return false
	var p: Variant = d.get("_prio", null)
	var s: Variant = d.get("_vals", null)
	if typeof(p) != TYPE_ARRAY and typeof(p) != TYPE_PACKED_FLOAT64_ARRAY:
		return false
	if typeof(s) != TYPE_ARRAY and typeof(s) != TYPE_PACKED_STRING_ARRAY:
		return false
	if typeof(d.get("_nb", null)) != TYPE_INT:
		return false
	var n: int = int(d.get("_nb"))
	if _conv_f64(p).size() != n or _conv_str(s).size() != n:
		return false
	_prio = _conv_f64(p)
	_vals = _conv_str(s)
	_nb = n
	return true

func _conv_f64(a: Variant) -> PackedFloat64Array:
	var r: PackedFloat64Array = PackedFloat64Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = float(a[i])
	return r

func _conv_str(a: Variant) -> PackedStringArray:
	var r: PackedStringArray = PackedStringArray()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = str(a[i])
	return r
func rapport() -> String:
	var s: Dictionary = sommet()
	if bool(s.get("ok", false)):
		return "tas : " + str(_nb) + " entree(s), sommet " + str(s.get("valeur", ""))
	return "tas : 0 entree(s)"