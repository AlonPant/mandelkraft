class_name PhysSolver
extends RefCounted

## Resolveur physique 2D deterministe sans allocation. Les corps vivent
## dans des tableaux plats pre-alloues (structure de tableaux, pas de
## tableau de structures) : positions, vitesses, rayons, masses inverses.
## Integration semi-implicite puis resolution des collisions cercle-cercle
## par impulsions sur un nombre fixe d iterations. Le pas est deterministe :
## aucune horloge reelle, meme entree = meme sortie.

const MAX_CORPS: int = 256
const GRAVITE_DEFAUT: float = 980.0
const ITERATIONS_DEFAUT: int = 4

var _pos: PackedVector2Array = PackedVector2Array()
var _vit: PackedVector2Array = PackedVector2Array()
var _rayon: PackedFloat64Array = PackedFloat64Array()
var _inv_masse: PackedFloat64Array = PackedFloat64Array()
var _nb: int = 0
var _gravite: Vector2 = Vector2(0.0, GRAVITE_DEFAUT)
var _restitution: float = 0.5
var _iterations: int = ITERATIONS_DEFAUT
var _collisions: int = 0

func _init(capacite: int = MAX_CORPS) -> void:
	var c: int = clampi(capacite, 2, MAX_CORPS)
	_pos.resize(c)
	_vit.resize(c)
	_rayon.resize(c)
	_inv_masse.resize(c)
	for i: int in range(c):
		_pos[i] = Vector2.ZERO
		_vit[i] = Vector2.ZERO
		_rayon[i] = 0.0
		_inv_masse[i] = 0.0

func ajouter_corps(position: Vector2, rayon: float, masse: float, vitesse: Vector2 = Vector2.ZERO) -> int:
	## ajoute un corps (masse 0 ou negative = statique). retourne l index
	## ou -1 si plein ou rayon invalide.
	if _nb >= _pos.size():
		return -1
	var r: float = rayon
	if r <= 0.0:
		return -1
	var im: float = 0.0
	if masse > 0.0:
		im = 1.0 / masse
	_pos[_nb] = position
	_vit[_nb] = vitesse
	_rayon[_nb] = r
	_inv_masse[_nb] = im
	_nb += 1
	return _nb - 1

func pas(dt: float) -> void:
	## un pas de simulation : integration puis collisions.
	var d: float = clampf(dt, 0.001, 0.1)
	for i: int in range(_nb):
		if _inv_masse[i] > 0.0:
			_vit[i] += _gravite * d
			_pos[i] += _vit[i] * d
	for tour: int in range(_iterations):
		_resoudre_collisions()

func _resoudre_collisions() -> void:
	for i: int in range(_nb):
		for j: int in range(i + 1, _nb):
			var delta: Vector2 = _pos[j] - _pos[i]
			var dist: float = delta.length()
			var somme: float = _rayon[i] + _rayon[j]
			if dist >= somme or dist <= 0.0001:
				continue
			var n: Vector2 = delta / dist
			var penetration: float = somme - dist
			var im_i: float = _inv_masse[i]
			var im_j: float = _inv_masse[j]
			var im_somme: float = im_i + im_j
			if im_somme <= 0.0:
				continue
			_pos[i] -= n * penetration * (im_i / im_somme)
			_pos[j] += n * penetration * (im_j / im_somme)
			var v_rel: Vector2 = _vit[j] - _vit[i]
			var v_n: float = v_rel.dot(n)
			if v_n < 0.0:
				var e: float = _restitution
				var imp: float = -(1.0 + e) * v_n / im_somme
				_vit[i] -= n * imp * im_i
				_vit[j] += n * imp * im_j
				_collisions += 1

func nb_corps() -> int:
	return _nb

func position(i: int) -> Vector2:
	if i < 0 or i >= _nb:
		return Vector2.ZERO
	return _pos[i]

func vitesse(i: int) -> Vector2:
	if i < 0 or i >= _nb:
		return Vector2.ZERO
	return _vit[i]

func definir_gravite(g: Vector2) -> void:
	_gravite = g

func definir_restitution(e: float) -> void:
	_restitution = clampf(e, 0.0, 1.0)

func collisions() -> int:
	return _collisions

