class_name RollingStats
extends RefCounted

## Statistiques glissantes sans allocation. Les valeurs vivent dans un
## anneau pre-alloue : enregistrer n alloue rien, ecrase la plus ancienne
## quand la fenetre est pleine. Moyenne, ecart-type, min et max sont
## calcules en une seconde passe bornee par la fenetre : aucune liste
## intermediaire, aucun objet alloue.

const MAX_FENETRE: int = 1024

var _valeurs: PackedFloat64Array = PackedFloat64Array()
var _tete: int = 0
var _nb: int = 0
var _fenetre: int = 64

func _init(fenetre: int = 64) -> void:
	_fenetre = clampi(fenetre, 2, MAX_FENETRE)
	_valeurs.resize(_fenetre)
	for i: int in range(_fenetre):
		_valeurs[i] = 0.0

func enregistrer(v: float) -> void:
	## enregistre une valeur O(1) (ecrasement de la plus ancienne).
	_valeurs[_tete] = clampf(v, -1000000000.0, 1000000000.0)
	_tete = (_tete + 1) % _fenetre
	if _nb < _fenetre:
		_nb += 1

func moyenne() -> float:
	if _nb == 0:
		return 0.0
	var somme: float = 0.0
	for i: int in range(_nb):
		somme += _valeurs[i]
	return somme / float(_nb)

func ecart_type() -> float:
	## ecart-type de population sur la fenetre courante.
	if _nb == 0:
		return 0.0
	var m: float = moyenne()
	var somme: float = 0.0
	for i: int in range(_nb):
		var d: float = _valeurs[i] - m
		somme += d * d
	return sqrt(somme / float(_nb))

func min_v() -> float:
	if _nb == 0:
		return 0.0
	var m: float = _valeurs[0]
	for i: int in range(1, _nb):
		if _valeurs[i] < m:
			m = _valeurs[i]
	return m

func max_v() -> float:
	if _nb == 0:
		return 0.0
	var m: float = _valeurs[0]
	for i: int in range(1, _nb):
		if _valeurs[i] > m:
			m = _valeurs[i]
	return m

func count() -> int:
	return _nb

func fenetre() -> int:
	return _fenetre

func vider() -> void:
	for i: int in range(_fenetre):
		_valeurs[i] = 0.0
	_tete = 0
	_nb = 0

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	var d: Dictionary = {"marqueur": "v6-50"}
	d["_valeurs"] = Array(_valeurs)
	d["_tete"] = _tete
	d["_nb"] = _nb
	d["_fenetre"] = _fenetre
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if str(d.get("marqueur", "")) != "v6-50":
		return false
	var v: Variant = d.get("_valeurs", null)
	if typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_PACKED_FLOAT64_ARRAY:
		return false
	if typeof(d.get("_tete", null)) != TYPE_INT:
		return false
	if typeof(d.get("_nb", null)) != TYPE_INT:
		return false
	if typeof(d.get("_fenetre", null)) != TYPE_INT:
		return false
	_valeurs = _conv_f64(v)
	_tete = int(d.get("_tete"))
	_nb = int(d.get("_nb"))
	_fenetre = int(d.get("_fenetre"))
	return true

func _conv_f64(a: Variant) -> PackedFloat64Array:
	var r: PackedFloat64Array = PackedFloat64Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = float(a[i])
	return r
func rapport() -> String:
	return "stats glissantes : " + str(_nb) + "/" + str(_fenetre) + " valeur(s), moyenne " + String.num(moyenne(), 2) + ", ecart-type " + String.num(ecart_type(), 2)