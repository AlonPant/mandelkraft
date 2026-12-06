class_name FlatGrid
extends RefCounted

## Grille 2D plate sans allocation. Les cellules vivent dans un
## PackedInt32Array fixe de largeur x hauteur. La region (composante
## connexe de cellules de meme valeur) est mesuree par remplissage
## iteratif a pile explicite pre-allouee, avec marquage par generation :
## aucun objet alloue pendant le parcours, aucune recursion.

const CELLULES_MAX: int = 1048576

var _cellules: PackedInt32Array = PackedInt32Array()
var _visite: PackedInt32Array = PackedInt32Array()
var _pile: PackedInt32Array = PackedInt32Array()
var _generation: int = 0
var _largeur: int = 0
var _hauteur: int = 0

func _init(l: int, h: int) -> void:
	var lw: int = clampi(l, 1, 1024)
	var hh: int = clampi(h, 1, 1024)
	while lw * hh > CELLULES_MAX:
		if lw > hh:
			lw = lw / 2
		else:
			hh = hh / 2
	_largeur = lw
	_hauteur = hh
	var n: int = _largeur * _hauteur
	_cellules.resize(n)
	_visite.resize(n)
	_pile.resize(n)
	for i: int in range(n):
		_cellules[i] = 0
		_visite[i] = 0
		_pile[i] = 0

func _index(x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= _largeur or y >= _hauteur:
		return -1
	return y * _largeur + x

func definir(x: int, y: int, v: int) -> bool:
	## pose une valeur de cellule (hors bornes refuse).
	var i: int = _index(x, y)
	if i < 0:
		return false
	_cellules[i] = v
	return true

func valeur(x: int, y: int) -> int:
	## lit une cellule (hors bornes = -1).
	var i: int = _index(x, y)
	if i < 0:
		return -1
	return _cellules[i]

func remplir(v: int) -> void:
	for i: int in range(_cellules.size()):
		_cellules[i] = v

func compter(v: int) -> int:
	var total: int = 0
	for i: int in range(_cellules.size()):
		if _cellules[i] == v:
			total += 1
	return total

func voisins(x: int, y: int) -> PackedInt32Array:
	## les 4 voisins 4-directions (-1 hors grille), ordre haut, bas,
	## gauche, droite.
	var sortis: PackedInt32Array = PackedInt32Array()
	sortis.append(valeur(x, y - 1))
	sortis.append(valeur(x, y + 1))
	sortis.append(valeur(x - 1, y))
	sortis.append(valeur(x + 1, y))
	return sortis

func region(x: int, y: int) -> int:
	## taille de la composante connexe 4-directions contenant (x, y).
	## hors bornes ou cellule vide = 0.
	var depart: int = _index(x, y)
	if depart < 0:
		return 0
	var v: int = _cellules[depart]
	if v == 0:
		return 0
	_generation += 1
	var sommet: int = 0
	_pile[sommet] = depart
	sommet += 1
	_visite[depart] = _generation
	var total: int = 0
	while sommet > 0:
		sommet -= 1
		var i: int = _pile[sommet]
		total += 1
		var cx: int = i % _largeur
		var j: int = i - _largeur
		if j >= 0 and _visite[j] != _generation and _cellules[j] == v:
			_visite[j] = _generation
			_pile[sommet] = j
			sommet += 1
		j = i + _largeur
		if j < _cellules.size() and _visite[j] != _generation and _cellules[j] == v:
			_visite[j] = _generation
			_pile[sommet] = j
			sommet += 1
		if cx > 0:
			j = i - 1
			if _visite[j] != _generation and _cellules[j] == v:
				_visite[j] = _generation
				_pile[sommet] = j
				sommet += 1
		if cx < _largeur - 1:
			j = i + 1
			if _visite[j] != _generation and _cellules[j] == v:
				_visite[j] = _generation
				_pile[sommet] = j
				sommet += 1
	return total

func largeur() -> int:
	return _largeur

func hauteur() -> int:
	return _hauteur

func vers_dico() -> Dictionary:
	## instantane complet de l etat utile, types serialisables (crashkit, sessionkit).
	## _visite et _pile sont des tampons de travail, jamais instantanies.
	var d: Dictionary = {"marqueur": "v6-50"}
	d["_cellules"] = Array(_cellules)
	d["_generation"] = _generation
	d["_largeur"] = _largeur
	d["_hauteur"] = _hauteur
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if str(d.get("marqueur", "")) != "v6-50":
		return false
	var v: Variant = d.get("_cellules", null)
	if typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_PACKED_INT32_ARRAY:
		return false
	if typeof(d.get("_generation", null)) != TYPE_INT:
		return false
	if typeof(d.get("_largeur", null)) != TYPE_INT:
		return false
	if typeof(d.get("_hauteur", null)) != TYPE_INT:
		return false
	var l: int = int(d.get("_largeur"))
	var h: int = int(d.get("_hauteur"))
	if l <= 0 or h <= 0 or l * h != _conv_i32(v).size():
		return false
	_cellules = _conv_i32(v)
	_generation = int(d.get("_generation"))
	_largeur = l
	_hauteur = h
	_visite = PackedInt32Array()
	_visite.resize(l * h)
	_pile = PackedInt32Array()
	_pile.resize(l * h)
	return true

func _conv_i32(a: Variant) -> PackedInt32Array:
	var r: PackedInt32Array = PackedInt32Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = int(a[i])
	return r
func rapport() -> String:
	return "grille : " + str(_largeur) + "x" + str(_hauteur) + ", cellules non nulles " + str(_cellules.size() - compter(0))