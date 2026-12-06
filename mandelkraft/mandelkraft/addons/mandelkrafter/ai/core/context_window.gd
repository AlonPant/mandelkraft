class_name ContextWindow
extends RefCounted

## Fenetrage glissant de contexte sans allocation. Les tours sont stockes
## dans un anneau pre-alloue de taille fixe (ecrasement du plus ancien,
## aucune reallocation), la tete de prompt systeme est toujours conservee
## en premier, la fenetre est construite par budget de caracteres avec un
## simple comptage (aucune copie intermediaire).

const MAX_TOURS: int = 64
const TETE_MAX: int = 2000

var _anneau: PackedStringArray = PackedStringArray()
var _tete_idx: int = 0
var _nb: int = 0
var _total_ajoutes: int = 0
var _total_ecartes: int = 0
var _tete: String = ""

func _init(taille: int = MAX_TOURS) -> void:
	var t: int = clampi(taille, 4, MAX_TOURS)
	_anneau.resize(t)
	for i: int in range(_anneau.size()):
		_anneau[i] = ""

func definir_tete(prompt_systeme: String) -> void:
	## fige la tete de prompt (toujours conservee en premier).
	_tete = prompt_systeme.substr(0, TETE_MAX)

func ajouter(tour: String) -> void:
	## empile un tour dans l anneau (ecrasement du plus ancien si plein).
	var t: String = tour.strip_edges()
	if t == "":
		return
	_anneau[_tete_idx] = t
	_tete_idx = (_tete_idx + 1) % _anneau.size()
	if _nb < _anneau.size():
		_nb += 1
	else:
		_total_ecartes += 1
	_total_ajoutes += 1

func construire(budget_car: int) -> Dictionary:
	## fenetre glissante : tete + tours les plus recents dans le budget.
	## retour {ok, fenetre, tours_conserves, tours_ecartes, taille}.
	var b: int = clampi(budget_car, 256, 262144)
	var morceaux: PackedStringArray = PackedStringArray()
	var utilise: int = 0
	if _tete != "":
		morceaux.append(_tete)
		utilise = _tete.length()
	var conserves: int = 0
	var ecartes: int = 0
	# parcours du plus recent au plus ancien dans l anneau.
	for k: int in range(_nb):
		var idx: int = (_tete_idx - 1 - k + _anneau.size() * 2) % _anneau.size()
		var tour: String = _anneau[idx]
		var cout: int = tour.length() + 1
		if utilise + cout > b:
			ecartes += 1
			continue
		morceaux.append(tour)
		utilise += cout
		conserves += 1
	# remise dans l ordre chronologique (les morceaux apres la tete sont
	# en ordre inverse).
	var corps: PackedStringArray = PackedStringArray()
	for j: int in range(1, morceaux.size()):
		corps.append(morceaux[morceaux.size() - j])
	var fenetre: String = ""
	if _tete != "":
		fenetre = _tete
	for j: int in range(corps.size()):
		fenetre += "\n" + corps[j]
	return {"ok": true, "fenetre": fenetre, "tours_conserves": conserves, "tours_ecartes": ecartes, "taille": fenetre.length()}

func tours() -> int:
	return _nb

func capacite() -> int:
	return _anneau.size()

func stats() -> Dictionary:
	return {"ajoutes": _total_ajoutes, "ecartes": _total_ecartes, "en_anneau": _nb, "capacite": _anneau.size()}

func reset() -> void:
	for i: int in range(_anneau.size()):
		_anneau[i] = ""
	_tete_idx = 0
	_nb = 0
	_total_ajoutes = 0
	_total_ecartes = 0

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	var d: Dictionary = {"marqueur": "v6-50"}
	d["_anneau"] = Array(_anneau)
	d["_tete_idx"] = _tete_idx
	d["_nb"] = _nb
	d["_total_ajoutes"] = _total_ajoutes
	d["_total_ecartes"] = _total_ecartes
	d["_tete"] = _tete
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if str(d.get("marqueur", "")) != "v6-50":
		return false
	var v: Variant = d.get("_anneau", null)
	if typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_PACKED_STRING_ARRAY:
		return false
	var ints: Array = ["_tete_idx", "_nb", "_total_ajoutes", "_total_ecartes"]
	for k: String in ints:
		if typeof(d.get(k, null)) != TYPE_INT:
			return false
	if typeof(d.get("_tete", null)) != TYPE_STRING:
		return false
	_anneau = _conv_str(v)
	_tete_idx = int(d.get("_tete_idx"))
	_nb = int(d.get("_nb"))
	_total_ajoutes = int(d.get("_total_ajoutes"))
	_total_ecartes = int(d.get("_total_ecartes"))
	_tete = str(d.get("_tete"))
	return true

func _conv_str(a: Variant) -> PackedStringArray:
	var r: PackedStringArray = PackedStringArray()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = str(a[i])
	return r
func rapport() -> String:
	return "fenetre contexte : " + str(_nb) + "/" + str(_anneau.size()) + " tour(s), " + str(_total_ajoutes) + " ajoute(s), " + str(_total_ecartes) + " ecarte(s)"