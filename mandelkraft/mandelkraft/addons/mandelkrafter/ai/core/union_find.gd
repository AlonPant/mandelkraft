class_name UnionFind
extends RefCounted

## Ensemble disjoints (union-find) par tableaux plats, union par taille
## et compression de chemin. Elements : entiers de 0 a n-1. Aucune
## allocation apres redemarrer, utilisable depuis un thread du pool.

const MAX_ELEMENTS: int = 100000

var _parent: PackedInt64Array = PackedInt64Array()
var _taille: PackedInt64Array = PackedInt64Array()
var _groupes: int = 0

func _init(n: int = 0) -> void:
	redemarrer(n)

func redemarrer(n: int) -> void:
	## n elements isoles (n borne 0 a 100000).
	var k: int = clampi(n, 0, MAX_ELEMENTS)
	_parent.resize(k)
	_taille.resize(k)
	for i: int in range(k):
		_parent[i] = i
		_taille[i] = 1
	_groupes = k

func trouver(x: int) -> int:
	## representant du groupe de x (-1 hors bornes), chemin compresse.
	if x < 0 or x >= _parent.size():
		return -1
	var racine: int = x
	while int(_parent[racine]) != racine:
		racine = int(_parent[racine])
	var courant: int = x
	while int(_parent[courant]) != racine:
		var suivant: int = int(_parent[courant])
		_parent[courant] = racine
		courant = suivant
	return racine

func union(a: int, b: int) -> bool:
	## fusionne les groupes de a et b (true si deux groupes differents fusionnes).
	var ra: int = trouver(a)
	var rb: int = trouver(b)
	if ra < 0 or rb < 0:
		return false
	if ra == rb:
		return false
	if int(_taille[ra]) < int(_taille[rb]):
		var tmp: int = ra
		ra = rb
		rb = tmp
	_parent[rb] = ra
	_taille[ra] = int(_taille[ra]) + int(_taille[rb])
	_groupes -= 1
	return true

func connectes(a: int, b: int) -> bool:
	## true si a et b appartiennent au meme groupe.
	var ra: int = trouver(a)
	var rb: int = trouver(b)
	if ra < 0 or rb < 0:
		return false
	return ra == rb

func taille_groupe(x: int) -> int:
	## nombre d elements du groupe de x (0 hors bornes).
	var r: int = trouver(x)
	if r < 0:
		return 0
	return int(_taille[r])

func groupes() -> int:
	## nombre de groupes distincts.
	return _groupes

func elements() -> int:
	## nombre total d elements.
	return _parent.size()

func rapport() -> String:
	return "union-find pret : " + str(_groupes) + " groupe(s) sur " + str(_parent.size()) + " element(s)"