func reset() -> void:
	for i: int in range(_pos.size()):
		_pos[i] = Vector2.ZERO
		_vit[i] = Vector2.ZERO
		_rayon[i] = 0.0
		_inv_masse[i] = 0.0
	_nb = 0
	_collisions = 0

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	## les Vector2 sont aplaties en tableaux de flottants, la gravite en deux champs.
	var d: Dictionary = {"marqueur": "v6-50"}
	var px: PackedFloat64Array = PackedFloat64Array()
	var py: PackedFloat64Array = PackedFloat64Array()
	var vx: PackedFloat64Array = PackedFloat64Array()
	var vy: PackedFloat64Array = PackedFloat64Array()
	for i: int in range(_nb):
		px.append(_pos[i].x)
		py.append(_pos[i].y)
		vx.append(_vit[i].x)
		vy.append(_vit[i].y)
	d["_pos_x"] = Array(px)
	d["_pos_y"] = Array(py)
	d["_vit_x"] = Array(vx)
	d["_vit_y"] = Array(vy)
	d["_rayon"] = Array(_rayon)
	d["_inv_masse"] = Array(_inv_masse)
	d["_nb"] = _nb
	d["_gravite_x"] = _gravite.x
	d["_gravite_y"] = _gravite.y
	d["_restitution"] = _restitution
	d["_iterations"] = _iterations
	d["_collisions"] = _collisions
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if str(d.get("marqueur", "")) != "v6-50":
		return false
	var pxa: Variant = d.get("_pos_x", null)
	var pya: Variant = d.get("_pos_y", null)
	var vxa: Variant = d.get("_vit_x", null)
	var vya: Variant = d.get("_vit_y", null)
	var ra: Variant = d.get("_rayon", null)
	var im: Variant = d.get("_inv_masse", null)
	if typeof(pxa) != TYPE_ARRAY or typeof(pya) != TYPE_ARRAY:
		return false
	if typeof(vxa) != TYPE_ARRAY or typeof(vya) != TYPE_ARRAY:
		return false
	if typeof(ra) != TYPE_ARRAY and typeof(ra) != TYPE_PACKED_FLOAT64_ARRAY:
		return false
	if typeof(im) != TYPE_ARRAY and typeof(im) != TYPE_PACKED_FLOAT64_ARRAY:
		return false
	if typeof(d.get("_nb", null)) != TYPE_INT:
		return false
	var gx: Variant = d.get("_gravite_x", null)
	var gy: Variant = d.get("_gravite_y", null)
	if typeof(gx) != TYPE_FLOAT and typeof(gx) != TYPE_INT:
		return false
	if typeof(gy) != TYPE_FLOAT and typeof(gy) != TYPE_INT:
		return false
	var rest: Variant = d.get("_restitution", null)
	if typeof(rest) != TYPE_FLOAT and typeof(rest) != TYPE_INT:
		return false
	if typeof(d.get("_iterations", null)) != TYPE_INT:
		return false
	if typeof(d.get("_collisions", null)) != TYPE_INT:
		return false
	var n: int = int(d.get("_nb"))
	if pxa.size() != n or pya.size() != n or vxa.size() != n or vya.size() != n or _conv_f64(ra).size() != n or _conv_f64(im).size() != n:
		return false
	_pos = PackedVector2Array()
	_vit = PackedVector2Array()
	for i: int in range(n):
		_pos.append(Vector2(float(pxa[i]), float(pya[i])))
		_vit.append(Vector2(float(vxa[i]), float(vya[i])))
	_rayon = _conv_f64(ra)
	_inv_masse = _conv_f64(im)
	_nb = n
	_gravite = Vector2(float(gx), float(gy))
	_restitution = float(rest)
	_iterations = int(d.get("_iterations"))
	_collisions = int(d.get("_collisions"))
	return true

func _conv_f64(a: Variant) -> PackedFloat64Array:
	var r: PackedFloat64Array = PackedFloat64Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = float(a[i])
	return r
func rapport() -> String:
	return "physique : " + str(_nb) + " corps, gravite " + str(_gravite.y) + ", restitution " + str(_restitution) + ", " + str(_collisions) + " collision(s)"